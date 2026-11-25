import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/constant.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';

import 'indexed_controller.dart';

class IndexedPage extends GetView<IndexedController> {
  const IndexedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return OrientationBuilder(
      builder: (context, orientation) {
        final isPortrait = orientation == Orientation.portrait;

        if (isPortrait) {
          return Scaffold(
            extendBody: true,
            body: Obx(
              () => IndexedStack(
                index: controller.index.value,
                children: controller.pages,
              ),
            ),
            bottomNavigationBar: Obx(
              () => GlassTabBar(
                items: controller.items
                    .map(
                      (item) => GlassTabItem(
                        title: item.title,
                        icon: item.iconData,
                        activeIcon: item.activeIconData,
                        sfSymbol: item.sfSymbol,
                        activeSfSymbol: item.activeSfSymbol,
                      ),
                    )
                    .toList(growable: false),
                currentIndex: controller.index.value,
                onTap: controller.setIndex,
                onReselect: controller.setIndex,
              ),
            ),
          );
        }

        return Scaffold(
          body: Row(
            children: [
              _FloatingGlassRail(controller: controller),
              Expanded(
                child: Obx(
                  () => IndexedStack(
                    index: controller.index.value,
                    children: controller.pages,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FloatingGlassRail extends StatelessWidget {
  final IndexedController controller;

  const _FloatingGlassRail({required this.controller});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final padding = MediaQuery.paddingOf(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        padding.left + 12,
        padding.top + 12,
        4,
        padding.bottom + 12,
      ),
      child: GlassSurface(
        borderRadius: 26,
        width: 78,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        child: Obx(() {
          final activeIdx = controller.index.value;
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (int i = 0; i < controller.items.length; i++) ...[
                if (i > 0) AppStyle.vGap8,
                _RailDestination(
                  item: controller.items[i],
                  selected: i == activeIdx,
                  activeColor: colorScheme.primary,
                  inactiveColor: colorScheme.onSurfaceVariant,
                  onTap: () => controller.setIndex(i),
                ),
              ],
            ],
          );
        }),
      ),
    );
  }
}

class _RailDestination extends StatelessWidget {
  final HomePageItem item;
  final bool selected;
  final Color activeColor;
  final Color inactiveColor;
  final VoidCallback onTap;

  const _RailDestination({
    required this.item,
    required this.selected,
    required this.activeColor,
    required this.inactiveColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: item.title,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppStyle.radius16,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOutCubic,
            width: 62,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
            decoration: BoxDecoration(
              color: selected ? activeColor.withValues(alpha: 0.14) : Colors.transparent,
              borderRadius: AppStyle.radius16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  selected ? item.activeIconData : item.iconData,
                  size: 22,
                  color: selected ? activeColor : inactiveColor,
                ),
                const SizedBox(height: 4),
                Text(
                  item.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.15,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? activeColor : inactiveColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
