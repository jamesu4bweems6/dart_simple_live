import Flutter
import UIKit

final class LiquidGlassButtonViewFactory: NSObject, FlutterPlatformViewFactory {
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
    return LiquidGlassButtonView(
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

final class LiquidGlassButtonView: NSObject, FlutterPlatformView {
  private let containerView: UIView
  private let button: UIButton
  private let channel: FlutterMethodChannel

  init(
    frame: CGRect,
    viewId: Int64,
    args: Any?,
    messenger: FlutterBinaryMessenger
  ) {
    containerView = UIView(frame: frame)
    button = UIButton(type: .system)
    channel = FlutterMethodChannel(
      name: "slive/glass_button_\(viewId)",
      binaryMessenger: messenger
    )
    super.init()

    containerView.isOpaque = false
    containerView.backgroundColor = .clear
    containerView.clipsToBounds = false

    button.translatesAutoresizingMaskIntoConstraints = false
    button.addTarget(self, action: #selector(handleTap), for: .touchUpInside)
    containerView.addSubview(button)

    NSLayoutConstraint.activate([
      button.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
      button.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
      button.topAnchor.constraint(equalTo: containerView.topAnchor),
      button.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
    ])

    if let params = args as? [String: Any] {
      apply(params: params)
    } else {
      apply(params: [:])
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
    let isDark = LiquidGlassHelper.bool(params, key: "isDark", default: false)
    let variant = LiquidGlassHelper.string(params, key: "variant") ?? "regular"
    let sfSymbol = LiquidGlassHelper.string(params, key: "sfSymbol")
    let label = LiquidGlassHelper.string(params, key: "label")
    let iconSize = max(12, LiquidGlassHelper.cgFloat(params, key: "iconSize") ?? 18)
    let enabled = LiquidGlassHelper.bool(params, key: "enabled", default: true)
    let tintColor = LiquidGlassHelper.color(fromARGB: params["tintColor"])
    let foregroundColor = LiquidGlassHelper.color(fromARGB: params["foregroundColor"])

    let interfaceStyle: UIUserInterfaceStyle = isDark ? .dark : .light
    containerView.overrideUserInterfaceStyle = interfaceStyle
    button.overrideUserInterfaceStyle = interfaceStyle
    button.isEnabled = enabled

    var config = makeConfiguration(variant: variant)
    config.cornerStyle = .capsule

    if let sfSymbol = sfSymbol {
      let symbolConfig = UIImage.SymbolConfiguration(pointSize: iconSize, weight: .medium)
      config.image = UIImage(systemName: sfSymbol, withConfiguration: symbolConfig)
      config.preferredSymbolConfigurationForImage = symbolConfig
    } else {
      config.image = nil
    }

    if let label = label {
      config.title = label
      config.imagePadding = (sfSymbol != nil) ? 6 : 0
      config.contentInsets = NSDirectionalEdgeInsets(top: 6, leading: 14, bottom: 6, trailing: 14)
      config.titleTextAttributesTransformer = UIConfigurationTextAttributesTransformer { incoming in
        var outgoing = incoming
        outgoing.font = UIFont.systemFont(ofSize: 14, weight: .semibold)
        return outgoing
      }
    } else {
      config.title = nil
      config.imagePadding = 0
      config.contentInsets = .zero
    }

    if let foregroundColor = foregroundColor {
      config.baseForegroundColor = foregroundColor
    }
    if let tintColor = tintColor {
      config.baseBackgroundColor = tintColor
    }

    button.configuration = config
  }

  private func makeConfiguration(variant: String) -> UIButton.Configuration {
    #if compiler(>=6.2)
    if #available(iOS 26.0, *) {
      switch variant {
      case "prominent":
        return .prominentGlass()
      case "clear":
        return .clearGlass()
      case "prominentClear":
        return .prominentClearGlass()
      default:
        return .glass()
      }
    }
    #endif

    switch variant {
    case "prominent", "prominentClear":
      return .filled()
    default:
      return .gray()
    }
  }

  @objc private func handleTap() {
    guard button.isEnabled else { return }
    channel.invokeMethod("onTap", arguments: nil)
  }
}
