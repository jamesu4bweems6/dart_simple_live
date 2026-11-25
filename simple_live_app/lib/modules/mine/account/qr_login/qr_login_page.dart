import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/modules/mine/account/qr_login/qr_login_controller.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';
import 'package:simple_live_core/simple_live_core.dart';

class QRLoginPage extends GetView<QRLoginController> {
  const QRLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final topInset = GlassPlatform.useNativeGlass ? GlassHeaderBar.topContentInset(context) : 12.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 24;

    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.useNativeGlass,
      appBar: GlassHeaderBar(
        titleText: "${controller.site.name}账号登录",
        actions: [
          GlassButton(
            sfSymbol: 'arrow.clockwise',
            icon: Icons.refresh_rounded,
            size: 38,
            iconSize: 18,
            tooltip: "刷新二维码",
            onPressed: controller.loadQRCode,
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(24, topInset, 24, bottomInset),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - topInset - bottomInset).clamp(0.0, double.infinity),
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 340),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SettingsCard(
                        radius: 24,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  controller.site.logo,
                                  width: 24,
                                  height: 24,
                                ),
                                AppStyle.hGap8,
                                Text(
                                  "${controller.site.name}扫码登录",
                                  style: theme.textTheme.titleMedium,
                                ),
                              ],
                            ),
                            AppStyle.vGap20,
                            Obx(() => _buildQRContent(context, theme, colorScheme)),
                          ],
                        ),
                      ),
                      AppStyle.vGap20,
                      Text(
                        "请使用${controller.site.name}手机客户端扫描上方二维码并确认登录",
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(height: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildQRContent(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    final status = controller.qrStatus.value;

    if (status == QRStatus.loading) {
      return SizedBox(
        width: 216,
        height: 216,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(strokeWidth: 2.8),
            AppStyle.vGap16,
            Text(
              "正在获取二维码...",
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      );
    }

    if (status == QRStatus.failed) {
      return SizedBox(
        width: 216,
        height: 216,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline_rounded,
              size: 40,
              color: colorScheme.error,
            ),
            AppStyle.vGap12,
            Text(
              "二维码加载失败",
              style: theme.textTheme.bodyLarge,
            ),
            AppStyle.vGap12,
            FilledButton.tonalIcon(
              onPressed: controller.loadQRCode,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text("重试"),
            ),
          ],
        ),
      );
    }

    if (status == QRStatus.expired) {
      return SizedBox(
        width: 216,
        height: 216,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.schedule_rounded,
              size: 40,
              color: colorScheme.primary,
            ),
            AppStyle.vGap12,
            Text(
              "二维码已失效",
              style: theme.textTheme.bodyLarge,
            ),
            AppStyle.vGap12,
            FilledButton.tonalIcon(
              onPressed: controller.loadQRCode,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text("刷新二维码"),
            ),
          ],
        ),
      );
    }

    final isScanned = status == QRStatus.scanned;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: AppStyle.radius16,
            border: Border.all(
              color: Colors.black.withValues(alpha: 0.06),
              width: 1,
            ),
          ),
          child: QrImageView(
            data: controller.qrcodeUrl.value,
            version: QrVersions.auto,
            backgroundColor: Colors.white,
            size: 196.0,
            padding: const EdgeInsets.all(4),
          ),
        ),
        AppStyle.vGap16,
        GlassBadge(
          backgroundColor: isScanned
              ? const Color(0xFF2E7D32).withValues(alpha: 0.16)
              : colorScheme.primary.withValues(alpha: 0.12),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isScanned ? Icons.check_circle_rounded : Icons.qr_code_scanner_rounded,
                size: 15,
                color: isScanned ? const Color(0xFF2E7D32) : colorScheme.primary,
              ),
              AppStyle.hGap8,
              Text(
                isScanned ? "已扫描，请在手机上确认登录" : "等待扫描二维码",
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: isScanned ? const Color(0xFF2E7D32) : colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
