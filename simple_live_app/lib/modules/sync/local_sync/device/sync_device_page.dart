import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/constant.dart';
import 'package:simple_live_app/modules/sync/local_sync/device/sync_device_controller.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_action.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';

class SyncDevicePage extends GetView<SyncDeviceController> {
  const SyncDevicePage({super.key});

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
        titleText: "设备同步",
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
        children: [
          AppStyle.sectionHeader(context, "目标设备", isFirst: true),
          SettingsCard(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: isDark ? 0.2 : 0.12),
                      borderRadius: AppStyle.radius12,
                    ),
                    child: IconTheme(
                      data: IconThemeData(size: 22, color: colorScheme.primary),
                      child: buildIcon(),
                    ),
                  ),
                  AppStyle.hGap12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          controller.info.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            GlassBadge(
                              backgroundColor: colorScheme.primary.withValues(alpha: 0.14),
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                              child: Text(
                                controller.info.type.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: colorScheme.primary,
                                ),
                              ),
                            ),
                            AppStyle.hGap8,
                            Flexible(
                              child: Text(
                                controller.info.address,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          AppStyle.sectionHeader(context, "同步数据项"),
          SettingsCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SettingsAction(
                  leading: const Icon(Remix.heart_line),
                  title: "同步关注列表",
                  onTap: controller.syncFollowAndTag,
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: const Icon(Remix.history_line),
                  title: "同步观看记录",
                  onTap: controller.syncHistory,
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: const Icon(Remix.shield_keyhole_line),
                  title: "同步弹幕屏蔽词",
                  onTap: controller.syncBlockedWord,
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: const Icon(Remix.account_circle_line),
                  title: "同步哔哩哔哩账号",
                  onTap: () => controller.syncAccount(siteId: Constant.kBiliBili),
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: const Icon(Remix.account_circle_line),
                  title: "同步斗鱼账号",
                  onTap: () => controller.syncAccount(siteId: Constant.kDouyu),
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: const Icon(Remix.tiktok_line),
                  title: "同步抖音账号",
                  onTap: () => controller.syncAccount(siteId: Constant.kDouyin),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildIcon() {
    final icon = controller.info.type.toLowerCase();

    if (icon == "android") {
      return const Icon(Remix.android_line);
    } else if (icon == "ios") {
      return const Icon(Remix.apple_line);
    } else if (icon == "tv") {
      return const Icon(Remix.tv_2_line);
    } else if (icon == "windows") {
      return const Icon(Remix.microsoft_fill);
    } else if (icon == "macos") {
      return const Icon(Remix.mac_line);
    } else if (icon == "linux") {
      return const Icon(Remix.ubuntu_line);
    } else {
      return const Icon(Remix.device_line);
    }
  }
}
