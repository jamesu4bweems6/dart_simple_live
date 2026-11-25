import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/sites.dart';
import 'package:simple_live_app/models/db/follow_user.dart';
import 'package:simple_live_app/widgets/net_image.dart';

class FollowUserItem extends StatelessWidget {
  final FollowUser item;
  final Function()? onRemove;
  final Function()? onTap;
  final Function()? onLongPress;
  final bool playing;
  final EdgeInsetsGeometry? margin;

  const FollowUserItem({
    required this.item,
    this.onRemove,
    this.onTap,
    this.onLongPress,
    this.playing = false,
    this.margin,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final site = Sites.allSites[item.siteId]!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final String displayName =
        item.remark?.isNotEmpty == true ? item.remark! : item.userName;
    final bool hasCustomTag = item.tag.isNotEmpty && item.tag != "全部";
    final Color cardBg = playing
        ? Color.alphaBlend(
            colorScheme.primary.withValues(alpha: isDark ? 0.14 : 0.07),
            AppStyle.groupedCardColor(context),
          )
        : AppStyle.groupedCardColor(context);

    return Container(
      margin: margin ?? const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: AppStyle.radius16,
        border: Border.all(
          color: playing
              ? colorScheme.primary.withValues(alpha: 0.42)
              : AppStyle.groupedCardBorderColor(context),
          width: playing ? 1.0 : 0.75,
        ),
        boxShadow: isDark
            ? const []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: AppStyle.radius16,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: AppStyle.radius16,
            onTap: onTap,
            onLongPress: onLongPress,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Obx(() {
                    final status = LiveStatus.fromCode(
                      item.liveStatus.value,
                      playing: playing,
                    );
                    final bool showStatus =
                        playing || item.liveStatus.value != 0;
                    final bool isActive = playing || item.liveStatus.value == 2;
                    return SizedBox(
                      width: 52,
                      height: 52,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.center,
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            padding: const EdgeInsets.all(2),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isActive
                                    ? status.color.withValues(alpha: 0.85)
                                    : AppStyle.groupedCardBorderColor(context),
                                width: isActive ? 2.0 : 1.0,
                              ),
                            ),
                            child: NetImage(
                              item.face,
                              width: 46,
                              height: 46,
                              borderRadius: 23,
                            ),
                          ),
                          if (showStatus)
                            Positioned(
                              right: 0,
                              bottom: 0,
                              child: Container(
                                width: 13,
                                height: 13,
                                decoration: BoxDecoration(
                                  color: status.color,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: cardBg,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  }),
                  AppStyle.hGap12,
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                displayName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppStyle.cardTitleStyle(context)
                                    .copyWith(fontSize: 15),
                              ),
                            ),
                            Obx(() {
                              if (!playing && item.liveStatus.value == 0) {
                                return const SizedBox.shrink();
                              }
                              final status = LiveStatus.fromCode(
                                item.liveStatus.value,
                                playing: playing,
                              );
                              final bool isHighlight =
                                  playing || item.liveStatus.value == 2;
                              return Padding(
                                padding: const EdgeInsets.only(left: 8),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2.5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isHighlight
                                        ? status.color.withValues(
                                            alpha: isDark ? 0.2 : 0.12,
                                          )
                                        : (isDark
                                            ? Colors.white
                                                .withValues(alpha: 0.07)
                                            : colorScheme
                                                .surfaceContainerHighest
                                                .withValues(alpha: 0.7)),
                                    borderRadius: AppStyle.radiusFull,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 6,
                                        height: 6,
                                        decoration: BoxDecoration(
                                          color: status.color,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        status.label,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                          height: 1.2,
                                          color: isHighlight
                                              ? status.color
                                              : colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                          ],
                        ),
                        Obx(() {
                          final roomTitle = item.title.value.trim();
                          if (item.liveStatus.value != 2 || roomTitle.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 3),
                            child: Text(
                              roomTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppStyle.cardMetaStyle(context),
                            ),
                          );
                        }),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _MetaPill(
                              leading: Image.asset(
                                site.logo,
                                width: 13,
                                height: 13,
                              ),
                              label: site.name,
                            ),
                            _MetaPill(
                              leading: Icon(
                                Remix.timer_2_line,
                                size: 12,
                                color: colorScheme.onSurfaceVariant,
                              ),
                              label:
                                  "${(item.watchDurationSec / 3600).toStringAsFixed(1)}h",
                            ),
                            if (hasCustomTag)
                              _MetaPill(
                                highlighted: true,
                                leading: Icon(
                                  Remix.price_tag_3_line,
                                  size: 11.5,
                                  color: colorScheme.primary,
                                ),
                                label: item.tag,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (onRemove != null) ...[
                    const SizedBox(width: 6),
                    Tooltip(
                      message: '取消关注',
                      child: Material(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.06)
                            : colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.55),
                        shape: const CircleBorder(),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: onRemove,
                          child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: Icon(
                              Remix.dislike_line,
                              size: 18,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  final Widget leading;
  final String label;
  final bool highlighted;

  const _MetaPill({
    required this.leading,
    required this.label,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final Color bgColor = highlighted
        ? colorScheme.primary.withValues(alpha: isDark ? 0.18 : 0.1)
        : (isDark
            ? Colors.white.withValues(alpha: 0.07)
            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.6));
    final Color textColor =
        highlighted ? colorScheme.primary : colorScheme.onSurfaceVariant;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: AppStyle.radiusFull,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          leading,
          const SizedBox(width: 4),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 110),
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: highlighted ? FontWeight.w600 : FontWeight.w500,
                height: 1.2,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum LiveStatus {
  reading('读取中', Colors.grey),
  notLiving('未开播', Colors.grey),
  living('直播中', Colors.green),
  watching('观看中', Colors.red);

  const LiveStatus(this.label, this.color);

  final String label;
  final Color color;

  static LiveStatus fromCode(int status, {bool playing = false}) {
    if (playing) {
      return LiveStatus.watching;
    }
    if (status == 0) {
      return LiveStatus.reading;
    } else if (status == 1) {
      return LiveStatus.notLiving;
    } else {
      return LiveStatus.living;
    }
  }
}
