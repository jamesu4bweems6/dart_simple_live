import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/modules/mine/account/bilibili/web_login_controller.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';

class BiliBiliWebLoginPage extends GetView<BiliBiliWebLoginController> {
  const BiliBiliWebLoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: GlassHeaderBar(
        titleText: "哔哩哔哩登录",
        actions: [
          GlassButton(
            sfSymbol: 'arrow.clockwise',
            icon: Icons.refresh_rounded,
            size: 36,
            iconSize: 17,
            tooltip: "刷新页面",
            onPressed: () {
              controller.webViewController?.reload();
            },
          ),
          GlassButton(
            sfSymbol: 'qrcode',
            icon: Icons.qr_code_rounded,
            label: "扫码",
            size: 36,
            iconSize: 17,
            tooltip: "切换为二维码登录",
            onPressed: controller.toQRLogin,
          ),
        ],
      ),
      body: InAppWebView(
        onWebViewCreated: controller.onWebViewCreated,
        onLoadStop: controller.onLoadStop,
        initialSettings: InAppWebViewSettings(
          userAgent:
              "Mozilla/5.0 (iPhone; CPU iPhone OS 13_2_3 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/13.0.3 Mobile/15E148 Safari/604.1 Edg/118.0.0.0",
          useShouldOverrideUrlLoading: true,
        ),
        shouldOverrideUrlLoading: (webController, navigationAction) async {
          final uri = navigationAction.request.url;
          if (uri == null) {
            return NavigationActionPolicy.ALLOW;
          }
          if (uri.host == "m.bilibili.com" || uri.host == "www.bilibili.com") {
            await controller.logined();
            return NavigationActionPolicy.CANCEL;
          }
          return NavigationActionPolicy.ALLOW;
        },
      ),
    );
  }
}
