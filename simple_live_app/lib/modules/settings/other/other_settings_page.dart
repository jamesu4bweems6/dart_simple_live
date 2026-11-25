import 'dart:io';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/controller/app_settings_controller.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/modules/settings/other/other_settings_controller.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';
import 'package:simple_live_app/widgets/settings/settings_menu.dart';
import 'package:simple_live_app/widgets/settings/settings_switch.dart';
import 'package:url_launcher/url_launcher_string.dart';

class OtherSettingsPage extends GetView<OtherSettingsController> {
  const OtherSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isDesktop = Platform.isWindows || Platform.isLinux || Platform.isMacOS;
    final topInset = GlassPlatform.useNativeGlass ? GlassHeaderBar.topContentInset(context) : 12.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 24;

    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.useNativeGlass,
      appBar: const GlassHeaderBar(
        titleText: "其他设置",
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
        children: [
          AppStyle.sectionHeader(context, "配置管理", isFirst: true),
          SettingsCard(
            child: IntrinsicHeight(
              child: Row(
                children: [
                  Expanded(
                    child: _buildQuickAction(
                      context,
                      icon: Remix.export_line,
                      label: "导出配置",
                      color: colorScheme.primary,
                      onTap: controller.exportConfig,
                    ),
                  ),
                  VerticalDivider(
                    width: 0.5,
                    thickness: 0.5,
                    indent: 12,
                    endIndent: 12,
                    color: AppStyle.groupedCardBorderColor(context),
                  ),
                  Expanded(
                    child: _buildQuickAction(
                      context,
                      icon: Remix.import_line,
                      label: "导入配置",
                      color: colorScheme.primary,
                      onTap: controller.importConfig,
                    ),
                  ),
                  VerticalDivider(
                    width: 0.5,
                    thickness: 0.5,
                    indent: 12,
                    endIndent: 12,
                    color: AppStyle.groupedCardBorderColor(context),
                  ),
                  Expanded(
                    child: _buildQuickAction(
                      context,
                      icon: Remix.restart_line,
                      label: "重置配置",
                      color: colorScheme.error,
                      onTap: controller.resetDefaultConfig,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AppStyle.sectionHeader(context, "播放器高级设置"),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: isDark ? 0.12 : 0.06),
                borderRadius: AppStyle.radius12,
                border: Border.all(
                  color: colorScheme.primary.withValues(alpha: 0.16),
                  width: 0.75,
                ),
              ),
              child: Text.rich(
                TextSpan(
                  text: "请勿随意修改以下参数，除非你明确了解其作用。修改前建议先查阅 ",
                  children: [
                    WidgetSpan(
                      alignment: PlaceholderAlignment.baseline,
                      baseline: TextBaseline.alphabetic,
                      child: GestureDetector(
                        onTap: () {
                          launchUrlString("https://mpv.io/manual/stable/#video-output-drivers");
                        },
                        child: Text(
                          "MPV 官方文档",
                          style: TextStyle(
                            color: colorScheme.primary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
              ),
            ),
          ),
          SettingsCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(
                  () => SettingsSwitch(
                    value: AppSettingsController.instance.customPlayerOutput.value,
                    title: "自定义输出驱动与硬件加速",
                    onChanged: AppSettingsController.instance.setCustomPlayerOutput,
                  ),
                ),
                AppStyle.divider,
                Obx(
                  () => SettingsMenu(
                    title: "视频输出驱动 (--vo)",
                    value: AppSettingsController.instance.videoOutputDriver.value,
                    valueMap: controller.videoOutputDrivers,
                    onChanged: AppSettingsController.instance.setVideoOutputDriver,
                  ),
                ),
                AppStyle.divider,
                Obx(
                  () => SettingsMenu(
                    title: "音频输出驱动 (--ao)",
                    value: AppSettingsController.instance.audioOutputDriver.value,
                    valueMap: controller.audioOutputDrivers,
                    onChanged: AppSettingsController.instance.setAudioOutputDriver,
                  ),
                ),
                AppStyle.divider,
                Obx(
                  () => SettingsMenu(
                    title: "硬件解码器 (--hwdec)",
                    value: AppSettingsController.instance.videoHardwareDecoder.value,
                    valueMap: controller.hardwareDecoder,
                    onChanged: AppSettingsController.instance.setVideoHardwareDecoder,
                  ),
                ),
                AppStyle.divider,
                Obx(
                  () => SettingsSwitch(
                    value: AppSettingsController.instance.videoDoubleBuffering.value,
                    title: "自定义开启双重缓存",
                    onChanged: AppSettingsController.instance.setVideoDoubleBuffering,
                  ),
                ),
                if (Platform.isWindows) ...[
                  AppStyle.divider,
                  Obx(
                    () => SettingsSwitch(
                      value: AppSettingsController.instance.enableRtxVsr.value,
                      title: "NVIDIA RTX VSR",
                      subtitle: "N 卡视频超分增强",
                      onChanged: (e) async {
                        if (e) {
                          final confirm = await Utils.showAlertDialog(
                            "开启前请注意以下事项与硬件要求：\n\n"
                            "1. 硬件限制：支持 NVIDIA GeForce RTX 20 / 30 / 40 系列及更新显卡，显卡驱动版本需在 545.84 以上。旧款 GTX 系列不受支持。\n\n"
                            "2. 前置配置：开启前必须在【NVIDIA 控制面板】或【NVIDIA App】中开启【RTX 视频增强 - 超分辨率 (RTX Video Enhancements - Super Resolution)】。\n\n"
                            "3. 功耗说明：开启后播放低分辨率直播流时将占用显卡 Tensor Core，显卡功耗与发热量会有所增加（可根据需要调整超分等级，建议 1~2 级或自动）。\n\n"
                            "4. 自动处理：当直播源原生分辨率等于或大于显示分辨率时（如 4K 屏播放 4K 直播），显卡驱动会自动 Pass-through（跳过超分），不会二次放大。",
                            title: "NVIDIA RTX VSR 功能说明",
                            confirm: "确认开启",
                          );
                          if (confirm) {
                            AppSettingsController.instance.setEnableRtxVsr(true);
                          }
                        } else {
                          AppSettingsController.instance.setEnableRtxVsr(false);
                        }
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isDesktop) ...[
            AppStyle.sectionHeader(context, "窗口管理"),
            SettingsCard(
              child: Obx(
                () => SettingsSwitch(
                  value: AppSettingsController.instance.windowMaxAuto.value,
                  title: "记忆窗口最大化",
                  subtitle: "测试性功能，副屏可能存在未知问题",
                  onChanged: controller.setWindowMaxAuto,
                ),
              ),
            ),
          ],
          AppStyle.sectionHeader(context, "日志记录"),
          SettingsCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(
                  () => SettingsSwitch(
                    value: AppSettingsController.instance.logEnable.value,
                    title: "开启日志记录",
                    subtitle: "记录调试日志，可导出提供给开发者排查问题",
                    onChanged: controller.setLogEnable,
                  ),
                ),
                if (Platform.isAndroid) ...[
                  AppStyle.divider,
                  Obx(
                    () => SettingsSwitch(
                      value: AppSettingsController.instance.firebaseEnable.value,
                      title: "开启崩溃分析",
                      subtitle: "应用崩溃时自动上传脱敏崩溃日志用于排查问题",
                      onChanged: controller.setFirebaseEnable,
                    ),
                  ),
                ],
              ],
            ),
          ),
          AppStyle.sectionHeader(
            context,
            "日志列表",
            trailing: TextButton.icon(
              onPressed: controller.cleanLog,
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              ),
              icon: const Icon(Icons.delete_sweep_rounded, size: 17),
              label: const Text("清空日志"),
            ),
          ),
          SettingsCard(
            child: Obx(() {
              if (controller.logFiles.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                  child: Center(
                    child: Text(
                      "暂无日志文件",
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                );
              }
              return ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 320),
                child: ListView.separated(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  itemCount: controller.logFiles.length,
                  separatorBuilder: (_, __) => AppStyle.divider,
                  itemBuilder: (context, index) {
                    final item = controller.logFiles[index];
                    return ListTile(
                      contentPadding: const EdgeInsets.fromLTRB(16, 4, 8, 4),
                      title: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(Utils.parseFileSize(item.size)),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!Platform.isLinux)
                            IconButton(
                              tooltip: "分享日志",
                              onPressed: () => controller.shareLogFile(item),
                              icon: const Icon(Icons.share_rounded, size: 20),
                            ),
                          IconButton(
                            tooltip: "保存日志",
                            onPressed: () => controller.saveLogFile(item),
                            icon: const Icon(Icons.save_alt_rounded, size: 20),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAction(
    BuildContext context, {
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: color),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
