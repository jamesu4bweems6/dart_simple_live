import 'dart:io';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/modules/sync/local_sync/local_sync_controller.dart';
import 'package:simple_live_app/services/sync_service.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';

class LocalSyncPage extends GetView<LocalSyncController> {
  const LocalSyncPage({super.key});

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
        titleText: "局域网同步",
        actions: [
          GlassButton(
            sfSymbol: 'qrcode',
            icon: Icons.qr_code_rounded,
            label: "本机码",
            size: 36,
            iconSize: 17,
            tooltip: "查看本机连接信息",
            onPressed: controller.showInfo,
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
        children: [
          AppStyle.sectionHeader(context, "连接设备", isFirst: true),
          GlassSearchBar(
            controller: controller.addressController,
            hintText: "输入客户端地址或扫码填入",
            height: 46,
            leading: Icon(
              Remix.wifi_line,
              size: 19,
              color: colorScheme.primary,
            ),
            trailing: (Platform.isAndroid || Platform.isIOS)
                ? Tooltip(
                    message: "扫描二维码",
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: controller.toScanQr,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                        child: Icon(
                          Remix.qr_scan_line,
                          size: 19,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                  )
                : null,
            onSubmitted: (_) => controller.connect(),
          ),
          AppStyle.vGap12,
          GlassButton(
            sfSymbol: 'link',
            icon: Icons.link_rounded,
            label: "连接设备",
            variant: GlassButtonVariant.prominent,
            size: 46,
            width: double.infinity,
            onPressed: controller.connect,
          ),
          Obx(
            () => AppStyle.sectionHeader(
              context,
              "已发现设备 (${SyncService.instance.scanClients.length})",
              trailing: TextButton.icon(
                onPressed: SyncService.instance.refreshClients,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: const Text("刷新"),
              ),
            ),
          ),
          SettingsCard(
            child: Obx(() {
              final clients = SyncService.instance.scanClients;
              if (clients.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Remix.radar_line,
                        size: 30,
                        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
                      ),
                      AppStyle.vGap8,
                      Text(
                        "暂未发现局域网设备",
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                );
              }

              return ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                physics: const NeverScrollableScrollPhysics(),
                separatorBuilder: (_, __) => AppStyle.divider,
                itemCount: clients.length,
                itemBuilder: (context, index) {
                  final client = clients[index];
                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    leading: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: isDark ? 0.2 : 0.12),
                        borderRadius: AppStyle.radius12,
                      ),
                      child: Icon(
                        Remix.device_line,
                        size: 20,
                        color: colorScheme.primary,
                      ),
                    ),
                    title: Text(client.name),
                    subtitle: Text(
                      client.address,
                      style: theme.textTheme.bodySmall?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                    trailing: Icon(
                      Icons.chevron_right_rounded,
                      color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                    ),
                    onTap: () => controller.connectClient(client),
                  );
                },
              );
            }),
          ),
          AppStyle.vGap16,
          Text(
            "如果无法自动发现设备，可扫描对方二维码或手动输入 IP 地址",
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
