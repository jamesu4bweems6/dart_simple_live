import 'package:material_ui/material_ui.dart';

import 'glass_button.dart';
import 'glass_platform.dart';

/// Unified modern floating navigation header bar.
///
/// On iOS, designed to pair with `Scaffold(extendBodyBehindAppBar: true)`:
/// renders a transparent top header with subtle legibility feathering and native
/// Liquid Glass back/action pills so scrolling content flows cleanly underneath.
class GlassHeaderBar extends StatelessWidget implements PreferredSizeWidget {
  const GlassHeaderBar({
    super.key,
    this.leading,
    this.title,
    this.titleText,
    this.centerTitle = false,
    this.actions,
    this.bottom,
    this.showBackButton = true,
    this.toolbarHeight = 56,
    this.backgroundColor,
  });

  final Widget? leading;
  final Widget? title;
  final String? titleText;
  final bool centerTitle;
  final List<Widget>? actions;
  final PreferredSizeWidget? bottom;
  final bool showBackButton;
  final double toolbarHeight;
  final Color? backgroundColor;

  /// Top content inset so scrollable lists start cleanly below [GlassHeaderBar]
  /// on iOS (`extendBodyBehindAppBar: true`), and return only [extra] on non-iOS
  /// where the app bar occupies layout height directly.
  static double topContentInset(
    BuildContext context, {
    double toolbarHeight = 56,
    double bottomHeight = 0,
    double extra = 8,
  }) {
    if (!GlassPlatform.useNativeGlass) {
      return extra;
    }
    final topPadding = MediaQuery.paddingOf(context).top;
    return topPadding + toolbarHeight + bottomHeight + extra;
  }

  /// Bottom content inset so scrollable lists clear the floating [GlassTabBar]
  /// while still scrolling behind it (`extendBody: true`).
  static double bottomTabBarInset(
    BuildContext context, {
    double extra = 12,
  }) {
    final bottomPadding = MediaQuery.paddingOf(context).bottom;
    final barHeight = GlassPlatform.useNativeGlass ? 64.0 : 72.0;
    return bottomPadding + barHeight + extra;
  }

  @override
  Size get preferredSize => Size.fromHeight(toolbarHeight + (bottom?.preferredSize.height ?? 0));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bool isNativeGlass = GlassPlatform.useNativeGlass;
    final double topInset = MediaQuery.paddingOf(context).top;

    final Widget? resolvedLeading = _resolveLeading(context);
    final Widget? resolvedTitle = _resolveTitle(context, theme);
    final List<Widget> resolvedActions = _buildSpacedActions();

    final Widget toolbarRow = SizedBox(
      height: toolbarHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14),
        child: centerTitle
            ? Stack(
                alignment: Alignment.center,
                children: [
                  Row(
                    children: [
                      if (resolvedLeading != null) resolvedLeading,
                      const Spacer(),
                      ...resolvedActions,
                    ],
                  ),
                  if (resolvedTitle != null)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 56),
                      child: DefaultTextStyle.merge(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        child: resolvedTitle,
                      ),
                    ),
                ],
              )
            : Row(
                children: [
                  if (resolvedLeading != null) ...[
                    resolvedLeading,
                    const SizedBox(width: 10),
                  ],
                  if (resolvedTitle != null) Expanded(child: resolvedTitle) else const Spacer(),
                  if (resolvedActions.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    ...resolvedActions,
                  ],
                ],
              ),
      ),
    );

    final Widget column = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(height: topInset),
        toolbarRow,
        if (bottom != null) bottom!,
      ],
    );

    if (isNativeGlass) {
      final Color featherBase = backgroundColor ?? theme.scaffoldBackgroundColor;
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0.0, 0.72, 1.0],
            colors: [
              featherBase.withValues(alpha: 0.86),
              featherBase.withValues(alpha: 0.48),
              featherBase.withValues(alpha: 0.0),
            ],
          ),
        ),
        child: column,
      );
    }

    return Material(
      color: backgroundColor ?? theme.scaffoldBackgroundColor,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      child: column,
    );
  }

  Widget? _resolveLeading(BuildContext context) {
    if (leading != null) {
      return leading;
    }
    if (!showBackButton || !Navigator.canPop(context)) {
      return null;
    }
    return GlassButton(
      sfSymbol: 'chevron.left',
      icon: Icons.arrow_back_ios_new_rounded,
      size: 38,
      iconSize: 17,
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: () => Navigator.maybePop(context),
    );
  }

  Widget? _resolveTitle(BuildContext context, ThemeData theme) {
    if (title != null) {
      return title;
    }
    if (titleText == null) {
      return null;
    }
    return Text(
      titleText!,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 19,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: theme.colorScheme.onSurface,
      ),
    );
  }

  List<Widget> _buildSpacedActions() {
    if (actions == null || actions!.isEmpty) {
      return const [];
    }
    final result = <Widget>[];
    for (int i = 0; i < actions!.length; i++) {
      if (i > 0) {
        result.add(const SizedBox(width: 8));
      }
      result.add(actions![i]);
    }
    return result;
  }
}
