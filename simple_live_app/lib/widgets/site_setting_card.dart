import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/sites.dart';
import 'package:simple_live_app/models/db/account.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/net_image.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';

/// 账号设置项：展示账号信息，点击跳转到登录/退出操作
class SiteSettingCard extends StatelessWidget {
  final Account account;
  final Function() onTap;
  final bool embedded;

  const SiteSettingCard(
    this.account, {
    super.key,
    required this.onTap,
    this.embedded = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final site = Sites.allSites[account.siteId]!;
    final logined = account.isActive;
    final updateTime =
        DateFormat('MM-dd HH:mm').format(DateTime.fromMillisecondsSinceEpoch(account.updatedAt));

    final Widget rowContent = InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 64),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              _buildLeading(context, site, logined, isDark, colorScheme),
              AppStyle.hGap12,
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            site.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodyLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        AppStyle.hGap8,
                        GlassBadge(
                          backgroundColor: logined
                              ? const Color(0xFF2E7D32).withValues(alpha: isDark ? 0.28 : 0.14)
                              : colorScheme.surfaceContainerHighest
                                  .withValues(alpha: isDark ? 0.7 : 0.9),
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          child: Text(
                            logined ? '已登录' : '未登录',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: logined
                                  ? (isDark ? const Color(0xFF81C784) : const Color(0xFF2E7D32))
                                  : colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      logined ? '${account.userName ?? '已登录账号'} · $updateTime' : '点击选择登录方式',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              AppStyle.hGap8,
              if (logined)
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
                )
              else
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

    if (embedded) {
      return rowContent;
    }

    return SettingsCard(
      radius: 16,
      child: rowContent,
    );
  }

  Widget _buildLeading(
    BuildContext context,
    Site site,
    bool logined,
    bool isDark,
    ColorScheme colorScheme,
  ) {
    final hasAvatar = logined && account.avatar?.isNotEmpty == true;
    if (hasAvatar) {
      return SizedBox(
        width: 44,
        height: 44,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            NetImage(
              account.avatar!,
              width: 42,
              height: 42,
              borderRadius: 21,
            ),
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: 18,
                height: 18,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: AppStyle.groupedCardColor(context),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: AppStyle.groupedCardBorderColor(context),
                    width: 0.75,
                  ),
                ),
                child: Image.asset(site.logo),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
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
        site.logo,
        fit: BoxFit.contain,
      ),
    );
  }
}
