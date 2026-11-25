import 'dart:io';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/controller/app_settings_controller.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';
import 'package:simple_live_app/widgets/settings/settings_menu.dart';
import 'package:simple_live_app/widgets/settings/settings_number.dart';
import 'package:simple_live_app/widgets/settings/settings_switch.dart';

class PlaySettingsPage extends GetView<AppSettingsController> {
  const PlaySettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final topInset = GlassPlatform.useNativeGlass ? GlassHeaderBar.topContentInset(context) : 12.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 24;

    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.useNativeGlass,
      appBar: const GlassHeaderBar(
        titleText: "播放设置",
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
        children: [
          AppStyle.sectionHeader(context, "播放器", isFirst: true),
          SettingsCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(
                  () => SettingsSwitch(
                    title: "硬件解码",
                    value: controller.hardwareDecode.value,
                    subtitle: "播放失败可尝试关闭此选项",
                    onChanged: controller.setHardwareDecode,
                  ),
                ),
                if (Platform.isAndroid) ...[
                  AppStyle.divider,
                  Obx(
                    () => SettingsSwitch(
                      title: "兼容模式",
                      subtitle: "若播放卡顿可尝试打开此选项",
                      value: controller.playerCompatMode.value,
                      onChanged: controller.setPlayerCompatMode,
                    ),
                  ),
                ],
                AppStyle.divider,
                Obx(
                  () => SettingsSwitch(
                    title: "进入后台自动暂停",
                    value: controller.playerAutoPause.value,
                    onChanged: controller.setPlayerAutoPause,
                  ),
                ),
                AppStyle.divider,
                Obx(
                  () => SettingsMenu<int>(
                    title: "画面尺寸",
                    value: controller.scaleMode.value,
                    valueMap: const {
                      0: "适应",
                      1: "拉伸",
                      2: "铺满",
                      3: "16:9",
                      4: "4:3",
                    },
                    onChanged: controller.setScaleMode,
                  ),
                ),
                AppStyle.divider,
                Obx(
                  () => SettingsSwitch(
                    title: "使用 HTTPS 链接",
                    subtitle: "将 http 链接替换为 https",
                    value: controller.playerForceHttps.value,
                    onChanged: controller.setPlayerForceHttps,
                  ),
                ),
                AppStyle.divider,
                Obx(
                  () => SettingsSwitch(
                    title: "抖音 HLS 流优先",
                    subtitle: "HLS 流可缓解部分直播间抖动问题，重启后生效",
                    value: controller.douyinHlsFirst.value,
                    onChanged: controller.setDouyinHlsFirst,
                  ),
                ),
                AppStyle.divider,
                Obx(
                  () => SettingsSwitch(
                    title: "禁用滑动控制（音量/亮度）",
                    value: controller.verticalDragLock.value,
                    onChanged: controller.setVerticalDragLock,
                  ),
                ),
              ],
            ),
          ),
          AppStyle.sectionHeader(context, "直播间"),
          SettingsCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(
                  () => SettingsSwitch(
                    title: "进入直播间自动全屏",
                    value: controller.autoFullScreen.value,
                    onChanged: controller.setAutoFullScreen,
                  ),
                ),
                if (Platform.isAndroid) ...[
                  AppStyle.divider,
                  Obx(
                    () => SettingsSwitch(
                      title: "进入小窗隐藏弹幕",
                      value: controller.pipHideDanmu.value,
                      onChanged: controller.setPipHideDanmu,
                    ),
                  ),
                ],
                AppStyle.divider,
                Obx(
                  () => SettingsSwitch(
                    title: "全屏模式自动 SC 弹出",
                    subtitle: "持续显示 15 秒",
                    value: controller.autoShowFullSCEnable.value,
                    onChanged: controller.setAutoShowFullSCEnable,
                  ),
                ),
              ],
            ),
          ),
          AppStyle.sectionHeader(context, "清晰度"),
          SettingsCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(
                  () => SettingsMenu<int>(
                    title: "默认清晰度",
                    value: controller.qualityLevel.value,
                    valueMap: const {
                      0: "最低",
                      1: "中等",
                      2: "最高",
                    },
                    onChanged: controller.setQualityLevel,
                  ),
                ),
                AppStyle.divider,
                Obx(
                  () => SettingsMenu<int>(
                    title: "数据网络清晰度",
                    value: controller.qualityLevelCellular.value,
                    valueMap: const {
                      0: "最低",
                      1: "中等",
                      2: "最高",
                    },
                    onChanged: controller.setQualityLevelCellular,
                  ),
                ),
              ],
            ),
          ),
          AppStyle.sectionHeader(context, "聊天区"),
          SettingsCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(
                  () => SettingsNumber(
                    title: "文字大小",
                    value: controller.chatTextSize.value.toInt(),
                    min: 8,
                    max: 36,
                    onChanged: (e) {
                      controller.setChatTextSize(e.toDouble());
                    },
                  ),
                ),
                AppStyle.divider,
                Obx(
                  () => SettingsNumber(
                    title: "上下间隔",
                    value: controller.chatTextGap.value.toInt(),
                    min: 0,
                    max: 12,
                    onChanged: (e) {
                      controller.setChatTextGap(e.toDouble());
                    },
                  ),
                ),
                AppStyle.divider,
                Obx(
                  () => SettingsSwitch(
                    title: "气泡样式",
                    value: controller.chatBubbleStyle.value,
                    onChanged: controller.setChatBubbleStyle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
