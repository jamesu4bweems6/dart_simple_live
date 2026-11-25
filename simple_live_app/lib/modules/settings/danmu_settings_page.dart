import 'dart:io';

import 'package:canvas_danmaku/canvas_danmaku.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/controller/app_settings_controller.dart';
import 'package:simple_live_app/routes/route_path.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_action.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';
import 'package:simple_live_app/widgets/settings/settings_number.dart';
import 'package:simple_live_app/widgets/settings/settings_switch.dart';

class DanmuSettingsPage extends StatelessWidget {
  const DanmuSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final topInset = GlassPlatform.useNativeGlass ? GlassHeaderBar.topContentInset(context) : 12.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 24;

    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.useNativeGlass,
      appBar: const GlassHeaderBar(
        titleText: "弹幕设置",
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
        children: const [
          DanmuSettingsView(),
        ],
      ),
    );
  }
}

class DanmuSettingsView extends GetView<AppSettingsController> {
  final Function()? onTapDanmuShield;
  final DanmakuController? danmakuController;

  const DanmuSettingsView({
    this.onTapDanmuShield,
    this.danmakuController,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = Platform.isWindows || Platform.isLinux || Platform.isMacOS;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppStyle.sectionHeader(context, "弹幕筛选", isFirst: true),
        SettingsCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SettingsAction(
                title: "关键词屏蔽",
                onTap: onTapDanmuShield ?? () => Get.toNamed(RoutePath.kSettingsDanmuShield),
              ),
              AppStyle.divider,
              Obx(
                () => SettingsSwitch(
                  title: "弹幕去重",
                  subtitle: "测试性功能",
                  value: controller.danmakuMaskEnable.value,
                  onChanged: controller.setDanmakuMaskEnable,
                ),
              ),
            ],
          ),
        ),
        AppStyle.sectionHeader(context, "弹幕样式"),
        SettingsCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(
                () => SettingsSwitch(
                  title: "默认开关",
                  value: controller.danmuEnable.value,
                  onChanged: controller.setDanmuEnable,
                ),
              ),
              AppStyle.divider,
              Obx(
                () => SettingsSwitch(
                  title: "表情包",
                  subtitle: "把 B 站弹幕与聊天区的表情渲染成图片",
                  value: controller.danmuEmoticonEnable.value,
                  onChanged: controller.setDanmuEmoticonEnable,
                ),
              ),
              AppStyle.divider,
              Obx(
                () => SettingsNumber(
                  title: "显示区域",
                  value: (controller.danmuArea.value * 100).toInt(),
                  min: 10,
                  max: 100,
                  step: 10,
                  unit: "%",
                  onChanged: (e) {
                    controller.setDanmuArea(e / 100.0);
                    updateDanmuOption(
                      danmakuController?.option.copyWith(area: e / 100.0),
                    );
                  },
                ),
              ),
              AppStyle.divider,
              Obx(
                () => SettingsNumber(
                  title: "不透明度",
                  value: (controller.danmuOpacity.value * 100).toInt(),
                  min: 10,
                  max: 100,
                  step: 10,
                  unit: "%",
                  onChanged: (e) {
                    controller.setDanmuOpacity(e / 100.0);
                    updateDanmuOption(
                      danmakuController?.option.copyWith(opacity: e / 100.0),
                    );
                  },
                ),
              ),
              AppStyle.divider,
              Obx(
                () => SettingsNumber(
                  title: "字体大小",
                  value: controller.danmuSize.toInt(),
                  min: 8,
                  max: 48,
                  onChanged: (e) {
                    controller.setDanmuSize(e.toDouble());
                    updateDanmuOption(
                      danmakuController?.option.copyWith(fontSize: e.toDouble()),
                    );
                  },
                ),
              ),
              AppStyle.divider,
              Obx(
                () => SettingsNumber(
                  title: "字体粗细",
                  value: controller.danmuFontWeight.value,
                  min: 0,
                  max: 8,
                  step: 1,
                  displayValue: const ["极细", "很细", "细", "正常", "小粗", "偏粗", "粗", "很粗", "极粗"]
                      [controller.danmuFontWeight.value],
                  onChanged: (e) {
                    controller.setDanmuFontWeight(e);
                    updateDanmuOption(
                      danmakuController?.option.copyWith(fontWeight: e),
                    );
                  },
                ),
              ),
              AppStyle.divider,
              Obx(
                () => SettingsNumber(
                  title: "滚动速度",
                  subtitle: "弹幕持续时间(秒)，越小速度越快",
                  value: controller.danmuSpeed.toInt(),
                  min: 4,
                  max: 20,
                  onChanged: (e) {
                    controller.setDanmuSpeed(e.toDouble());
                    updateDanmuOption(
                      danmakuController?.option.copyWith(duration: e.toDouble()),
                    );
                  },
                ),
              ),
              AppStyle.divider,
              Obx(
                () => SettingsNumber(
                  title: "字体描边",
                  value: controller.danmuStrokeWidth.toInt(),
                  min: 0,
                  max: 10,
                  onChanged: (e) {
                    controller.setDanmuStrokeWidth(e.toDouble());
                    updateDanmuOption(
                      danmakuController?.option.copyWith(strokeWidth: e.toDouble()),
                    );
                  },
                ),
              ),
              AppStyle.divider,
              Obx(
                () => SettingsNumber(
                  title: "顶部边距",
                  subtitle: "曲面屏显示不全可设置此选项",
                  value: controller.danmuTopMargin.toInt(),
                  min: 0,
                  max: 48,
                  step: 4,
                  onChanged: (e) {
                    controller.setDanmuTopMargin(e.toDouble());
                  },
                ),
              ),
              AppStyle.divider,
              Obx(
                () => SettingsNumber(
                  title: "底部边距",
                  subtitle: "曲面屏显示不全可设置此选项",
                  value: controller.danmuBottomMargin.toInt(),
                  min: 0,
                  max: 48,
                  step: 4,
                  onChanged: (e) {
                    controller.setDanmuBottomMargin(e.toDouble());
                  },
                ),
              ),
              if (isDesktop)
                Obx(
                  () => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppStyle.divider,
                      SettingsSwitch(
                        title: "弹幕随窗口大小缩放",
                        subtitle: "以窗口高度为准，窗口变化后生效",
                        value: controller.danmakuFontClamped.value,
                        onChanged: controller.setDanmakuFontClamped,
                      ),
                      if (controller.danmakuFontClamped.value) ...[
                        AppStyle.divider,
                        SettingsNumber(
                          title: "弹幕随窗口大小放大比率",
                          subtitle: "范围：0~15，越大越快",
                          value: controller.danmakuFontClampUpSens.value.toInt(),
                          min: 0,
                          max: 15,
                          onChanged: (e) {
                            controller.setDanmakuFontClampUpSens(e.toDouble());
                          },
                        ),
                        AppStyle.divider,
                        SettingsNumber(
                          title: "弹幕随窗口大小缩放比率",
                          subtitle: "范围：0~10，越大越快",
                          value: controller.danmakuFontClampDownSens.value.toInt(),
                          min: 0,
                          max: 10,
                          onChanged: (e) {
                            controller.setDanmakuFontClampDownSens(e.toDouble());
                          },
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
        AppStyle.sectionHeader(context, "弹幕去重参数设置"),
        SettingsCard(
          child: Obx(
            () => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SettingsNumber(
                  title: "去重窗口大小(秒)",
                  value: AppSettingsController.instance.danmuWindowMs.value,
                  step: 1,
                  max: 45,
                  min: 10,
                  onChanged: AppSettingsController.instance.setDanmuWindowMs,
                ),
                AppStyle.divider,
                SettingsSwitch(
                  value: AppSettingsController.instance.danmuTextNormalization.value,
                  title: "文本归一化",
                  onChanged: AppSettingsController.instance.setDanmuTextNormalization,
                ),
                AppStyle.divider,
                SettingsSwitch(
                  value: AppSettingsController.instance.danmuFrequencyControl.value,
                  title: "弹幕显示频率",
                  onChanged: AppSettingsController.instance.setDanmuFrequencyControl,
                ),
                if (AppSettingsController.instance.danmuFrequencyControl.value) ...[
                  AppStyle.divider,
                  SettingsNumber(
                    title: "显示频率(次)",
                    value: AppSettingsController.instance.danmuMaxFrequency.value,
                    step: 1,
                    max: 10,
                    min: 1,
                    onChanged: AppSettingsController.instance.setDanmuMaxFrequency,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  void updateDanmuOption(DanmakuOption? option) {
    if (danmakuController == null || option == null) return;
    danmakuController!.updateOption(option);
  }
}
