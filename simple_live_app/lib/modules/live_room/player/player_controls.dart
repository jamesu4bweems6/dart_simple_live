import 'dart:io';

import 'package:canvas_danmaku/canvas_danmaku.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/controller/app_settings_controller.dart';
import 'package:simple_live_app/app/sites.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/modules/live_room/live_room_controller.dart';
import 'package:simple_live_app/modules/settings/appstyle_settings/appstyle_setting_contorller.dart';
import 'package:simple_live_app/modules/settings/danmu_settings_page.dart';
import 'package:simple_live_app/services/follow_service.dart';
import 'package:simple_live_app/widgets/desktop_refresh_button.dart';
import 'package:simple_live_app/widgets/follow_user_item.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';
import 'package:window_manager/window_manager.dart';

Widget playerControls(
  VideoState videoState,
  LiveRoomController controller,
) {
  return Obx(() {
    if (controller.fullScreenState.value) {
      return buildFullControls(
        videoState,
        controller,
      );
    }
    return buildControls(
      videoState.context.orientation == Orientation.portrait,
      videoState,
      controller,
    );
  });
}

Widget buildDragToMoveArea({required Widget child}) {
  return (!Platform.isAndroid && !Platform.isIOS)
      ? DragToMoveArea(
          child: child,
        )
      : child;
}

/// Mounts HUD widgets ONLY while [visible] is true (unmounting after transition),
/// so live 60fps video playback has ZERO hidden PlatformViews (`UiKitView`) overhead.
Widget _buildHudVisibility({
  required bool visible,
  required Key contentKey,
  required Widget Function() builder,
  Offset hiddenOffset = Offset.zero,
}) {
  return IgnorePointer(
    ignoring: !visible,
    child: AnimatedSwitcher(
      duration: const Duration(milliseconds: 180),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        final Widget transitioned = hiddenOffset == Offset.zero
            ? ScaleTransition(
                scale: Tween<double>(begin: 0.94, end: 1.0).animate(animation),
                child: child,
              )
            : SlideTransition(
                position: Tween<Offset>(begin: hiddenOffset, end: Offset.zero).animate(animation),
                child: child,
              );
        return FadeTransition(opacity: animation, child: transitioned);
      },
      child: visible
          ? KeyedSubtree(
              key: contentKey,
              child: builder(),
            )
          : const SizedBox.shrink(key: ValueKey<String>('hud_hidden')),
    ),
  );
}

Widget _buildBufferingIndicator(VideoState videoState) {
  return Center(
    child: StreamBuilder<bool>(
      stream: videoState.widget.controller.player.stream.buffering,
      initialData: videoState.widget.controller.player.state.buffering,
      builder: (_, s) {
        if (!(s.data ?? false)) {
          return const SizedBox.shrink();
        }
        return Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.45),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.16),
              width: 0.6,
            ),
          ),
          child: Center(
            child: GlassPlatform.isIOS
                ? const CupertinoActivityIndicator(
                    radius: 12,
                    color: Colors.white,
                  )
                : const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      color: Colors.white,
                    ),
                  ),
          ),
        );
      },
    ),
  );
}

Widget _buildGestureTipOverlay(LiveRoomController controller) {
  return Positioned.fill(
    child: IgnorePointer(
      child: Center(
        child: Obx(
          () => _buildHudVisibility(
            visible: controller.showGestureTip.value,
            contentKey: const ValueKey<String>('gesture_tip'),
            builder: () {
              final text = controller.gestureTipText.value;
              final bool isBrightness = text.startsWith("亮度");
              final bool isVolume = text.startsWith("音量");
              return GlassSurface(
                style: GlassStyle.clear,
                isCapsule: true,
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (isBrightness || isVolume) ...[
                      Icon(
                        isBrightness ? Icons.brightness_6_rounded : Icons.volume_up_rounded,
                        color: Colors.white,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      text,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    ),
  );
}

Widget _buildHudIconButton({
  Key? key,
  required Widget icon,
  required VoidCallback onPressed,
  String? tooltip,
  double size = 36,
}) {
  Widget button = Material(
    type: MaterialType.transparency,
    child: InkWell(
      key: key,
      onTap: onPressed,
      borderRadius: AppStyle.radiusFull,
      splashColor: Colors.white.withValues(alpha: 0.16),
      highlightColor: Colors.white.withValues(alpha: 0.12),
      child: SizedBox(
        width: size,
        height: size,
        child: Center(child: icon),
      ),
    ),
  );
  if (tooltip != null && tooltip.isNotEmpty) {
    button = Tooltip(message: tooltip, child: button);
  }
  return button;
}

Widget _buildHudTextButton({
  required String text,
  required VoidCallback onPressed,
}) {
  return Material(
    type: MaterialType.transparency,
    child: InkWell(
      onTap: onPressed,
      borderRadius: AppStyle.radiusFull,
      splashColor: Colors.white.withValues(alpha: 0.16),
      highlightColor: Colors.white.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            height: 1.15,
          ),
        ),
      ),
    ),
  );
}

Widget _buildHudDivider() {
  return Container(
    width: 1,
    height: 14,
    margin: const EdgeInsets.symmetric(horizontal: 2),
    color: Colors.white.withValues(alpha: 0.22),
  );
}

Widget buildFullControls(
  VideoState videoState,
  LiveRoomController controller,
) {
  final padding = MediaQuery.paddingOf(videoState.context);
  final GlobalKey volumeButtonKey = GlobalKey();
  return buildDragToMoveArea(
    child: Stack(
      children: [
        const SizedBox.expand(),
        buildDanmuView(videoState, controller),
        _buildBufferingIndicator(videoState),
        Positioned.fill(
          child: GestureDetector(
            onTap: controller.onTap,
            onDoubleTapDown: controller.onDoubleTap,
            onLongPress: () {
              if (controller.lockControlsState.value) {
                return;
              }
              showFollowUser(controller);
            },
            onVerticalDragStart: controller.onVerticalDragStart,
            onVerticalDragUpdate: controller.onVerticalDragUpdate,
            onVerticalDragEnd: controller.onVerticalDragEnd,
            child: MouseRegion(
              onHover: (PointerHoverEvent event) {
                controller.onHover(event, videoState.context);
              },
              child: const SizedBox.expand(
                child: ColoredBox(color: Colors.transparent),
              ),
            ),
          ),
        ),

        // Top floating Liquid Glass HUD bar (unmounts when hidden)
        Positioned(
          left: padding.left + 14,
          right: padding.right + 14,
          top: padding.top + 12,
          child: Obx(() {
            final bool showTopBottom =
                controller.showControlsState.value && !controller.lockControlsState.value;
            return _buildHudVisibility(
              visible: showTopBottom,
              contentKey: const ValueKey<String>('full_top_hud'),
              hiddenOffset: const Offset(0, -0.35),
              builder: () => _buildFullTopBar(controller),
            );
          }),
        ),

        // Bottom floating Liquid Glass HUD bar (unmounts when hidden)
        Positioned(
          left: padding.left + 14,
          right: padding.right + 14,
          bottom: padding.bottom + 14,
          child: Obx(() {
            final bool showTopBottom =
                controller.showControlsState.value && !controller.lockControlsState.value;
            return _buildHudVisibility(
              visible: showTopBottom,
              contentKey: const ValueKey<String>('full_bottom_hud'),
              hiddenOffset: const Offset(0, 0.35),
              builder: () => _buildFullBottomBar(controller, volumeButtonKey),
            );
          }),
        ),

        // Right floating circular Liquid Glass lock button
        Positioned(
          top: 0,
          bottom: 0,
          right: padding.right + 14,
          child: Center(
            child: Obx(
              () => _buildHudVisibility(
                visible: controller.showControlsState.value,
                contentKey: const ValueKey<String>('right_lock_hud'),
                hiddenOffset: const Offset(0.4, 0),
                builder: () => buildLockButton(controller),
              ),
            ),
          ),
        ),

        // Left floating circular Liquid Glass lock button (fixed padding.left!)
        Positioned(
          top: 0,
          bottom: 0,
          left: padding.left + 14,
          child: Center(
            child: Obx(
              () => _buildHudVisibility(
                visible: controller.showControlsState.value,
                contentKey: const ValueKey<String>('left_lock_hud'),
                hiddenOffset: const Offset(-0.4, 0),
                builder: () => buildLockButton(controller),
              ),
            ),
          ),
        ),

        // Floating gesture tip pill (unmounts when hidden)
        _buildGestureTipOverlay(controller),
      ],
    ),
  );
}

Widget _buildFullTopBar(LiveRoomController controller) {
  return LayoutBuilder(
    builder: (context, constraints) {
      final bool isCompact = constraints.maxWidth < 400;
      return Row(
        children: [
          GlassButton(
            variant: GlassButtonVariant.clear,
            sfSymbol: 'chevron.left',
            icon: Icons.arrow_back_ios_new_rounded,
            size: 40,
            iconSize: 18,
            tooltip: "退出全屏",
            onPressed: () {
              if (controller.smallWindowState.value) {
                controller.exitSmallWindow();
              } else {
                controller.exitFull();
              }
            },
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: GlassSurface(
                style: GlassStyle.clear,
                isCapsule: true,
                height: 40,
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Center(
                  widthFactor: 1,
                  child: Obx(() {
                    final title = controller.detail.value?.title ?? "";
                    final userName = controller.detail.value?.userName ?? "";
                    final displayTitle = (title.isNotEmpty && userName.isNotEmpty)
                        ? "$title · $userName"
                        : (title.isNotEmpty
                            ? title
                            : (userName.isNotEmpty ? userName : "直播间"));
                    return Text(
                      displayTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14.5,
                        fontWeight: FontWeight.w600,
                        height: 1.2,
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          GlassSurface(
            style: GlassStyle.clear,
            isCapsule: true,
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!isCompact) ...[
                  _buildHudIconButton(
                    tooltip: "截图",
                    onPressed: () {
                      controller.resetHideControlsTimer();
                      controller.saveScreenshot();
                    },
                    icon: const Icon(
                      Icons.camera_alt_outlined,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  _buildHudIconButton(
                    tooltip: "醒目留言",
                    onPressed: () {
                      controller.resetHideControlsTimer();
                      controller.showSuperChatSheet();
                    },
                    icon: const Icon(
                      RemixIcons.discuss_line,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                  _buildHudIconButton(
                    tooltip: "关注列表",
                    onPressed: () {
                      controller.resetHideControlsTimer();
                      showFollowUser(controller);
                    },
                    icon: const Icon(
                      Remix.play_list_2_line,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ],
                if (Platform.isAndroid)
                  _buildHudIconButton(
                    tooltip: "小窗播放",
                    onPressed: () {
                      controller.enablePIP();
                    },
                    icon: const Icon(
                      Icons.picture_in_picture_alt_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                _buildHudIconButton(
                  tooltip: "画面设置",
                  onPressed: () {
                    controller.resetHideControlsTimer();
                    showPlayerSettings(controller);
                  },
                  icon: const Icon(
                    Icons.more_horiz_rounded,
                    color: Colors.white,
                    size: 21,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

Widget _buildFullBottomBar(
  LiveRoomController controller,
  GlobalKey volumeButtonKey,
) {
  return LayoutBuilder(
    builder: (context, constraints) {
      final bool isCompact = constraints.maxWidth < 400;
      return Row(
        children: [
          GlassSurface(
            style: GlassStyle.clear,
            isCapsule: true,
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 5),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildHudIconButton(
                  tooltip: "刷新",
                  onPressed: () {
                    controller.resetHideControlsTimer();
                    controller.refreshRoom();
                  },
                  icon: const Icon(
                    Remix.refresh_line,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                Obx(
                  () => _buildHudIconButton(
                    tooltip: controller.showDanmakuState.value ? "关闭弹幕" : "开启弹幕",
                    onPressed: () {
                      controller.resetHideControlsTimer();
                      controller.showDanmakuState.value = !controller.showDanmakuState.value;
                    },
                    icon: ImageIcon(
                      AssetImage(
                        controller.showDanmakuState.value
                            ? 'assets/icons/icon_danmaku_close.png'
                            : 'assets/icons/icon_danmaku_open.png',
                      ),
                      size: 22,
                      color: Colors.white,
                    ),
                  ),
                ),
                if (!isCompact)
                  _buildHudIconButton(
                    tooltip: "弹幕设置",
                    onPressed: () {
                      controller.resetHideControlsTimer();
                      showDanmakuSettings(controller);
                    },
                    icon: const ImageIcon(
                      AssetImage('assets/icons/icon_danmaku_setting.png'),
                      size: 22,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
          const Spacer(),
          GlassSurface(
            style: GlassStyle.clear,
            isCapsule: true,
            height: 42,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!Platform.isAndroid && !Platform.isIOS)
                  _buildHudIconButton(
                    key: volumeButtonKey,
                    tooltip: "音量",
                    onPressed: () {
                      controller.resetHideControlsTimer();
                      controller.showVolumeSlider(volumeButtonKey.currentContext!);
                    },
                    icon: const Icon(
                      Icons.volume_up_rounded,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                if (!isCompact) ...[
                  Obx(() {
                    final q = controller.currentQualityInfo.value;
                    if (q.isEmpty) return const SizedBox.shrink();
                    return _buildHudTextButton(
                      text: q,
                      onPressed: () {
                        controller.resetHideControlsTimer();
                        showQualitesInfo(controller);
                      },
                    );
                  }),
                  Obx(() {
                    final line = controller.currentLineInfo.value;
                    if (line.isEmpty) return const SizedBox.shrink();
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (controller.currentQualityInfo.value.isNotEmpty) _buildHudDivider(),
                        _buildHudTextButton(
                          text: line,
                          onPressed: () {
                            controller.resetHideControlsTimer();
                            showLinesInfo(controller);
                          },
                        ),
                      ],
                    );
                  }),
                ],
                Obx(
                  () => controller.smallWindowState.value
                      ? _buildHudIconButton(
                          tooltip: "全屏",
                          onPressed: controller.enterFullScreen,
                          icon: const Icon(
                            Remix.fullscreen_line,
                            color: Colors.white,
                            size: 20,
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
                if (!isCompact) _buildHudDivider(),
                _buildHudIconButton(
                  tooltip: controller.smallWindowState.value ? "退出小窗" : "退出全屏",
                  onPressed: () {
                    if (controller.smallWindowState.value) {
                      controller.exitSmallWindow();
                    } else {
                      controller.exitFull();
                    }
                  },
                  icon: const Icon(
                    Remix.fullscreen_exit_fill,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
}

Widget buildLockButton(LiveRoomController controller) {
  return Obx(() {
    final locked = controller.lockControlsState.value;
    return GlassButton(
      variant: GlassButtonVariant.clear,
      sfSymbol: locked ? 'lock.fill' : 'lock.open.fill',
      icon: locked ? Icons.lock_rounded : Icons.lock_open_rounded,
      size: 42,
      iconSize: 19,
      tooltip: locked ? "解锁屏幕" : "锁定屏幕",
      onPressed: controller.setLockState,
    );
  });
}

Widget buildControls(
  bool isPortrait,
  VideoState videoState,
  LiveRoomController controller,
) {
  final GlobalKey volumeButtonKey = GlobalKey();
  return Stack(
    children: [
      const SizedBox.expand(),
      buildDanmuView(videoState, controller),
      _buildBufferingIndicator(videoState),
      Positioned.fill(
        child: GestureDetector(
          onTap: controller.onTap,
          onDoubleTapDown: controller.onDoubleTap,
          onVerticalDragStart: controller.onVerticalDragStart,
          onVerticalDragUpdate: controller.onVerticalDragUpdate,
          onVerticalDragEnd: controller.onVerticalDragEnd,
          child: MouseRegion(
            onHover: (PointerHoverEvent event) {
              controller.onHover(event, videoState.context);
            },
            child: const SizedBox.expand(
              child: ColoredBox(color: Colors.transparent),
            ),
          ),
        ),
      ),

      // Inline floating Liquid Glass bottom HUD (unmounts when hidden)
      Positioned(
        left: 10,
        right: 10,
        bottom: 10,
        child: Obx(
          () => _buildHudVisibility(
            visible: controller.showControlsState.value,
            contentKey: const ValueKey<String>('inline_bottom_hud'),
            hiddenOffset: const Offset(0, 0.35),
            builder: () => _buildInlineBottomBar(
              isPortrait,
              controller,
              volumeButtonKey,
            ),
          ),
        ),
      ),

      // Floating gesture tip pill (unmounts when hidden)
      _buildGestureTipOverlay(controller),
    ],
  );
}

Widget _buildInlineBottomBar(
  bool isPortrait,
  LiveRoomController controller,
  GlobalKey volumeButtonKey,
) {
  final bool isDesktop = !Platform.isAndroid && !Platform.isIOS;
  final bool compactRight = isPortrait && !isDesktop;

  return Row(
    children: [
      GlassSurface(
        style: GlassStyle.clear,
        isCapsule: true,
        height: 40,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHudIconButton(
              tooltip: "刷新",
              onPressed: () {
                controller.resetHideControlsTimer();
                controller.refreshRoom();
              },
              icon: const Icon(
                Remix.refresh_line,
                color: Colors.white,
                size: 19,
              ),
            ),
            Obx(
              () => _buildHudIconButton(
                tooltip: controller.showDanmakuState.value ? "关闭弹幕" : "开启弹幕",
                onPressed: () {
                  controller.resetHideControlsTimer();
                  controller.showDanmakuState.value = !controller.showDanmakuState.value;
                },
                icon: ImageIcon(
                  AssetImage(
                    controller.showDanmakuState.value
                        ? 'assets/icons/icon_danmaku_close.png'
                        : 'assets/icons/icon_danmaku_open.png',
                  ),
                  size: 21,
                  color: Colors.white,
                ),
              ),
            ),
            Obx(
              () => _buildHudIconButton(
                tooltip: controller.showVideoState.value ? "关闭画面" : "开启画面",
                onPressed: () {
                  controller.resetHideControlsTimer();
                  controller.setVideoState();
                },
                icon: Icon(
                  controller.showVideoState.value ? RemixIcons.video_on_line : Remix.video_off_line,
                  size: 19,
                  color: Colors.white,
                ),
              ),
            ),
            _buildHudIconButton(
              tooltip: "弹幕设置",
              onPressed: () {
                controller.resetHideControlsTimer();
                controller.showDanmuSettingsSheet();
              },
              icon: const ImageIcon(
                AssetImage('assets/icons/icon_danmaku_setting.png'),
                size: 21,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
      const Spacer(),
      if (compactRight)
        GlassButton(
          variant: GlassButtonVariant.clear,
          sfSymbol: 'arrow.up.left.and.arrow.down.right',
          icon: Remix.fullscreen_line,
          size: 40,
          iconSize: 18,
          tooltip: "全屏",
          onPressed: controller.enterFullScreen,
        )
      else
        GlassSurface(
          style: GlassStyle.clear,
          isCapsule: true,
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (isDesktop)
                _buildHudIconButton(
                  key: volumeButtonKey,
                  tooltip: "音量",
                  onPressed: () {
                    controller.resetHideControlsTimer();
                    controller.showVolumeSlider(volumeButtonKey.currentContext!);
                  },
                  icon: const Icon(
                    Icons.volume_up_rounded,
                    size: 19,
                    color: Colors.white,
                  ),
                ),
              if (!isPortrait) ...[
                Obx(() {
                  final q = controller.currentQualityInfo.value;
                  if (q.isEmpty) return const SizedBox.shrink();
                  return _buildHudTextButton(
                    text: q,
                    onPressed: () {
                      controller.resetHideControlsTimer();
                      controller.showQualitySheet();
                    },
                  );
                }),
                Obx(() {
                  final line = controller.currentLineInfo.value;
                  if (line.isEmpty) return const SizedBox.shrink();
                  return Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (controller.currentQualityInfo.value.isNotEmpty) _buildHudDivider(),
                      _buildHudTextButton(
                        text: line,
                        onPressed: () {
                          controller.resetHideControlsTimer();
                          controller.showPlayUrlsSheet();
                        },
                      ),
                    ],
                  );
                }),
              ],
              if (isDesktop)
                _buildHudIconButton(
                  tooltip: "小窗播放",
                  onPressed: controller.enterSmallWindow,
                  icon: const Icon(
                    Icons.picture_in_picture_alt_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
              _buildHudIconButton(
                tooltip: "全屏",
                onPressed: controller.enterFullScreen,
                icon: const Icon(
                  Remix.fullscreen_line,
                  color: Colors.white,
                  size: 19,
                ),
              ),
            ],
          ),
        ),
    ],
  );
}

Widget buildDanmuView(VideoState videoState, LiveRoomController controller) {
  final padding = MediaQuery.paddingOf(videoState.context);
  // completed: resizeDanmakuFontSize if clamped is true
  // danmakuFontResize is temp
  final reSize = AppSettingsController.instance.danmakuFontClamped.value
      ? AppSettingsController.instance.danmakuFontResize
      : AppSettingsController.instance.danmuSize.value;
  controller.danmakuView ??= DanmakuScreen(
    createdController: controller.initDanmakuController,
    option: DanmakuOption(
      fontSize: reSize,
      area: AppSettingsController.instance.danmuArea.value,
      duration: AppSettingsController.instance.danmuSpeed.value,
      opacity: AppSettingsController.instance.danmuOpacity.value,
      strokeWidth: AppSettingsController.instance.danmuStrokeWidth.value,
      fontWeight: AppSettingsController.instance.danmuFontWeight.value,
      fontFamily: AppStyleSettingController.instance.curFontName.value,
    ),
  );
  return Positioned.fill(
    top: padding.top,
    bottom: padding.bottom,
    child: Obx(
      () => Offstage(
        offstage: !controller.showDanmakuState.value,
        child: Padding(
          padding: controller.fullScreenState.value
              ? EdgeInsets.only(
                  top: AppSettingsController.instance.danmuTopMargin.value,
                  bottom: AppSettingsController.instance.danmuBottomMargin.value,
                )
              : EdgeInsets.zero,
          child: controller.danmakuView!,
        ),
      ),
    ),
  );
}

Widget _buildSelectableDrawerOption({
  required BuildContext context,
  required String title,
  required bool selected,
  required VoidCallback onTap,
  Widget? badge,
  Widget? trailingExtra,
}) {
  final colorScheme = Theme.of(context).colorScheme;
  return Material(
    color: selected ? colorScheme.primary.withValues(alpha: 0.14) : Colors.transparent,
    borderRadius: AppStyle.radius12,
    child: InkWell(
      borderRadius: AppStyle.radius12,
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 46),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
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
                  size: 19,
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

Widget _buildStreamProtocolBadge(BuildContext context, bool isFlv, {required bool selected}) {
  final colorScheme = Theme.of(context).colorScheme;
  final Color fg = selected ? colorScheme.primary : colorScheme.onSurfaceVariant;
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      color: (selected ? colorScheme.primary : colorScheme.onSurfaceVariant).withValues(alpha: 0.12),
      borderRadius: AppStyle.radiusFull,
    ),
    child: Text(
      isFlv ? "FLV" : "HLS",
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: fg,
        height: 1.2,
      ),
    ),
  );
}

void showLinesInfo(LiveRoomController controller) {
  if (controller.isVertical.value) {
    controller.showPlayUrlsSheet();
    return;
  }
  Utils.showRightDialog(
    title: "切换线路",
    useSystem: true,
    child: Obx(
      () {
        final activeIndex = controller.currentLineIndex;
        final lineInfo = controller.currentLineInfo.value;
        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 6),
          itemCount: controller.playUrls.length,
          separatorBuilder: (_, __) => const SizedBox(height: 4),
          itemBuilder: (context, i) {
            final selected = activeIndex == i || lineInfo == "线路${i + 1}";
            final isFlv = controller.playUrls[i].contains(".flv");
            return _buildSelectableDrawerOption(
              context: context,
              title: "线路${i + 1}",
              selected: selected,
              badge: _buildStreamProtocolBadge(context, isFlv, selected: selected),
              onTap: () {
                Utils.hideRightDialog();
                controller.changePlayLine(i);
              },
            );
          },
        );
      },
    ),
  );
}

void showQualitesInfo(LiveRoomController controller) {
  if (controller.isVertical.value) {
    controller.showQualitySheet();
    return;
  }
  Utils.showRightDialog(
    title: "切换清晰度",
    useSystem: true,
    child: Obx(
      () {
        final activeIndex = controller.currentQuality;
        final activeInfo = controller.currentQualityInfo.value;
        return ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 6),
          itemCount: controller.qualities.length,
          separatorBuilder: (_, __) => const SizedBox(height: 4),
          itemBuilder: (context, i) {
            final item = controller.qualities[i];
            final selected = activeIndex == i || (activeIndex < 0 && activeInfo == item.quality);
            return _buildSelectableDrawerOption(
              context: context,
              title: item.quality,
              selected: selected,
              onTap: () {
                Utils.hideRightDialog();
                controller.currentQuality = i;
                controller.getPlayUrl();
              },
            );
          },
        );
      },
    ),
  );
}

void showDanmakuSettings(LiveRoomController controller) {
  if (controller.isVertical.value) {
    controller.showDanmuSettingsSheet();
    return;
  }
  Utils.showRightDialog(
    title: "弹幕设置",
    width: 400,
    useSystem: true,
    child: ListView(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 16),
      children: [
        DanmuSettingsView(
          danmakuController: controller.danmakuController,
        ),
      ],
    ),
  );
}

void showPlayerSettings(LiveRoomController controller) {
  if (controller.isVertical.value) {
    controller.showPlayerSettingsSheet();
    return;
  }
  Utils.showRightDialog(
    title: "画面设置",
    width: 320,
    useSystem: true,
    child: Builder(
      builder: (context) => Obx(() {
        final currentMode = AppSettingsController.instance.scaleMode.value;
        final aspectText =
            "自定义（${AppSettingsController.instance.aspectWidth.value}:${AppSettingsController.instance.aspectHeight.value}）";
        final options = <(int, String)>[
          (0, "适应"),
          (1, "拉伸"),
          (2, "铺满"),
          (3, "16:9"),
          (4, "4:3"),
          (5, aspectText),
        ];

        return ListView(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 16),
          children: [
            AppStyle.sectionHeader(context, "画面尺寸", isFirst: true),
            SettingsCard(
              padding: const EdgeInsets.all(6),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int idx = 0; idx < options.length; idx++) ...[
                    if (idx > 0) const SizedBox(height: 2),
                    _buildSelectableDrawerOption(
                      context: context,
                      title: options[idx].$2,
                      selected: currentMode == options[idx].$1,
                      trailingExtra: options[idx].$1 == 5
                          ? InkWell(
                              borderRadius: AppStyle.radiusFull,
                              onTap: () {
                                Utils.hideRightDialog();
                                controller.showAspectRatioSheet();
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
                        AppSettingsController.instance.setScaleMode(options[idx].$1);
                        controller.updateScaleMode();
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      }),
    ),
  );
}

void showFollowUser(LiveRoomController controller) {
  if (controller.isVertical.value) {
    controller.showFollowUserSheet();
    return;
  }

  Utils.showRightDialog(
    title: "关注列表",
    width: 380,
    useSystem: true,
    child: Obx(
      () {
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
                          height: 260,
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
                            playing:
                                controller.rxSite.value.id == item.siteId && controller.rxRoomId.value == item.roomId,
                            onTap: () {
                              Utils.hideRightDialog();
                              controller.resetRoom(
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
                right: 8,
                bottom: 8,
                child: Obx(
                  () => DesktopRefreshButton(
                    refreshing: FollowService.instance.updating.value,
                    onPressed: FollowService.instance.loadData,
                  ),
                ),
              ),
          ],
        );
      },
    ),
  );
}
