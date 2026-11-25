import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/sites.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/models/db/follow_user.dart';
import 'package:simple_live_app/routes/app_navigation.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/net_image.dart';
import 'package:simple_live_app/widgets/shadow_card.dart';

class FollowUserCard extends StatelessWidget {
  final FollowUser item;
  final Function()? onLongPress;
  final Function()? onFollowRemove;

  const FollowUserCard(
    this.item, {
    super.key,
    this.onLongPress,
    this.onFollowRemove,
  });

  @override
  Widget build(BuildContext context) {
    final Site site = Sites.allSites[item.siteId]!;
    final colorScheme = Theme.of(context).colorScheme;
    final String displayName =
        item.remark?.isNotEmpty == true ? item.remark! : item.userName;
    final bool hasCustomTag = item.tag.isNotEmpty && item.tag != "全部";

    return ShadowCard(
      radius: 16,
      onTap: () {
        AppNavigator.toLiveRoomDetail(site: site, roomId: item.roomId);
      },
      onLongPress: onLongPress,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Obx(
                  () => NetImage(
                    item.cover.value,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 44,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.48),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 8,
                  right: 8,
                  child: Row(
                    children: [
                      Obx(() {
                        final status = item.liveStatus.value;
                        if (status == 0) {
                          return const SizedBox.shrink();
                        }
                        final bool isLive = status == 2;
                        return GlassBadge(
                          backgroundColor: isLive
                              ? Colors.black.withValues(alpha: 0.54)
                              : Colors.black.withValues(alpha: 0.44),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: isLive
                                      ? const Color(0xFF34C759)
                                      : Colors.white.withValues(alpha: 0.55),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                isLive ? "直播中" : "未开播",
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: isLive
                                      ? Colors.white
                                      : Colors.white.withValues(alpha: 0.8),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      const Spacer(),
                      if (hasCustomTag)
                        Flexible(
                          child: GlassBadge(
                            backgroundColor:
                                Colors.black.withValues(alpha: 0.5),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Remix.price_tag_3_line,
                                  size: 11,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 4),
                                Flexible(
                                  child: Text(
                                    item.tag,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                Positioned(
                  left: 8,
                  right: 8,
                  bottom: 8,
                  child: Row(
                    children: [
                      GlassBadge(
                        backgroundColor: Colors.black.withValues(alpha: 0.52),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              site.iconData,
                              color: Colors.white,
                              size: 12,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              site.name,
                              style: const TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Obx(() {
                        final online = item.online.value;
                        if (online <= 0 && item.liveStatus.value != 2) {
                          return const SizedBox.shrink();
                        }
                        return GlassBadge(
                          backgroundColor: Colors.black.withValues(alpha: 0.52),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 3,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Remix.fire_fill,
                                size: 11.5,
                                color: Color(0xFFFF9F43),
                              ),
                              const SizedBox(width: 3),
                              Text(
                                Utils.onlineToString(online),
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 8, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                NetImage(
                  item.face,
                  width: 32,
                  height: 32,
                  borderRadius: 16,
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Obx(() {
                        final roomTitle = item.title.value.trim();
                        return Text(
                          roomTitle.isNotEmpty ? roomTitle : displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppStyle.cardTitleStyle(context),
                        );
                      }),
                      const SizedBox(height: 2),
                      Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppStyle.cardMetaStyle(context),
                      ),
                    ],
                  ),
                ),
                if (onFollowRemove != null) ...[
                  const SizedBox(width: 4),
                  Tooltip(
                    message: '取消关注',
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        borderRadius: AppStyle.radiusFull,
                        onTap: onFollowRemove,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            Remix.dislike_line,
                            size: 17,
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
        ],
      ),
    );
  }
}
