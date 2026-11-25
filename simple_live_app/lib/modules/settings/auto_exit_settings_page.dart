import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/controller/app_settings_controller.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_action.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';
import 'package:simple_live_app/widgets/settings/settings_switch.dart';

class AutoExitSettingsPage extends GetView<AppSettingsController> {
  const AutoExitSettingsPage({super.key});

  static const List<int> _presetMinutes = [15, 30, 45, 60, 120];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final topInset = GlassPlatform.useNativeGlass ? GlassHeaderBar.topContentInset(context) : 12.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 24;

    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.useNativeGlass,
      appBar: const GlassHeaderBar(
        titleText: "定时关闭",
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
        children: [
          AppStyle.sectionHeader(context, "定时关闭设置", isFirst: true),
          SettingsCard(
            child: Obx(() {
              final enabled = controller.autoExitEnable.value;
              final minutes = controller.autoExitDuration.value;
              final hours = minutes ~/ 60;
              final remainMinutes = minutes % 60;
              final formatted = hours > 0
                  ? (remainMinutes > 0 ? "$hours小时$remainMinutes分钟" : "$hours小时")
                  : "$remainMinutes分钟";

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SettingsSwitch(
                    value: enabled,
                    title: "启用定时关闭",
                    subtitle: "到达设定时长后自动关闭应用",
                    onChanged: controller.setAutoExitEnable,
                  ),
                  if (enabled) ...[
                    AppStyle.divider,
                    SettingsAction(
                      title: "自动关闭时间",
                      value: formatted,
                      subtitle: "从进入直播间开始倒计时",
                      onTap: () => setTimer(context),
                    ),
                    AppStyle.divider,
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _presetMinutes.map((preset) {
                          final selected = minutes == preset;
                          final label = preset >= 60 ? "${preset ~/ 60}小时" : "$preset分钟";
                          return Material(
                            color: selected
                                ? colorScheme.primary.withValues(alpha: isDark ? 0.28 : 0.14)
                                : (isDark
                                    ? Colors.white.withValues(alpha: 0.06)
                                    : colorScheme.surfaceContainerHighest.withValues(alpha: 0.65)),
                            shape: StadiumBorder(
                              side: BorderSide(
                                color: selected
                                    ? colorScheme.primary.withValues(alpha: 0.6)
                                    : AppStyle.groupedCardBorderColor(context),
                                width: 0.8,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () => controller.setAutoExitDuration(preset),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                                child: Text(
                                  label,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: selected ? colorScheme.primary : colorScheme.onSurface,
                                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  void setTimer(BuildContext context) async {
    final value = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: controller.autoExitDuration.value ~/ 60,
        minute: controller.autoExitDuration.value % 60,
      ),
      initialEntryMode: TimePickerEntryMode.inputOnly,
      builder: (_, child) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            alwaysUse24HourFormat: true,
          ),
          child: child!,
        );
      },
    );
    if (value == null || (value.hour == 0 && value.minute == 0)) {
      return;
    }
    final duration = Duration(hours: value.hour, minutes: value.minute);
    controller.setAutoExitDuration(duration.inMinutes);
  }
}
