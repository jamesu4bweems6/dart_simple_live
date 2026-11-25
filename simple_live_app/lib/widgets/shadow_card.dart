import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/app_style.dart';

class ShadowCard extends StatelessWidget {
  final Widget child;
  final double radius;
  final Function()? onTap;
  final Function()? onLongPress;

  const ShadowCard({
    required this.child,
    this.radius = 16.0,
    this.onTap,
    this.onLongPress,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderRadius = BorderRadius.circular(radius);

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: borderRadius,
        border: Border.all(
          color: AppStyle.groupedCardBorderColor(context),
          width: 0.75,
        ),
        boxShadow: isDark
            ? const []
            : [
                BoxShadow(
                  blurRadius: 14,
                  offset: const Offset(0, 4),
                  color: Colors.black.withValues(alpha: 0.045),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: borderRadius,
            onLongPress: onLongPress,
            onTap: onTap,
            child: child,
          ),
        ),
      ),
    );
  }
}
