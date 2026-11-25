import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/constant.dart';
import 'package:simple_live_app/modules/settings/appstyle_settings/appstyle_setting_contorller.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';
import 'package:simple_live_app/widgets/settings/settings_menu.dart';
import 'package:simple_live_app/widgets/settings/settings_switch.dart';

class AppStyleSettingPage extends GetView<AppStyleSettingController> {
  const AppStyleSettingPage({super.key});

  static const List<Color> _themeColors = <Color>[
    Color(0xffEF5350),
    Color(0xff3498db),
    Color(0xffF06292),
    Color(0xff9575CD),
    Color(0xff26C6DA),
    Color(0xff26A69A),
    Color(0xffFFF176),
    Color(0xffFF9800),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final topInset = GlassPlatform.useNativeGlass ? GlassHeaderBar.topContentInset(context) : 12.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 24;

    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.useNativeGlass,
      appBar: const GlassHeaderBar(
        titleText: "外观设置",
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
        children: [
          AppStyle.sectionHeader(context, "显示主题", isFirst: true),
          Obx(
            () => GlassSegmentedControl(
              labels: const ["跟随系统", "浅色模式", "深色模式"],
              selectedIndex: controller.themeMode.value.clamp(0, 2),
              height: 40,
              onChanged: controller.setTheme,
            ),
          ),
          AppStyle.sectionHeader(context, "主题颜色"),
          SettingsCard(
            child: Obx(
              () => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SettingsSwitch(
                    value: controller.isDynamic.value,
                    title: "动态取色",
                    subtitle: "根据系统主题自动生成配色方案",
                    onChanged: (e) {
                      controller.setIsDynamic(e);
                      Get.forceAppUpdate();
                    },
                  ),
                  if (!controller.isDynamic.value) ...[
                    AppStyle.divider,
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      child: Wrap(
                        spacing: 14,
                        runSpacing: 14,
                        children: _themeColors.map((color) {
                          final selected = controller.styleColor.value == color.v;
                          final checkColor = ThemeData.estimateBrightnessForColor(color) == Brightness.dark
                              ? Colors.white
                              : Colors.black87;
                          return GestureDetector(
                            onTap: () {
                              controller.setStyleColor(color.v);
                              Get.forceAppUpdate();
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              curve: Curves.easeOutCubic,
                              width: 42,
                              height: 42,
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: selected ? color : Colors.transparent,
                                  width: 2.2,
                                ),
                              ),
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.black.withValues(alpha: 0.08),
                                    width: 0.75,
                                  ),
                                ),
                                child: AnimatedOpacity(
                                  duration: const Duration(milliseconds: 160),
                                  opacity: selected ? 1.0 : 0.0,
                                  child: Icon(
                                    Icons.check_rounded,
                                    size: 20,
                                    color: checkColor,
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
              ),
            ),
          ),
          AppStyle.sectionHeader(context, "字体设置"),
          SettingsCard(
            child: Obx(() {
              final model = controller.curFontModel.value;
              if (model == null) {
                return Padding(
                  padding: AppStyle.edgeInsetsA16,
                  child: Text(
                    "暂无可用字体配置",
                    style: theme.textTheme.bodySmall,
                  ),
                );
              }

              final fontState = controller.fontState.value;
              final activeName = controller.curFontName.value;
              final isApplied = activeName == model.id;

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SettingsMenu(
                    title: "选择字体",
                    subtitle: activeName == null ? "当前：系统默认字体" : "当前：$activeName",
                    value: model,
                    valueMap: controller.fontMap,
                    onChanged: (e) {
                      controller.onFontSelected(e);
                    },
                  ),
                  AppStyle.divider,
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: switch (fontState) {
                            DownloadState.notDownloaded => FilledButton.icon(
                                onPressed: controller.downloadFont,
                                icon: const Icon(Icons.download_rounded, size: 18),
                                label: const Text("下载字体"),
                              ),
                            DownloadState.downloading => FilledButton.tonal(
                                onPressed: null,
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    ),
                                    AppStyle.hGap8,
                                    Text("下载中..."),
                                  ],
                                ),
                              ),
                            DownloadState.downloaded => FilledButton.icon(
                                onPressed: controller.changeFontFamily,
                                icon: Icon(
                                  isApplied
                                      ? Icons.check_circle_rounded
                                      : Icons.check_circle_outline_rounded,
                                  size: 18,
                                ),
                                label: Text(isApplied ? "已应用" : "应用字体"),
                              ),
                          },
                        ),
                        if (fontState == DownloadState.downloaded) ...[
                          AppStyle.hGap8,
                          Tooltip(
                            message: "删除已下载字体",
                            child: IconButton.filledTonal(
                              onPressed: controller.fontDelete,
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 19,
                                color: colorScheme.error,
                              ),
                            ),
                          ),
                        ],
                        AppStyle.hGap8,
                        Tooltip(
                          message: "重置为默认字体",
                          child: IconButton.filledTonal(
                            onPressed: controller.fontReset,
                            icon: const Icon(
                              Icons.settings_backup_restore_rounded,
                              size: 19,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }
}

extension ColorExt on Color {
  static int _floatToInt8(double x) {
    return (x * 255.0).round() & 0xff;
  }

  int get v => _floatToInt8(a) << 24 | _floatToInt8(r) << 16 | _floatToInt8(g) << 8 | _floatToInt8(b) << 0;
}
