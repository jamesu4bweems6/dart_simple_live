import 'dart:io';
import 'dart:math' as math;

import 'package:floating/floating.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:media_kit_video/media_kit_video.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/controller/app_settings_controller.dart';
import 'package:simple_live_app/app/sites.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/modules/live_room/danmaku/chat_emoticon_span.dart';
import 'package:simple_live_app/modules/live_room/live_room_controller.dart';
import 'package:simple_live_app/modules/live_room/player/player_controls.dart';
import 'package:simple_live_app/services/follow_service.dart';
import 'package:simple_live_app/widgets/context_menu.dart';
import 'package:simple_live_app/widgets/desktop_refresh_button.dart';
import 'package:simple_live_app/widgets/follow_user_item.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/keep_alive_wrapper.dart';
import 'package:simple_live_app/widgets/net_image.dart';
import 'package:simple_live_app/widgets/settings/settings_action.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';
import 'package:simple_live_app/widgets/settings/settings_number.dart';
import 'package:simple_live_app/widgets/settings/settings_switch.dart';
import 'package:simple_live_app/widgets/superchat_card.dart';
import 'package:simple_live_core/simple_live_core.dart';

class LiveRoomPage extends GetView<LiveRoomController> {
  const LiveRoomPage({super.key});

  @override
  Widget build(BuildContext context) {
    final page = Obx(
      () {
        if (controller.loadError.value) {
          return _buildLoadErrorPage(context);
        }
        if (controller.fullScreenState.value) {
          return PopScope(
            canPop: false,
            onPopInvokedWithResult: (e, r) {
              controller.exitFull();
            },
            child: Scaffold(
              backgroundColor: Colors.black,
              body: buildMediaPlayer(),
            ),
          );
        } else {
          return buildPageUI();
        }
      },
    );
    if (!Platform.isAndroid) {
      return page;
    }
    return PiPSwitcher(
      floating: controller.pip,
      childWhenDisabled: page,
      childWhenEnabled: buildMediaPlayer(),
    );
  }

  Widget _buildLoadErrorPage(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.useNativeGlass,
      appBar: const GlassHeaderBar(
        titleText: "直播间加载失败",
      ),
      body: Padding(
        padding: EdgeInsets.fromLTRB(
          24,
          GlassPlatform.useNativeGlass ? GlassHeaderBar.topContentInset(context) : 24,
          24,
          24,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                LottieBuilder.asset(
                  'assets/lotties/error.json',
                  height: 136,
                  repeat: false,
                ),
                AppStyle.vGap8,
                Text(
                  "直播间加载失败",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                AppStyle.vGap8,
                Text(
                  controller.error?.toString() ?? "未知错误",
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                ),
                AppStyle.vGap4,
                Text(
                  "${controller.rxSite.value.name} · ${controller.rxRoomId.value}",
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.78),
                      ),
                ),
                AppStyle.vGap20,
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: [
                    GlassButton(
                      variant: GlassButtonVariant.regular,
                      sfSymbol: 'doc.on.doc',
                      icon: Remix.file_copy_line,
                      label: "复制信息",
                      size: 40,
                      iconSize: 16,
                      onPressed: controller.copyErrorDetail,
                    ),
                    GlassButton(
                      variant: GlassButtonVariant.prominent,
                      sfSymbol: 'arrow.clockwise',
                      icon: Remix.refresh_line,
                      label: "重新加载",
                      size: 40,
                      iconSize: 16,
                      onPressed: controller.refreshRoom,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildPageUI() {
    return OrientationBuilder(
      builder: (context, orientation) {
        return Obx(
          () => Scaffold(
            appBar: controller.showMessagePanel.value
                ? GlassHeaderBar(
                    title: Obx(
                      () => Text(
                        controller.detail.value?.title ?? "直播间",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              letterSpacing: -0.2,
                            ),
                      ),
                    ),
                    actions: buildAppbarActions(context),
                  )
                : null,
            body: orientation == Orientation.portrait ? buildPhoneUI(context) : buildTabletUI(context),
          ),
        );
      },
    );
  }

  Widget buildPhoneUI(BuildContext context) {
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 16 / 9,
          child: buildMediaPlayer(),
        ),
        buildUserProfile(context),
        buildMessageArea(context),
        buildBottomActions(context),
      ],
    );
  }

  Widget buildTabletUI(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    const double panelWidth = 328;

    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: ColoredBox(
                  color: Colors.black,
                  child: buildMediaPlayer(),
                ),
              ),
              Obx(
                () => TweenAnimationBuilder<double>(
                  tween: Tween<double>(
                    end: controller.showMessagePanel.value ? panelWidth : 0,
                  ),
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.fastOutSlowIn,
                  builder: (context, width, child) {
                    if (width <= 0.5) {
                      return const SizedBox.shrink();
                    }
                    return SizedBox(
                      width: width,
                      child: child,
                    );
                  },
                  child: OverflowBox(
                    alignment: Alignment.centerLeft,
                    minWidth: panelWidth,
                    maxWidth: panelWidth,
                    child: Container(
                      width: panelWidth,
                      decoration: BoxDecoration(
                        color: theme.scaffoldBackgroundColor,
                        border: Border(
                          left: BorderSide(
                            color: theme.dividerColor,
                            width: 0.6,
                          ),
                        ),
                      ),
                      child: Column(
                        children: [
                          buildUserProfile(context, compact: true),
                          buildMessageArea(context),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Obx(
          () => AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: (controller.showControlsState.value || controller.showMessagePanel.value)
                ? Container(
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      border: Border(
                        top: BorderSide(
                          color: theme.dividerColor,
                          width: 0.6,
                        ),
                      ),
                    ),
                    padding: EdgeInsets.fromLTRB(
                      12,
                      6,
                      12,
                      math.max(bottomInset, 6),
                    ),
                    child: Row(
                      children: [
                        _buildDockActionButton(
                          context: context,
                          icon: Remix.refresh_line,
                          label: "刷新",
                          onPressed: controller.refreshRoom,
                        ),
                        const SizedBox(width: 4),
                        Obx(
                          () => _buildDockActionButton(
                            context: context,
                            icon: controller.followed.value ? Remix.heart_fill : Remix.heart_line,
                            label: controller.followed.value ? "已关注" : "关注",
                            accentColor: controller.followed.value ? colorScheme.primary : null,
                            onPressed: controller.followed.value
                                ? controller.removeFollowUser
                                : controller.followUser,
                          ),
                        ),
                        const Spacer(),
                        _buildDockActionButton(
                          context: context,
                          icon: Remix.share_line,
                          label: "分享",
                          onPressed: controller.share,
                        ),
                        const SizedBox(width: 4),
                        (Platform.isWindows || Platform.isLinux)
                            ? _buildDockActionButton(
                                context: context,
                                icon: Remix.chrome_fill,
                                label: "浏览器打开",
                                onPressed: controller.visitWebLive,
                              )
                            : _buildDockActionButton(
                                context: context,
                                icon: Remix.file_copy_line,
                                label: "复制链接",
                                onPressed: controller.copyUrl,
                              ),
                        const SizedBox(width: 6),
                        Obx(
                          () => GlassButton(
                            sfSymbol: controller.showMessagePanel.value ? 'sidebar.right' : 'sidebar.left',
                            icon: controller.showMessagePanel.value
                                ? Icons.chevron_right_rounded
                                : Icons.chevron_left_rounded,
                            size: 36,
                            iconSize: 18,
                            tooltip: controller.showMessagePanel.value ? "收起侧栏" : "展开侧栏",
                            onPressed: controller.setShowMessagePanel,
                          ),
                        ),
                      ],
                    ),
                  )
                : const SizedBox(width: double.infinity, height: 0),
          ),
        ),
      ],
    );
  }

  Widget _buildDockActionButton({
    required BuildContext context,
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    Color? accentColor,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    final fg = accentColor ?? colorScheme.onSurface;
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onPressed,
        borderRadius: AppStyle.radiusFull,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 17, color: fg),
              const SizedBox(width: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildMediaPlayer() {
    var boxFit = BoxFit.contain;
    double? aspectRatio;
    if (AppSettingsController.instance.scaleMode.value == 0) {
      boxFit = BoxFit.contain;
    } else if (AppSettingsController.instance.scaleMode.value == 1) {
      boxFit = BoxFit.fill;
    } else if (AppSettingsController.instance.scaleMode.value == 2) {
      boxFit = BoxFit.cover;
    } else if (AppSettingsController.instance.scaleMode.value == 3) {
      boxFit = BoxFit.contain;
      aspectRatio = 16 / 9;
    } else if (AppSettingsController.instance.scaleMode.value == 4) {
      boxFit = BoxFit.contain;
      aspectRatio = 4 / 3;
    } else if (AppSettingsController.instance.scaleMode.value == 5) {
      boxFit = BoxFit.contain;
      double aspectByUser = AppSettingsController.instance.aspectByUser.value;
      aspectRatio = aspectByUser;
    }
    return Stack(
      children: [
        Video(
          key: controller.globalPlayerKey,
          controller: controller.videoController,
          pauseUponEnteringBackgroundMode: AppSettingsController.instance.playerAutoPause.value,
          resumeUponEnteringForegroundMode: AppSettingsController.instance.playerAutoPause.value,
          controls: (state) {
            return playerControls(state, controller);
          },
          aspectRatio: aspectRatio,
          fit: boxFit,
          // 自己实现
          wakelock: false,
        ),
        Obx(() {
          if (controller.liveStatus.value) {
            return const SizedBox.shrink();
          }
          return const Center(
            child: IgnorePointer(
              child: GlassBadge(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Remix.live_line, size: 15, color: Colors.white70),
                    SizedBox(width: 6),
                    Text(
                      "主播暂未开播",
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget buildUserProfile(BuildContext context, {bool compact = false}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final double avatarSize = compact ? 42 : 46;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        border: Border(
          bottom: BorderSide(
            color: theme.dividerColor,
            width: 0.6,
          ),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 14,
        vertical: compact ? 10 : 12,
      ),
      child: Obx(() {
        final detail = controller.detail.value;
        final isLive = controller.liveStatus.value;
        final isFollowed = controller.followed.value;
        final onlineCount =
            controller.online.value > 0 ? controller.online.value : (detail?.online ?? 0);
        final roomTitle = detail?.title.isNotEmpty == true
            ? detail!.title
            : (detail?.userName ?? "加载中...");
        final streamerName = detail?.userName ?? "";
        final metaStyle = theme.textTheme.bodySmall?.copyWith(
              fontSize: 12,
              color: colorScheme.onSurfaceVariant,
              height: 1.25,
            ) ??
            TextStyle(fontSize: 12, color: colorScheme.onSurfaceVariant);

        return Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  padding: const EdgeInsets.all(1.5),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isLive
                          ? const Color(0xFF22C55E).withValues(alpha: 0.85)
                          : AppStyle.groupedCardBorderColor(context),
                      width: isLive ? 1.8 : 1.0,
                    ),
                  ),
                  child: NetImage(
                    detail?.userAvatar ?? "",
                    width: avatarSize,
                    height: avatarSize,
                    borderRadius: avatarSize / 2,
                  ),
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: isLive ? const Color(0xFF22C55E) : colorScheme.outlineVariant,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.cardColor,
                        width: 2,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    roomTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontSize: compact ? 14 : 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.15,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (streamerName.isNotEmpty) ...[
                        Flexible(
                          child: Text(
                            streamerName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: metaStyle.copyWith(fontWeight: FontWeight.w500),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Text("·", style: metaStyle),
                        ),
                      ],
                      ClipRRect(
                        borderRadius: BorderRadius.circular(3),
                        child: Image.asset(
                          controller.site.logo,
                          width: 14,
                          height: 14,
                        ),
                      ),
                      if (!compact) ...[
                        const SizedBox(width: 4),
                        Text(controller.site.name, style: metaStyle),
                      ],
                      const SizedBox(width: 8),
                      const Icon(
                        Remix.fire_fill,
                        size: 13.5,
                        color: Colors.orange,
                      ),
                      const SizedBox(width: 2),
                      Text(
                        Utils.onlineToString(onlineCount),
                        style: metaStyle.copyWith(
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            GlassButton(
              variant: isFollowed ? GlassButtonVariant.regular : GlassButtonVariant.prominent,
              sfSymbol: isFollowed ? 'heart.fill' : 'heart',
              icon: isFollowed ? Remix.heart_fill : Remix.heart_line,
              label: compact ? null : (isFollowed ? "已关注" : "关注"),
              tintColor: isFollowed ? null : colorScheme.primary,
              foregroundColor: isFollowed ? colorScheme.primary : null,
              size: 36,
              iconSize: 16,
              tooltip: isFollowed ? "取消关注" : "关注",
              onPressed: isFollowed ? controller.removeFollowUser : controller.followUser,
            ),
          ],
        );
      }),
    );
  }

  Widget buildBottomActions(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      color: theme.scaffoldBackgroundColor,
      padding: EdgeInsets.fromLTRB(
        14,
        8,
        14,
        math.max(bottomInset, 10),
      ),
      child: GlassSurface(
        style: GlassStyle.regular,
        isCapsule: true,
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        child: Row(
          children: [
            Expanded(
              child: Obx(
                () => _buildPortraitDockItem(
                  context: context,
                  icon: controller.followed.value ? Remix.heart_fill : Remix.heart_line,
                  label: controller.followed.value ? "已关注" : "关注",
                  color: controller.followed.value ? colorScheme.primary : colorScheme.onSurface,
                  onTap: controller.followed.value
                      ? controller.removeFollowUser
                      : controller.followUser,
                ),
              ),
            ),
            Container(
              width: 0.6,
              height: 18,
              color: theme.dividerColor,
            ),
            Expanded(
              child: _buildPortraitDockItem(
                context: context,
                icon: Remix.refresh_line,
                label: "刷新",
                color: colorScheme.onSurface,
                onTap: controller.refreshRoom,
              ),
            ),
            Container(
              width: 0.6,
              height: 18,
              color: theme.dividerColor,
            ),
            Expanded(
              child: _buildPortraitDockItem(
                context: context,
                icon: Remix.share_line,
                label: "分享",
                color: colorScheme.onSurface,
                onTap: controller.share,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPortraitDockItem({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppStyle.radiusFull,
        child: SizedBox(
          height: 40,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildMessageArea(BuildContext context) {
    return Expanded(
      child: _LiveRoomTabArea(
        controller: controller,
        chatBuilder: (ctx) => _buildChatTab(ctx),
        superChatBuilder: (ctx) => buildSuperChats(ctx),
        followBuilder: (ctx) => buildFollowList(ctx),
        settingsBuilder: (ctx) => buildSettings(ctx),
      ),
    );
  }

  Widget _buildChatTab(BuildContext context) {
    return Obx(
      () => Stack(
        children: [
          ListView.separated(
            controller: controller.scrollController,
            separatorBuilder: (_, i) => Obx(
              () => SizedBox(
                // *2与原来的EdgeInsets.symmetric(vertical: )做兼容
                height: AppSettingsController.instance.chatTextGap.value * 2,
              ),
            ),
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
            itemCount: controller.messages.length,
            itemBuilder: (context, i) {
              final item = controller.messages[i];
              return buildMessageItem(item, context);
            },
          ),
          Positioned(
            right: 14,
            bottom: 14,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: controller.disableAutoScroll.value
                  ? KeyedSubtree(
                      key: const ValueKey<String>('scroll_latest_pill'),
                      child: GlassButton(
                        variant: GlassButtonVariant.prominent,
                        sfSymbol: 'chevron.down',
                        icon: Icons.keyboard_arrow_down_rounded,
                        label: "最新",
                        size: 36,
                        iconSize: 15,
                        onPressed: () {
                          controller.disableAutoScroll.value = false;
                          controller.chatScrollToBottom();
                        },
                      ),
                    )
                  : const SizedBox.shrink(key: ValueKey<String>('scroll_latest_hidden')),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildMessageItem(LiveMessage message, BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    if (message.userName == "LiveSysMessage") {
      return Obx(
        () => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 3, right: 6),
                child: Icon(
                  Remix.information_line,
                  size: 13.5,
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                ),
              ),
              Expanded(
                child: SelectableText(
                  message.message,
                  style: TextStyle(
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.8),
                    fontSize: math.max(11.5, AppSettingsController.instance.chatTextSize.value - 1),
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final userNameColor = colorScheme.primary.withValues(alpha: isDark ? 0.9 : 0.86);
    final bodyColor = colorScheme.onSurface;
    final bubbleColor = isDark
        ? colorScheme.surfaceContainerHigh.withValues(alpha: 0.88)
        : colorScheme.surfaceContainerHighest.withValues(alpha: 0.58);

    return Obx(() {
      final fontSize = AppSettingsController.instance.chatTextSize.value;
      final bodyStyle = TextStyle(
        color: bodyColor,
        // 行内表情的高度按这份 style 的字号推算，必须与正文同源，
        // 否则用户调「聊天字号」后文字与表情尺寸脱节
        fontSize: fontSize,
        height: 1.42,
      );
      final userStyle = TextStyle(
        color: userNameColor,
        fontSize: fontSize,
        fontWeight: FontWeight.w600,
        height: 1.42,
      );

      if (AppSettingsController.instance.chatBubbleStyle.value) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              child: Container(
                decoration: BoxDecoration(
                  color: bubbleColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(14),
                    bottomLeft: Radius.circular(14),
                    bottomRight: Radius.circular(14),
                  ),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                child: SelectableText.rich(
                  TextSpan(
                    text: "${message.userName}：",
                    style: userStyle,
                    children: buildChatMessageSpans(
                      context,
                      message,
                      bodyStyle,
                      emoticonsEnabled: AppSettingsController.instance.danmuEmoticonEnable.value,
                    ),
                  ),
                  contextMenuBuilder: _contextMenuBuilderFor(
                    message,
                    fallback: _defaultContextMenu,
                  ),
                ),
              ),
            ),
          ],
        );
      }

      return SelectableText.rich(
        TextSpan(
          text: "${message.userName}：",
          style: userStyle,
          children: buildChatMessageSpans(
            context,
            message,
            bodyStyle,
            emoticonsEnabled: AppSettingsController.instance.danmuEmoticonEnable.value,
          ),
        ),
        contextMenuBuilder: _contextMenuBuilderFor(
          message,
          fallback: _contextMenuBuilder,
        ),
      );
    });
  }

  /// 会渲染出表情的消息，只在**选区里没有真实文字**时不建上下文菜单。
  ///
  /// `SelectableText.rich` 里的 `WidgetSpan` 在文本里是一个占位字符（`\uFFFC`）。
  /// 右键落在图片上时会把这个占位符当成一个"词"选中：selection 是**有效的**，
  /// 但 `customContextMenuBuilder` 拿它去 `textInside` 时又可能越界抛
  /// `RangeError (start)`；系统默认菜单则干脆给出「复制」，复制出来的是一个
  /// 看不见的占位符——两者都不是可用状态。
  /// 判据因此不能只看 `selection.isValid`，要看剥掉占位符与空白之后还剩不剩
  /// 真实文字：混排消息（`白花300块[热]`）右键点在正文上仍应保留屏蔽/复制能力。
  Widget Function(BuildContext, EditableTextState) _contextMenuBuilderFor(
    LiveMessage message, {
    required Widget Function(BuildContext, EditableTextState) fallback,
  }) {
    final rendersEmoticon =
        AppSettingsController.instance.danmuEmoticonEnable.value && (message.emoticons?.isNotEmpty ?? false);
    if (!rendersEmoticon) {
      return fallback;
    }
    return (context, state) {
      final value = state.textEditingValue;
      if (!shouldShowContextMenu(value.text, value.selection)) {
        return _noContextMenu(context, state);
      }
      return fallback(context, state);
    };
  }

  Widget _noContextMenu(BuildContext context, EditableTextState state) {
    return const SizedBox.shrink();
  }

  /// 与 `SelectableText` 的默认菜单等价（框架里那份 `_defaultContextMenuBuilder`
  /// 是私有的，这里照抄它唯一的一行），保证气泡样式下普通消息的菜单不变。
  Widget _defaultContextMenu(BuildContext context, EditableTextState state) {
    return AdaptiveTextSelectionToolbar.editableText(editableTextState: state);
  }

  Widget _contextMenuBuilder(BuildContext context, EditableTextState editableTextState) {
    // 入参要先剥掉表情占位符：拖选跨过 `白花300块[热]` 时选中文本里带着 \uFFFC，
    // 原样写进屏蔽表就与弹幕原文 `[热]` 永远匹配不上，屏蔽词静默失效
    return customContextMenuBuilder(
      context,
      editableTextState,
      {
        '屏蔽用户': (s) => controller.addCurBlockAccount(stripEmoticonPlaceholder(s)),
        '屏蔽关键词': (s) => controller.addCurBlockWord(stripEmoticonPlaceholder(s)),
      },
    );
  }

  Widget buildSuperChats(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return KeepAliveWrapper(
      child: Obx(() {
        if (controller.superChats.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Remix.discuss_line,
                  size: 36,
                  color: colorScheme.onSurfaceVariant.withValues(alpha: 0.42),
                ),
                AppStyle.vGap8,
                Text(
                  "暂无醒目留言",
                  style: AppStyle.subTitleStyle(context),
                ),
              ],
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
          itemCount: controller.superChats.length,
          separatorBuilder: (_, i) => AppStyle.vGap12,
          itemBuilder: (_, i) {
            final item = controller.superChats[i];
            return SuperChatCard(item);
          },
        );
      }),
    );
  }

  Widget buildSettings(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 20),
      children: [
        Obx(() {
          if (!controller.autoExitEnable.value) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SettingsCard(
              child: InkWell(
                onTap: controller.showAutoExitSheet,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
                  child: Row(
                    children: [
                      Icon(
                        Remix.timer_flash_line,
                        size: 20,
                        color: colorScheme.primary,
                      ),
                      AppStyle.hGap12,
                      Expanded(
                        child: Text(
                          "${parseDuration(controller.countdown.value)}后自动关闭",
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w600,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 20,
                        color: colorScheme.primary.withValues(alpha: 0.7),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
        AppStyle.sectionHeader(context, "聊天区", isFirst: true),
        SettingsCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(
                () => SettingsNumber(
                  title: "文字大小",
                  value: AppSettingsController.instance.chatTextSize.value.toInt(),
                  min: 8,
                  max: 36,
                  onChanged: (e) {
                    AppSettingsController.instance.setChatTextSize(e.toDouble());
                  },
                ),
              ),
              AppStyle.divider,
              Obx(
                () => SettingsNumber(
                  title: "上下间隔",
                  value: AppSettingsController.instance.chatTextGap.value.toInt(),
                  min: 0,
                  max: 12,
                  onChanged: (e) {
                    AppSettingsController.instance.setChatTextGap(e.toDouble());
                  },
                ),
              ),
              AppStyle.divider,
              Obx(
                () => SettingsSwitch(
                  title: "气泡样式",
                  value: AppSettingsController.instance.chatBubbleStyle.value,
                  onChanged: (e) {
                    AppSettingsController.instance.setChatBubbleStyle(e);
                  },
                ),
              ),
            ],
          ),
        ),
        AppStyle.sectionHeader(context, "屏蔽与弹幕"),
        SettingsCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SettingsAction(
                leading: const Icon(Remix.shield_keyhole_line),
                title: "关键词屏蔽",
                onTap: controller.showFollowBlockShield,
              ),
              AppStyle.divider,
              SettingsAction(
                leading: const Icon(Remix.user_forbid_line),
                title: "用户屏蔽",
                onTap: () => controller.showFollowBlockShield(blockWords: false),
              ),
              AppStyle.divider,
              SettingsAction(
                leading: const Icon(Remix.chat_settings_line),
                title: "弹幕设置",
                onTap: controller.showDanmuSettingsSheet,
              ),
            ],
          ),
        ),
        AppStyle.sectionHeader(context, "播放与定时"),
        SettingsCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Obx(
                () => SettingsAction(
                  leading: const Icon(Remix.timer_line),
                  title: "定时关闭",
                  value: controller.autoExitEnable.value
                      ? "${controller.autoExitMinutes.value}分钟"
                      : null,
                  onTap: controller.showAutoExitSheet,
                ),
              ),
              AppStyle.divider,
              SettingsAction(
                leading: const Icon(Remix.aspect_ratio_line),
                title: "画面尺寸",
                onTap: controller.showPlayerSettingsSheet,
              ),
              AppStyle.divider,
              Obx(
                () => SettingsAction(
                  leading: const Icon(Remix.crop_line),
                  title: "自定义画面尺寸",
                  value:
                      "${AppSettingsController.instance.aspectWidth.value}:${AppSettingsController.instance.aspectHeight.value}",
                  onTap: controller.showAspectRatioSheet,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildFollowList(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Obx(() {
      final liveList = FollowService.instance.liveList;
      return Stack(
        children: [
          RefreshIndicator(
            onRefresh: FollowService.instance.loadData,
            child: liveList.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: 240,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Remix.heart_line,
                                size: 36,
                                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.42),
                              ),
                              AppStyle.vGap8,
                              Text(
                                "暂无正在直播的关注主播",
                                style: AppStyle.subTitleStyle(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 4, bottom: 16),
                    itemCount: liveList.length,
                    itemBuilder: (_, i) {
                      final item = liveList[i];
                      return Obx(
                        () => FollowUserItem(
                          item: item,
                          playing:
                              controller.rxSite.value.id == item.siteId && controller.rxRoomId.value == item.roomId,
                          onTap: () {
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
    });
  }

  List<Widget> buildAppbarActions(BuildContext context) {
    return [
      GlassButton(
        sfSymbol: 'ellipsis',
        icon: Icons.more_horiz_rounded,
        size: 38,
        iconSize: 19,
        tooltip: "更多选项",
        onPressed: showMore,
      ),
    ];
  }

  void showMore() {
    showModalBottomSheet(
      context: Get.context!,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.36),
      elevation: 0,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: const BoxConstraints(
        maxWidth: 600,
      ),
      builder: (ctx) {
        final size = MediaQuery.sizeOf(ctx);
        final maxSheetHeight = math.max(260.0, size.height * 0.82);

        return GlassSheetContainer(
          title: "更多选项",
          showDragHandle: true,
          maxHeight: maxSheetHeight,
          trailing: GlassButton(
            sfSymbol: 'xmark',
            icon: Remix.close_line,
            size: 32,
            iconSize: 17,
            variant: GlassButtonVariant.regular,
            onPressed: Get.back,
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppStyle.sectionHeader(ctx, "播放控制", isFirst: true),
                  SettingsCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SettingsAction(
                          leading: const Icon(Remix.refresh_line),
                          title: "刷新直播间",
                          onTap: () {
                            Get.back();
                            controller.refreshRoom();
                          },
                        ),
                        AppStyle.divider,
                        Obx(
                          () => SettingsAction(
                            leading: const Icon(Remix.hd_line),
                            title: "切换清晰度",
                            value: controller.currentQualityInfo.value.isNotEmpty
                                ? controller.currentQualityInfo.value
                                : null,
                            onTap: () {
                              Get.back();
                              controller.showQualitySheet();
                            },
                          ),
                        ),
                        AppStyle.divider,
                        Obx(
                          () => SettingsAction(
                            leading: const Icon(Remix.route_line),
                            title: "切换线路",
                            value: controller.currentLineInfo.value.isNotEmpty
                                ? controller.currentLineInfo.value
                                : null,
                            onTap: () {
                              Get.back();
                              controller.showPlayUrlsSheet();
                            },
                          ),
                        ),
                        AppStyle.divider,
                        SettingsAction(
                          leading: const Icon(Remix.aspect_ratio_line),
                          title: "画面尺寸",
                          onTap: () {
                            Get.back();
                            controller.showPlayerSettingsSheet();
                          },
                        ),
                        AppStyle.divider,
                        SettingsAction(
                          leading: const Icon(Remix.camera_line),
                          title: "截图",
                          onTap: () {
                            Get.back();
                            controller.saveScreenshot();
                          },
                        ),
                        if (Platform.isAndroid) ...[
                          AppStyle.divider,
                          SettingsAction(
                            leading: const Icon(Remix.picture_in_picture_2_line),
                            title: "小窗播放",
                            onTap: () {
                              Get.back();
                              controller.enablePIP();
                            },
                          ),
                        ],
                        AppStyle.divider,
                        SettingsAction(
                          leading: const Icon(Remix.timer_line),
                          title: "定时关闭",
                          onTap: () {
                            Get.back();
                            controller.showAutoExitSheet();
                          },
                        ),
                      ],
                    ),
                  ),
                  AppStyle.sectionHeader(ctx, "互动与弹幕"),
                  SettingsCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SettingsAction(
                          leading: const Icon(Remix.chat_settings_line),
                          title: "弹幕设置",
                          onTap: () {
                            Get.back();
                            controller.showDanmuSettingsSheet();
                          },
                        ),
                        AppStyle.divider,
                        SettingsAction(
                          leading: const Icon(Remix.shield_keyhole_line),
                          title: "关键词屏蔽",
                          onTap: () {
                            Get.back();
                            controller.showFollowBlockShield();
                          },
                        ),
                        AppStyle.divider,
                        SettingsAction(
                          leading: const Icon(Remix.user_forbid_line),
                          title: "用户屏蔽",
                          onTap: () {
                            Get.back();
                            controller.showFollowBlockShield(blockWords: false);
                          },
                        ),
                      ],
                    ),
                  ),
                  AppStyle.sectionHeader(ctx, "房间与分享"),
                  SettingsCard(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SettingsAction(
                          leading: const Icon(Remix.share_line),
                          title: "分享直播间",
                          onTap: () {
                            Get.back();
                            controller.share();
                          },
                        ),
                        AppStyle.divider,
                        SettingsAction(
                          leading: const Icon(Remix.file_copy_line),
                          title: "复制链接",
                          onTap: () {
                            Get.back();
                            controller.copyUrl();
                          },
                        ),
                        AppStyle.divider,
                        SettingsAction(
                          leading: const Icon(Remix.external_link_line),
                          title: "APP 中打开",
                          onTap: () {
                            Get.back();
                            controller.openNaviteAPP();
                          },
                        ),
                        AppStyle.divider,
                        SettingsAction(
                          leading: const Icon(Remix.information_line),
                          title: "播放信息",
                          onTap: () {
                            Get.back();
                            controller.showDebugInfo();
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
      },
    );
  }

  String parseDuration(int sec) {
    // 转为时分秒
    final h = sec ~/ 3600;
    final m = (sec % 3600) ~/ 60;
    final s = sec % 60;
    if (h > 0) {
      return "${h.toString().padLeft(2, '0')}小时${m.toString().padLeft(2, '0')}分钟${s.toString().padLeft(2, '0')}秒";
    }
    if (m > 0) {
      return "${m.toString().padLeft(2, '0')}分钟${s.toString().padLeft(2, '0')}秒";
    }
    return "${s.toString().padLeft(2, '0')}秒";
  }
}

class _LiveRoomTabArea extends StatefulWidget {
  final LiveRoomController controller;
  final WidgetBuilder chatBuilder;
  final WidgetBuilder superChatBuilder;
  final WidgetBuilder followBuilder;
  final WidgetBuilder settingsBuilder;

  const _LiveRoomTabArea({
    required this.controller,
    required this.chatBuilder,
    required this.superChatBuilder,
    required this.followBuilder,
    required this.settingsBuilder,
  });

  @override
  State<_LiveRoomTabArea> createState() => _LiveRoomTabAreaState();
}

class _LiveRoomTabAreaState extends State<_LiveRoomTabArea> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(_onTabControllerChanged);
  }

  void _onTabControllerChanged() {
    final idx = _tabController.index;
    if (idx != _selectedIndex && mounted) {
      setState(() {
        _selectedIndex = idx;
      });
    }
  }

  @override
  void dispose() {
    _tabController.removeListener(_onTabControllerChanged);
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
          child: Obx(
            () => GlassSegmentedControl(
              height: 36,
              labels: [
                "聊天",
                widget.controller.superChats.isNotEmpty
                    ? "SC(${widget.controller.superChats.length})"
                    : "SC",
                "关注",
                "设置",
              ],
              selectedIndex: _selectedIndex,
              onChanged: (index) {
                if (_selectedIndex != index) {
                  setState(() {
                    _selectedIndex = index;
                  });
                }
                if (_tabController.index != index) {
                  _tabController.animateTo(index);
                }
              },
            ),
          ),
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              widget.chatBuilder(context),
              widget.superChatBuilder(context),
              widget.followBuilder(context),
              widget.settingsBuilder(context),
            ],
          ),
        ),
      ],
    );
  }
}
