import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/controller/app_settings_controller.dart';
import 'package:simple_live_app/app/sites.dart';
import 'package:simple_live_app/modules/follow_user/follow_user_controller.dart';
import 'package:simple_live_app/routes/app_navigation.dart';
import 'package:simple_live_app/services/follow_service.dart';
import 'package:simple_live_app/widgets/filter_button.dart';
import 'package:simple_live_app/widgets/follow_user_card.dart';
import 'package:simple_live_app/widgets/follow_user_item.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/keep_alive_wrapper.dart';
import 'package:simple_live_app/widgets/page_grid_view.dart';

class FollowUserPage extends GetView<FollowUserController> {
  const FollowUserPage({super.key});

  static const double _tagBarHeight = 50.0;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isPortrait = MediaQuery.orientationOf(context) == Orientation.portrait;
    final bool isNativeGlass = GlassPlatform.useNativeGlass;

    final int listCrossCount = (size.width ~/ 380).clamp(1, 4);
    final int gridCrossCount = (size.width ~/ 200).clamp(2, 6);

    final double topInset = isNativeGlass
        ? GlassHeaderBar.topContentInset(
            context,
            bottomHeight: _tagBarHeight,
            extra: 8,
          )
        : 8.0;
    final double bottomInset = isPortrait
        ? GlassHeaderBar.bottomTabBarInset(context, extra: 12)
        : MediaQuery.paddingOf(context).bottom + 16;

    return Scaffold(
      extendBodyBehindAppBar: isNativeGlass,
      appBar: GlassHeaderBar(
        titleText: "关注",
        showBackButton: false,
        actions: [
          Obx(() {
            if (FollowService.instance.updating.value) {
              return const GlassSurface(
                isCapsule: true,
                width: 36,
                height: 36,
                child: Center(
                  child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                  ),
                ),
              );
            }
            return GlassButton(
              sfSymbol: 'arrow.clockwise',
              icon: Icons.refresh_rounded,
              size: 36,
              iconSize: 17,
              tooltip: '刷新',
              onPressed: controller.refreshData,
            );
          }),
          Obx(() {
            final bool isCompact =
                AppSettingsController.instance.followStyleNotGrid.value;
            return GlassButton(
              sfSymbol: isCompact ? 'square.grid.2x2' : 'list.bullet',
              icon: isCompact ? Remix.layout_grid_line : Remix.list_check_2,
              size: 36,
              iconSize: 17,
              tooltip: isCompact ? '切换卡片模式' : '切换紧凑模式',
              onPressed: () {
                AppSettingsController.instance
                    .setFollowStyleNotGrid(!isCompact);
              },
            );
          }),
          GlassButton(
            sfSymbol: 'arrow.up.arrow.down',
            icon: Remix.sort_asc,
            size: 36,
            iconSize: 17,
            tooltip: '排序方式',
            onPressed: controller.showSortDialog,
          ),
          GlassButton(
            sfSymbol: 'ellipsis',
            icon: Remix.more_2_line,
            size: 36,
            iconSize: 17,
            tooltip: '更多与设置',
            onPressed: () => controller.showMoreMenu(context),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(_tagBarHeight),
          child: _buildTagFilterBar(),
        ),
      ),
      body: KeepAliveWrapper(
        child: Obx(
          () {
            final hide =
                AppSettingsController.instance.hideRemoveFollowButton.value;
            final mode =
                AppSettingsController.instance.followStyleNotGrid.value;
            final crossCount = mode ? listCrossCount : gridCrossCount;
            final double horizontalPadding = mode ? 16.0 : 12.0;
            final double mainAxisSpacing = mode ? 10.0 : 12.0;

            return PageGridView(
              pageController: controller,
              contentPadding: EdgeInsets.fromLTRB(
                horizontalPadding,
                topInset,
                horizontalPadding,
                bottomInset,
              ),
              firstRefresh: true,
              showPCRefreshButton: false,
              mainAxisSpacing: mainAxisSpacing,
              crossAxisSpacing: 12,
              crossAxisCount: crossCount,
              itemBuilder: (_, i) {
                final item = controller.list[i];
                final site = Sites.allSites[item.siteId]!;
                return mode
                    ? FollowUserItem(
                        item: item,
                        margin: EdgeInsets.zero,
                        onRemove:
                            hide ? null : () => controller.removeFollow(item),
                        onTap: () {
                          AppNavigator.toLiveRoomDetail(
                            site: site,
                            roomId: item.roomId,
                          );
                        },
                        onLongPress: () {
                          controller.showBottomMenu(item);
                        },
                      )
                    : FollowUserCard(
                        item,
                        onFollowRemove:
                            hide ? null : () => controller.removeFollow(item),
                        onLongPress: () {
                          controller.showBottomMenu(item);
                        },
                      );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildTagFilterBar() {
    return SizedBox(
      height: _tagBarHeight,
      child: Obx(() {
        final selected = controller.filterMode.value;
        final tags = controller.tagList;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          itemCount: tags.length,
          separatorBuilder: (context, index) => const SizedBox(width: 8),
          itemBuilder: (_, index) {
            final option = tags[index];
            return FilterButton(
              text: option.tag,
              selected: selected == option,
              onTap: () {
                controller.setFilterMode(option);
              },
            );
          },
        );
      }),
    );
  }
}
