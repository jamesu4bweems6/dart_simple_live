import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/constant.dart';
import 'package:simple_live_app/app/sites.dart';
import 'package:simple_live_app/modules/mine/parse/parse_controller.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';

class ParsePage extends GetView<ParseController> {
  const ParsePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final topInset = GlassPlatform.useNativeGlass ? GlassHeaderBar.topContentInset(context) : 12.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 24;

    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.useNativeGlass,
      appBar: const GlassHeaderBar(
        titleText: "链接解析",
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
        children: [
          AppStyle.sectionHeader(context, "直播间跳转", isFirst: true),
          GlassSearchBar(
            controller: controller.roomJumpToController,
            hintText: "输入或粘贴直播间链接...",
            height: 46,
            leading: Icon(
              Remix.link,
              size: 19,
              color: colorScheme.primary,
            ),
            trailing: Tooltip(
              message: "从剪贴板粘贴",
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => controller.pasteTo(controller.roomJumpToController),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                  child: Icon(
                    Icons.content_paste_rounded,
                    size: 18,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            onSubmitted: controller.jumpToRoom,
          ),
          AppStyle.vGap12,
          GlassButton(
            sfSymbol: 'play.circle.fill',
            icon: Remix.play_circle_line,
            label: "解析并进入直播间",
            variant: GlassButtonVariant.prominent,
            size: 46,
            width: double.infinity,
            onPressed: () {
              controller.jumpToRoom(controller.roomJumpToController.text);
            },
          ),
          AppStyle.sectionHeader(context, "获取播放直链"),
          GlassSearchBar(
            controller: controller.getUrlController,
            hintText: "输入或粘贴直播间链接...",
            height: 46,
            leading: Icon(
              Remix.links_line,
              size: 19,
              color: colorScheme.primary,
            ),
            trailing: Tooltip(
              message: "从剪贴板粘贴",
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => controller.pasteTo(controller.getUrlController),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                  child: Icon(
                    Icons.content_paste_rounded,
                    size: 18,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
            onSubmitted: controller.getPlayUrl,
          ),
          AppStyle.vGap12,
          GlassButton(
            sfSymbol: 'link',
            icon: Remix.link,
            label: "解析并复制直链",
            variant: GlassButtonVariant.regular,
            size: 46,
            width: double.infinity,
            onPressed: () {
              controller.getPlayUrl(controller.getUrlController.text);
            },
          ),
          AppStyle.sectionHeader(context, "支持的链接格式"),
          SettingsCard(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildFormatRow(
                  context,
                  siteId: Constant.kBiliBili,
                  title: "哔哩哔哩",
                  examples: "https://live.bilibili.com/xxxxx\nhttps://b23.tv/xxxxx",
                ),
                AppStyle.divider,
                _buildFormatRow(
                  context,
                  siteId: Constant.kHuya,
                  title: "虎牙直播",
                  examples: "https://www.huya.com/xxxxx",
                ),
                AppStyle.divider,
                _buildFormatRow(
                  context,
                  siteId: Constant.kDouyu,
                  title: "斗鱼直播",
                  examples: "https://www.douyu.com/xxxxx\nhttps://www.douyu.com/topic/xxxx",
                ),
                AppStyle.divider,
                _buildFormatRow(
                  context,
                  siteId: Constant.kDouyin,
                  title: "抖音直播",
                  examples:
                      "https://live.douyin.com/xxxxx\nhttps://webcast.amemv.com/douyin/webcast/reflow/xxxxx",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormatRow(
    BuildContext context, {
    required String siteId,
    required String title,
    required String examples,
  }) {
    final theme = Theme.of(context);
    final site = Sites.allSites[siteId];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (site != null) ...[
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Image.asset(
                site.logo,
                width: 22,
                height: 22,
              ),
            ),
            AppStyle.hGap12,
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  examples,
                  style: theme.textTheme.bodySmall?.copyWith(height: 1.45),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
