import Flutter
import UIKit

private final class DockHostView: UIView {
  var onWindowChanged: (() -> Void)?
  var tabBarProvider: (() -> UITabBar?)?

  override func didMoveToWindow() {
    super.didMoveToWindow()
    onWindowChanged?()
  }

  override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
    guard let tabBar = tabBarProvider?(), tabBar.window != nil, !tabBar.bounds.isEmpty else {
      return super.hitTest(point, with: event)
    }
    let tabBarPoint = convert(point, to: tabBar)
    if tabBar.bounds.insetBy(dx: -12, dy: -12).contains(tabBarPoint) {
      return super.hitTest(point, with: event)
    }
    return nil
  }
}

final class LiquidGlassTabBarViewFactory: NSObject, FlutterPlatformViewFactory {
  private let messenger: FlutterBinaryMessenger

  init(messenger: FlutterBinaryMessenger) {
    self.messenger = messenger
    super.init()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    return LiquidGlassTabBarView(
      frame: frame,
      viewId: viewId,
      args: args,
      messenger: messenger
    )
  }

  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    return FlutterStandardMessageCodec.sharedInstance()
  }
}

final class LiquidGlassTabBarView: NSObject, FlutterPlatformView, UITabBarControllerDelegate {
  private let containerView: DockHostView
  private let tabBarController: UITabBarController
  private let channel: FlutterMethodChannel

  private var currentSelectedIndex: Int = 0
  private var lastItemSignatures: [String] = []

  init(
    frame: CGRect,
    viewId: Int64,
    args: Any?,
    messenger: FlutterBinaryMessenger
  ) {
    containerView = DockHostView(frame: frame)
    tabBarController = UITabBarController()
    channel = FlutterMethodChannel(
      name: "slive/glass_tab_bar_\(viewId)",
      binaryMessenger: messenger
    )
    super.init()

    containerView.isOpaque = false
    containerView.backgroundColor = .clear
    containerView.clipsToBounds = false
    containerView.tabBarProvider = { [weak self] in
      self?.tabBarController.tabBar
    }

    tabBarController.loadViewIfNeeded()
    tabBarController.view.backgroundColor = .clear
    tabBarController.view.isOpaque = false
    tabBarController.view.clipsToBounds = false
    tabBarController.delegate = self

    // Keep the floating bottom dock on iPad/regular widths instead of switching to a top tab bar.
    if #available(iOS 17.0, *) {
      tabBarController.traitOverrides.horizontalSizeClass = .compact
    }
    if #available(iOS 18.0, *) {
      tabBarController.mode = .tabBar
    }

    configureLegacyAppearanceIfNeeded()

    tabBarController.view.frame = containerView.bounds
    tabBarController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    containerView.addSubview(tabBarController.view)

    containerView.onWindowChanged = { [weak self] in
      self?.updateContainment()
    }

    if let params = args as? [String: Any] {
      apply(params: params)
    }

    channel.setMethodCallHandler { [weak self] call, result in
      guard let self = self else {
        result(nil)
        return
      }
      if call.method == "update", let params = call.arguments as? [String: Any] {
        DispatchQueue.main.async {
          self.apply(params: params)
          result(nil)
        }
      } else {
        result(FlutterMethodNotImplemented)
      }
    }
  }

  deinit {
    tabBarController.delegate = nil
    channel.setMethodCallHandler(nil)
    if tabBarController.parent != nil {
      detachController()
    }
  }

  func view() -> UIView {
    return containerView
  }

  private func configureLegacyAppearanceIfNeeded() {
    #if compiler(>=6.2)
    if #available(iOS 26.0, *) {
      // Leave appearance under UIKit's full control so iOS 26 renders the native
      // full-size floating Liquid Glass dock, margins, and drag lensing.
      return
    }
    #endif

    let appearance = UITabBarAppearance()
    appearance.configureWithDefaultBackground()
    tabBarController.tabBar.standardAppearance = appearance
    tabBarController.tabBar.scrollEdgeAppearance = appearance
  }

  private func findParentViewController() -> UIViewController? {
    var responder: UIResponder? = containerView.next
    while let current = responder {
      if let viewController = current as? UIViewController {
        return viewController
      }
      responder = current.next
    }
    return containerView.window?.rootViewController
  }

  private func updateContainment() {
    if containerView.window != nil,
       tabBarController.parent == nil,
       let parent = findParentViewController() {
      tabBarController.view.removeFromSuperview()
      parent.addChild(tabBarController)
      tabBarController.view.frame = containerView.bounds
      tabBarController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
      containerView.addSubview(tabBarController.view)
      tabBarController.didMove(toParent: parent)
    } else if containerView.window == nil, tabBarController.parent != nil {
      detachController()
    }
  }

  private func detachController() {
    tabBarController.willMove(toParent: nil)
    tabBarController.view.removeFromSuperview()
    tabBarController.removeFromParent()
  }

  private func apply(params: [String: Any]) {
    let isDark = LiquidGlassHelper.bool(params, key: "isDark", default: false)
    let interfaceStyle: UIUserInterfaceStyle = isDark ? .dark : .light
    containerView.overrideUserInterfaceStyle = interfaceStyle
    tabBarController.overrideUserInterfaceStyle = interfaceStyle
    tabBarController.tabBar.overrideUserInterfaceStyle = interfaceStyle

    if let tint = LiquidGlassHelper.color(fromARGB: params["tintColor"]) {
      tabBarController.tabBar.tintColor = tint
    }

    if let rawItems = params["items"] as? [[String: Any]] {
      let signatures = rawItems.map { item -> String in
        let title = item["title"] as? String ?? ""
        let symbol = item["sfSymbol"] as? String ?? ""
        let activeSymbol = item["activeSfSymbol"] as? String ?? ""
        return "\(title)|\(symbol)|\(activeSymbol)"
      }

      if signatures != lastItemSignatures {
        lastItemSignatures = signatures
        let controllers: [UIViewController] = rawItems.enumerated().map { idx, item in
          let title = item["title"] as? String ?? ""
          let symbol = item["sfSymbol"] as? String ?? "circle"
          let activeSymbol = item["activeSfSymbol"] as? String ?? symbol
          let image = UIImage(systemName: symbol)
          let selectedImage = UIImage(systemName: activeSymbol) ?? image

          let page = UIViewController()
          page.view.backgroundColor = .clear
          page.view.isOpaque = false
          page.view.isUserInteractionEnabled = false
          page.tabBarItem = UITabBarItem(
            title: title,
            image: image,
            selectedImage: selectedImage
          )
          page.tabBarItem.tag = idx
          return page
        }
        tabBarController.setViewControllers(controllers, animated: false)
        tabBarController.customizableViewControllers = []
      }
    }

    let selectedIndex = LiquidGlassHelper.int(
      params,
      key: "selectedIndex",
      default: currentSelectedIndex
    )
    if let controllers = tabBarController.viewControllers,
       selectedIndex >= 0,
       selectedIndex < controllers.count {
      currentSelectedIndex = selectedIndex
      if tabBarController.selectedIndex != selectedIndex {
        tabBarController.selectedIndex = selectedIndex
      }
    }
  }

  func tabBarController(
    _ tabBarController: UITabBarController,
    shouldSelect viewController: UIViewController
  ) -> Bool {
    guard let tappedIndex = tabBarController.viewControllers?.firstIndex(of: viewController) else {
      return true
    }
    if tappedIndex == currentSelectedIndex {
      channel.invokeMethod("onReselect", arguments: ["index": tappedIndex])
    } else {
      currentSelectedIndex = tappedIndex
      channel.invokeMethod("onSelect", arguments: ["index": tappedIndex])
    }
    return true
  }

  func tabBarController(
    _ tabBarController: UITabBarController,
    didSelect viewController: UIViewController
  ) {
    guard let selectedIndex = tabBarController.viewControllers?.firstIndex(of: viewController) else {
      return
    }
    if selectedIndex != currentSelectedIndex {
      currentSelectedIndex = selectedIndex
      channel.invokeMethod("onSelect", arguments: ["index": selectedIndex])
    }
  }
}
