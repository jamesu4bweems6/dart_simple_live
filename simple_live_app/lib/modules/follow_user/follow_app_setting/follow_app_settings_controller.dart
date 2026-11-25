import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:fractional_indexing_dart/fractional_indexing_dart.dart';
import 'package:get/get.dart' hide Condition;
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/constant.dart';
import 'package:simple_live_app/app/controller/app_settings_controller.dart';
import 'package:simple_live_app/app/controller/base_controller.dart';
import 'package:simple_live_app/app/event_bus.dart';
import 'package:simple_live_app/app/log.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/app/utils/dynamic_filter.dart';
import 'package:simple_live_app/app/utils/extensions/duration_2_str_utils.dart';
import 'package:simple_live_app/models/db/follow_user.dart';
import 'package:simple_live_app/models/db/follow_user_tag.dart';
import 'package:simple_live_app/services/follow_service.dart';
import 'package:simple_live_app/services/history_service.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';

class FollowAppSettingsController extends BaseController {
  final appC = Get.find<AppSettingsController>();

  // 用户自定义标签
  RxList<FollowUserTag> userTagList = <FollowUserTag>[].obs;

  // 用户自定义条件
  Rx<int> takeLast = 15.obs;
  Rx<int> minutes = 30.obs;

  @override
  void onInit() {
    updateTagList();
    super.onInit();
  }

  // 修改用户自定义关注设置
  void setFollowSetting(bool hideOfflineFollow) {
    appC.setHideOfflineFollow(hideOfflineFollow);
    EventBus.instance.emit(Constant.kUpdateFollow, 0);
  }

  // 修改隐藏快速取关按钮
  void setRemoveFollowButton(bool hideFollowCardRemoveButton) {
    appC.setHideRemoveFollowButton(hideFollowCardRemoveButton);
  }

  // 标签管理
  void updateTagList() {
    userTagList.assignAll(FollowService.instance.followTagList);
    // 修改tag 通知 follo_user_controller 数据更新
    EventBus.instance.emit(Constant.kUpdateFollow, 0);
  }

  Future removeTag(FollowUserTag tag) async {
    await FollowService.instance.removeFollowUserTag(tag);
    updateTagList();
    Log.i('删除tag${tag.tag}');
  }

  void addTag(String tag) async {
    await FollowService.instance.addFollowUserTag(tag);
    updateTagList();
  }

  Future<void> updateTag(FollowUserTag followUserTag) async {
    await FollowService.instance.updateFollowUserTag(followUserTag);
  }

  void updateTagName(FollowUserTag followUserTag, String newTagName) {
    // 未操作
    if (followUserTag.tag == newTagName) {
      return;
    }
    // 避免重名
    if (userTagList.any((item) => item.tag == newTagName)) {
      SmartDialog.showToast("标签名重复，修改失败");
      return;
    }
    FollowService.instance.updateTagName(followUserTag, newTagName);
    SmartDialog.showToast("标签名修改成功");
    updateTagList();
  }

  void updateTagOrder(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1; // 处理索引调整
    final item = userTagList.removeAt(oldIndex);
    String newTagKey = FractionalIndexing.generateKeyBetween(
      newIndex > 0 ? userTagList[newIndex - 1].id : null,
      newIndex < userTagList.length ? userTagList[newIndex].id : null,
    );
    final newTag = FollowUserTag(
      id: newTagKey,
      tag: item.tag,
      userId: item.userId,
    );
    FollowService.instance.updateFollowTagOrder(item, newTag);
    updateTagList();
  }

  Future<void> followDataCheck() async {
    await FollowService.instance.followUserAllDataCheck();
    SmartDialog.showToast("数据校准完成");
  }

  // 标签管理弹窗
  void showTagsManager() {
    Utils.showBottomSheet(
      title: '标签管理',
      child: Builder(
        builder: (context) {
          final colorScheme = Theme.of(context).colorScheme;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SettingsCard(
                child: InkWell(
                  onTap: () {
                    editTagDialog("添加标签");
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.add_rounded,
                          size: 21,
                          color: colorScheme.primary,
                        ),
                        AppStyle.hGap12,
                        Expanded(
                          child: Text(
                            "添加标签",
                            style: Theme.of(context)
                                .textTheme
                                .bodyLarge
                                ?.copyWith(
                                  color: colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 20,
                          color: colorScheme.onSurfaceVariant
                              .withValues(alpha: 0.6),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
                child: Text(
                  "长按或点击编辑可重命名，拖动右侧手柄调整顺序",
                  style: AppStyle.subTitleStyle(context),
                ),
              ),
              Expanded(
                child: Obx(() {
                  if (userTagList.isEmpty) {
                    return Center(
                      child: Text(
                        "暂无自定义标签",
                        style: AppStyle.subTitleStyle(context),
                      ),
                    );
                  }
                  return ReorderableListView.builder(
                    buildDefaultDragHandles: false,
                    itemCount: userTagList.length,
                    onReorderItem: (int oldIndex, int newIndex) {
                      updateTagOrder(oldIndex, newIndex);
                    },
                    itemBuilder: (context, index) {
                      final FollowUserTag item = userTagList[index];
                      final rowColorScheme = Theme.of(context).colorScheme;
                      return Container(
                        key: ValueKey(item.id),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: AppStyle.groupedCardColor(context),
                          borderRadius: AppStyle.radius14,
                          border: Border.all(
                            color: AppStyle.groupedCardBorderColor(context),
                            width: 0.75,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                tooltip: '删除标签',
                                icon: Icon(
                                  Remix.delete_bin_line,
                                  size: 19,
                                  color: rowColorScheme.error,
                                ),
                                onPressed: () {
                                  removeTag(item);
                                },
                              ),
                              Expanded(
                                child: GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onLongPress: () {
                                    editTagDialog(
                                      "修改标签",
                                      followUserTag: item,
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 4,
                                    ),
                                    child: Text(
                                      item.tag,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge,
                                    ),
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: '修改标签',
                                icon: Icon(
                                  Remix.edit_line,
                                  size: 18,
                                  color: rowColorScheme.onSurfaceVariant,
                                ),
                                onPressed: () {
                                  editTagDialog("修改标签", followUserTag: item);
                                },
                              ),
                              ReorderableDelayedDragStartListener(
                                index: index,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 8,
                                  ),
                                  child: Icon(
                                    Icons.drag_handle_rounded,
                                    color: rowColorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> editTagDialog(
    String title, {
    FollowUserTag? followUserTag,
  }) async {
    final bool upMode = title == "添加标签";
    final result = await Utils.showEditTextDialog(
      followUserTag?.tag ?? '',
      title: title,
      hintText: '请输入标签名称',
    );
    if (result == null) {
      return;
    }
    final trimmed = result.trim();
    if (trimmed.isEmpty) {
      SmartDialog.showToast("标签名不能为空");
      return;
    }
    if (upMode) {
      addTag(trimmed);
    } else if (followUserTag != null) {
      updateTagName(followUserTag, trimmed);
    }
  }

  // 关注清理功能
  Future<void> cleanFollow(List<FollowUser> cleanPool) async {
    if (cleanPool.isEmpty) {
      SmartDialog.showToast("没有需要清理的用户");
      return;
    }
    SmartDialog.showLoading(msg: "清理中");
    for (var follow in cleanPool) {
      // 取消关注同时删除标签内的 userId
      if (follow.tag != "全部") {
        var tag = userTagList.firstWhereOrNull((tag) => tag.tag == follow.tag);
        if (tag != null) {
          tag.userId.remove(follow.id);
          await updateTag(tag);
        }
      }
      await FollowService.instance.removeFollowUser(follow.id);
    }
    SmartDialog.dismiss();
    EventBus.instance.emit(Constant.kUpdateFollow, 0);
    SmartDialog.showToast("清理完成");
  }

  List<FollowUser> buildAutoCleanPool() {
    var followList = FollowService.instance.followList;
    var histories = HistoryService.instance.getHistories();
    if (histories.isEmpty || followList.isEmpty) return [];
    // 筛选出历史记录里已关注的
    final followedIds = followList.map((follow) => follow.id).toSet();
    final followedHistories =
        histories.where((history) => followedIds.contains(history.id)).toList();
    if (followedHistories.isEmpty) return [];

    List<Condition> conditions = [
      Condition(
        'watchDuration',
        FilterOperator.lessThan,
        Duration(minutes: minutes.value),
        comparableValueProvider: (watchDuration) {
          if (watchDuration is String) {
            return watchDuration.toDuration();
          }
          return null;
        },
      ),
    ];
    // 根据动态条件筛选出需要清理的 关注id
    final df =
        dynamicFilter(followedHistories, conditions, takeLast: takeLast.value);
    final uidsToClean = df.map((history) => history.id).toSet();

    final autoCleanPool =
        followList.where((follow) => uidsToClean.contains(follow.id)).toList();
    return autoCleanPool;
  }
}
