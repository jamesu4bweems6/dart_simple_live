import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/modules/sync/remote_sync/room/remote_sync_room_controller.dart';
import 'package:simple_live_app/services/signalr_service.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_action.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';

class RemoteSyncRoomPage extends GetView<RemoteSyncRoomController> {
  const RemoteSyncRoomPage({super.key});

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
        titleText: "房间同步",
        actions: [
          StreamBuilder<SignalRConnectionState>(
            stream: controller.signalR.stateStream,
            builder: (context, snapshot) {
              return _buildConnectionBadge(context, snapshot.data, isDark, colorScheme);
            },
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
        children: [
          if (controller.roomId.isEmpty) ...[
            SettingsCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Icon(Remix.timer_line, size: 19, color: colorScheme.primary),
                    AppStyle.hGap12,
                    Expanded(
                      child: Obx(
                        () => Text(
                          "${controller.countDown.value} 秒后房间将会自动关闭",
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            AppStyle.vGap8,
          ],
          AppStyle.sectionHeader(
            context,
            "房间号",
            isFirst: controller.roomId.isNotEmpty,
          ),
          SettingsCard(
            child: Obx(
              () => Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                child: Row(
                  children: [
                    Expanded(
                      child: SelectableText(
                        controller.currentRoomId.value,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          letterSpacing: 2.0,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: "复制房间号",
                      icon: const Icon(Icons.copy_rounded, size: 20),
                      onPressed: () {
                        Utils.copyToClipboard(controller.currentRoomId.value);
                      },
                    ),
                    IconButton(
                      tooltip: "展示房间二维码",
                      icon: const Icon(Icons.qr_code_rounded, size: 21),
                      onPressed: controller.showQRInfo,
                    ),
                  ],
                ),
              ),
            ),
          ),
          AppStyle.sectionHeader(context, "同步数据至其他设备"),
          SettingsCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SettingsAction(
                  leading: const Icon(Remix.heart_line),
                  title: "发送关注列表",
                  onTap: controller.syncFollow,
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: const Icon(Remix.history_line),
                  title: "发送观看记录",
                  onTap: controller.syncHistory,
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: const Icon(Remix.shield_keyhole_line),
                  title: "发送弹幕屏蔽词",
                  onTap: controller.syncBlockedWord,
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: const Icon(Remix.account_circle_line),
                  title: "发送哔哩哔哩账号",
                  onTap: controller.syncBiliAccount,
                ),
              ],
            ),
          ),
          AppStyle.sectionHeader(context, "已连接设备"),
          SettingsCard(
            child: Obx(() {
              if (controller.roomUsers.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                  child: Center(
                    child: Text(
                      "等待其他设备加入房间...",
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                );
              }
              return ListView.separated(
                padding: EdgeInsets.zero,
                itemCount: controller.roomUsers.length,
                shrinkWrap: true,
                separatorBuilder: (_, __) => AppStyle.divider,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, index) {
                  final user = controller.roomUsers[index];
                  final isLocal =
                      controller.signalR.hubConnection?.connectionId == user.connectionId;
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: isDark ? 0.2 : 0.12),
                        borderRadius: AppStyle.radius12,
                      ),
                      child: IconTheme(
                        data: IconThemeData(size: 20, color: colorScheme.primary),
                        child: buildIcon(user.platform),
                      ),
                    ),
                    title: Row(
                      children: [
                        Flexible(
                          child: Text(
                            user.shortId,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (user.isCreator == true) ...[
                          AppStyle.hGap8,
                          GlassBadge(
                            backgroundColor: colorScheme.primary.withValues(alpha: 0.14),
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                            child: Text(
                              "创建者",
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: colorScheme.primary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    subtitle: Text("${user.app} - v${user.version}"),
                    trailing: isLocal
                        ? GlassBadge(
                            backgroundColor: colorScheme.surfaceContainerHighest
                                .withValues(alpha: isDark ? 0.7 : 0.9),
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            child: Text(
                              "本机",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          )
                        : null,
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectionBadge(
    BuildContext context,
    SignalRConnectionState? state,
    bool isDark,
    ColorScheme colorScheme,
  ) {
    switch (state) {
      case SignalRConnectionState.connected:
        return GlassBadge(
          backgroundColor: const Color(0xFF2E7D32).withValues(alpha: isDark ? 0.3 : 0.15),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: const BoxDecoration(
                  color: Color(0xFF4CAF50),
                  shape: BoxShape.circle,
                ),
              ),
              AppStyle.hGap4,
              Text(
                '已连接',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? const Color(0xFF81C784) : const Color(0xFF2E7D32),
                ),
              ),
            ],
          ),
        );
      case SignalRConnectionState.disconnected:
        return GlassBadge(
          backgroundColor: colorScheme.error.withValues(alpha: isDark ? 0.28 : 0.14),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: colorScheme.error,
                  shape: BoxShape.circle,
                ),
              ),
              AppStyle.hGap4,
              Text(
                '已断开',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.error,
                ),
              ),
            ],
          ),
        );
      default:
        return GlassBadge(
          backgroundColor: colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 11,
                height: 11,
                child: CircularProgressIndicator(strokeWidth: 1.8),
              ),
              AppStyle.hGap4,
              Text(
                '连接中',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
    }
  }

  Widget buildIcon(String platform) {
    if (platform == "android") {
      return const Icon(Remix.android_line);
    } else if (platform == "ios") {
      return const Icon(Remix.apple_line);
    } else if (platform == "tv") {
      return const Icon(Remix.tv_2_line);
    } else if (platform == "windows") {
      return const Icon(Remix.microsoft_fill);
    } else if (platform == "xbox") {
      return const Icon(Remix.xbox_line);
    } else if (platform == "macos") {
      return const Icon(Remix.mac_line);
    } else if (platform == "linux") {
      return const Icon(Remix.ubuntu_line);
    } else {
      return const Icon(Remix.device_line);
    }
  }
}
