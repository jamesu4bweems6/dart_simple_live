import Flutter
import UIKit

internal enum LiquidGlassHelper {
  static func color(fromARGB value: Any?) -> UIColor? {
    guard let number = value as? NSNumber else { return nil }
    let argb = UInt32(truncatingIfNeeded: number.int64Value)
    let alpha = CGFloat((argb >> 24) & 0xFF) / 255.0
    let red = CGFloat((argb >> 16) & 0xFF) / 255.0
    let green = CGFloat((argb >> 8) & 0xFF) / 255.0
    let blue = CGFloat(argb & 0xFF) / 255.0
    return UIColor(red: red, green: green, blue: blue, alpha: alpha)
  }

  static func cgFloat(_ params: [String: Any], key: String) -> CGFloat? {
    guard let number = params[key] as? NSNumber else { return nil }
    return CGFloat(number.doubleValue)
  }

  static func bool(_ params: [String: Any], key: String, default defaultValue: Bool) -> Bool {
    if let value = params[key] as? Bool {
      return value
    }
    if let number = params[key] as? NSNumber {
      return number.boolValue
    }
    return defaultValue
  }

  static func int(_ params: [String: Any], key: String, default defaultValue: Int) -> Int {
    if let value = params[key] as? Int {
      return value
    }
    if let number = params[key] as? NSNumber {
      return number.intValue
    }
    return defaultValue
  }

  static func string(_ params: [String: Any], key: String) -> String? {
    guard let value = params[key] as? String, !value.isEmpty else {
      return nil
    }
    return value
  }
}

final class LiquidGlassPlugin: NSObject {
  private static var capabilityChannel: FlutterMethodChannel?

  static func register(with registry: FlutterPluginRegistry) {
    guard let registrar = registry.registrar(forPlugin: "SliveLiquidGlassPlugin") else {
      return
    }
    let messenger = registrar.messenger()

    registrar.register(
      LiquidGlassSurfaceViewFactory(messenger: messenger),
      withId: "slive/glass_surface"
    )
    registrar.register(
      LiquidGlassTabBarViewFactory(messenger: messenger),
      withId: "slive/glass_tab_bar"
    )
    registrar.register(
      LiquidGlassSegmentedControlViewFactory(messenger: messenger),
      withId: "slive/glass_segmented_control"
    )
    registrar.register(
      LiquidGlassButtonViewFactory(messenger: messenger),
      withId: "slive/glass_button"
    )

    let channel = FlutterMethodChannel(
      name: "slive/ios_liquid_glass",
      binaryMessenger: messenger
    )
    channel.setMethodCallHandler { call, result in
      switch call.method {
      case "getCapabilities":
        let version = ProcessInfo.processInfo.operatingSystemVersion
        let versionString = "\(version.majorVersion).\(version.minorVersion).\(version.patchVersion)"
        var supportsLiquidGlass = false
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
          supportsLiquidGlass = true
        }
        #endif
        result([
          "iosVersion": versionString,
          "majorVersion": version.majorVersion,
          "supportsLiquidGlass": supportsLiquidGlass,
        ])
      default:
        result(FlutterMethodNotImplemented)
      }
    }
    capabilityChannel = channel
  }
}
