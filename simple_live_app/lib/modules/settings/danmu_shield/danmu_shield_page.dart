import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/modules/settings/danmu_shield/danmu_shield_controller.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';

class DanmuShieldPage extends GetView<DanmuShieldController> {
  const DanmuShieldPage({super.key});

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
        titleText: "弹幕屏蔽",
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
        children: [
          Row(
            children: [
              Expanded(
                child: GlassSearchBar(
                  controller: controller.textEditingController,
                  hintText: "输入关键词或 /正则表达式/",
                  height: 44,
                  leading: Icon(
                    Remix.shield_keyhole_line,
                    size: 19,
                    color: colorScheme.primary,
                  ),
                  onSubmitted: (_) => controller.add(),
                ),
              ),
              const SizedBox(width: 10),
              GlassButton(
                sfSymbol: 'plus',
                icon: Icons.add_rounded,
                label: "添加",
                variant: GlassButtonVariant.prominent,
                size: 44,
                iconSize: 18,
                onPressed: controller.add,
              ),
            ],
          ),
          AppStyle.vGap8,
          Padding(
            padding: AppStyle.edgeInsetsH4,
            child: Text(
              '以 "/" 开头和结尾将视作正则表达式，如 "/\\d+/" 表示屏蔽所有数字',
              style: theme.textTheme.bodySmall,
            ),
          ),
          Obx(
            () => AppStyle.sectionHeader(
              context,
              "已屏蔽关键词 (${controller.settingsController.shieldList.length})",
              trailing: Text(
                "点击标签移除",
                style: AppStyle.cardMetaStyle(context),
              ),
            ),
          ),
          SettingsCard(
            padding: AppStyle.edgeInsetsA16,
            child: Obx(() {
              final list = controller.settingsController.shieldList;
              if (list.isEmpty) {
                return Padding(
                  padding: AppStyle.edgeInsetsV24,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Remix.shield_check_line,
                        size: 32,
                        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
                      ),
                      AppStyle.vGap8,
                      Text(
                        "暂无屏蔽关键词",
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                );
              }
              return Wrap(
                runSpacing: 10,
                spacing: 10,
                children: list.map((item) {
                  return Material(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.08)
                        : colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
                    shape: StadiumBorder(
                      side: BorderSide(
                        color: AppStyle.groupedCardBorderColor(context),
                        width: 0.75,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => controller.remove(item),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 7, 10, 7),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Flexible(
                              child: Text(
                                item,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            AppStyle.hGap4,
                            Icon(
                              Icons.close_rounded,
                              size: 15,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            }),
          ),
        ],
      ),
    );
  }
}
