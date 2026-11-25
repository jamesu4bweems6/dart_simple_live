import 'package:flutter/services.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/modules/sync/remote_sync/webdav/remote_sync_webdav_controller.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/none_border_circular_textfield.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';

class RemoteSyncWebDAVConfigPage extends StatefulWidget {
  const RemoteSyncWebDAVConfigPage({super.key});

  @override
  State<RemoteSyncWebDAVConfigPage> createState() => _RemoteSyncWebDAVConfigPageState();
}

class _RemoteSyncWebDAVConfigPageState extends State<RemoteSyncWebDAVConfigPage> {
  late TextEditingController _urlController;
  late TextEditingController _userNameController;
  late TextEditingController _passwordController;

  @override
  void initState() {
    _urlController = TextEditingController();
    _userNameController = TextEditingController();
    _passwordController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _urlController.dispose();
    _userNameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final topInset = GlassPlatform.useNativeGlass ? GlassHeaderBar.topContentInset(context) : 12.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 24;

    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.useNativeGlass,
      appBar: GlassHeaderBar(
        titleText: "WebDAV 配置",
        actions: [
          GlassButton(
            sfSymbol: 'questionmark.circle',
            icon: Icons.help_outline_rounded,
            size: 38,
            iconSize: 19,
            tooltip: "配置帮助",
            onPressed: _showHelpDialog,
          ),
        ],
      ),
      body: GetX<RemoteSyncWebDAVController>(
        builder: (controller) {
          return ListView(
            padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
            children: [
              AppStyle.sectionHeader(context, "服务器凭据", isFirst: true),
              SettingsCard(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    NoneBorderCircularTextField(
                      editingController: _urlController,
                      labelText: "WebDAV 服务器地址",
                      hintText: "请以 http:// 或 https:// 开头",
                      prefixIcon: const Icon(Icons.public_rounded),
                      trailing: GestureDetector(
                        onTap: () => _urlController.clear(),
                        child: Icon(
                          Icons.cancel_rounded,
                          size: 19,
                          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                    NoneBorderCircularTextField(
                      editingController: _userNameController,
                      labelText: "账号",
                      prefixIcon: const Icon(Icons.account_circle_outlined),
                      trailing: GestureDetector(
                        onTap: () => _userNameController.clear(),
                        child: Icon(
                          Icons.cancel_rounded,
                          size: 19,
                          color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                        ),
                      ),
                    ),
                    NoneBorderCircularTextField(
                      editingController: _passwordController,
                      labelText: "密码 / 应用授权码",
                      prefixIcon: const Icon(Icons.lock_outline_rounded),
                      obscureText: controller.passwordVisible.value,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GestureDetector(
                            onTap: () => _passwordController.clear(),
                            child: Icon(
                              Icons.cancel_rounded,
                              size: 19,
                              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                            ),
                          ),
                          AppStyle.hGap12,
                          GestureDetector(
                            onTap: controller.changePasswordVisible,
                            child: Icon(
                              controller.passwordVisible.value
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              size: 20,
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              AppStyle.vGap20,
              GlassButton(
                sfSymbol: 'checkmark.circle.fill',
                icon: Icons.login_rounded,
                label: "验证并登录",
                variant: GlassButtonVariant.prominent,
                size: 48,
                width: double.infinity,
                onPressed: () {
                  controller.doWebDAVLogin(
                    _urlController.text.trim(),
                    _userNameController.text.trim(),
                    _passwordController.text,
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }

  void _showHelpDialog() {
    final colorScheme = Theme.of(context).colorScheme;
    Utils.showInformationHelpDialog(
      content: [
        const Text("此功能可以将您的数据备份到 WebDAV 服务器中或者进行数据恢复。\n"),
        const Text("WebDAV 服务器地址请以 http:// 或 https:// 开头，例如坚果云（点击复制）："),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: InkWell(
            borderRadius: AppStyle.radius8,
            onTap: () {
              Clipboard.setData(const ClipboardData(text: "https://dav.jianguoyun.com/dav/"));
              SmartDialog.showToast("复制成功");
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Text(
                "https://dav.jianguoyun.com/dav/",
                style: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
