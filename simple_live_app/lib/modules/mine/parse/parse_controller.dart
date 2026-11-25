import 'package:flutter/services.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/sites.dart';
import 'package:simple_live_app/app/utils/url_parse.dart';
import 'package:simple_live_app/routes/app_navigation.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_core/simple_live_core.dart';

class ParseController extends GetxController {
  final TextEditingController roomJumpToController = TextEditingController();
  final TextEditingController getUrlController = TextEditingController();

  Future<void> pasteTo(TextEditingController target) async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) {
      SmartDialog.showToast("剪贴板为空");
      return;
    }
    target.text = text;
    target.selection = TextSelection.collapsed(offset: text.length);
  }

  void jumpToRoom(String e) async {
    final input = e.trim();
    if (input.isEmpty) {
      SmartDialog.showToast("链接不能为空");
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();

    final parseResult = await UrlParse.instance.parse(input);
    if (parseResult.isEmpty || parseResult.first == "") {
      SmartDialog.showToast("无法解析此链接");
      return;
    }

    Future.delayed(const Duration(milliseconds: 200), () {
      final Site site = parseResult[1];
      AppNavigator.toLiveRoomDetail(site: site, roomId: parseResult.first);
    });
  }

  void getPlayUrl(String e) async {
    final input = e.trim();
    if (input.isEmpty) {
      SmartDialog.showToast("链接不能为空");
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();

    final parseResult = await UrlParse.instance.parse(input);
    if (parseResult.isEmpty || parseResult.first == "") {
      SmartDialog.showToast("无法解析此链接");
      return;
    }
    final Site site = parseResult[1];
    try {
      SmartDialog.showLoading(msg: "");
      final detail = await site.liveSite.getRoomDetail(roomId: parseResult.first);
      final qualities = await site.liveSite.getPlayQualities(detail: detail);
      SmartDialog.dismiss(status: SmartStatus.loading);
      if (qualities.isEmpty) {
        SmartDialog.showToast("读取直链失败，无法读取清晰度");
        return;
      }
      final result = await Get.dialog<LivePlayQuality>(
        GlassDialogContainer(
          title: "选择清晰度",
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 360),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: qualities.length,
              separatorBuilder: (_, __) => AppStyle.divider,
              itemBuilder: (_, index) {
                final q = qualities[index];
                return ListTile(
                  title: Text(
                    q.quality,
                    textAlign: TextAlign.center,
                  ),
                  onTap: () => Get.back(result: q),
                );
              },
            ),
          ),
        ),
        barrierColor: Colors.black.withValues(alpha: 0.36),
      );
      if (result == null) {
        return;
      }
      SmartDialog.showLoading(msg: "");
      final playUrl = await site.liveSite.getPlayUrls(detail: detail, quality: result);
      SmartDialog.dismiss(status: SmartStatus.loading);
      await Get.dialog<void>(
        GlassDialogContainer(
          title: "选择线路（点击复制）",
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 360),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: playUrl.urls.length,
              separatorBuilder: (_, __) => AppStyle.divider,
              itemBuilder: (_, index) {
                final url = playUrl.urls[index];
                return ListTile(
                  title: Text("线路 ${index + 1}"),
                  subtitle: Text(
                    url,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: const Icon(Icons.copy_rounded, size: 18),
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: url));
                    Get.back();
                    SmartDialog.showToast("已复制直链");
                  },
                );
              },
            ),
          ),
        ),
        barrierColor: Colors.black.withValues(alpha: 0.36),
      );
    } catch (_) {
      SmartDialog.showToast("读取直链失败");
    } finally {
      SmartDialog.dismiss(status: SmartStatus.loading);
    }
  }

  @override
  void onClose() {
    roomJumpToController.dispose();
    getUrlController.dispose();
    super.onClose();
  }
}
