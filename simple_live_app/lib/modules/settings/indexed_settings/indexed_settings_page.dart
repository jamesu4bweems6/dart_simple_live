import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/constant.dart';
import 'package:simple_live_app/app/sites.dart';
import 'package:simple_live_app/modules/settings/indexed_settings/indexed_settings_controller.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';

class IndexedSettingsPage extends GetView<IndexedSettingsController> {
  const IndexedSettingsPage({super.key});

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
        titleText: "首页设置",
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
        children: [
          AppStyle.sectionHeader(
            context,
            "主页排序",
            isFirst: true,
            trailing: Text(
              "长按拖动 · 重启生效",
              style: AppStyle.cardMetaStyle(context),
            ),
          ),
          SettingsCard(
            child: Obx(() {
              final keys = controller.homeSort.toList();
              return ReorderableListView(
                shrinkWrap: true,
                buildDefaultDragHandles: true,
                physics: const NeverScrollableScrollPhysics(),
                proxyDecorator: (child, index, animation) {
                  return Material(
                    elevation: 6,
                    color: AppStyle.groupedCardColor(context),
                    borderRadius: AppStyle.radius12,
                    child: child,
                  );
                },
                onReorderItem: controller.updateHomeSort,
                children: [
                  for (int i = 0; i < keys.length; i++)
                    _buildHomeSortTile(
                      context,
                      key: ValueKey(Constant.allHomePages[keys[i]]!.title),
                      item: Constant.allHomePages[keys[i]]!,
                      showDivider: i < keys.length - 1,
                      colorScheme: colorScheme,
                    ),
                ],
              );
            }),
          ),
          AppStyle.sectionHeader(
            context,
            "平台排序",
            trailing: Text(
              "长按拖动 · 重启生效",
              style: AppStyle.cardMetaStyle(context),
            ),
          ),
          SettingsCard(
            child: Obx(() {
              final keys =
                  controller.siteSort.where((key) => Sites.allSites[key]?.name != 'Twitch').toList();
              return ReorderableListView(
                shrinkWrap: true,
                buildDefaultDragHandles: true,
                physics: const NeverScrollableScrollPhysics(),
                proxyDecorator: (child, index, animation) {
                  return Material(
                    elevation: 6,
                    color: AppStyle.groupedCardColor(context),
                    borderRadius: AppStyle.radius12,
                    child: child,
                  );
                },
                onReorderItem: controller.updateSiteSort,
                children: [
                  for (int i = 0; i < keys.length; i++)
                    _buildSiteSortTile(
                      context,
                      key: ValueKey(Sites.allSites[keys[i]]!.id),
                      site: Sites.allSites[keys[i]]!,
                      showDivider: i < keys.length - 1,
                      colorScheme: colorScheme,
                      isDark: isDark,
                    ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildHomeSortTile(
    BuildContext context, {
    required Key key,
    required HomePageItem item,
    required bool showDivider,
    required ColorScheme colorScheme,
  }) {
    return Column(
      key: key,
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          contentPadding: AppStyle.edgeInsetsH16,
          leading: Icon(
            item.iconData,
            size: 21,
            color: colorScheme.primary,
          ),
          title: Text(item.title),
          trailing: Icon(
            Icons.drag_handle_rounded,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
          ),
        ),
        if (showDivider) AppStyle.divider,
      ],
    );
  }

  Widget _buildSiteSortTile(
    BuildContext context, {
    required Key key,
    required Site site,
    required bool showDivider,
    required ColorScheme colorScheme,
    required bool isDark,
  }) {
    return Column(
      key: key,
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          contentPadding: AppStyle.edgeInsetsH16,
          leading: Container(
            width: 32,
            height: 32,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.06)
                  : colorScheme.surfaceContainerHighest.withValues(alpha: 0.55),
              borderRadius: AppStyle.radius8,
            ),
            child: Image.asset(
              site.logo,
              fit: BoxFit.contain,
            ),
          ),
          title: Text(site.name),
          trailing: Icon(
            Icons.drag_handle_rounded,
            color: colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
          ),
        ),
        if (showDivider) AppStyle.divider,
      ],
    );
  }
}
