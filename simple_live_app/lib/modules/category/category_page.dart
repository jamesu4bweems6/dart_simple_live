import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/sites.dart';
import 'package:simple_live_app/modules/category/category_controller.dart';
import 'package:simple_live_app/modules/category/category_list_view.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';

class CategoryPage extends GetView<CategoryController> {
  const CategoryPage({super.key});

  static const double siteBarHeight = 46;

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
    final labels = sites.map(_shortSiteName).toList(growable: false);

    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.isIOS,
      appBar: GlassHeaderBar(
        titleText: "分类",
        showBackButton: false,
        actions: [
          GlassButton(
            sfSymbol: 'magnifyingglass',
            icon: Remix.search_2_line,
            tooltip: "搜索",
            size: 38,
            iconSize: 19,
            onPressed: controller.toSearch,
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(siteBarHeight),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 2, 14, 8),
            child: Obx(
              () => GlassSegmentedControl(
                labels: labels,
                selectedIndex: controller.tabIndex.value,
                onChanged: controller.selectSite,
                height: 36,
              ),
            ),
          ),
        ),
      ),
      body: TabBarView(
        controller: controller.tabController,
        children: sites.map((e) => CategoryListView(e.id)).toList(growable: false),
      ),
    );
  }
}
