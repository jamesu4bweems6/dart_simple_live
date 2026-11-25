import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/sites.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/modules/follow_user/follow_info_setting/follow_info_controller.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/net_image.dart';
import 'package:simple_live_app/widgets/settings/settings_action.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';
import 'package:simple_live_app/widgets/settings/settings_menu.dart';

class FollowInfoPage extends GetView<FollowInfoController> {
  const FollowInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bool isNativeGlass = GlassPlatform.useNativeGlass;
    final double topInset = isNativeGlass
        ? GlassHeaderBar.topContentInset(context, extra: 8)
        : 12.0;
    final double bottomInset = MediaQuery.paddingOf(context).bottom + 24;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      extendBodyBehindAppBar: isNativeGlass,
      appBar: GlassHeaderBar(
        titleText: "关注信息设置",
        actions: [
          Obx(() {
            if (controller.pageLoadding.value) {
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
              tooltip: '刷新用户信息',
              onPressed: controller.refreshData,
            );
          }),
        ],
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
        children: [
          // 顶部主播信息卡
          SettingsCard(
            padding: AppStyle.edgeInsetsA16,
            child: Obx(() {
              final user = controller.followUser.value;
              if (user == null) {
                return const SizedBox.shrink();
              }
              final site = Sites.allSites[user.siteId]!;
              final hasRemark = user.remark?.isNotEmpty == true;
              return Row(
                children: [
                  NetImage(
                    user.face,
                    width: 56,
                    height: 56,
                    borderRadius: 28,
                  ),
                  AppStyle.hGap12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          hasRemark
                              ? '${user.userName} (${user.remark!})'
                              : user.userName,
                          style: AppStyle.titleStyle(context)
                              .copyWith(fontSize: 17.5),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? Colors.white.withValues(alpha: 0.08)
                                    : colorScheme.surfaceContainerHighest
                                        .withValues(alpha: 0.65),
                                borderRadius: AppStyle.radiusFull,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Image.asset(site.logo, width: 14, height: 14),
                                  const SizedBox(width: 5),
                                  Text(
                                    site.name,
                                    style: AppStyle.cardMetaStyle(context)
                                        .copyWith(fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '房间号：${user.roomId}',
                              style: AppStyle.cardMetaStyle(context),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            }),
          ),

          AppStyle.sectionHeader(context, "基本信息"),
          SettingsCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(() {
                  final items = controller.tagOptions;
                  final selected = controller.selectedTag.value;
                  final Map<String, String> valueMap = {
                    for (final t in items) t.tag: t.tag,
                  };
                  return SettingsMenu<String>(
                    title: '标签设置',
                    value: selected?.tag ?? '全部',
                    valueMap: valueMap,
                    onChanged: (value) {
                      final target = items.firstWhere(
                        (e) => e.tag == value,
                        orElse: () => items.first,
                      );
                      controller.changeTag(target);
                    },
                  );
                }),
                AppStyle.divider,
                Obx(
                  () => SettingsAction(
                    title: '修改备注',
                    value: (controller.followUser.value?.remark ?? '').isEmpty
                        ? '未设置'
                        : controller.followUser.value!.remark!,
                    onTap: () async {
                      var res = await Utils.showEditTextDialog(
                        controller.followUser.value?.remark ?? '',
                        title: '修改备注',
                      );
                      if (res != null && res.isNotEmpty) {
                        controller.updateRemark(res);
                      }
                    },
                  ),
                ),
                AppStyle.divider,
                Obx(
                  () => SettingsAction(
                    title: '修改观看时长',
                    value:
                        '${controller.followUser.value?.watchDurationSec ?? 0} 秒',
                    onTap: () async {
                      bool isPositiveInteger(String text) {
                        return RegExp(r'^\d+$').hasMatch(text);
                      }

                      var res = await Utils.showEditTextDialog(
                        '${controller.followUser.value?.watchDurationSec ?? 0}',
                        title: '修改观看时长',
                        hintText: '请输入正整数',
                        validate: isPositiveInteger,
                      );
                      if (res != null && res.isNotEmpty) {
                        controller.updateWatchDurationSec(int.tryParse(res)!);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),

          AppStyle.sectionHeader(context, "平台迁移"),
          SettingsCard(
            padding: AppStyle.edgeInsetsA16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(
                      Remix.link,
                      size: 18,
                      color: colorScheme.primary,
                    ),
                    AppStyle.hGap8,
                    Expanded(
                      child: Text(
                        '输入直播链接进行解析',
                        style: AppStyle.cardTitleStyle(context),
                      ),
                    ),
                  ],
                ),
                AppStyle.vGap4,
                Text(
                  '粘贴主播在新平台的直播间链接，迁移后保留备注与观看记录',
                  style: AppStyle.subTitleStyle(context),
                ),
                AppStyle.vGap12,
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: controller.migrationUrlController,
                        decoration: const InputDecoration(
                          hintText: '粘贴直播间链接，如 https://...',
                          isDense: true,
                        ),
                        onSubmitted: (_) => controller.parseAndMigrate(),
                      ),
                    ),
                    AppStyle.hGap8,
                    Tooltip(
                      message: '粘贴',
                      child: Material(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.08)
                            : colorScheme.surfaceContainerHighest
                                .withValues(alpha: 0.65),
                        borderRadius: AppStyle.radius14,
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: controller.pasteFromClipboard,
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: Icon(
                              Remix.clipboard_line,
                              size: 19,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                AppStyle.vGap12,
                FilledButton.icon(
                  onPressed: controller.parseAndMigrate,
                  icon: const Icon(Remix.arrow_right_line, size: 18),
                  label: const Text('解析并迁移'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
