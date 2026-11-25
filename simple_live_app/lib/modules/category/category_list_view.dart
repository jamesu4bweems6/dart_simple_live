import 'package:easy_refresh/easy_refresh.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/modules/category/category_list_controller.dart';
import 'package:simple_live_app/modules/category/category_page.dart';
import 'package:simple_live_app/routes/app_navigation.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/keep_alive_wrapper.dart';
import 'package:simple_live_app/widgets/net_image.dart';
import 'package:simple_live_app/widgets/shadow_card.dart';
import 'package:simple_live_app/widgets/status/app_empty_widget.dart';
import 'package:simple_live_app/widgets/status/app_error_widget.dart';
import 'package:simple_live_core/simple_live_core.dart';

class CategoryListView extends StatelessWidget {
  final String tag;

  const CategoryListView(this.tag, {super.key});

  CategoryListController get controller => Get.find<CategoryListController>(tag: tag);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isPortrait = MediaQuery.orientationOf(context) == Orientation.portrait;
    final crossAxisCount = ((size.width - 28) / 108).floor().clamp(3, 8);

    final topInset = GlassPlatform.isIOS
        ? GlassHeaderBar.topContentInset(
            context,
            toolbarHeight: 56,
            bottomHeight: CategoryPage.siteBarHeight,
            extra: 8,
          )
        : 12.0;

    final bottomInset = isPortrait
        ? GlassHeaderBar.bottomTabBarInset(context, extra: 12)
        : MediaQuery.paddingOf(context).bottom + 20.0;

    return KeepAliveWrapper(
      child: Obx(
        () => Stack(
          children: [
            EasyRefresh(
              refreshOnStart: true,
              controller: controller.easyRefreshController,
              onRefresh: controller.refreshData,
              header: GlassPlatform.isIOS
                  ? const CupertinoHeader(
                      processedDuration: Duration(milliseconds: 300),
                      safeArea: true,
                    )
                  : const MaterialHeader(
                      processedDuration: Duration(milliseconds: 350),
                    ),
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(14, topInset, 14, bottomInset),
                itemCount: controller.list.length,
                controller: controller.scrollController,
                separatorBuilder: (_, __) => AppStyle.vGap20,
                itemBuilder: (ctx, i) {
                  final item = controller.list[i];
                  return _buildCategorySection(ctx, item, crossAxisCount);
                },
              ),
            ),
            if (controller.pageEmpty.value)
              AppEmptyWidget(
                onRefresh: controller.refreshData,
              ),
            if (controller.pageError.value)
              AppErrorWidget(
                errorMsg: controller.errorMsg.value,
                onRefresh: controller.refreshData,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySection(
    BuildContext context,
    AppLiveCategory item,
    int crossAxisCount,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final hasOverflow = item.children.length >= 19;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, right: 2, bottom: 10),
          child: Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    AppStyle.hGap8,
                    GlassBadge(
                      backgroundColor: colorScheme.primary.withValues(alpha: 0.12),
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      child: Text(
                        "${item.children.length}",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: colorScheme.primary,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (hasOverflow)
                Obx(
                  () => GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => item.showAll.value = !item.showAll.value,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.showAll.value ? "收起" : "全部",
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 2),
                          Icon(
                            item.showAll.value
                                ? Icons.keyboard_arrow_up_rounded
                                : Icons.keyboard_arrow_down_rounded,
                            size: 16,
                            color: colorScheme.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        Obx(() {
          final visibleChildren = item.showAll.value ? item.children : item.take15;
          final showMoreTile = !item.showAll.value && item.children.length > item.take15.length;
          return GridView.builder(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: visibleChildren.length + (showMoreTile ? 1 : 0),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 0.96,
            ),
            itemBuilder: (ctx, index) {
              if (showMoreTile && index == visibleChildren.length) {
                return buildShowMore(ctx, item);
              }
              return buildSubCategory(ctx, visibleChildren[index]);
            },
          );
        }),
      ],
    );
  }

  Widget buildSubCategory(BuildContext context, LiveSubCategory item) {
    final theme = Theme.of(context);
    return ShadowCard(
      radius: 14,
      onTap: () {
        AppNavigator.toCategoryDetail(site: controller.site, category: item);
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            NetImage(
              item.pic ?? "",
              width: 44,
              height: 44,
              borderRadius: 12,
            ),
            AppStyle.vGap8,
            Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildShowMore(BuildContext context, AppLiveCategory item) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ShadowCard(
      radius: 14,
      onTap: () {
        item.showAll.value = true;
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: AppStyle.radius12,
              ),
              child: Icon(
                Remix.apps_2_line,
                size: 20,
                color: colorScheme.primary,
              ),
            ),
            AppStyle.vGap8,
            Text(
              "全部 (${item.children.length})",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelMedium?.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colorScheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
