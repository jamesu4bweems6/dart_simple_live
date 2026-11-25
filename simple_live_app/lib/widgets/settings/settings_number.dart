import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';

class SettingsNumber extends StatelessWidget {
  final String title;
  final String? subtitle;
  final String unit;
  final int value;
  final int step;
  final int min;
  final int max;
  final String? displayValue;
  final Function(int)? onChanged;

  const SettingsNumber({
    required this.title,
    required this.value,
    required this.max,
    this.subtitle,
    this.onChanged,
    this.step = 1,
    this.min = 0,
    this.unit = '',
    this.displayValue,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final canDecrement = value > min;
    final canIncrement = value < max;

    return InkWell(
      onTap: () => openSilder(context),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 52),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.bodyLarge,
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              AppStyle.hGap12,
              Container(
                height: 34,
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.08)
                      : colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
                  borderRadius: AppStyle.radiusFull,
                  border: Border.all(
                    color: AppStyle.groupedCardBorderColor(context),
                    width: 0.75,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StepperButton(
                      icon: Icons.remove_rounded,
                      enabled: canDecrement,
                      onTap: () {
                        int newValue = value - step;
                        if (newValue < min) {
                          newValue = min;
                        }
                        onChanged?.call(newValue);
                      },
                    ),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minWidth: 38),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          displayValue ?? "$value$unit",
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colorScheme.onSurface,
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                    _StepperButton(
                      icon: Icons.add_rounded,
                      enabled: canIncrement,
                      onTap: () {
                        int newValue = value + step;
                        if (newValue > max) {
                          newValue = max;
                        }
                        onChanged?.call(newValue);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void openSilder(BuildContext context) {
    final newValue = value.clamp(min, max).obs;
    final divisions = step > 0 && max > min ? (max - min) ~/ step : null;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.36),
      elevation: 0,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 600),
      builder: (ctx) {
        final theme = Theme.of(ctx);
        final colorScheme = theme.colorScheme;

        return GlassSheetContainer(
          title: title,
          showDragHandle: true,
          trailing: GlassButton(
            sfSymbol: 'xmark',
            icon: Remix.close_line,
            size: 32,
            iconSize: 17,
            variant: GlassButtonVariant.regular,
            onPressed: Get.back,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Obx(
                    () => GlassBadge(
                      backgroundColor: colorScheme.primary.withValues(alpha: 0.14),
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: Text(
                        "${newValue.value}$unit",
                        style: theme.textTheme.titleMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ),
                ),
                AppStyle.vGap12,
                Obx(
                  () => Slider(
                    value: newValue.value.toDouble().clamp(min.toDouble(), max.toDouble()),
                    min: min.toDouble(),
                    max: max.toDouble(),
                    divisions: (divisions != null && divisions > 0 && divisions <= 100) ? divisions : null,
                    onChanged: (e) {
                      newValue.value = e.round().clamp(min, max);
                    },
                  ),
                ),
                Padding(
                  padding: AppStyle.edgeInsetsH8,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "$min$unit",
                        style: theme.textTheme.labelSmall,
                      ),
                      Text(
                        "$max$unit",
                        style: theme.textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
                AppStyle.vGap16,
                FilledButton(
                  onPressed: () {
                    onChanged?.call(newValue.value);
                    Get.back();
                  },
                  child: const Text("确定"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepperButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: AppStyle.radiusFull,
      onTap: enabled ? onTap : null,
      child: SizedBox(
        width: 32,
        height: 34,
        child: Center(
          child: Icon(
            icon,
            size: 17,
            color: enabled
                ? colorScheme.onSurface
                : colorScheme.onSurface.withValues(alpha: 0.28),
          ),
        ),
      ),
    );
  }
}
