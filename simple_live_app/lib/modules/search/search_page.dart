import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/sites.dart';
import 'package:simple_live_app/modules/search/search_controller.dart';
import 'package:simple_live_app/modules/search/search_list_view.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';

class SearchPage extends GetView<AppSearchController> {
  const SearchPage({super.key});

  static const double filterAreaHeight = 92;

  static String _shortSiteName(Site site) {
    return switch (site.name) {
      '斗鱼直播' => '斗鱼',
      '虎牙直播' => '虎牙',
      '抖音直播' => '抖音',
      _ => site.name,
    };
  }

  @override
  Widget build(BuildContext context) {
    final sites = Sites.supportSites;
    final siteLabels = sites.map(_shortSiteName).toList(growable: false);

    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.isIOS,
      appBar: GlassHeaderBar(
        toolbarHeight: 56,
        title: GlassSearchBar(
          controller: controller.searchController,
          autofocus: true,
          height: 42,
          hintText: "搜索直播间或主播",
          onSubmitted: (_) => controller.doSearch(),
        ),
        actions: [
          GlassButton(
            sfSymbol: 'magnifyingglass',
            icon: Remix.search_2_line,
            variant: GlassButtonVariant.prominent,
            size: 38,
            iconSize: 18,
            tooltip: "搜索",
            onPressed: controller.doSearch,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(filterAreaHeight),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(
                  () => GlassSegmentedControl(
                    labels: const ['直播间', '主播'],
                    selectedIndex: controller.searchMode.value,
                    onChanged: controller.setSearchMode,
                    height: 34,
                  ),
                ),
                AppStyle.vGap8,
                Obx(
                  () => GlassSegmentedControl(
                    labels: siteLabels,
                    selectedIndex: controller.tabIndex.value,
                    onChanged: controller.selectSite,
                    height: 36,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: controller.tabController,
        children: sites.map((e) => SearchListView(e.id)).toList(growable: false),
      ),
    );
  }
}
