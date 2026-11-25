// ignore_for_file: invalid_use_of_protected_member

import 'dart:async';

import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/constant.dart';
import 'package:simple_live_app/app/controller/app_settings_controller.dart';
import 'package:simple_live_app/app/controller/base_controller.dart';
import 'package:simple_live_app/app/event_bus.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/models/db/follow_user.dart';
import 'package:simple_live_app/models/db/follow_user_tag.dart';
import 'package:simple_live_app/routes/app_navigation.dart';
import 'package:simple_live_app/routes/route_path.dart';
import 'package:simple_live_app/services/follow_service.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_action.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';

class FollowUserController extends BasePageController<FollowUser> {
  StreamSubscription<dynamic>? onUpdatedIndexedStream;
  StreamSubscription<dynamic>? onUpdatedListStream;

  /// 0:全部 1:直播中 2:未直播
  var filterMode = FollowUserTag(id: "0", tag: "全部", userId: []).obs;
  RxList<FollowUserTag> tagList = [
    FollowUserTag(id: "0", tag: "全部", userId: []),
    FollowUserTag(id: "1", tag: "直播中", userId: []),
    FollowUserTag(id: "2", tag: "未开播", userId: []),
  ].obs;

  // 用户自定义标签
  RxList<FollowUserTag> userTagList = <FollowUserTag>[].obs;

  // 用户自定义显示顺序 - default：watchDuration
  Rx<SortMethod> sortMethod = SortMethod.watchDuration.obs;

  // 排序方式
  var sortMap = {
    SortMethod.watchDuration: "观看时长",
    SortMethod.siteId: "直播平台",
    SortMethod.recently: "最近添加",
    SortMethod.userNameASC: "用户名A-Z",
    SortMethod.userNameDESC: "用户名Z-A",
    SortMethod.tag: "自定义标签",
  };

  // 关注列表样式
  var followStyleMap = {true: "紧凑模式", false: "卡片模式"};

  @override
  void onInit() {
    onUpdatedIndexedStream = EventBus.instance.listen(
      EventBus.kBottomNavigationBarClicked,
      (index) {
        if (index == 1) {
          scrollToTopOrRefresh();
        }
      },
    );
    onUpdatedListStream = FollowService.instance.updatedListStream.listen(
      (event) {
        updateTagList();
        filterData();
      },
    );

    sortMethod = AppSettingsController.instance.followSortMethod;
    super.onInit();
  }

  @override
  Future refreshData() async {
    await FollowService.instance.loadData();
    updateTagList();
    super.refreshData();
  }

  @override
  Future<List<FollowUser>> getData(int page, int pageSize) async {
    if (page > 1) {
      return Future.value([]);
    }
    FollowService.instance.filterDataByTag(filterMode.value);
    return FollowService.instance.curTagFollowList.value;
  }

  void updateTagList() {
    userTagList.assignAll(FollowService.instance.followTagList);
    tagList.value = tagList.take(3).toList();
    for (var i in userTagList) {
      if (!tagList.contains(i)) {
        tagList.add(i);
      }
    }
  }

  // 数据清洗：不关心中间 data_flow，最终由filterData决定显示数据
  void filterData() {
    bool hideOffline = AppSettingsController.instance.hideOfflineFollow.value;

    FollowService.instance
        .filterDataByTag(filterMode.value, hideOffline: hideOffline);
    list.assignAll(FollowService.instance.curTagFollowList);
  }

  // 用户自定义关注样式
  Future<void> showFollowStyleDialog() async {
    var res = await Utils.showMapOptionDialog(
      title: "关注样式切换",
      followStyleMap,
      AppSettingsController.instance.followStyleNotGrid.value,
    );
    if (res != null) {
      AppSettingsController.instance.setFollowStyleNotGrid(res);
    }
  }

  // 用户自定义顺序dialog
  Future<void> showSortDialog() async {
    var res = await Utils.showMapOptionDialog(
      sortMap,
      sortMethod.value,
      title: "排序方式",
    );
    if (res != null) {
      sortMethod.value = res;
      AppSettingsController.instance.setFollowSortMethod(sortMethod.value);
      if (filterMode.value.tag == "未开播" ||
          filterMode.value.tag == "全部" ||
          filterMode.value.tag == "直播中") {
        FollowService.instance.liveListSort();
      }
      filterData();
    }
  }

  void setFilterMode(FollowUserTag tag) {
    filterMode.value = tag;
    filterData();
  }

  void removeFollow(FollowUser follow) async {
    var result = await Utils.showAlertDialog(
      "确定要取消关注${follow.userName}吗?",
      title: "取消关注",
    );
    if (!result) {
      return;
    }
    // 取消关注同时删除标签内的 userId
    if (follow.tag != "全部") {
      var tag = tagList.firstWhereOrNull((tag) => tag.tag == follow.tag);
      if (tag != null) {
        tag.userId.remove(follow.id);
        updateTag(tag);
      }
    }
    await FollowService.instance.removeFollowUser(follow.id);
    filterData();
  }

  Future<void> updateFollow(FollowUser follow) async {
    await FollowService.instance.addFollow(follow);
  }

  void setFollowTag(FollowUser follow, FollowUserTag targetTag) {
    FollowService.instance.setFollowTag(follow, targetTag);
    filterData();
  }

  Future<void> updateTag(FollowUserTag followUserTag) async {
    await FollowService.instance.updateFollowUserTag(followUserTag);
  }

  // 更多与设置底部弹窗
  void showMoreMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.36),
      elevation: 0,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 600),
      builder: (ctx) {
        final currentStyle =
            followStyleMap[AppSettingsController.instance.followStyleNotGrid.value] ??
                '卡片模式';
        final currentSort = sortMap[sortMethod.value] ?? '观看时长';

        return GlassSheetContainer(
          title: '关注选项',
          showDragHandle: true,
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.78,
          trailing: GlassButton(
            sfSymbol: 'xmark',
            icon: Remix.close_line,
            size: 32,
            iconSize: 17,
            variant: GlassButtonVariant.regular,
            onPressed: Get.back,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SettingsCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SettingsAction(
                        leading: const Icon(Remix.heart_line),
                        title: '关注设置',
                        onTap: () {
                          Get.back();
                          Get.toNamed(RoutePath.kSettingsFollow);
                        },
                      ),
                      AppStyle.divider,
                      SettingsAction(
                        leading: const Icon(Remix.blender_line),
                        title: '模式切换',
                        value: currentStyle,
                        onTap: () {
                          Get.back();
                          showFollowStyleDialog();
                        },
                      ),
                      AppStyle.divider,
                      SettingsAction(
                        leading: const Icon(Remix.sort_asc),
                        title: '按序排列',
                        value: currentSort,
                        onTap: () {
                          Get.back();
                          showSortDialog();
                        },
                      ),
                    ],
                  ),
                ),
                AppStyle.vGap12,
                SettingsCard(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SettingsAction(
                        leading: const Icon(Remix.save_2_line),
                        title: '导出文件',
                        onTap: () {
                          Get.back();
                          FollowService.instance.exportFile();
                        },
                      ),
                      AppStyle.divider,
                      SettingsAction(
                        leading: const Icon(Remix.folder_open_line),
                        title: '导入文件',
                        onTap: () {
                          Get.back();
                          FollowService.instance.inputFile();
                        },
                      ),
                      AppStyle.divider,
                      SettingsAction(
                        leading: const Icon(Remix.text),
                        title: '导出文本',
                        onTap: () {
                          Get.back();
                          FollowService.instance.exportText();
                        },
                      ),
                      AppStyle.divider,
                      SettingsAction(
                        leading: const Icon(Remix.file_text_line),
                        title: '导入文本',
                        onTap: () {
                          Get.back();
                          FollowService.instance.inputText();
                        },
                      ),
                    ],
                  ),
                ),
                AppStyle.vGap12,
                SettingsCard(
                  child: SettingsAction(
                    leading: const Icon(Remix.trophy_line),
                    title: '赛事订阅',
                    onTap: () {
                      Get.back();
                      SmartDialog.showToast("此功能暂未开放！敬请期待！");
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // 弹出底部菜单栏
  void showBottomMenu(FollowUser item) {
    final ctx = Get.context;
    if (ctx == null) return;
    final displayName =
        item.remark?.isNotEmpty == true ? item.remark! : item.userName;

    showModalBottomSheet(
      context: ctx,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.36),
      elevation: 0,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(maxWidth: 600),
      builder: (sheetCtx) {
        final colorScheme = Theme.of(sheetCtx).colorScheme;
        return GlassSheetContainer(
          title: displayName,
          showDragHandle: true,
          trailing: GlassButton(
            sfSymbol: 'xmark',
            icon: Remix.close_line,
            size: 32,
            iconSize: 17,
            variant: GlassButtonVariant.regular,
            onPressed: Get.back,
          ),
          child: SettingsCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SettingsAction(
                  leading: const Icon(Remix.price_tag_3_line),
                  title: '设置标签',
                  value: item.tag,
                  onTap: () {
                    Get.back();
                    setFollowTagDialog(item);
                  },
                ),
                AppStyle.divider,
                SettingsAction(
                  leading: const Icon(Remix.information_line),
                  title: '查看详情',
                  onTap: () {
                    Get.back();
                    AppNavigator.toFollowInfo(item);
                  },
                ),
                AppStyle.divider,
                InkWell(
                  onTap: () {
                    Get.back();
                    removeFollow(item);
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 52),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Remix.dislike_line,
                            size: 21,
                            color: colorScheme.error,
                          ),
                          AppStyle.hGap12,
                          Expanded(
                            child: Text(
                              '取消关注',
                              style: Theme.of(sheetCtx)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(color: colorScheme.error),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> setFollowTagDialog(FollowUser follow) async {
    final List<FollowUserTag> copiedList = [
      tagList.first,
      ...tagList.skip(3),
    ];
    final initialTag = copiedList.firstWhereOrNull((t) => t.tag == follow.tag) ??
        (tagList.indexOf(filterMode.value) < 3
            ? copiedList.first
            : filterMode.value);
    final Rx<FollowUserTag> checkTag = initialTag.obs;
    final ScrollController scrollController = ScrollController();

    final int initialIndex = copiedList.indexOf(initialTag);
    if (initialIndex > 0) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (scrollController.hasClients) {
          final targetOffset = (initialIndex * 52.0).clamp(
            0.0,
            scrollController.position.maxScrollExtent,
          );
          scrollController.animateTo(
            targetOffset,
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
          );
        }
      });
    }

    await Get.dialog(
      GlassDialogContainer(
        title: '设置标签',
        actions: [
          TextButton(
            onPressed: Get.back,
            child: const Text('取消'),
          ),
          FilledButton(
            onPressed: () {
              setFollowTag(follow, checkTag.value);
              Get.back();
            },
            child: const Text('确定'),
          ),
        ],
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 320),
          child: Obx(() {
            final currentSelected = checkTag.value;
            return ListView.separated(
              controller: scrollController,
              shrinkWrap: true,
              itemCount: copiedList.length,
              separatorBuilder: (context, index) => const SizedBox(height: 6),
              itemBuilder: (context, index) {
                final tagItem = copiedList[index];
                final isSelected = tagItem == currentSelected;
                final colorScheme = Theme.of(context).colorScheme;
                final isDark = Theme.of(context).brightness == Brightness.dark;

                return Material(
                  color: isSelected
                      ? colorScheme.primary
                          .withValues(alpha: isDark ? 0.22 : 0.12)
                      : (isDark
                          ? Colors.white.withValues(alpha: 0.05)
                          : colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.45)),
                  borderRadius: AppStyle.radius14,
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      checkTag.value = tagItem;
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Remix.price_tag_3_line,
                            size: 17,
                            color: isSelected
                                ? colorScheme.primary
                                : colorScheme.onSurfaceVariant,
                          ),
                          AppStyle.hGap12,
                          Expanded(
                            child: Text(
                              tagItem.tag,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyLarge
                                  ?.copyWith(
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.w500,
                                    color: isSelected
                                        ? colorScheme.primary
                                        : colorScheme.onSurface,
                                  ),
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check_rounded,
                              size: 20,
                              color: colorScheme.primary,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          }),
        ),
      ),
      barrierColor: Colors.black.withValues(alpha: 0.36),
    );

    Future.delayed(const Duration(milliseconds: 350), scrollController.dispose);
  }

  @override
  void onClose() {
    onUpdatedIndexedStream?.cancel();
    onUpdatedListStream?.cancel();
    super.onClose();
  }
}
