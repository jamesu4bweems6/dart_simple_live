import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'glass_platform.dart';
import 'glass_surface.dart';

/// Native iOS 26 Liquid Glass button (`UIButton.Configuration.glass()` /
/// `.prominentGlass()` / `.clearGlass()` / `.prominentClearGlass()`) when
/// `sfSymbol` is supplied on iOS, or an interactive `GlassSurface` capsule button
/// when rendering custom Dart icons/widgets.
class GlassButton extends StatefulWidget {
  const GlassButton({
    super.key,
    this.onPressed,
    this.sfSymbol,
    this.icon,
    this.label,
    this.variant = GlassButtonVariant.regular,
    this.tintColor,
    this.foregroundColor,
    this.size = 40,
    this.width,
    this.iconSize = 20,
    this.tooltip,
    this.enabled = true,
  });

  final VoidCallback? onPressed;
  final String? sfSymbol;
  final IconData? icon;
  final String? label;
  final GlassButtonVariant variant;
  final Color? tintColor;
  final Color? foregroundColor;
  final double size;
  final double? width;
  final double iconSize;
  final String? tooltip;
  final bool enabled;

  @override
  State<GlassButton> createState() => _GlassButtonState();
}

class _GlassButtonState extends State<GlassButton> {
  MethodChannel? _channel;
  Map<String, dynamic>? _lastParams;

  bool get _isInteractiveEnabled => widget.enabled && widget.onPressed != null;

  bool get _isClearVariant =>
      widget.variant == GlassButtonVariant.clear || widget.variant == GlassButtonVariant.prominentClear;

  bool get _isProminentVariant =>
      widget.variant == GlassButtonVariant.prominent || widget.variant == GlassButtonVariant.prominentClear;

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
  void didUpdateWidget(covariant GlassButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncNativeParamsIfNeeded();
  }

  Map<String, dynamic> _buildNativeParams(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final Color? effectiveTint = widget.tintColor ??
        (_isProminentVariant ? theme.colorScheme.primary : null);
    return <String, dynamic>{
      'isDark': isDark,
      'variant': GlassChannelCodec.buttonVariantName(widget.variant),
      if (widget.sfSymbol != null) 'sfSymbol': widget.sfSymbol,
      if (widget.label != null) 'label': widget.label,
      'iconSize': widget.iconSize,
      'enabled': _isInteractiveEnabled,
      if (effectiveTint != null) 'tintColor': GlassChannelCodec.colorToArgb(effectiveTint),
      if (widget.foregroundColor != null)
        'foregroundColor': GlassChannelCodec.colorToArgb(widget.foregroundColor),
    };
  }

  void _onPlatformViewCreated(int viewId) {
    _channel?.setMethodCallHandler(null);
    final channel = MethodChannel('slive/glass_button_$viewId');
    channel.setMethodCallHandler((call) async {
      if (call.method == 'onTap' && _isInteractiveEnabled) {
        widget.onPressed?.call();
      }
    });
    _channel = channel;
    if (mounted) {
      final params = _buildNativeParams(context);
      _lastParams = params;
      GlassChannelCodec.invokeSafe(_channel, 'update', params);
    }
  }

  void _syncNativeParamsIfNeeded() {
    if (!GlassPlatform.useNativeGlass || widget.sfSymbol == null || _channel == null || !mounted) {
      return;
    }
    final params = _buildNativeParams(context);
    if (!mapEquals(_lastParams, params)) {
      _lastParams = params;
      GlassChannelCodec.invokeSafe(_channel, 'update', params);
    }
  }

  double _computeNativeWidth(BuildContext context) {
    if (widget.width != null) {
      return widget.width!;
    }
    final label = widget.label;
    if (label == null || label.isEmpty) {
      return widget.size;
    }
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final symbolAllowance = widget.sfSymbol != null ? (widget.iconSize * 1.25 + 8.0) : 0.0;
    final computed = textPainter.width + symbolAllowance + 38.0;
    return computed < widget.size ? widget.size : computed;
  }

  Widget _wrapWithTooltip(Widget child) {
    if (widget.tooltip == null || widget.tooltip!.isEmpty) {
      return child;
    }
    return Tooltip(message: widget.tooltip!, child: child);
  }

  @override
  Widget build(BuildContext context) {
    if (GlassPlatform.useNativeGlass) {
      if (widget.sfSymbol != null && widget.sfSymbol!.isNotEmpty) {
        return _wrapWithTooltip(_buildNativeUiKitButton(context));
      }
      return _wrapWithTooltip(_buildNativeSurfaceButton(context));
    }
    return _wrapWithTooltip(_buildFallbackButton(context));
  }

  Widget _buildNativeUiKitButton(BuildContext context) {
    final params = _buildNativeParams(context);
    _lastParams ??= params;

    return SizedBox(
      width: _computeNativeWidth(context),
      height: widget.size,
      child: UiKitView(
        viewType: 'slive/glass_button',
        layoutDirection: TextDirection.ltr,
        creationParams: params,
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: _onPlatformViewCreated,
        gestureRecognizers: <Factory<OneSequenceGestureRecognizer>>{
          Factory<EagerGestureRecognizer>(() => EagerGestureRecognizer()),
        },
      ),
    );
  }

  Widget _buildNativeSurfaceButton(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final Color fg = widget.foregroundColor ??
        (_isProminentVariant
            ? colorScheme.onPrimary
            : (_isClearVariant ? Colors.white : colorScheme.onSurface));
    final Color? effectiveTint = widget.tintColor ?? (_isProminentVariant ? colorScheme.primary : null);
    final bool hasLabel = widget.label != null && widget.label!.isNotEmpty;

    return Opacity(
      opacity: _isInteractiveEnabled ? 1.0 : 0.45,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _isInteractiveEnabled ? widget.onPressed : null,
        child: GlassSurface(
          style: _isClearVariant ? GlassStyle.clear : GlassStyle.regular,
          isCapsule: true,
          interactive: true,
          tintColor: effectiveTint,
          width: widget.width ?? (hasLabel ? null : widget.size),
          height: widget.size,
          padding: hasLabel ? const EdgeInsets.symmetric(horizontal: 14) : EdgeInsets.zero,
          child: Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (widget.icon != null)
                  Icon(
                    widget.icon,
                    size: widget.iconSize,
                    color: fg,
                  ),
                if (widget.icon != null && hasLabel) const SizedBox(width: 6),
                if (hasLabel)
                  Text(
                    widget.label!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: fg,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFallbackButton(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final bool hasLabel = widget.label != null && widget.label!.isNotEmpty;

    final Color backgroundColor;
    final Color foregroundColor;
    final BorderSide borderSide;

    switch (widget.variant) {
      case GlassButtonVariant.prominent:
        backgroundColor = widget.tintColor ?? colorScheme.primary;
        foregroundColor = widget.foregroundColor ?? colorScheme.onPrimary;
        borderSide = BorderSide.none;
      case GlassButtonVariant.prominentClear:
        backgroundColor = (widget.tintColor ?? colorScheme.primary).withValues(alpha: 0.85);
        foregroundColor = widget.foregroundColor ?? Colors.white;
        borderSide = BorderSide(color: Colors.white.withValues(alpha: 0.22), width: 0.8);
      case GlassButtonVariant.clear:
        backgroundColor = (widget.tintColor ?? Colors.black).withValues(alpha: 0.42);
        foregroundColor = widget.foregroundColor ?? Colors.white;
        borderSide = BorderSide(color: Colors.white.withValues(alpha: 0.2), width: 0.8);
      case GlassButtonVariant.regular:
        backgroundColor = widget.tintColor != null
            ? widget.tintColor!.withValues(alpha: isDark ? 0.24 : 0.14)
            : (isDark
                ? colorScheme.surfaceContainerHigh
                : colorScheme.surfaceContainerHighest.withValues(alpha: 0.72));
        foregroundColor = widget.foregroundColor ?? colorScheme.onSurface;
        borderSide = BorderSide(
          color: colorScheme.outlineVariant.withValues(alpha: isDark ? 0.3 : 0.5),
          width: 0.7,
        );
    }

    return Opacity(
      opacity: _isInteractiveEnabled ? 1.0 : 0.45,
      child: Material(
        color: backgroundColor,
        shape: StadiumBorder(side: borderSide),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: _isInteractiveEnabled ? widget.onPressed : null,
          child: SizedBox(
            width: widget.width ?? (hasLabel ? null : widget.size),
            height: widget.size,
            child: Padding(
              padding: hasLabel ? const EdgeInsets.symmetric(horizontal: 14) : EdgeInsets.zero,
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (widget.icon != null)
                      Icon(
                        widget.icon,
                        size: widget.iconSize,
                        color: foregroundColor,
                      ),
                    if (widget.icon != null && hasLabel) const SizedBox(width: 6),
                    if (hasLabel)
                      Text(
                        widget.label!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: foregroundColor,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
