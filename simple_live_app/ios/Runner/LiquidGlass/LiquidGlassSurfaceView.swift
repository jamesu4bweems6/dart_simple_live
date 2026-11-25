import Flutter
import UIKit

private final class GlassPassThroughContainerView: UIView {
  var onLayout: (() -> Void)?

  override init(frame: CGRect) {
    super.init(frame: frame)
    isOpaque = false
    backgroundColor = .clear
    clipsToBounds = false
    isUserInteractionEnabled = false
  }

  required init?(coder: NSCoder) {
    fatalError("init(coder:) has not been implemented")
  }

  override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
    return nil
  }

  override func layoutSubviews() {
    super.layoutSubviews()
    onLayout?()
  }
}

final class LiquidGlassSurfaceViewFactory: NSObject, FlutterPlatformViewFactory {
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
    return LiquidGlassSurfaceView(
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

final class LiquidGlassSurfaceView: NSObject, FlutterPlatformView {
  private let containerView: GlassPassThroughContainerView
  private let effectView: UIVisualEffectView
  private let channel: FlutterMethodChannel

  private var isCapsule: Bool = false
  private var borderRadius: CGFloat = 20
  private var topLeftRadius: CGFloat?
  private var topRightRadius: CGFloat?
  private var bottomLeftRadius: CGFloat?
  private var bottomRightRadius: CGFloat?

  init(
    frame: CGRect,
    viewId: Int64,
    args: Any?,
    messenger: FlutterBinaryMessenger
  ) {
    containerView = GlassPassThroughContainerView(frame: frame)
    effectView = UIVisualEffectView(effect: nil)
    channel = FlutterMethodChannel(
      name: "slive/glass_surface_\(viewId)",
      binaryMessenger: messenger
    )
    super.init()

    effectView.translatesAutoresizingMaskIntoConstraints = false
    effectView.isOpaque = false
    effectView.backgroundColor = .clear
    effectView.isUserInteractionEnabled = false
    containerView.addSubview(effectView)

    NSLayoutConstraint.activate([
      effectView.leadingAnchor.constraint(equalTo: containerView.leadingAnchor),
      effectView.trailingAnchor.constraint(equalTo: containerView.trailingAnchor),
      effectView.topAnchor.constraint(equalTo: containerView.topAnchor),
      effectView.bottomAnchor.constraint(equalTo: containerView.bottomAnchor),
    ])

    containerView.onLayout = { [weak self] in
      self?.updateLegacyCornerRadiusIfNeeded()
    }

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
    let style = LiquidGlassHelper.string(params, key: "style") ?? "regular"
    let interactive = LiquidGlassHelper.bool(params, key: "interactive", default: false)
    let tintColor = LiquidGlassHelper.color(fromARGB: params["tintColor"])

    isCapsule = LiquidGlassHelper.bool(params, key: "isCapsule", default: false)
    borderRadius = max(0, LiquidGlassHelper.cgFloat(params, key: "borderRadius") ?? 20)
    topLeftRadius = LiquidGlassHelper.cgFloat(params, key: "topLeftRadius")
    topRightRadius = LiquidGlassHelper.cgFloat(params, key: "topRightRadius")
    bottomLeftRadius = LiquidGlassHelper.cgFloat(params, key: "bottomLeftRadius")
    bottomRightRadius = LiquidGlassHelper.cgFloat(params, key: "bottomRightRadius")

    let interfaceStyle: UIUserInterfaceStyle = isDark ? .dark : .light
    containerView.overrideUserInterfaceStyle = interfaceStyle
    effectView.overrideUserInterfaceStyle = interfaceStyle

    #if compiler(>=6.2)
    if #available(iOS 26.0, *) {
      let glassStyle: UIGlassEffect.Style = (style == "clear") ? .clear : .regular
      let glassEffect = UIGlassEffect(style: glassStyle)
      glassEffect.isInteractive = interactive
      glassEffect.tintColor = tintColor
      effectView.effect = glassEffect
      effectView.clipsToBounds = false
      effectView.contentView.backgroundColor = .clear
      applyNativeCornerConfiguration()
      return
    }
    #endif

    applyLegacyBlur(tintColor: tintColor)
  }

  #if compiler(>=6.2)
  @available(iOS 26.0, *)
  private func applyNativeCornerConfiguration() {
    if isCapsule {
      effectView.cornerConfiguration = .capsule()
      return
    }

    if topLeftRadius != nil || topRightRadius != nil || bottomLeftRadius != nil || bottomRightRadius != nil {
      let tl = max(0, topLeftRadius ?? borderRadius)
      let tr = max(0, topRightRadius ?? borderRadius)
      let bl = max(0, bottomLeftRadius ?? borderRadius)
      let br = max(0, bottomRightRadius ?? borderRadius)
      effectView.cornerConfiguration = .corners(
        topLeftRadius: tl > 0 ? .fixed(tl) : nil,
        topRightRadius: tr > 0 ? .fixed(tr) : nil,
        bottomLeftRadius: bl > 0 ? .fixed(bl) : nil,
        bottomRightRadius: br > 0 ? .fixed(br) : nil
      )
      return
    }

    effectView.cornerConfiguration = .uniformCorners(radius: .fixed(borderRadius))
  }
  #endif

  private func applyLegacyBlur(tintColor: UIColor?) {
    effectView.effect = UIBlurEffect(style: .systemThinMaterial)
    effectView.clipsToBounds = true
    effectView.layer.cornerCurve = .continuous
    effectView.contentView.backgroundColor = tintColor?.withAlphaComponent(0.14) ?? .clear
    updateLegacyCornerRadiusIfNeeded()
  }

  private func updateLegacyCornerRadiusIfNeeded() {
    #if compiler(>=6.2)
    if #available(iOS 26.0, *) {
      return
    }
    #endif

    if isCapsule {
      effectView.layer.maskedCorners = [
        .layerMinXMinYCorner,
        .layerMaxXMinYCorner,
        .layerMinXMaxYCorner,
        .layerMaxXMaxYCorner,
      ]
      effectView.layer.cornerRadius = containerView.bounds.height * 0.5
      return
    }

    if topLeftRadius != nil || topRightRadius != nil || bottomLeftRadius != nil || bottomRightRadius != nil {
      let tl = max(0, topLeftRadius ?? 0)
      let tr = max(0, topRightRadius ?? 0)
      let bl = max(0, bottomLeftRadius ?? 0)
      let br = max(0, bottomRightRadius ?? 0)
      var corners: CACornerMask = []
      if tl > 0 { corners.insert(.layerMinXMinYCorner) }
      if tr > 0 { corners.insert(.layerMaxXMinYCorner) }
      if bl > 0 { corners.insert(.layerMinXMaxYCorner) }
      if br > 0 { corners.insert(.layerMaxXMaxYCorner) }
      effectView.layer.maskedCorners = corners
      effectView.layer.cornerRadius = max(tl, tr, bl, br)
      return
    }

    effectView.layer.maskedCorners = [
      .layerMinXMinYCorner,
      .layerMaxXMinYCorner,
      .layerMinXMaxYCorner,
      .layerMaxXMaxYCorner,
    ]
    effectView.layer.cornerRadius = borderRadius
  }
}
