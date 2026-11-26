import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'glass_platform.dart';

/// Descriptor for a single destination in [GlassTabBar].
class GlassTabItem {
  const GlassTabItem({
    required this.title,
    required this.icon,
    required this.activeIcon,
    required this.sfSymbol,
    required this.activeSfSymbol,
  });

  final String title;
  final IconData icon;
  final IconData activeIcon;
  final String sfSymbol;
  final String activeSfSymbol;
}

/// Native iOS 26 floating Liquid Glass `UITabBar` on iOS, and a modern floating
/// Material 3 navigation dock on non-iOS platforms.
class GlassTabBar extends StatefulWidget {
  static const double nativeHeight = 88.0;
  static const double fallbackHeight = 68.0;

  const GlassTabBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.onReselect,
    this.tintColor,
  });

  final List<GlassTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final ValueChanged<int>? onReselect;
  final Color? tintColor;

  @override
  State<GlassTabBar> createState() => _GlassTabBarState();
}

class _GlassTabBarState extends State<GlassTabBar> {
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
  void didUpdateWidget(covariant GlassTabBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncNativeParamsIfNeeded();
  }

  Map<String, dynamic> _buildNativeParams(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final Color accent = widget.tintColor ?? theme.colorScheme.primary;
    return <String, dynamic>{
      'isDark': isDark,
      'selectedIndex': widget.currentIndex,
      'tintColor': GlassChannelCodec.colorToArgb(accent),
      'items': widget.items
          .map(
            (item) => <String, dynamic>{
              'title': item.title,
              'sfSymbol': item.sfSymbol,
              'activeSfSymbol': item.activeSfSymbol,
            },
          )
          .toList(growable: false),
    };
  }

  String _computeSignature(Map<String, dynamic> params) {
    final items = params['items'] as List<dynamic>;
    final itemsKey = items
        .map((e) {
          final map = e as Map<String, dynamic>;
          return '${map['title']}|${map['sfSymbol']}|${map['activeSfSymbol']}';
        })
        .join(';');
    return '${params['isDark']}|${params['selectedIndex']}|${params['tintColor']}|$itemsKey';
  }

  void _onPlatformViewCreated(int viewId) {
    _channel?.setMethodCallHandler(null);
    final channel = MethodChannel('slive/glass_tab_bar_$viewId');
    channel.setMethodCallHandler((call) async {
      final args = call.arguments;
      final int? index = args is Map ? (args['index'] as int?) : null;
      if (index == null || index < 0 || index >= widget.items.length) {
        return;
      }
      if (call.method == 'onSelect') {
        widget.onTap(index);
      } else if (call.method == 'onReselect') {
        if (widget.onReselect != null) {
          widget.onReselect!(index);
        } else {
          widget.onTap(index);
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
    if (GlassPlatform.useNativeGlass) {
      return _buildNativeIosTabBar(context);
    }
    return _buildFallbackTabBar(context);
  }

  Widget _buildNativeIosTabBar(BuildContext context) {
    final params = _buildNativeParams(context);
    _lastParamsSignature ??= _computeSignature(params);
    // UIKit's UITabBarController supplies its own full-size iOS 26 Liquid Glass
    // floating capsule, side margins, and home-indicator inset. Do not wrap in
    // SafeArea or ClipRRect.
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    return SizedBox(
      height: GlassTabBar.nativeHeight + bottomInset,
      width: double.infinity,
      child: UiKitView(
        viewType: 'slive/glass_tab_bar',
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

  Widget _buildFallbackTabBar(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;
    final Color activeColor = widget.tintColor ?? colorScheme.primary;
    final Color inactiveColor = colorScheme.onSurfaceVariant;

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Container(
          height: GlassTabBar.fallbackHeight,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          decoration: BoxDecoration(
            color: isDark
                ? colorScheme.surfaceContainerHigh.withValues(alpha: 0.96)
                : colorScheme.surface.withValues(alpha: 0.98),
            borderRadius: BorderRadius.circular(34),
            border: Border.all(
              color: colorScheme.outlineVariant.withValues(alpha: isDark ? 0.32 : 0.55),
              width: 0.8,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.34 : 0.10),
                blurRadius: 22,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            children: List.generate(widget.items.length, (i) {
              final item = widget.items[i];
              final bool selected = i == widget.currentIndex;
              return Expanded(
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(28),
                    onTap: () {
                      if (selected && widget.onReselect != null) {
                        widget.onReselect!(i);
                      } else {
                        widget.onTap(i);
                      }
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      decoration: BoxDecoration(
                        color: selected
                            ? activeColor.withValues(alpha: isDark ? 0.22 : 0.12)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(28),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            selected ? item.activeIcon : item.icon,
                            size: 24,
                            color: selected ? activeColor : inactiveColor,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 11.5,
                              height: 1.15,
                              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                              color: selected ? activeColor : inactiveColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
