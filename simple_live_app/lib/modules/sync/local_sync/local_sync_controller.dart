import 'dart:io';

import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/controller/base_controller.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/requests/sync_client_request.dart';
import 'package:simple_live_app/routes/app_navigation.dart';
import 'package:simple_live_app/routes/route_path.dart';
import 'package:simple_live_app/services/sync_service.dart';
import 'package:simple_live_app/widgets/settings/settings_card.dart';

class LocalSyncController extends BaseController {
  final String? address;
  LocalSyncController(this.address);

  @override
  void onInit() {
    SyncService.instance.refreshClients();
    Future.delayed(Duration.zero, initConnect);
    super.onInit();
  }

  void initConnect() {
    if (address != null && address!.isNotEmpty) {
      addressController.text = address!;
      connect();
    }
  }

  TextEditingController addressController = TextEditingController();
  SyncClientRequest request = SyncClientRequest();

  void connect() async {
    var addr = addressController.text.trim();
    if (addr.isEmpty) {
      SmartDialog.showToast("请输入地址");
      return;
    }
    if (addr.startsWith('http')) {
      final uri = Uri.tryParse(addr);
      if (uri != null) {
        addr = uri.host;
      }
    } else if (addr.contains(':')) {
      final parts = addr.split(":");
      addr = parts.first;
    }

    final client = SyncClinet(
      id: 'manual',
      address: addr,
      port: SyncService.httpPort,
      name: "手动输入",
      type: Platform.operatingSystem,
    );
    connectClient(client);
  }

  void connectClient(SyncClinet client) async {
    try {
      SmartDialog.showLoading(msg: "连接中...");
      final info = await request.getClientInfo(client);
      AppNavigator.toSyncDevice(client, info);
    } catch (e) {
      SmartDialog.showToast("连接失败:$e");
    } finally {
      SmartDialog.dismiss();
    }
  }

  void toScanQr() async {
    final result = await Get.toNamed(RoutePath.kSyncScan);
    if (result == null || (result is String && result.isEmpty)) {
      return;
    }
    final addressList = (result as String).split(";");
    if (addressList.length >= 2) {
      showPickerAddress(addressList);
    } else {
      addressController.text = result;
    }
  }

  void showPickerAddress(List<String> addressList) {
    SmartDialog.showToast("扫描到多个地址，请选择一个连接");
    Utils.showBottomSheet(
      title: '请选择地址',
      child: ListView(
        children: [
          SettingsCard(
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: addressList.length,
              separatorBuilder: (_, __) => AppStyle.divider,
              itemBuilder: (_, i) {
                return ListTile(
                  title: Text(addressList[i]),
                  trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                  onTap: () {
                    Get.back();
                    addressController.text = addressList[i];
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void showInfo() {
    final running = SyncService.instance.httpRunning.value;
    final ipText = SyncService.instance.ipAddress.value
        .split(';')
        .map((e) => '$e:${SyncService.httpPort}')
        .join('；');

    Utils.showBottomSheet(
      title: "本机信息",
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (running) ...[
              GestureDetector(
                onTap: Get.back,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: AppStyle.radius16,
                    border: Border.all(
                      color: Colors.black.withValues(alpha: 0.06),
                      width: 1,
                    ),
                  ),
                  child: QrImageView(
                    data: SyncService.instance.ipAddress.value,
                    version: QrVersions.auto,
                    backgroundColor: Colors.white,
                    padding: const EdgeInsets.all(4),
                    size: 196,
                  ),
                ),
              ),
              AppStyle.vGap16,
              SelectableText(
                '服务已启动：$ipText',
                textAlign: TextAlign.center,
                style: Get.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              AppStyle.vGap8,
              Text(
                "请使用其他 Slive 客户端扫描上方二维码\n建立连接后可选择需要同步的数据",
                textAlign: TextAlign.center,
                style: Get.textTheme.bodySmall?.copyWith(height: 1.5),
              ),
            ] else ...[
              AppStyle.vGap24,
              Text(
                'HTTP 服务未启动：${SyncService.instance.httpErrorMsg}，请尝试重启应用',
                textAlign: TextAlign.center,
                style: Get.textTheme.bodyMedium,
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  void onClose() {
    addressController.dispose();
    super.onClose();
  }
}
