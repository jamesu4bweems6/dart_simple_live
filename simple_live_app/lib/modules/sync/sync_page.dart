import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/routes/route_path.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_action.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';

class SyncPage extends StatelessWidget {
  const SyncPage({super.key});

  @override
  Widget build(BuildContext context) {
    final topInset = GlassPlatform.useNativeGlass ? GlassHeaderBar.topContentInset(context) : 12.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 24;

    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.useNativeGlass,
      appBar: GlassHeaderBar(
        titleText: "数据同步",
        actions: [
          if (GetPlatform.isAndroid || GetPlatform.isIOS)
            GlassButton(
              sfSymbol: 'qrcode.viewfinder',
              icon: Remix.qr_scan_line,
              label: "扫一扫",
              size: 36,
              iconSize: 17,
              onPressed: () async {
                final result = await Get.toNamed(RoutePath.kSyncScan);
                if (result == null || (result is String && result.isEmpty)) {
                  return;
                }
                if (result is String && result.length == 5) {
                  Get.toNamed(RoutePath.kRemoteSyncRoom, arguments: result);
                } else {
                  Get.toNamed(RoutePath.kLocalSync, arguments: result);
                }
              },
            ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
        children: [
          AppStyle.sectionHeader(context, "远程同步", isFirst: true),
          SettingsCard(
            child: SettingsAction(
              leading: _buildIconBadge(
                context,
                icon: Icons.cloud_upload_outlined,
                color: const Color(0xFF3498DB),
              ),
              title: "WebDAV 同步",
              subtitle: "通过 WebDAV 云端备份与恢复所有数据",
              onTap: () => Get.toNamed(RoutePath.kRemoteSyncWebDav),
            ),
          ),
          AppStyle.sectionHeader(context, "局域网同步"),
          SettingsCard(
            child: SettingsAction(
              leading: _buildIconBadge(
                context,
                icon: Remix.device_line,
                color: const Color(0xFF26A69A),
              ),
              title: "局域网同步",
              subtitle: "在同一局域网内的设备间直接传输数据",
              onTap: () => Get.toNamed(RoutePath.kLocalSync),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIconBadge(
    BuildContext context, {
    required IconData icon,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Icon(
          icon,
          size: 20,
          color: color,
        ),
      ),
    );
  }
}
