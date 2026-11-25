import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/app_style.dart';

class FilterButton extends StatelessWidget {
  final bool selected;
  final String text;
  final Function()? onTap;

  const FilterButton({
    this.selected = false,
    required this.text,
    this.onTap,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final Color backgroundColor = selected
        ? colorScheme.primary
        : (isDark
            ? Colors.white.withValues(alpha: 0.08)
            : AppStyle.groupedCardColor(context));
    final Color borderColor = selected
        ? colorScheme.primary
        : AppStyle.groupedCardBorderColor(context);
    final Color textColor =
        selected ? colorScheme.onPrimary : colorScheme.onSurfaceVariant;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppStyle.radiusFull,
        border: Border.all(
          color: borderColor,
          width: selected ? 1.0 : 0.75,
        ),
        boxShadow: selected && !isDark
            ? [
                BoxShadow(
                  color: colorScheme.primary.withValues(alpha: 0.22),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ]
            : const [],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: AppStyle.radiusFull,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            child: Center(
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOutCubic,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  height: 1.2,
                  color: textColor,
                ),
                child: Text(
                  text,
                  maxLines: 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
