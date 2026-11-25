import 'dart:math' as math;

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/sites.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/modules/mine/history/history_controller.dart';
import 'package:simple_live_app/routes/app_navigation.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/net_image.dart';
import 'package:simple_live_app/widgets/page_grid_view.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';

class HistoryPage extends GetView<HistoryController> {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final rowCount = math.max(1, MediaQuery.sizeOf(context).width ~/ 440);
    final topInset = GlassPlatform.useNativeGlass ? GlassHeaderBar.topContentInset(context) : 12.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 24;

    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.useNativeGlass,
      appBar: GlassHeaderBar(
        titleText: "观看记录",
        actions: [
          GlassButton(
            sfSymbol: 'trash',
            icon: Icons.delete_outline_rounded,
            size: 38,
            iconSize: 18,
            tooltip: "清空观看记录",
            onPressed: controller.clean,
          ),
        ],
      ),
      body: PageGridView(
        crossAxisSpacing: 12,
        mainAxisSpacing: 10,
        crossAxisCount: rowCount,
        contentPadding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
        pageController: controller,
        firstRefresh: true,
        itemBuilder: (_, i) {
          final item = controller.list[i];
          final site = Sites.allSites[item.siteId]!;
          final hasDuration =
              item.watchDuration != null && item.watchDuration!.isNotEmpty && item.watchDuration != "00:00:00";

          return Dismissible(
            key: ValueKey(item.id),
            direction: DismissDirection.endToStart,
            background: Container(
              decoration: BoxDecoration(
                color: colorScheme.error,
                borderRadius: AppStyle.radius16,
              ),
              padding: AppStyle.edgeInsetsH20,
              alignment: Alignment.centerRight,
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.delete_outline_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                  AppStyle.hGap4,
                  Text(
                    "删除",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 13.5,
                    ),
                  ),
                ],
              ),
            ),
            confirmDismiss: (_) async {
              return await Utils.showAlertDialog("确定要删除此记录吗?", title: "删除记录");
            },
            onDismissed: (_) {
              controller.removeItem(item);
            },
            child: SettingsCard(
              radius: 16,
              child: InkWell(
                onTap: () {
                  AppNavigator.toLiveRoomDetail(site: site, roomId: item.roomId);
                },
                onLongPress: () async {
                  final result = await Utils.showAlertDialog("确定要删除此记录吗?", title: "删除记录");
                  if (!result) {
                    return;
                  }
                  controller.removeItem(item);
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(
                    children: [
                      NetImage(
                        item.face,
                        width: 48,
                        height: 48,
                        borderRadius: 24,
                      ),
                      AppStyle.hGap12,
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.userName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? Colors.white.withValues(alpha: 0.08)
                                        : colorScheme.surfaceContainerHighest.withValues(alpha: 0.7),
                                    borderRadius: AppStyle.radiusFull,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Image.asset(
                                        site.logo,
                                        width: 14,
                                        height: 14,
                                      ),
                                      AppStyle.hGap4,
                                      Text(
                                        site.name,
                                        style: theme.textTheme.labelSmall?.copyWith(
                                          color: colorScheme.onSurfaceVariant,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (hasDuration) ...[
                                  AppStyle.hGap8,
                                  Text(
                                    item.watchDuration!,
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontFeatures: const [FontFeature.tabularFigures()],
                                    ),
                                  ),
                                ],
                                const Spacer(),
                                Text(
                                  Utils.parseTime(item.updateTime),
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    fontFeatures: const [FontFeature.tabularFigures()],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
