import 'dart:convert';

import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/constant.dart';
import 'package:simple_live_app/app/sites.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/models/db/account.dart';
import 'package:simple_live_app/routes/app_navigation.dart';
import 'package:simple_live_app/services/platform_service.dart';
import 'package:simple_live_app/widgets/settings/settings_action.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';

class AccountController extends GetxController {
  var accountList = PlatformService.instance.accountList;
  late Account curAccount;
  late Site site;

  void tap(Account ac) async {
    curAccount = ac;
    site = Sites.allSites[curAccount.siteId]!;
    if (ac.isActive) {
      final result = await Utils.showAlertDialog("确定要退出${site.name}账号吗？", title: "退出登录");
      if (result) {
        await PlatformService.instance.accountLogout(ac);
      }
    } else {
      login(ac);
    }
  }

  void login(Account account) {
    final items = <Widget>[
      if (account.supportWebLogin)
        SettingsAction(
          leading: const Icon(Icons.language_rounded),
          title: "Web 登录",
          subtitle: "在网页中填写账号密码登录",
          onTap: () {
            Get.back();
            AppNavigator.toBiliBiliWebLogin(account: account);
          },
        ),
      if (account.supportQRLogin)
        SettingsAction(
          leading: const Icon(Icons.qr_code_rounded),
          title: "扫码登录",
          subtitle: "使用${site.name}客户端扫描二维码登录",
          onTap: () {
            Get.back();
            AppNavigator.toQRCoreLogin(account: curAccount);
          },
        ),
      SettingsAction(
        leading: const Icon(Icons.key_rounded),
        title: "Cookie 登录",
        subtitle: "手动输入 Cookie 参数登录",
        onTap: () {
          Get.back();
          doLogin();
        },
      ),
    ];

    final separated = <Widget>[];
    for (int i = 0; i < items.length; i++) {
      if (i > 0) separated.add(AppStyle.divider);
      separated.add(items[i]);
    }

    Utils.showBottomSheet(
      title: "登录${site.name}",
      child: SingleChildScrollView(
        child: SettingsCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: separated,
          ),
        ),
      ),
    );
  }

  void doLogin() async {
    final params = await Utils.showEditTextsDialog(
      [
        TextEditItem(
          value: '',
          label: 'cookie',
          hintText: 'dy_did=...; acf_did=...;etc',
          key: 'cookie',
        ),
        if (site.id == Constant.kDouyu) ...[
          TextEditItem(
            value: '',
            label: 'dy_did',
            hintText: '10000000000000000000000000001501',
            key: 'dy_did',
          ),
          TextEditItem(
            value: '',
            label: 'ltp0',
            hintText: '自动更新cookie',
            obscureText: true,
            key: 'ltp0',
          ),
        ]
      ],
      title: '请输入${site.name}参数',
    );
    if (params == null || params.isEmpty) {
      return;
    }
    final res =
        await PlatformService.instance.accountLogin(curAccount.copyWith(credential: jsonEncode(params)));
    if (res) {
      SmartDialog.showToast('${site.name}登录成功!');
    } else {
      SmartDialog.showToast('${site.name}参数认证错误，请重新设置');
    }
  }
}
