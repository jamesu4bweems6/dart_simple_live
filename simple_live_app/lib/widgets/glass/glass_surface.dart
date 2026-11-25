import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'glass_platform.dart';

/// Native iOS 26 Liquid Glass backdrop surface (`UIVisualEffectView` + `UIGlassEffect`)
/// with a clean modern Material 3 surface on non-iOS platforms.
///
/// Important: Never place inside repeating scrolling grid/list items. Reserve for
/// floating navigation, headers, pills, sheets, dialogs, and player HUD chrome.
class GlassSurface extends StatefulWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.style = GlassStyle.regular,
    this.borderRadius = 20,
    this.customBorderRadius,
    this.isCapsule = false,
    this.interactive = false,
    this.tintColor,
    this.padding,
    this.width,
    this.height,
    this.fallbackColor,
    this.fallbackBorder,
  });

  final Widget child;
  final GlassStyle style;
  final double borderRadius;
  final BorderRadius? customBorderRadius;
  final bool isCapsule;
  final bool interactive;
  final Color? tintColor;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final Color? fallbackColor;
  final BoxBorder? fallbackBorder;

  @override
  State<GlassSurface> createState() => _GlassSurfaceState();
}

class _GlassSurfaceState extends State<GlassSurface> {
  MethodChannel? _channel;
  Map<String, dynamic>? _lastParams;

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    _channel = null;
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncNativeParamsIfNeeded();
  }

  @override
  void didUpdateWidget(covariant GlassSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncNativeParamsIfNeeded();
  }

  Map<String, dynamic> _buildNativeParams(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final custom = widget.customBorderRadius;
    return <String, dynamic>{
      'isDark': isDark,
      'style': GlassChannelCodec.styleName(widget.style),
      'borderRadius': widget.borderRadius,
      'isCapsule': widget.isCapsule,
      'interactive': widget.interactive,
      if (widget.tintColor != null) 'tintColor': GlassChannelCodec.colorToArgb(widget.tintColor),
      if (custom != null) ...<String, dynamic>{
        'topLeftRadius': custom.topLeft.x,
        'topRightRadius': custom.topRight.x,
        'bottomLeftRadius': custom.bottomLeft.x,
        'bottomRightRadius': custom.bottomRight.x,
      },
    };
  }

  void _onPlatformViewCreated(int viewId) {
    _channel?.setMethodCallHandler(null);
    _channel = MethodChannel('slive/glass_surface_$viewId');
    if (mounted) {
      final params = _buildNativeParams(context);
      _lastParams = params;
      GlassChannelCodec.invokeSafe(_channel, 'update', params);
    }
  }

  void _syncNativeParamsIfNeeded() {
    if (!GlassPlatform.useNativeGlass || _channel == null || !mounted) {
      return;
    }
    final params = _buildNativeParams(context);
    if (!mapEquals(_lastParams, params)) {
      _lastParams = params;
      GlassChannelCodec.invokeSafe(_channel, 'update', params);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (GlassPlatform.useNativeGlass) {
      return _buildNativeIosGlass(context);
    }
    return _buildFallbackSurface(context);
  }

  Widget _buildNativeIosGlass(BuildContext context) {
    final params = _buildNativeParams(context);
    _lastParams ??= params;

    final Widget content = widget.padding != null
        ? Padding(padding: widget.padding!, child: widget.child)
        : widget.child;

    // Never wrap UiKitView in ClipRRect: native cornerConfiguration handles shape
    // so specular highlights and edge refraction remain unclipped.
    final Widget stack = Stack(
      clipBehavior: Clip.none,
      fit: StackFit.passthrough,
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: UiKitView(
              viewType: 'slive/glass_surface',
              layoutDirection: TextDirection.ltr,
              hitTestBehavior: PlatformViewHitTestBehavior.transparent,
              creationParams: params,
              creationParamsCodec: const StandardMessageCodec(),
              onPlatformViewCreated: _onPlatformViewCreated,
            ),
          ),
        ),
        content,
      ],
    );

    if (widget.width != null || widget.height != null) {
      return SizedBox(
        width: widget.width,
        height: widget.height,
        child: stack,
      );
    }
    return stack;
  }

  Widget _buildFallbackSurface(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    final BorderRadius resolvedRadius = widget.isCapsule
        ? BorderRadius.circular(999)
        : (widget.customBorderRadius ?? BorderRadius.circular(widget.borderRadius));

    final Color defaultColor = widget.style == GlassStyle.clear
        ? Colors.black.withValues(alpha: 0.48)
        : (isDark
            ? colorScheme.surfaceContainerHigh.withValues(alpha: 0.94)
            : colorScheme.surface.withValues(alpha: 0.96));

    final Color effectiveColor = widget.fallbackColor ??
        (widget.tintColor != null
            ? Color.alphaBlend(
                widget.tintColor!.withValues(alpha: widget.style == GlassStyle.clear ? 0.24 : 0.14),
                defaultColor,
              )
            : defaultColor);

    final BoxBorder effectiveBorder = widget.fallbackBorder ??
        Border.all(
          color: widget.style == GlassStyle.clear
              ? Colors.white.withValues(alpha: 0.18)
              : colorScheme.outlineVariant.withValues(alpha: isDark ? 0.35 : 0.55),
          width: 0.8,
        );

    return Container(
      width: widget.width,
      height: widget.height,
      padding: widget.padding,
      decoration: BoxDecoration(
        color: effectiveColor,
        borderRadius: resolvedRadius,
        border: effectiveBorder,
        boxShadow: widget.style == GlassStyle.clear
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.07),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: widget.child,
    );
  }
}
