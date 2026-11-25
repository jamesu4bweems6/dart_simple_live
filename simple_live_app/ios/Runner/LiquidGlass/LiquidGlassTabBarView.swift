import Flutter
import UIKit

private final class StandaloneLiquidGlassTabBar: UITabBar {
  override func sizeThatFits(_ size: CGSize) -> CGSize {
    var fitted = super.sizeThatFits(size)
    if size.height > 0 {
      fitted.height = max(fitted.height, size.height)
    }
    return fitted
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

final class LiquidGlassTabBarView: NSObject, FlutterPlatformView, UITabBarDelegate {
  private let containerView: UIView
  private let tabBar: StandaloneLiquidGlassTabBar
  private let channel: FlutterMethodChannel

  private var currentSelectedIndex: Int = 0
  private var lastItemSignatures: [String] = []

  init(
    frame: CGRect,
    viewId: Int64,
    args: Any?,
    messenger: FlutterBinaryMessenger
  ) {
    containerView = UIView(frame: frame)
    tabBar = StandaloneLiquidGlassTabBar(frame: .zero)
    channel = FlutterMethodChannel(
      name: "slive/glass_tab_bar_\(viewId)",
      binaryMessenger: messenger
    )
    super.init()

    containerView.isOpaque = false
    containerView.backgroundColor = .clear
    containerView.clipsToBounds = false

    tabBar.translatesAutoresizingMaskIntoConstraints = false
    tabBar.delegate = self
    tabBar.isTranslucent = true
    tabBar.clipsToBounds = false

    configureAppearance()
    containerView.addSubview(tabBar)

    NSLayoutConstraint.activate([
      tabBar.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
      tabBar.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
      tabBar.topAnchor.constraint(equalTo: containerView.topAnchor),
      tabBar.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
    ])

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
    tabBar.delegate = nil
    channel.setMethodCallHandler(nil)
  }

  func view() -> UIView {
    return containerView
  }

  private func configureAppearance() {
    #if compiler(>=6.2)
    if #available(iOS 26.0, *) {
      // Preserve iOS 26 system Liquid Glass floating tab bar platter and drag lensing.
      return
    }
    #endif

    let appearance = UITabBarAppearance()
    appearance.configureWithDefaultBackground()
    tabBar.standardAppearance = appearance
    tabBar.scrollEdgeAppearance = appearance
  }

  private func apply(params: [String: Any]) {
    let isDark = LiquidGlassHelper.bool(params, key: "isDark", default: false)
    let interfaceStyle: UIUserInterfaceStyle = isDark ? .dark : .light
    containerView.overrideUserInterfaceStyle = interfaceStyle
    tabBar.overrideUserInterfaceStyle = interfaceStyle

    if let tint = LiquidGlassHelper.color(fromARGB: params["tintColor"]) {
      tabBar.tintColor = tint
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
        let barItems: [UITabBarItem] = rawItems.enumerated().map { idx, item in
          let title = item["title"] as? String ?? ""
          let symbol = item["sfSymbol"] as? String ?? "circle"
          let activeSymbol = item["activeSfSymbol"] as? String ?? symbol
          let image = UIImage(systemName: symbol)
          let selectedImage = UIImage(systemName: activeSymbol) ?? image
          let tabItem = UITabBarItem(
            title: title,
            image: image,
            selectedImage: selectedImage
          )
          tabItem.tag = idx
          return tabItem
        }
        tabBar.setItems(barItems, animated: false)
      }
    }

    let selectedIndex = LiquidGlassHelper.int(
      params,
      key: "selectedIndex",
      default: currentSelectedIndex
    )
    if let items = tabBar.items, selectedIndex >= 0, selectedIndex < items.count {
      currentSelectedIndex = selectedIndex
      if tabBar.selectedItem !== items[selectedIndex] {
        tabBar.selectedItem = items[selectedIndex]
      }
    }
  }

  func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
    let tappedIndex = item.tag
    if tappedIndex == currentSelectedIndex {
      channel.invokeMethod("onReselect", arguments: ["index": tappedIndex])
    } else {
      currentSelectedIndex = tappedIndex
      channel.invokeMethod("onSelect", arguments: ["index": tappedIndex])
    }
  }
}
