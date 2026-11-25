import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/controller/app_settings_controller.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/modules/settings/safe_settings/safe_settings_controller.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/settings/settings_action.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';
import 'package:simple_live_app/widgets/settings/settings_switch.dart';

class SafeSettingPage extends GetView<SafeSettingsController> {
  const SafeSettingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final topInset = GlassPlatform.useNativeGlass ? GlassHeaderBar.topContentInset(context) : 12.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 24;

    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.useNativeGlass,
      appBar: GlassHeaderBar(
        titleText: "数据安全",
        actions: [
          GlassButton(
            sfSymbol: 'questionmark.circle',
            icon: Icons.help_outline_rounded,
            size: 38,
            iconSize: 19,
            tooltip: "数据安全说明",
            onPressed: _showHelpDialog,
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
        children: [
          AppStyle.sectionHeader(context, "加密与密钥", isFirst: true),
          SettingsCard(
            child: Obx(
              () => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SettingsSwitch(
                    value: AppSettingsController.instance.appStoreKey.value,
                    title: "启用安全模式",
                    subtitle:
                        '当前数据格式：${AppSettingsController.instance.appSafeEnable.value ? '加密格式' : '明文格式'}',
                    onChanged: (e) async {
                      if (e) {
                        await controller.setStoreKey();
                      } else {
                        await controller.removeStoreKey();
                      }
                    },
                  ),
                  if (AppSettingsController.instance.appStoreKey.value) ...[
                    AppStyle.divider,
                    SettingsSwitch(
                      title: "加密数据",
                      subtitle: "加密 WebDAV 密码与平台 Cookies",
                      value: AppSettingsController.instance.appSafeEnable.value,
                      onChanged: (e) async {
                        if (e) {
                          await controller.encodeData();
                        } else {
                          await controller.decodeData();
                        }
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),
          AppStyle.sectionHeader(context, "危险操作"),
          SettingsCard(
            child: SettingsAction(
              leading: Icon(
                Remix.delete_bin_2_line,
                color: colorScheme.error,
              ),
              title: "敏感数据重置",
              subtitle: "清除本地 Cookies、WebDAV 凭据及加密密钥",
              onTap: () async {
                await controller.reset();
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog() {
    Utils.showInformationHelpDialog(
      content: const [
        Text("Slive v1.8.15及以后使用了新的密钥存储方式。\n"),
        Text("Slive 是一款开源软件，某些人通过某些方法获取到数据库中的第三方敏感数据，会造成一些不好的后果。\n"),
        Text("因此，Slive 会为每一个用户生成一个独一无二的密钥并将其存储到系统特定的区域中，使敏感数据无法轻易被破解，这也会导致部分厂商判断为风险，请自行斟酌。\n"),
        Text("你可以理解密钥是登录密码。\n"),
        Text("只加密第三方敏感数据，不加密所有数据。加/解密数据量极少，性能影响微乎其微。\n"),
        Text("密钥是 base64 编码 32 字节形式的，你可以自行生成使用并保存。\n"),
        Text("点击生成密钥后，请选择复制妥善保存。\n"),
        Text("当数据为加密数据时，需要开启安全模式输入密钥，否则你的部分敏感数据会因为解密失败无法使用。\n"),
        Text("数据远程同步过程中，请保持本地远端数据加密格式一致，否则会出现数据损坏。\n"),
        Text("如果密钥忘了也没关系，你可以重新设置数据，会覆盖加密数据，注意这个操作会使原来所有加密数据不再可用。\n"),
        Text("点击重置数据按钮后，请重启 App 确保其他数据正常。\n"),
        Text("为了你的数据安全，请在可信源下载使用 Slive，不要下载第三方网盘分发的 App。\n"),
      ],
    );
  }
}
