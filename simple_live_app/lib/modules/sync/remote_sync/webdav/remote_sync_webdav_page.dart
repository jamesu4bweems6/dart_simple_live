import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/modules/sync/remote_sync/webdav/remote_sync_webdav_controller.dart';
import 'package:simple_live_app/routes/route_path.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_action.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';

class RemoteSyncWebDAVPage extends GetView<RemoteSyncWebDAVController> {
  const RemoteSyncWebDAVPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final topInset = GlassPlatform.useNativeGlass ? GlassHeaderBar.topContentInset(context) : 12.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 24;

    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.useNativeGlass,
      appBar: GlassHeaderBar(
        titleText: "WebDAV 同步",
        actions: [
          Obx(() {
            if (controller.notLogin.value) {
              return const SizedBox.shrink();
            }
            return GlassButton(
              sfSymbol: 'slider.horizontal.3',
              icon: Icons.tune_rounded,
              size: 38,
              iconSize: 18,
              tooltip: "同步选项",
              onPressed: showSetting,
            );
          }),
        ],
      ),
      body: Obx(() {
        if (controller.notLogin.value) {
          return ListView(
            padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
            children: [
              SettingsCard(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: isDark ? 0.2 : 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.cloud_outlined,
                        size: 28,
                        color: colorScheme.primary,
                      ),
                    ),
                    AppStyle.vGap16,
                    Text(
                      "尚未配置 WebDAV 账号",
                      style: theme.textTheme.titleMedium,
                    ),
                    AppStyle.vGap8,
                    Text(
                      "登录后可将关注列表、观看记录、屏蔽词与设置安全备份至云端",
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
                    ),
                  ],
                ),
              ),
              AppStyle.vGap16,
              GlassButton(
                sfSymbol: 'person.crop.circle.badge.plus',
                icon: Icons.login_rounded,
                label: "配置并登录 WebDAV",
                variant: GlassButtonVariant.prominent,
                size: 48,
                width: double.infinity,
                onPressed: () => Get.toNamed(RoutePath.kRemoteSyncWebDavConfig),
              ),
            ],
          );
        }

        return ListView(
          padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
          children: [
            AppStyle.sectionHeader(context, "账号状态", isFirst: true),
            SettingsCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  InkWell(
                    onTap: controller.onLogout,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFF2E7D32)
                                  .withValues(alpha: isDark ? 0.24 : 0.12),
                              borderRadius: AppStyle.radius12,
                            ),
                            child: Icon(
                              Icons.cloud_done_outlined,
                              size: 21,
                              color: isDark ? const Color(0xFF81C784) : const Color(0xFF2E7D32),
                            ),
                          ),
                          AppStyle.hGap12,
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      "已登录",
                                      style: theme.textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    AppStyle.hGap8,
                                    GlassBadge(
                                      backgroundColor: const Color(0xFF2E7D32)
                                          .withValues(alpha: isDark ? 0.28 : 0.14),
                                      padding:
                                          const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                      child: Text(
                                        "已连接",
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: isDark
                                              ? const Color(0xFF81C784)
                                              : const Color(0xFF2E7D32),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  controller.user.value,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          AppStyle.hGap8,
                          Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: colorScheme.error.withValues(alpha: isDark ? 0.18 : 0.1),
                              borderRadius: AppStyle.radiusFull,
                            ),
                            child: Icon(
                              Icons.logout_rounded,
                              size: 17,
                              color: colorScheme.error,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  AppStyle.divider,
                  Obx(
                    () => SettingsAction(
                      leading: const Icon(Icons.drive_folder_upload_outlined),
                      title: "云端备份目录",
                      subtitle: controller.webDavBackupDirectory.value,
                      onTap: _showEditBackupDirectory,
                    ),
                  ),
                ],
              ),
            ),
            AppStyle.sectionHeader(context, "同步操作"),
            SettingsCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Obx(
                    () => SettingsAction(
                      leading: const Icon(Icons.cloud_upload_outlined),
                      title: "上传到云端",
                      subtitle: "上次上传：${controller.lastUploadTime.value}",
                      onTap: controller.doWebDAVUpload,
                    ),
                  ),
                  AppStyle.divider,
                  Obx(
                    () => SettingsAction(
                      leading: const Icon(Icons.cloud_download_outlined),
                      title: "恢复到本地",
                      subtitle: "上次恢复：${controller.lastRecoverTime.value}",
                      onTap: controller.doWebDAVRecovery,
                    ),
                  ),
                  AppStyle.divider,
                  Obx(
                    () => SettingsAction(
                      leading: const Icon(Icons.cloud_sync_outlined),
                      title: "双向同步数据",
                      subtitle: "上次同步：${controller.lastRecoverTime.value}",
                      onTap: controller.doWebDAVBidirectional,
                    ),
                  ),
                  AppStyle.divider,
                  SettingsAction(
                    leading: const Icon(Icons.tune_rounded),
                    title: "同步内容选项",
                    subtitle: "选择需要参与云端同步的数据类型",
                    onTap: showSetting,
                  ),
                ],
              ),
            ),
          ],
        );
      }),
    );
  }

  void showSetting() {
    Utils.showBottomSheet(
      title: '同步选项',
      child: SingleChildScrollView(
        child: SettingsCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Obx(
                () => CheckboxListTile(
                  secondary: const Icon(Remix.heart_line),
                  title: const Text("同步关注列表"),
                  value: controller.isSyncFollows.value,
                  controlAffinity: ListTileControlAffinity.trailing,
                  onChanged: (_) => controller.changeIsSyncFollows(),
                ),
              ),
              AppStyle.divider,
              Obx(
                () => CheckboxListTile(
                  secondary: const Icon(Remix.history_line),
                  title: const Text("同步播放历史记录"),
                  value: controller.isSyncHistories.value,
                  controlAffinity: ListTileControlAffinity.trailing,
                  onChanged: (_) => controller.changeIsSyncHistories(),
                ),
              ),
              AppStyle.divider,
              Obx(
                () => CheckboxListTile(
                  secondary: const Icon(Remix.shield_keyhole_line),
                  title: const Text("同步屏蔽字"),
                  value: controller.isSyncBlockWord.value,
                  controlAffinity: ListTileControlAffinity.trailing,
                  onChanged: (_) => controller.changeIsSyncBlockWord(),
                ),
              ),
              AppStyle.divider,
              Obx(
                () => CheckboxListTile(
                  secondary: const Icon(Remix.account_circle_line),
                  title: const Text("同步用户平台账号"),
                  value: controller.isSyncAccount.value,
                  controlAffinity: ListTileControlAffinity.trailing,
                  onChanged: (_) => controller.changeIsSyncAccount(),
                ),
              ),
              AppStyle.divider,
              Obx(
                () => CheckboxListTile(
                  secondary: const Icon(Remix.user_settings_line),
                  title: const Text("同步用户设置"),
                  value: controller.isSyncSetting.value,
                  controlAffinity: ListTileControlAffinity.trailing,
                  onChanged: (_) => controller.changeIsSyncSetting(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditBackupDirectory() async {
    final directory = await Utils.showEditTextDialog(
      controller.webDavBackupDirectory.value,
      title: "修改远程备份文件夹",
    );
    if (directory == null || directory.isEmpty) {
      return;
    }
    controller.setWebDavBackupDirectory(newDirectory: directory);
  }
}
