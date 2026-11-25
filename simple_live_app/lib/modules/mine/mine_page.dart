import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/log.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/modules/settings/appstyle_settings/appstyle_setting_contorller.dart';
import 'package:simple_live_app/routes/route_path.dart';
import 'package:simple_live_app/services/signalr_service.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_action.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';
import 'package:url_launcher/url_launcher_string.dart';

class MinePage extends StatelessWidget {
  const MinePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isPortrait = MediaQuery.orientationOf(context) == Orientation.portrait;
    final topInset = GlassPlatform.useNativeGlass ? GlassHeaderBar.topContentInset(context) : 12.0;
    final bottomInset =
        isPortrait ? GlassHeaderBar.bottomTabBarInset(context) : MediaQuery.paddingOf(context).bottom + 24;

    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.useNativeGlass,
      appBar: GlassHeaderBar(
        titleText: "我的",
        showBackButton: false,
        actions: [
          Obx(() {
            final styleController = AppStyleSettingController.instance;
            final mode = styleController.themeMode.value;
            final isDark = mode == 2 || (mode == 0 && theme.brightness == Brightness.dark);
            return GlassButton(
              sfSymbol: isDark ? 'sun.max' : 'moon.stars',
              icon: isDark ? Remix.sun_line : Remix.moon_line,
              size: 38,
              iconSize: 18,
              tooltip: isDark ? "切换到浅色模式" : "切换到深色模式",
              onPressed: () {
                styleController.setTheme(isDark ? 1 : 2);
              },
            );
          }),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
        children: [
          _buildBrandCard(context, theme, colorScheme),
          AppStyle.sectionHeader(context, "常用功能"),
          SettingsCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SettingsAction(
                  leading: _buildIconBadge(
                    context,
                    icon: Remix.account_circle_line,
                    color: const Color(0xFF3498DB),
                  ),
                  title: "账号管理",
                  subtitle: "平台账号登录与配置",
                  onTap: () => Get.toNamed(RoutePath.kSettingsAccount),
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: _buildIconBadge(
                    context,
                    icon: Remix.history_line,
                    color: const Color(0xFF26A69A),
                  ),
                  title: "观看记录",
                  onTap: () => Get.toNamed(RoutePath.kHistory),
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: _buildIconBadge(
                    context,
                    icon: Remix.link,
                    color: const Color(0xFFFF9800),
                  ),
                  title: "链接解析",
                  onTap: () => Get.toNamed(RoutePath.kTools),
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: _buildIconBadge(
                    context,
                    icon: Remix.device_line,
                    color: const Color(0xFF7E57C2),
                  ),
                  title: "数据同步",
                  onTap: () => Get.toNamed(RoutePath.kSync),
                ),
              ],
            ),
          ),
          AppStyle.sectionHeader(context, "偏好设置"),
          SettingsCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SettingsAction(
                  leading: _buildIconBadge(
                    context,
                    icon: Remix.palette_line,
                    color: const Color(0xFFEC407A),
                  ),
                  title: "外观设置",
                  onTap: () => Get.toNamed(RoutePath.kAppstyleSetting),
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: _buildIconBadge(
                    context,
                    icon: Remix.home_2_line,
                    color: const Color(0xFF42A5F5),
                  ),
                  title: "首页设置",
                  onTap: () => Get.toNamed(RoutePath.kSettingsIndexed),
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: _buildIconBadge(
                    context,
                    icon: Remix.heart_line,
                    color: const Color(0xFFEF5350),
                  ),
                  title: "关注设置",
                  onTap: () => Get.toNamed(RoutePath.kSettingsFollow),
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: _buildIconBadge(
                    context,
                    icon: Remix.play_circle_line,
                    color: const Color(0xFF26C6DA),
                  ),
                  title: "播放设置",
                  onTap: () => Get.toNamed(RoutePath.kSettingsPlay),
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: _buildIconBadge(
                    context,
                    icon: Remix.chat_4_line,
                    color: const Color(0xFF66BB6A),
                  ),
                  title: "弹幕设置",
                  onTap: () => Get.toNamed(RoutePath.kSettingsDanmu),
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: _buildIconBadge(
                    context,
                    icon: Remix.timer_2_line,
                    color: const Color(0xFFFFA726),
                  ),
                  title: "定时关闭",
                  onTap: () => Get.toNamed(RoutePath.kSettingsAutoExit),
                ),
              ],
            ),
          ),
          AppStyle.sectionHeader(context, "安全与关于"),
          SettingsCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SettingsAction(
                  leading: _buildIconBadge(
                    context,
                    icon: Remix.shield_keyhole_line,
                    color: const Color(0xFF5C6BC0),
                  ),
                  title: "安全设置",
                  onTap: () => Get.toNamed(RoutePath.kSettingsSafe),
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: _buildIconBadge(
                    context,
                    icon: Remix.settings_3_line,
                    color: const Color(0xFF78909C),
                  ),
                  title: "其他设置",
                  onTap: () => Get.toNamed(RoutePath.kSettingsOther),
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: _buildIconBadge(
                    context,
                    icon: Remix.upload_2_line,
                    color: const Color(0xFF29B6F6),
                  ),
                  title: "检查更新",
                  value: "v${Utils.packageInfo.version}",
                  onTap: () => Utils.checkUpdate(showMsg: true),
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: _buildIconBadge(
                    context,
                    icon: Remix.github_line,
                    color: colorScheme.onSurface,
                  ),
                  title: "开源主页",
                  onTap: () {
                    launchUrlString(
                      "https://github.com/slotsun/dart_simple_live",
                      mode: LaunchMode.externalApplication,
                    );
                  },
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: _buildIconBadge(
                    context,
                    icon: Remix.error_warning_line,
                    color: const Color(0xFFFF7043),
                  ),
                  title: "免责声明",
                  onTap: Utils.showStatement,
                ),
                if (kDebugMode) ...[
                  AppStyle.divider,
                  SettingsAction(
                    leading: _buildIconBadge(
                      context,
                      icon: Remix.bug_line,
                      color: const Color(0xFFAB47BC),
                    ),
                    title: "测试 (Debug)",
                    onTap: () async {
                      final signalRService = SignalRService();
                      await signalRService.connect();
                      final room = await signalRService.createRoom();
                      Log.logPrint(room);
                    },
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandCard(
    BuildContext context,
    ThemeData theme,
    ColorScheme colorScheme,
  ) {
    return SettingsCard(
      child: InkWell(
        onTap: () => _showAboutDialog(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: AppStyle.radius14,
                  border: Border.all(
                    color: AppStyle.groupedCardBorderColor(context),
                    width: 0.75,
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  'assets/images/logo.png',
                  width: 52,
                  height: 52,
                  fit: BoxFit.cover,
                ),
              ),
              AppStyle.hGap16,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Text(
                          "Slive",
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        AppStyle.hGap8,
                        GlassBadge(
                          backgroundColor: colorScheme.primary.withValues(alpha: 0.14),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          child: Text(
                            "v${Utils.packageInfo.version}",
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: colorScheme.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      "我就默默看你表演",
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
              ),
            ],
          ),
        ),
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
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Center(
        child: Icon(
          icon,
          size: 18,
          color: color,
        ),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    Get.dialog(
      GlassDialogContainer(
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              showLicensePage(
                context: context,
                applicationName: "Slive",
                applicationVersion: "Ver ${Utils.packageInfo.version}",
                applicationIcon: Padding(
                  padding: AppStyle.edgeInsetsV8,
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 48,
                    height: 48,
                  ),
                ),
              );
            },
            child: const Text("开源许可"),
          ),
          FilledButton(
            onPressed: Get.back,
            child: const Text("确定"),
          ),
        ],
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ClipRRect(
              borderRadius: AppStyle.radius16,
              child: Image.asset(
                'assets/images/logo.png',
                width: 64,
                height: 64,
              ),
            ),
            AppStyle.vGap12,
            Text(
              "Slive",
              style: theme.textTheme.titleLarge,
            ),
            AppStyle.vGap4,
            Text(
              "我就默默看你表演",
              style: theme.textTheme.bodySmall,
            ),
            AppStyle.vGap8,
            GlassBadge(
              backgroundColor: colorScheme.primary.withValues(alpha: 0.14),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              child: Text(
                "Ver ${Utils.packageInfo.version}",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colorScheme.primary,
                ),
              ),
            ),
          ],
        ),
      ),
      barrierColor: Colors.black.withValues(alpha: 0.36),
    );
  }
}
