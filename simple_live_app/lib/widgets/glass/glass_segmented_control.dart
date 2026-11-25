import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'glass_platform.dart';

/// Native iOS 26 Liquid Glass `UISegmentedControl` on iOS, and a sleek pill
/// segmented control with animated sliding indicator on non-iOS platforms.
class GlassSegmentedControl extends StatefulWidget {
  const GlassSegmentedControl({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onChanged,
    this.tintColor,
    this.height = 38,
  });

  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final Color? tintColor;
  final double height;

  @override
  State<GlassSegmentedControl> createState() => _GlassSegmentedControlState();
}

class _GlassSegmentedControlState extends State<GlassSegmentedControl> {
  MethodChannel? _channel;
  String? _lastParamsSignature;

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
  void didUpdateWidget(covariant GlassSegmentedControl oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncNativeParamsIfNeeded();
  }

  Map<String, dynamic> _buildNativeParams(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return <String, dynamic>{
      'isDark': isDark,
      'labels': widget.labels,
      'selectedIndex': widget.selectedIndex,
      if (widget.tintColor != null) 'tintColor': GlassChannelCodec.colorToArgb(widget.tintColor),
    };
  }

  String _computeSignature(Map<String, dynamic> params) {
    final labels = (params['labels'] as List<dynamic>).join('\u0000');
    return '${params['isDark']}|${params['selectedIndex']}|${params['tintColor']}|$labels';
  }

  void _onPlatformViewCreated(int viewId) {
    _channel?.setMethodCallHandler(null);
    final channel = MethodChannel('slive/glass_segmented_$viewId');
    channel.setMethodCallHandler((call) async {
      if (call.method == 'onChanged') {
        final args = call.arguments;
        final int? index = args is Map ? (args['index'] as int?) : null;
        if (index != null && index >= 0 && index < widget.labels.length) {
          widget.onChanged(index);
        }
      }
    });
    _channel = channel;
    if (mounted) {
      final params = _buildNativeParams(context);
      _lastParamsSignature = _computeSignature(params);
      GlassChannelCodec.invokeSafe(_channel, 'update', params);
    }
  }

  void _syncNativeParamsIfNeeded() {
    if (!GlassPlatform.useNativeGlass || _channel == null || !mounted) {
      return;
    }
    final params = _buildNativeParams(context);
    final signature = _computeSignature(params);
    if (_lastParamsSignature != signature) {
      _lastParamsSignature = signature;
      GlassChannelCodec.invokeSafe(_channel, 'update', params);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.labels.isEmpty) {
      return SizedBox(height: widget.height);
    }
    if (GlassPlatform.useNativeGlass) {
      return _buildNativeIosSegmented(context);
    }
    return _buildFallbackSegmented(context);
  }

  Widget _buildNativeIosSegmented(BuildContext context) {
    final params = _buildNativeParams(context);
    _lastParamsSignature ??= _computeSignature(params);

    return SizedBox(
      height: widget.height,
      width: double.infinity,
      child: UiKitView(
        viewType: 'slive/glass_segmented_control',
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

  Widget _buildFallbackSegmented(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final int count = widget.labels.length;
    final int clampedIndex = widget.selectedIndex.clamp(0, count - 1);
    final Color activeBg = widget.tintColor ??
        (isDark ? colorScheme.surfaceContainerHighest : colorScheme.surface);
    final Color activeFg = widget.tintColor != null
        ? (ThemeData.estimateBrightnessForColor(widget.tintColor!) == Brightness.dark
            ? Colors.white
            : Colors.black)
        : colorScheme.onSurface;

    return Container(
      height: widget.height,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: isDark
            ? colorScheme.surfaceContainerLow
            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: colorScheme.outlineVariant.withValues(alpha: isDark ? 0.25 : 0.45),
          width: 0.7,
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double segmentWidth = constraints.maxWidth / count;
          return Stack(
            children: [
              AnimatedPositioned(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                left: segmentWidth * clampedIndex,
                top: 0,
                bottom: 0,
                width: segmentWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: activeBg,
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.24 : 0.08),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
              Row(
                children: List.generate(count, (i) {
                  final bool selected = i == clampedIndex;
                  return Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => widget.onChanged(i),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            widget.labels[i],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected ? activeFg : colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}
