import 'package:material_ui/material_ui.dart';

import 'glass_platform.dart';
import 'glass_surface.dart';

/// Native iOS 26 Liquid Glass bottom sheet / right side-drawer chrome container.
///
/// Pair with transparent `backgroundColor` on `showModalBottomSheet` / dialogs so
/// native `UIGlassEffect` refracts the underlying screen cleanly.
class GlassSheetContainer extends StatelessWidget {
  const GlassSheetContainer({
    super.key,
    required this.child,
    this.title,
    this.trailing,
    this.showDragHandle = true,
    this.padding,
    this.maxHeight,
    this.isSideDrawer = false,
  });

  final Widget child;
  final String? title;
  final Widget? trailing;
  final bool showDragHandle;
  final EdgeInsetsGeometry? padding;
  final double? maxHeight;
  final bool isSideDrawer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final BorderRadius sheetRadius = isSideDrawer
        ? BorderRadius.circular(24)
        : const BorderRadius.vertical(top: Radius.circular(28));

    final bool hasHeader = (title != null && title!.isNotEmpty) || trailing != null;

    Widget content = Column(
      mainAxisSize: isSideDrawer ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!isSideDrawer && showDragHandle)
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Center(
              child: Container(
                width: 38,
                height: 4.5,
                decoration: BoxDecoration(
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.34),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        if (hasHeader)
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              (!isSideDrawer && showDragHandle) ? 8 : 16,
              12,
              10,
            ),
            child: Row(
              children: [
                if (title != null && title!.isNotEmpty)
                  Expanded(
                    child: Text(
                      title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.2,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  )
                else
                  const Spacer(),
                if (trailing != null) trailing!,
              ],
            ),
          ),
        if (isSideDrawer)
          Expanded(
            child: Padding(
              padding: padding ?? const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: child,
            ),
          )
        else
          Flexible(
            child: Padding(
              padding: padding ?? const EdgeInsets.fromLTRB(16, 4, 16, 16),
              child: child,
            ),
          ),
      ],
    );

    if (maxHeight != null) {
      content = ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight!),
        child: content,
      );
    }

    return Material(
      type: MaterialType.transparency,
      child: GlassSurface(
        style: GlassStyle.regular,
        customBorderRadius: sheetRadius,
        child: SafeArea(
          top: isSideDrawer,
          left: !isSideDrawer,
          right: true,
          bottom: true,
          child: content,
        ),
      ),
    );
  }
}

/// Native iOS 26 Liquid Glass dialog chrome container.
///
/// Works cleanly when passed directly to `Get.dialog(...)` or `showDialog(...)`.
class GlassDialogContainer extends StatelessWidget {
  const GlassDialogContainer({
    super.key,
    required this.child,
    this.title,
    this.actions,
    this.padding,
  });

  final Widget child;
  final String? title;
  final List<Widget>? actions;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dialog(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: GlassSurface(
          style: GlassStyle.regular,
          borderRadius: 26,
          padding: padding ?? const EdgeInsets.fromLTRB(20, 20, 20, 16),
          child: DefaultTextStyle.merge(
            style: TextStyle(
              fontSize: 15,
              color: colorScheme.onSurface,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null && title!.isNotEmpty) ...[
                  Text(
                    title!,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Flexible(child: child),
                if (actions != null && actions!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: _spaceActions(actions!),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _spaceActions(List<Widget> items) {
    final spaced = <Widget>[];
    for (int i = 0; i < items.length; i++) {
      if (i > 0) {
        spaced.add(const SizedBox(width: 8));
      }
      spaced.add(items[i]);
    }
    return spaced;
  }
}

/// Lightweight translucent pill badge rendered purely in Flutter.
///
/// Safe for 120Hz scrolling grids and lists (NEVER creates a `UiKitView`).
class GlassBadge extends StatelessWidget {
  const GlassBadge({
    super.key,
    required this.child,
    this.backgroundColor,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    this.borderRadius = 999,
  });

  final Widget child;
  final Color? backgroundColor;
  final EdgeInsetsGeometry padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.black.withValues(alpha: 0.56),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.16),
          width: 0.6,
        ),
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          height: 1.2,
        ),
        child: child,
      ),
    );
  }
}
