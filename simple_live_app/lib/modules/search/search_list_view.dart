import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/modules/search/search_list_controller.dart';
import 'package:simple_live_app/modules/search/search_page.dart';
import 'package:simple_live_app/routes/app_navigation.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/keep_alive_wrapper.dart';
import 'package:simple_live_app/widgets/live_room_card.dart';
import 'package:simple_live_app/widgets/net_image.dart';
import 'package:simple_live_app/widgets/page_grid_view.dart';
import 'package:simple_live_app/widgets/shadow_card.dart';
import 'package:simple_live_core/simple_live_core.dart';

class SearchListView extends StatelessWidget {
  final String tag;

  const SearchListView(this.tag, {super.key});

  SearchListController get controller => Get.find<SearchListController>(tag: tag);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final roomCrossCount = (size.width / 220).floor().clamp(2, 6);
    final anchorCrossCount = (size.width / 360).floor().clamp(1, 3);

    final topInset = GlassPlatform.isIOS
        ? GlassHeaderBar.topContentInset(
            context,
            toolbarHeight: 56,
            bottomHeight: SearchPage.filterAreaHeight,
            extra: 8,
          )
        : 12.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 20.0;

    return KeepAliveWrapper(
      child: Obx(
        () => controller.searchMode.value == 0
            ? PageGridView(
                pageController: controller,
                contentPadding: EdgeInsets.fromLTRB(14, topInset, 14, bottomInset),
                firstRefresh: false,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                crossAxisCount: roomCrossCount,
                showPageLoadding: true,
                itemBuilder: (_, i) {
                  var item = controller.list[i] as LiveRoomItem;
                  return LiveRoomCard(controller.site, item);
                },
              )
            : PageGridView(
                pageController: controller,
                contentPadding: EdgeInsets.fromLTRB(14, topInset, 14, bottomInset),
                firstRefresh: false,
                showPageLoadding: true,
                mainAxisSpacing: 10,
                crossAxisSpacing: 12,
                crossAxisCount: anchorCrossCount,
                itemBuilder: (ctx, i) {
                  var item = controller.list[i] as LiveAnchorItem;
                  return _buildAnchorCard(ctx, item);
                },
              ),
      ),
    );
  }

  Widget _buildAnchorCard(BuildContext context, LiveAnchorItem item) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isLive = item.liveStatus;
    const liveGreen = Color(0xFF22C55E);

    return ShadowCard(
      radius: 16,
      onTap: () {
        AppNavigator.toLiveRoomDetail(site: controller.site, roomId: item.roomId);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isLive
                      ? liveGreen.withValues(alpha: 0.85)
                      : AppStyle.groupedCardBorderColor(context),
                  width: isLive ? 2 : 1,
                ),
              ),
              child: NetImage(
                item.avatar,
                width: 48,
                height: 48,
                borderRadius: 24,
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
                      Expanded(
                        child: Text(
                          item.userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      AppStyle.hGap8,
                      GlassBadge(
                        backgroundColor: isLive
                            ? liveGreen.withValues(alpha: 0.14)
                            : colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 6,
                              height: 6,
                              decoration: BoxDecoration(
                                color: isLive ? liveGreen : colorScheme.onSurfaceVariant,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 5),
                            Text(
                              isLive ? "直播中" : "未开播",
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isLive ? liveGreen : colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: Image.asset(
                          controller.site.logo,
                          width: 14,
                          height: 14,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        controller.site.name,
                        style: AppStyle.cardMetaStyle(context),
                      ),
                      if (item.roomId.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            "·",
                            style: AppStyle.cardMetaStyle(context),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            "房间 ${item.roomId}",
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppStyle.cardMetaStyle(context),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            AppStyle.hGap4,
            Icon(
              Icons.chevron_right_rounded,
              size: 20,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
            ),
          ],
        ),
      ),
    );
  }
}
