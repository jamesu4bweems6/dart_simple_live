import Flutter
import UIKit

final class LiquidGlassSegmentedControlViewFactory: NSObject, FlutterPlatformViewFactory {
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
    return LiquidGlassSegmentedControlView(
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

final class LiquidGlassSegmentedControlView: NSObject, FlutterPlatformView {
  private let containerView: UIView
  private let segmentedControl: UISegmentedControl
  private let channel: FlutterMethodChannel

  private var lastLabels: [String] = []
  private var isUpdatingProgrammatically: Bool = false

  init(
    frame: CGRect,
    viewId: Int64,
    args: Any?,
    messenger: FlutterBinaryMessenger
  ) {
    containerView = UIView(frame: frame)
    segmentedControl = UISegmentedControl(items: [])
    channel = FlutterMethodChannel(
      name: "slive/glass_segmented_\(viewId)",
      binaryMessenger: messenger
    )
    super.init()

    containerView.isOpaque = false
    containerView.backgroundColor = .clear
    containerView.clipsToBounds = false

    segmentedControl.translatesAutoresizingMaskIntoConstraints = false
    segmentedControl.apportionsSegmentWidthsByContent = true
    segmentedControl.addTarget(
      self,
      action: #selector(handleValueChanged),
      for: .valueChanged
    )

    containerView.addSubview(segmentedControl)
    NSLayoutConstraint.activate([
      segmentedControl.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
      segmentedControl.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
      segmentedControl.topAnchor.constraint(equalTo: containerView.topAnchor),
      segmentedControl.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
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
    channel.setMethodCallHandler(nil)
  }

  func view() -> UIView {
    return containerView
  }

  private func apply(params: [String: Any]) {
    isUpdatingProgrammatically = true
    defer { isUpdatingProgrammatically = false }

    let isDark = LiquidGlassHelper.bool(params, key: "isDark", default: false)
    let interfaceStyle: UIUserInterfaceStyle = isDark ? .dark : .light
    containerView.overrideUserInterfaceStyle = interfaceStyle
    segmentedControl.overrideUserInterfaceStyle = interfaceStyle

    if let tint = LiquidGlassHelper.color(fromARGB: params["tintColor"]) {
      segmentedControl.tintColor = tint
    }

    let normalAttrs: [NSAttributedString.Key: Any] = [
      .font: UIFont.systemFont(ofSize: 13.5, weight: .medium),
    ]
    let selectedAttrs: [NSAttributedString.Key: Any] = [
      .font: UIFont.systemFont(ofSize: 13.5, weight: .semibold),
    ]
    segmentedControl.setTitleTextAttributes(normalAttrs, for: .normal)
    segmentedControl.setTitleTextAttributes(selectedAttrs, for: .selected)

    if let labels = params["labels"] as? [String], labels != lastLabels {
      lastLabels = labels
      segmentedControl.removeAllSegments()
      for (index, label) in labels.enumerated() {
        segmentedControl.insertSegment(withTitle: label, at: index, animated: false)
      }
    }

    let selectedIndex = LiquidGlassHelper.int(
      params,
      key: "selectedIndex",
      default: UISegmentedControl.noSegment
    )
    if selectedIndex >= 0 && selectedIndex < segmentedControl.numberOfSegments {
      if segmentedControl.selectedSegmentIndex != selectedIndex {
        segmentedControl.selectedSegmentIndex = selectedIndex
      }
    } else if segmentedControl.numberOfSegments > 0 && segmentedControl.selectedSegmentIndex == UISegmentedControl.noSegment {
      segmentedControl.selectedSegmentIndex = 0
    }
  }

  @objc private func handleValueChanged() {
    guard !isUpdatingProgrammatically else { return }
    let index = segmentedControl.selectedSegmentIndex
    guard index >= 0 else { return }
    channel.invokeMethod("onChanged", arguments: ["index": index])
  }
}
