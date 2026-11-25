import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/modules/mine/account/account_controller.dart';
import 'package:simple_live_app/services/platform_service.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';
import 'package:simple_live_app/widgets/site_setting_card.dart';

class AccountPage extends GetView<AccountController> {
  const AccountPage({super.key});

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
        titleText: "账号管理",
      ),
      body: Obx(
        () => ListView(
          padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: isDark ? 0.14 : 0.08),
                borderRadius: AppStyle.radius14,
                border: Border.all(
                  color: colorScheme.primary.withValues(alpha: 0.18),
                  width: 0.75,
                ),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Remix.information_line,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  AppStyle.hGap8,
                  Expanded(
                    child: Text(
                      "哔哩哔哩与斗鱼账号需要登录后才能观看高清晰度直播，其他平台暂无此限制。",
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurface.withValues(alpha: 0.85),
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AppStyle.sectionHeader(context, "平台账号"),
            SettingsCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int i = 0; i < controller.accountList.length; i++) ...[
                    if (i > 0) AppStyle.divider,
                    SiteSettingCard(
                      controller.accountList[i],
                      embedded: true,
                      onTap: () => controller.tap(controller.accountList[i]),
                    ),
                  ],
                ],
              ),
            ),
            AppStyle.sectionHeader(context, "平台参数"),
            SettingsCard(
              child: Obx(() {
                final customized = PlatformService.instance.huyaSdkUa.value.isNotEmpty;
                return InkWell(
                  onTap: () async {
                    final result = await Utils.showAlertDialog(
                      "是否从网络拉取虎牙最新配置？",
                      title: "拉取虎牙配置",
                    );
                    if (result) {
                      await PlatformService.instance.fetchHuyaSdkUa();
                    }
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 64),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      child: Row(
                        children: [
                          Container(
                            width: 42,
                            height: 42,
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? Colors.white.withValues(alpha: 0.06)
                                  : colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
                              borderRadius: AppStyle.radius12,
                            ),
                            child: Image.asset(
                              'assets/images/huya.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                          AppStyle.hGap12,
                          Expanded(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      "虎牙直播",
                                      style: theme.textTheme.bodyLarge?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    AppStyle.hGap8,
                                    GlassBadge(
                                      backgroundColor: customized
                                          ? colorScheme.primary.withValues(alpha: isDark ? 0.26 : 0.14)
                                          : colorScheme.surfaceContainerHighest
                                              .withValues(alpha: isDark ? 0.7 : 0.9),
                                      padding:
                                          const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                      child: Text(
                                        customized ? "已配置" : "默认",
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          color: customized
                                              ? colorScheme.primary
                                              : colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  customized ? "已自定义 HYSDK_UA，点击可重新拉取" : "点击拉取最新 HYSDK_UA 配置",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                          AppStyle.hGap8,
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
              }),
            ),
          ],
        ),
      ),
    );
  }
}
