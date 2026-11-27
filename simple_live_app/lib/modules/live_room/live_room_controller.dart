import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:canvas_danmaku/canvas_danmaku.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit/media_kit.dart';
import 'package:remixicon/remixicon.dart';
import 'package:share_plus/share_plus.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/constant.dart';
import 'package:simple_live_app/app/controller/app_settings_controller.dart';
import 'package:simple_live_app/app/event_bus.dart';
import 'package:simple_live_app/app/log.dart';
import 'package:simple_live_app/app/sites.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/app/utils/sandbox.dart';
import 'package:simple_live_app/models/db/follow_user.dart';
import 'package:simple_live_app/models/db/follow_user_block.dart';
import 'package:simple_live_app/models/db/history.dart';
import 'package:simple_live_app/modules/live_room/danmaku/danmaku_emoticon.dart';
import 'package:simple_live_app/modules/live_room/player/player_controller.dart';
import 'package:simple_live_app/modules/live_room/player/player_controls.dart';
import 'package:simple_live_app/modules/settings/danmu_settings_page.dart';
import 'package:simple_live_app/rust/api/danmaku_mask.dart';
import 'package:simple_live_app/services/db_service.dart';
import 'package:simple_live_app/services/follow_block_service.dart';
import 'package:simple_live_app/services/follow_service.dart';
import 'package:simple_live_app/services/history_service.dart';
import 'package:simple_live_app/services/hot_key_service.dart';
import 'package:simple_live_app/widgets/desktop_refresh_button.dart';
import 'package:simple_live_app/widgets/follow_user_item.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_action.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';
import 'package:simple_live_app/widgets/settings/settings_switch.dart';
import 'package:simple_live_app/widgets/superchat_card.dart';
import 'package:simple_live_core/simple_live_core.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

class LiveRoomController extends PlayerController with WidgetsBindingObserver {
  StreamSubscription<dynamic>? subscription;
  final Site pSite;
  final String pRoomId;
  late LiveDanmaku liveDanmaku;
  late DanmakuMask rustDanmakuMask;

  List<LiveMessage> danmakuBuffer = [];
  Timer? danmakuTimer;
  bool _isProcessingBuffer = false;

  LiveRoomController({
    required this.pSite,
    required this.pRoomId,
  }) {
    rxSite = pSite.obs;
    rxRoomId = pRoomId.obs;
    liveDanmaku = site.liveSite.getDanmaku();
    // 抖音应该默认是竖屏的
    if (site.id == "douyin") {
      isVertical.value = true;
    }
  }

  late Rx<Site> rxSite;

  Site get site => rxSite.value;
  late Rx<String> rxRoomId;

  String get roomId => rxRoomId.value;

  Rx<LiveRoomDetail?> detail = Rx<LiveRoomDetail?>(null);
  var online = 0.obs;
  var followed = false.obs;
  var liveStatus = false.obs;
  RxList<LiveSuperChatMessage> superChats = RxList<LiveSuperChatMessage>();

  /// 滚动控制
  final ScrollController scrollController = ScrollController();

  /// 聊天信息
  RxList<LiveMessage> messages = RxList<LiveMessage>();

  /// 当前直播间屏蔽项
  Rx<FollowUserBlock?> followUserBlock = Rx<FollowUserBlock?>(null);

  /// 清晰度数据
  RxList<LivePlayQuality> qualities = RxList<LivePlayQuality>();

  /// 当前清晰度
  var currentQuality = -1;
  var currentQualityInfo = "".obs;

  /// 线路数据
  RxList<String> playUrls = RxList<String>();

  Map<String, String>? playHeaders;

  /// 当前线路
  var currentLineIndex = -1;
  var currentLineInfo = "".obs;

  /// 退出倒计时
  var countdown = 60.obs;

  Timer? autoExitTimer;

  /// 设置的自动关闭时间（分钟）
  var autoExitMinutes = 60.obs;

  ///是否延迟自动关闭
  var delayAutoExit = false.obs;

  /// 是否启用自动关闭
  var autoExitEnable = false.obs;

  /// 是否禁用自动滚动聊天栏
  /// - 当用户向上滚动聊天栏时，不再自动滚动
  var disableAutoScroll = false.obs;

  /// 是否处于后台
  var isBackground = false;

  /// 直播间加载失败
  var loadError = false.obs;
  Error? error;

  int _count = 0;

  final int _kMaxChatMessageCount = 150;

  // hotkey
  VoidCallback? _hotkeyShowFollowFull;
  VoidCallback? _hotkeyShowSCListFull;
  VoidCallback? _hotkeyShowSettingFull;
  VoidCallback? _hotkeyShowMessagePanel;

  // ui control
  RxBool showMessagePanel = true.obs;

  @override
  void onInit() {
    WidgetsBinding.instance.addObserver(this);
    if (FollowService.instance.followList.isEmpty) {
      FollowService.instance.loadData();
    }
    _initHotKey();
    initAutoExit();
    showDanmakuState.value = AppSettingsController.instance.danmuEnable.value;
    followed.value = FollowService.instance.getFollowExist("${site.id}_$roomId");
    // 解冻：更新 lastWatchTime 并从休眠列表移除
    FollowService.instance.resumeUser("${site.id}_$roomId");
    loadData();

    scrollController.addListener(scrollListener);
    subscription = EventBus.instance.listen(Constant.kUpdateDanmaku, (data) {
      if (danmakuController?.option.fontSize != data as double) {
        updateDanmuOption(danmakuController?.option.copyWith(fontSize: data));
      }
    });
    _initDanmakuMask();
    super.onInit();
  }

  void _initHotKey() {
    if (Platform.isAndroid || Platform.isIOS) {
      return;
    }
    _hotkeyShowFollowFull = HotKeyService.instance.register(
      HotKeyService.instance.hotKeyShowFollowFull,
      _buildFullHotKeyRegister(() => showFollowUser(this)),
    );
    _hotkeyShowSCListFull = HotKeyService.instance.register(
      HotKeyService.instance.hotkeyShowSCListFull,
      _buildFullHotKeyRegister(() => showSuperChatSheet()),
    );
    _hotkeyShowSettingFull = HotKeyService.instance.register(
      HotKeyService.instance.hotkeyShowSettingFull,
      _buildFullHotKeyRegister(() => showPlayerSettings(this)),
    );
    _hotkeyShowMessagePanel = HotKeyService.instance.register(
      HotKeyService.instance.hotkeyShowMessagePanel,
      () => setShowMessagePanel(),
    );
  }

  VoidCallback _buildFullHotKeyRegister(VoidCallback fun) {
    return () {
      if (fullScreenState.value || showMessagePanel.value == false) {
        if (SmartDialog.checkExist()) {
          SmartDialog.dismiss(status: SmartStatus.allCustom);
        } else {
          fun(); // call()
        }
      }
    };
  }

  // dispose need use
  void _unregisterHotkey() {
    _hotkeyShowFollowFull?.call();
    _hotkeyShowFollowFull = null;
    _hotkeyShowSCListFull?.call();
    _hotkeyShowSCListFull = null;
    _hotkeyShowSettingFull?.call();
    _hotkeyShowSettingFull = null;
    _hotkeyShowMessagePanel?.call();
    _hotkeyShowMessagePanel = null;
  }

  void setShowMessagePanel() {
    showMessagePanel.value = !showMessagePanel.value;
  }

  void _initDanmakuMask() async {
    rustDanmakuMask = DanmakuMask(
      baseWindowMs: AppSettingsController.instance.danmuWindowMs.value * 1000,
      bucketCount: AppSettingsController.instance.danmuWindowMs.value,
      useNormalization: AppSettingsController.instance.danmuTextNormalization.value,
      useFrequencyControl: AppSettingsController.instance.danmuFrequencyControl.value,
      maxFrequency: AppSettingsController.instance.danmuMaxFrequency.value,
    );
    danmakuTimer = Timer.periodic(
      const Duration(milliseconds: 500),
      (timer) {
        _processDanmakuBuffer();
        // sc同步计时调用 先刷后删
        _count = (_count + 1) % 2;
        if (_count == 0) {
          superChats.refresh();
          removeSuperChats();
        }
      },
    );
  }

  // 缓存降低跨线程消息开销 估算弹幕延迟在800ms左右
  void _processDanmakuBuffer() async {
    if (_isProcessingBuffer) return;
    if (danmakuBuffer.isEmpty) return;

    _isProcessingBuffer = true;
    try {
      final batch = List<LiveMessage>.from(danmakuBuffer);
      danmakuBuffer.clear();

      final batchMessages = batch.map((e) => e.message).toList();
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final allowedResults = await rustDanmakuMask.allowListBatch(texts: batchMessages, nowMs: BigInt.from(nowMs));

      final filteredBatch = <LiveMessage>[];
      for (int i = 0; i < batch.length; i++) {
        if (allowedResults[i] == 1) {
          filteredBatch.add(batch[i]);
        }
      }

      if (filteredBatch.isEmpty) return;

      messages.addAll(filteredBatch);
      if (messages.length > _kMaxChatMessageCount && !disableAutoScroll.value) {
        messages.removeRange(0, messages.length - _kMaxChatMessageCount);
      }

      WidgetsBinding.instance.addPostFrameCallback(
        (_) => chatScrollToBottom(),
      );
      if (!liveStatus.value || isBackground) {
        return;
      }

      addDanmaku(filteredBatch
          .map((msg) => DanmakuContentItem(
                msg.message,
                color: Color.fromARGB(
                  255,
                  msg.color.r,
                  msg.color.g,
                  msg.color.b,
                ),
                // 表情包（目前仅 B 站下发）：交给渲染层把 [占位符] 换成图片
                extra: msg.emoticons,
              ))
          .toList());
    } finally {
      _isProcessingBuffer = false;
    }
  }

  void scrollListener() {
    if (scrollController.position.userScrollDirection == ScrollDirection.forward) {
      disableAutoScroll.value = true;
    }
  }

  /// 初始化自动关闭倒计时
  void initAutoExit() {
    if (AppSettingsController.instance.autoExitEnable.value) {
      autoExitEnable.value = true;
      autoExitMinutes.value = AppSettingsController.instance.autoExitDuration.value;
      setAutoExit();
    } else {
      autoExitMinutes.value = AppSettingsController.instance.roomAutoExitDuration.value;
    }
  }

  void setAutoExit() {
    if (!autoExitEnable.value) {
      autoExitTimer?.cancel();
      return;
    }
    autoExitTimer?.cancel();
    countdown.value = autoExitMinutes.value * 60;
    autoExitTimer = Timer.periodic(const Duration(seconds: 1), (timer) async {
      countdown.value -= 1;
      if (countdown.value <= 0) {
        timer = Timer(const Duration(seconds: 10), () async {
          await WakelockPlus.disable();
          exit(0);
        });
        autoExitTimer?.cancel();
        var delay = await Utils.showAlertDialog("定时关闭已到时,是否延迟关闭?",
            title: "延迟关闭", confirm: "延迟", cancel: "关闭", selectable: true);
        if (delay) {
          timer.cancel();
          delayAutoExit.value = true;
          showAutoExitSheet();
          setAutoExit();
        } else {
          delayAutoExit.value = false;
          await WakelockPlus.disable();
          exit(0);
        }
      }
    });
  }

  // 弹窗逻辑

  void refreshRoom() {
    //messages.clear();
    superChats.clear();
    liveDanmaku.stop();

    loadData();
  }

  /// 聊天栏始终滚动到底部
  void chatScrollToBottom() {
    if (scrollController.hasClients) {
      // 如果手动上拉过，就不自动滚动到底部
      if (disableAutoScroll.value) {
        return;
      }
      scrollController.jumpTo(scrollController.position.maxScrollExtent);
    }
  }

  /// 初始化弹幕接收事件
  void initDanmau() {
    liveDanmaku.onMessage = onWSMessage;
    liveDanmaku.onClose = onWSClose;
    liveDanmaku.onReady = onWSReady;
  }

  /// 接收到WebSocket信息
  void onWSMessage(LiveMessage msg) async {
    if (msg.type == LiveMessageType.chat) {
      // 关键词屏蔽检查
      for (var keyword in AppSettingsController.instance.shieldList) {
        Pattern? pattern;
        if (Utils.isRegexFormat(keyword)) {
          String removedSlash = Utils.removeRegexFormat(keyword);
          try {
            pattern = RegExp(removedSlash);
          } catch (e) {
            // should avoid this during add keyword
            Log.d("关键词：$keyword 正则格式错误");
          }
        } else {
          pattern = keyword;
        }
        if (pattern != null && msg.message.contains(pattern)) {
          Log.d("关键词：$keyword\n已屏蔽消息内容：${msg.message}");
          return;
        }
      }

      // 当前直播间关键词屏蔽检查
      for (var keyword in followUserBlock.value!.blockWords) {
        Pattern? pattern;
        if (Utils.isRegexFormat(keyword)) {
          String removedSlash = Utils.removeRegexFormat(keyword);
          try {
            pattern = RegExp(removedSlash);
          } catch (e) {
            Log.d("关键词：$keyword 正则格式错误");
          }
        } else {
          pattern = keyword;
        }
        if (pattern != null && msg.message.contains(pattern)) {
          Log.d("关键词：$keyword\n已屏蔽${site.id}_$roomId消息内容：${msg.message}");
          return;
        }
      }
      // 当前直播间发言用户屏蔽
      // todo: 更精细化的uid匹配
      var accountInBlock = followUserBlock.value!.blockAccounts.any((item) => item.name == msg.userName);
      if (accountInBlock) {
        return;
      }

      //  messages.length>n 预加载部分弹幕后启用去重功能
      if (AppSettingsController.instance.danmakuMaskEnable.value && messages.length > 50) {
        danmakuBuffer.add(msg);
      } else {
        if (messages.length > _kMaxChatMessageCount && !disableAutoScroll.value) {
          messages.removeAt(0);
        }
        messages.add(msg);
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => chatScrollToBottom(),
        );
        if (!liveStatus.value || isBackground) {
          return;
        }

        addDanmaku([
          DanmakuContentItem(
            msg.message,
            color: Color.fromARGB(
              255,
              msg.color.r,
              msg.color.g,
              msg.color.b,
            ),
            // 表情包（目前仅 B 站下发）：交给渲染层把 [占位符] 换成图片
            extra: msg.emoticons,
          ),
        ]);
      }
    } else if (msg.type == LiveMessageType.online) {
      online.value = msg.data;
    } else if (msg.type == LiveMessageType.superChat) {
      // set newest sc at the top， limit 20 better I think
      // unique ensures from front
      // 没想到 huya-data居然会有时间戳不准的问题
      LiveSuperChatMessage scData = msg.data;
      bool contain = superChats.any(
        (s) => s.price == scData.price && s.userName == scData.userName && s.message == scData.message,
      );
      if (!contain) {
        superChats.insert(0, msg.data);
        if (superChats.length > 20) {
          superChats.removeRange(20, superChats.length);
        }
        // 全屏下显示15s
        if (AppSettingsController.instance.autoShowFullSCEnable.value) {
          showSuperChatSheet(duration: 15);
        }
      }
    }
  }

  /// 添加当前房间屏蔽词
  void addCurBlockWord(String word) {
    // 为剥离getx做准备
    if (!followUserBlock.value!.blockWords.contains(word) && word != "") {
      followUserBlock.value!.blockWords.add(word);
      FollowBlockService.instance.addBlockWord(siteId: site.id, roomId: roomId, word: word);
      followUserBlock.refresh();
    }
    SmartDialog.showToast("已屏蔽词:$word");
  }

  void delCurBlockWord(String word) {
    if (followUserBlock.value!.blockWords.contains(word)) {
      followUserBlock.value!.blockWords.remove(word);
      FollowBlockService.instance.removeBlockWord(siteId: site.id, roomId: roomId, word: word);
      followUserBlock.refresh();
    }
  }

  /// 添加当前房间屏蔽用户
  void addCurBlockAccount(String accName) {
    bool exists = followUserBlock.value!.blockAccounts.any((acc) => acc.name == accName);
    if (!exists && accName != "") {
      //todo: temp use uid == 0
      var accInMessage = messages.firstWhereOrNull((e) => e.userName == accName);
      var accId = accInMessage?.userId ?? "0";
      var acc = FollowUserBlockAccount(uid: accId, name: accName);
      followUserBlock.value!.blockAccounts.add(acc);
      FollowBlockService.instance.addBlockAccount(siteId: site.id, roomId: roomId, account: acc);
      followUserBlock.refresh();
    }
    SmartDialog.showToast("已屏蔽用户:$accName");
  }

  void delCurBlockAccount(String accName) {
    bool exists = followUserBlock.value!.blockAccounts.any((acc) => acc.name == accName);
    if (exists) {
      followUserBlock.value!.blockAccounts.removeWhere((e) => e.name == accName);
      FollowBlockService.instance.removeBlockAccount(siteId: site.id, roomId: roomId, name: accName);
      followUserBlock.refresh();
    }
  }

  /// 添加一条系统消息
  void addSysMsg(String msg) {
    messages.add(
      LiveMessage(
        type: LiveMessageType.chat,
        userName: "LiveSysMessage",
        message: msg,
        color: LiveMessageColor.white,
      ),
    );
  }

  /// 接收到WebSocket关闭信息
  void onWSClose(String msg) {
    addSysMsg(msg);
  }

  /// WebSocket准备就绪
  void onWSReady() {
    addSysMsg("弹幕服务器连接正常");
  }

  /// 加载直播间信息
  void loadData() async {
    try {
      SmartDialog.showLoading(msg: "");
      loadError.value = false;
      addSysMsg("正在读取直播间信息");
      detail.value = await site.liveSite.getRoomDetail(roomId: roomId);

      if (site.id == Constant.kDouyin) {
        // 1.6.0之前收藏的WebRid
        // 1.6.0收藏的RoomID
        // 1.6.0之后改回WebRid
        if (detail.value!.roomId != roomId) {
          var oldId = roomId;
          rxRoomId.value = detail.value!.roomId;
          if (followed.value) {
            // 更新关注列表
            DBService.instance.deleteFollow("${site.id}_$oldId");
            DBService.instance.addFollow(
              FollowUser(
                id: "${site.id}_$roomId",
                roomId: roomId,
                siteId: site.id,
                userName: detail.value!.userName,
                face: detail.value!.userAvatar,
                addTime: DateTime.now(),
              ),
            );
          } else {
            followed.value = DBService.instance.getFollowExist("${site.id}_$roomId");
          }
        }
      }

      addHistory();
      // 确认房间关注状态
      followed.value = FollowService.instance.getFollowExist("${site.id}_$roomId");
      online.value = detail.value!.online;
      liveStatus.value = detail.value!.status || detail.value!.isRecord;
      followUserBlock.value = FollowBlockService.instance.getBlock(siteId: site.id, roomId: roomId);
      if (liveStatus.value) {
        getSuperChatMessage();
        getPlayQualities();
        addSysMsg("开始连接弹幕服务器");
        initDanmau();
        liveDanmaku.start(detail.value?.danmakuData);
      }
      if (detail.value!.isRecord) {
        addSysMsg("当前主播未开播，正在轮播录像");
      }
    } catch (e) {
      Log.logPrint(e);
      //SmartDialog.showToast(e.toString());
      loadError.value = true;
      if (e is Error) {
        error = e;
      }
    } finally {
      SmartDialog.dismiss(status: SmartStatus.loading);
    }
  }

  /// 初始化播放器
  void getPlayQualities() async {
    currentQuality = -1;

    try {
      var playQualities = await site.liveSite.getPlayQualities(detail: detail.value!);

      if (playQualities.isEmpty) {
        SmartDialog.showToast("无法读取播放清晰度");
        return;
      }
      qualities.assignAll(playQualities);
      var qualityLevel = await getQualityLevel();
      if (qualityLevel == 2) {
        //最高
        currentQuality = 0;
      } else if (qualityLevel == 0) {
        //最低
        currentQuality = playQualities.length - 1;
      } else {
        //中间值
        int middle = (playQualities.length / 2).floor();
        currentQuality = middle;
      }
      await getPlayUrl();
    } catch (e) {
      Log.logPrint(e);
      SmartDialog.showToast("无法读取播放清晰度");
    }
  }

  Future<int> getQualityLevel() async {
    var qualityLevel = AppSettingsController.instance.qualityLevel.value;
    try {
      var connectivityResult = await (Connectivity().checkConnectivity());
      if (connectivityResult.first == ConnectivityResult.mobile) {
        qualityLevel = AppSettingsController.instance.qualityLevelCellular.value;
      }
    } catch (e) {
      Log.logPrint(e);
    }
    return qualityLevel;
  }

  Future<void> getPlayUrl() async {
    currentQualityInfo.value = qualities[currentQuality].quality;
    currentLineInfo.value = "";
    currentLineIndex = -1;
    var playUrl = await site.liveSite.getPlayUrls(detail: detail.value!, quality: qualities[currentQuality]);
    if (playUrl.urls.isEmpty) {
      SmartDialog.showToast("无法读取播放地址");
      return;
    }
    playUrls.assignAll(playUrl.urls); // 深拷贝
    playHeaders = playUrl.headers;
    currentLineIndex = 0;
    currentLineInfo.value = "线路${currentLineIndex + 1}";
    //重置错误次数
    mediaErrorRetryCount = 0;
    initPlaylist();
  }

  void changePlayLine(int index) {
    currentLineIndex = index;
    //重置错误次数
    mediaErrorRetryCount = 0;
    setPlayer();
  }

  void initPlaylist() async {
    currentLineInfo.value = "线路${currentLineIndex + 1}";
    errorMsg.value = "";

    final mediaList = playUrls.map((url) {
      var finalUrl = url;
      if (AppSettingsController.instance.playerForceHttps.value) {
        finalUrl = finalUrl.replaceAll("http://", "https://");
      }
      return Media(finalUrl, httpHeaders: playHeaders);
    }).toList();

    // 初始化播放器并设置 ao 参数
    await initializePlayer();

    await player.open(Playlist(mediaList));
  }

  void setPlayer() async {
    currentLineInfo.value = "线路${currentLineIndex + 1}";
    errorMsg.value = "";

    await player.jump(currentLineIndex);
  }

  @override
  void mediaEnd() async {
    super.mediaEnd();
    if (mediaErrorRetryCount < 2) {
      Log.d("播放结束，尝试第${mediaErrorRetryCount + 1}次刷新");
      if (mediaErrorRetryCount == 1) {
        //延迟一秒再刷新
        await Future.delayed(const Duration(seconds: 1));
      }
      mediaErrorRetryCount += 1;
      //刷新一次
      setPlayer();
      return;
    }

    Log.d("播放结束");
    // 遍历线路，如果全部链接都断开就是直播结束了
    if (playUrls.length - 1 == currentLineIndex) {
      liveStatus.value = false;
    } else {
      changePlayLine(currentLineIndex + 1);

      //setPlayer();
    }
  }

  int mediaErrorRetryCount = 0;

  @override
  void mediaError(String error) async {
    super.mediaEnd();
    if (mediaErrorRetryCount < 2) {
      Log.d("播放失败，尝试第${mediaErrorRetryCount + 1}次刷新");
      if (mediaErrorRetryCount == 1) {
        //延迟一秒再刷新
        await Future.delayed(const Duration(seconds: 1));
      }
      mediaErrorRetryCount += 1;
      //刷新一次
      setPlayer();
      return;
    }

    if (playUrls.length - 1 == currentLineIndex) {
      errorMsg.value = "播放失败";
      SmartDialog.showToast("播放失败:$error");
    } else {
      //currentLineIndex += 1;
      //setPlayer();
      changePlayLine(currentLineIndex + 1);
    }
  }

  /// 读取SC
  void getSuperChatMessage() async {
    try {
      var sc = await site.liveSite.getSuperChatMessage(roomId: detail.value!.roomId);
      superChats.addAll(sc);
    } catch (e) {
      Log.logPrint(e);
      addSysMsg("SC读取失败");
    }
  }

  /// 移除掉已到期的SC
  void removeSuperChats() async {
    var now = DateTime.now().millisecondsSinceEpoch;
    superChats.removeWhere((x) => x.endTime.millisecondsSinceEpoch <= now);
  }

  /// 添加历史记录
  void addHistory() {
    if (detail.value == null) {
      return;
    }
    var id = "${site.id}_$roomId";
    History history = History(
      id: id,
      roomId: roomId,
      siteId: site.id,
      userName: detail.value?.userName ?? "",
      face: detail.value?.userAvatar ?? "",
      updateTime: DateTime.now(),
    );
    HistoryService.instance.start(history);
  }

  /// 关注用户
  Future<void> followUser() async {
    if (detail.value == null) {
      return;
    }
    var id = "${site.id}_$roomId";
    var historyDurationSec = HistoryService.instance.getHistoryDurationSec(followUserId: id);
    await FollowService.instance.addFollow(
      FollowUser(
        id: id,
        roomId: roomId,
        siteId: site.id,
        userName: detail.value?.userName ?? "",
        face: detail.value?.userAvatar ?? "",
        addTime: DateTime.now(),
        lastWatchTime: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        watchDurationSec: historyDurationSec,
      )
        ..liveStatus.value = liveStatus.value ? 2 : 1
        ..cover.value = detail.value?.cover ?? "",
    );
    followed.value = true;
    EventBus.instance.emit(Constant.kUpdateFollow, id);
  }

  /// 取消关注用户
  void removeFollowUser() async {
    if (detail.value == null) {
      return;
    }
    if (!await Utils.showAlertDialog("确定要取消关注该用户吗？", title: "取消关注")) {
      return;
    }

    var id = "${site.id}_$roomId";
    await FollowService.instance.removeFollowUser(id);
    followed.value = false;
    EventBus.instance.emit(Constant.kUpdateFollow, id);
  }

  void share() {
    if (detail.value == null) {
      return;
    }
    SharePlus.instance.share(ShareParams(text: detail.value!.url));
  }

  void copyUrl() {
    if (detail.value == null) {
      return;
    }
    Utils.copyToClipboard(detail.value!.url);
    SmartDialog.showToast("已复制直播间链接");
  }

  Future<void> visitWebLive() async {
    Uri uri = Uri.parse(detail.value!.url);
    if (await canLaunchUrl(uri) || runningInSandbox()) {
      await launchUrl(uri);
    } else {
      throw '无法打开网页 $uri';
    }
  }

  /// 底部打开播放器设置
  void showDanmuSettingsSheet() {
    Utils.showBottomSheet(
      title: "弹幕设置",
      child: ListView(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 16),
        children: [
          DanmuSettingsView(
            danmakuController: danmakuController,
            onTapDanmuShield: () {
              Get.back();
              showFollowBlockShield();
            },
          ),
        ],
      ),
    );
  }

  void showVolumeSlider(BuildContext targetContext) {
    SmartDialog.showAttach(
      targetContext: targetContext,
      alignment: Alignment.topCenter,
      displayTime: const Duration(seconds: 3),
      maskColor: const Color(0x00000000),
      builder: (context) {
        return GlassSurface(
          style: GlassStyle.regular,
          borderRadius: 20,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Obx(() {
            final vol = AppSettingsController.instance.playerVolume.value;
            return SizedBox(
              width: 236,
              child: Row(
                children: [
                  Icon(
                    vol <= 0 ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                    size: 18,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  Expanded(
                    child: Slider(
                      min: 0,
                      max: 100,
                      value: vol,
                      onChanged: (newValue) {
                        player.setVolume(newValue);
                        AppSettingsController.instance.setPlayerVolume(newValue);
                      },
                    ),
                  ),
                  SizedBox(
                    width: 34,
                    child: Text(
                      "${vol.round()}%",
                      textAlign: TextAlign.end,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                    ),
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildSheetSelectableItem({
    required BuildContext context,
    required String title,
    required bool selected,
    required VoidCallback onTap,
    Widget? badge,
    Widget? trailingExtra,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? colorScheme.primary.withValues(alpha: 0.12) : Colors.transparent,
      borderRadius: AppStyle.radius12,
      child: InkWell(
        borderRadius: AppStyle.radius12,
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: selected ? colorScheme.primary : colorScheme.onSurface,
                                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                              ),
                        ),
                      ),
                      if (badge != null) ...[
                        AppStyle.hGap8,
                        badge,
                      ],
                    ],
                  ),
                ),
                if (trailingExtra != null) ...[
                  AppStyle.hGap4,
                  trailingExtra,
                ],
                if (selected) ...[
                  AppStyle.hGap8,
                  Icon(
                    Icons.check_rounded,
                    size: 20,
                    color: colorScheme.primary,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void showQualitySheet() {
    Utils.showBottomSheet(
      title: "切换清晰度",
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 6),
        itemCount: qualities.length,
        separatorBuilder: (_, __) => const SizedBox(height: 4),
        itemBuilder: (context, i) {
          final item = qualities[i];
          return _buildSheetSelectableItem(
            context: context,
            title: item.quality,
            selected: currentQuality == i,
            onTap: () async {
              Get.back();
              currentQuality = i;
              await getPlayUrl();
            },
          );
        },
      ),
    );
  }

  void showPlayUrlsSheet() {
    Utils.showBottomSheet(
      title: "切换线路",
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(vertical: 6),
        itemCount: playUrls.length,
        separatorBuilder: (_, __) => const SizedBox(height: 4),
        itemBuilder: (context, i) {
          final selected = currentLineIndex == i;
          final isFlv = playUrls[i].contains(".flv");
          final colorScheme = Theme.of(context).colorScheme;
          return _buildSheetSelectableItem(
            context: context,
            title: "线路${i + 1}",
            selected: selected,
            badge: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: (selected ? colorScheme.primary : colorScheme.onSurfaceVariant)
                    .withValues(alpha: 0.12),
                borderRadius: AppStyle.radiusFull,
              ),
              child: Text(
                isFlv ? "FLV" : "HLS",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: selected ? colorScheme.primary : colorScheme.onSurfaceVariant,
                  height: 1.2,
                ),
              ),
            ),
            onTap: () {
              Get.back();
              changePlayLine(i);
            },
          );
        },
      ),
    );
  }

  void showPlayerSettingsSheet() {
    Utils.showBottomSheet(
      title: "画面尺寸",
      child: Builder(
        builder: (context) => Obx(() {
          final currentMode = AppSettingsController.instance.scaleMode.value;
          final customLabel =
              "自定义（${AppSettingsController.instance.aspectWidth.value}:${AppSettingsController.instance.aspectHeight.value}）";
          final options = <(int, String)>[
            (0, "适应"),
            (1, "拉伸"),
            (2, "铺满"),
            (3, "16:9"),
            (4, "4:3"),
            (5, customLabel),
          ];

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 6),
            itemCount: options.length,
            separatorBuilder: (_, __) => const SizedBox(height: 4),
            itemBuilder: (_, idx) {
              final (mode, label) = options[idx];
              return _buildSheetSelectableItem(
                context: context,
                title: label,
                selected: currentMode == mode,
                trailingExtra: mode == 5
                    ? InkWell(
                        borderRadius: AppStyle.radiusFull,
                        onTap: () {
                          Get.back();
                          showAspectRatioSheet();
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          child: Text(
                            "调整",
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                      )
                    : null,
                onTap: () {
                  AppSettingsController.instance.setScaleMode(mode);
                  updateScaleMode();
                },
              );
            },
          );
        }),
      ),
    );
  }

  void showAspectRatioSheet() {
    final widthController =
        TextEditingController(text: AppSettingsController.instance.aspectWidth.value.toString());
    final heightController =
        TextEditingController(text: AppSettingsController.instance.aspectHeight.value.toString());
    Utils.showBottomSheet(
      title: "自定义缩放比例",
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: widthController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "宽",
                    ),
                  ),
                ),
                AppStyle.hGap12,
                const Text(
                  ":",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                ),
                AppStyle.hGap12,
                Expanded(
                  child: TextField(
                    controller: heightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "高",
                    ),
                  ),
                ),
              ],
            ),
            AppStyle.vGap20,
            FilledButton(
              onPressed: () {
                final w = int.tryParse(widthController.text) ?? 16;
                final h = int.tryParse(heightController.text) ?? 9;
                if (w <= 0 || h <= 0) return;
                AppSettingsController.instance.setAspectWidth(w);
                AppSettingsController.instance.setAspectHeight(h);
                AppSettingsController.instance.setAspectByUser(w / h);
                AppSettingsController.instance.setScaleMode(5);
                updateScaleMode();
                Get.back();
              },
              child: const Text("应用比例"),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 350), () {
        widthController.dispose();
        heightController.dispose();
      });
    });
  }

  void showFollowBlockShield({bool blockWords = true}) {
    final TextEditingController keywordController = TextEditingController();

    void addItem() {
      final text = keywordController.text.trim();
      if (text.isEmpty) {
        SmartDialog.showToast("请输入${blockWords ? "关键词" : "用户名"}");
        return;
      }
      if (blockWords) {
        addCurBlockWord(text);
      } else {
        addCurBlockAccount(text);
      }
      keywordController.clear();
    }

    Utils.showBottomSheet(
      title: "当前主播${blockWords ? "弹幕" : "用户"}屏蔽",
      child: Builder(
        builder: (context) {
          final colorScheme = Theme.of(context).colorScheme;
          return ListView(
            padding: const EdgeInsets.fromLTRB(4, 6, 4, 16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: keywordController,
                      decoration: InputDecoration(
                        hintText: "请输入${blockWords ? "关键词" : "用户名"}",
                      ),
                      onSubmitted: (_) => addItem(),
                    ),
                  ),
                  AppStyle.hGap8,
                  GlassButton(
                    variant: GlassButtonVariant.prominent,
                    sfSymbol: 'plus',
                    icon: Icons.add_rounded,
                    label: "添加",
                    size: 44,
                    iconSize: 17,
                    onPressed: addItem,
                  ),
                ],
              ),
              AppStyle.vGap16,
              Obx(() {
                final block = followUserBlock.value;
                final len = block == null
                    ? 0
                    : (blockWords ? block.blockWords.length : block.blockAccounts.length);
                return Text(
                  "已添加 $len 个${blockWords ? "关键词" : "用户"}（点击移除）",
                  style: AppStyle.sectionHeaderStyle(context),
                );
              }),
              AppStyle.vGap12,
              Obx(() {
                final block = followUserBlock.value;
                final List<({String label, VoidCallback onTap})> items = block == null
                    ? const []
                    : blockWords
                        ? block.blockWords
                            .map(
                              (item) => (
                                label: item,
                                onTap: () => delCurBlockWord(item),
                              ),
                            )
                            .toList()
                        : block.blockAccounts
                            .map(
                              (item) => (
                                label: item.name,
                                onTap: () => delCurBlockAccount(item.name),
                              ),
                            )
                            .toList();

                if (items.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Center(
                      child: Text(
                        "暂无屏蔽${blockWords ? "关键词" : "用户"}",
                        style: AppStyle.subTitleStyle(context),
                      ),
                    ),
                  );
                }

                return Wrap(
                  runSpacing: 10,
                  spacing: 10,
                  children: items
                      .map(
                        (item) => Material(
                          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.65),
                          borderRadius: AppStyle.radiusFull,
                          child: InkWell(
                            borderRadius: AppStyle.radiusFull,
                            onTap: item.onTap,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    item.label,
                                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                  const SizedBox(width: 5),
                                  Icon(
                                    Icons.close_rounded,
                                    size: 15,
                                    color: colorScheme.onSurfaceVariant,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                );
              }),
            ],
          );
        },
      ),
    ).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 350), keywordController.dispose);
    });
  }

  void showFollowUserSheet() {
    Utils.showBottomSheet(
      title: "关注列表",
      child: Obx(() {
        final list = FollowService.instance.liveList;
        return Stack(
          children: [
            RefreshIndicator(
              onRefresh: FollowService.instance.loadData,
              child: list.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: 220,
                          child: Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Remix.heart_line,
                                  size: 36,
                                  color: Theme.of(Get.context!).colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
                                ),
                                AppStyle.vGap8,
                                Text(
                                  "暂无正在直播的关注主播",
                                  style: AppStyle.subTitleStyle(Get.context!),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.only(top: 4, bottom: 16),
                      itemCount: list.length,
                      itemBuilder: (_, i) {
                        final item = list[i];
                        return Obx(
                          () => FollowUserItem(
                            item: item,
                            playing: rxSite.value.id == item.siteId && rxRoomId.value == item.roomId,
                            onTap: () {
                              Get.back();
                              resetRoom(
                                Sites.allSites[item.siteId]!,
                                item.roomId,
                              );
                            },
                          ),
                        );
                      },
                    ),
            ),
            if (Platform.isLinux || Platform.isWindows || Platform.isMacOS)
              Positioned(
                right: 12,
                bottom: 12,
                child: Obx(
                  () => DesktopRefreshButton(
                    refreshing: FollowService.instance.updating.value,
                    onPressed: FollowService.instance.loadData,
                  ),
                ),
              ),
          ],
        );
      }),
    );
  }

  // 弹出sc列表
  void showSuperChatSheet({int? duration}) {
    if (fullScreenState.value || showMessagePanel.value == false) {
      if (isVertical.value && duration == null) {
        // 不适配竖屏直播间
        Utils.showBottomSheet(
          title: "醒目留言",
          child: Obx(() {
            if (superChats.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Remix.discuss_line,
                      size: 36,
                      color: Theme.of(Get.context!).colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
                    ),
                    AppStyle.vGap8,
                    Text(
                      "暂无醒目留言",
                      style: AppStyle.subTitleStyle(Get.context!),
                    ),
                  ],
                ),
              );
            }
            return ListView.separated(
              padding: const EdgeInsets.fromLTRB(4, 6, 4, 16),
              itemCount: superChats.length,
              separatorBuilder: (_, i) => AppStyle.vGap12,
              itemBuilder: (_, i) {
                return SuperChatCard(superChats[i]);
              },
            );
          }),
        );
      } else {
        // 完全封装
        Utils.showScRightDialog(
          title: duration == null ? "醒目留言" : null,
          duration: duration,
          child: Obx(() {
            if (duration == null && superChats.isEmpty) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Remix.discuss_line,
                      size: 36,
                      color: Theme.of(Get.context!).colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
                    ),
                    AppStyle.vGap8,
                    Text(
                      "暂无醒目留言",
                      style: AppStyle.subTitleStyle(Get.context!),
                    ),
                  ],
                ),
              );
            }
            return ListView.separated(
              padding: duration == null
                  ? const EdgeInsets.fromLTRB(4, 6, 4, 16)
                  : const EdgeInsets.all(6),
              itemCount: duration == null ? superChats.length : math.min(superChats.length, 3),
              separatorBuilder: (_, i) => AppStyle.vGap12,
              itemBuilder: (_, i) {
                return SuperChatCard(superChats[i]);
              },
            );
          }),
        );
      }
    }
  }

  void showAutoExitSheet() {
    if (AppSettingsController.instance.autoExitEnable.value && !delayAutoExit.value) {
      SmartDialog.showToast("已设置了全局定时关闭");
      return;
    }
    Utils.showBottomSheet(
      title: "定时关闭",
      child: ListView(
        padding: const EdgeInsets.fromLTRB(4, 6, 4, 16),
        children: [
          SettingsCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Obx(
                  () => SettingsSwitch(
                    title: "启用定时关闭",
                    subtitle: "到达设定时间后自动退出播放",
                    value: autoExitEnable.value,
                    onChanged: (e) {
                      autoExitEnable.value = e;
                      setAutoExit();
                    },
                  ),
                ),
                AppStyle.divider,
                Obx(
                  () => Opacity(
                    opacity: autoExitEnable.value ? 1.0 : 0.45,
                    child: SettingsAction(
                      title: "自动关闭时间",
                      value: "${autoExitMinutes.value ~/ 60}小时${autoExitMinutes.value % 60}分钟",
                      onTap: !autoExitEnable.value
                          ? null
                          : () async {
                              final value = await showTimePicker(
                                context: Get.context!,
                                initialTime: TimeOfDay(
                                  hour: autoExitMinutes.value ~/ 60,
                                  minute: autoExitMinutes.value % 60,
                                ),
                                initialEntryMode: TimePickerEntryMode.inputOnly,
                                builder: (_, child) {
                                  return MediaQuery(
                                    data: Get.mediaQuery.copyWith(
                                      alwaysUse24HourFormat: true,
                                    ),
                                    child: child!,
                                  );
                                },
                              );
                              if (value == null || (value.hour == 0 && value.minute == 0)) {
                                return;
                              }
                              final duration = Duration(hours: value.hour, minutes: value.minute);
                              autoExitMinutes.value = duration.inMinutes;
                              AppSettingsController.instance
                                  .setRoomAutoExitDuration(autoExitMinutes.value);
                              setAutoExit();
                            },
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void openNaviteAPP() async {
    var naviteUrl = "";
    var webUrl = "";
    if (site.id == Constant.kBiliBili) {
      naviteUrl = "bilibili://live/${detail.value?.roomId}";
      webUrl = "https://live.bilibili.com/${detail.value?.roomId}";
    } else if (site.id == Constant.kDouyin) {
      var args = detail.value?.danmakuData as DouyinDanmakuArgs;
      naviteUrl = "snssdk1128://webcast_room?room_id=${args.roomId}";
      webUrl = "https://live.douyin.com/${args.webRid}";
    } else if (site.id == Constant.kHuya) {
      var args = detail.value?.danmakuData as HuyaDanmakuArgs;
      naviteUrl =
          "yykiwi://homepage/index.html?banneraction=https%3A%2F%2Fdiy-front.cdn.huya.com%2Fzt%2Ffrontpage%2Fcc%2Fupdate.html%3Fhyaction%3Dlive%26channelid%3D${args.subSid}%26subid%3D${args.subSid}%26liveuid%3D${args.subSid}%26screentype%3D1%26sourcetype%3D0%26fromapp%3Dhuya_wap%252Fclick%252Fopen_app_guide%26&fromapp=huya_wap/click/open_app_guide";
      webUrl = "https://www.huya.com/${detail.value?.roomId}";
    } else if (site.id == Constant.kDouyu) {
      naviteUrl =
          "douyulink://?type=90001&schemeUrl=douyuapp%3A%2F%2Froom%3FliveType%3D0%26rid%3D${detail.value?.roomId}";
      webUrl = "https://www.douyu.com/${detail.value?.roomId}";
    }
    try {
      await launchUrlString(naviteUrl, mode: LaunchMode.externalApplication);
    } catch (e) {
      Log.logPrint(e);
      SmartDialog.showToast("无法打开APP，将使用浏览器打开");
      await launchUrlString(webUrl, mode: LaunchMode.externalApplication);
    }
  }

  void resetRoom(Site site, String roomId) async {
    if (this.site == site && this.roomId == roomId) {
      return;
    }

    rxSite.value = site;
    rxRoomId.value = roomId;

    // 清除全部消息
    liveDanmaku.stop();
    messages.clear();
    superChats.clear();
    danmakuController?.clear();
    // 表情包是分房间下发的，换房间后上一个房间的合成位图没有复用价值
    DanmakuEmoticonRenderer.clearCache();

    // 重新设置LiveDanmaku
    liveDanmaku = site.liveSite.getDanmaku();
    rustDanmakuMask.reset();

    // 停止播放
    await player.stop();

    // 刷新信息
    loadData();
    HistoryService.instance.reset("${site.id}_$roomId");
  }

  void copyErrorDetail() {
    Utils.copyToClipboard('''直播平台：${rxSite.value.name}
房间号：${rxRoomId.value}
错误信息：
${error?.toString()}
----------------
${error?.stackTrace}''');
    SmartDialog.showToast("已复制错误信息");
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);

    if (state == AppLifecycleState.paused) {
      var height = MediaQuery.of(Get.context!).padding.top;
      Log.d("当前状态栏高度$height");
      Log.d("进入后台");
      //进入后台，关闭弹幕
      danmakuController?.clear();
      isBackground = true;
      _disableVideoInBackground();
    } else
    //返回前台
    if (state == AppLifecycleState.resumed) {
      // update();
      var height = MediaQuery.of(Get.context!).padding.top;
      Log.d("当前状态栏高度$height");
      Log.d("返回前台");
      danmakuController?.resume();
      isBackground = false;
      _restoreVideoFromBackground();
    }
  }

  /// 是否因进入后台而临时关闭了视频轨
  bool _videoDisabledByBackground = false;

  /// iOS 开启了后台音频，进入后台后 mpv 仍会持续解码并渲染画面。
  /// 后台画面不可见，临时关闭视频轨只保留音频，降低 CPU/GPU 占用与耗电。
  void _disableVideoInBackground() {
    if (!Platform.isIOS || !showVideoState.value || _videoDisabledByBackground) {
      return;
    }
    _videoDisabledByBackground = true;
    player.setVideoTrack(VideoTrack.no());
  }

  /// 返回前台时恢复视频轨（用户手动开启“仅音频”时不恢复）
  void _restoreVideoFromBackground() {
    if (!_videoDisabledByBackground) {
      return;
    }
    _videoDisabledByBackground = false;
    if (showVideoState.value) {
      player.setVideoTrack(VideoTrack.auto());
    }
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    scrollController.removeListener(scrollListener);
    autoExitTimer?.cancel();
    danmakuTimer?.cancel();
    HistoryService.instance.stop();

    liveDanmaku.stop();
    danmakuController = null;
    // 直接退出直播间不经过 resetRoom，这里补一次：表情是分房间下发的，
    // 留在静态缓存里的源图句柄与合成位图出房间后就没有复用价值了。
    DanmakuEmoticonRenderer.clearCache();
    rustDanmakuMask.dispose();
    _unregisterHotkey();
    super.onClose();
  }
}
