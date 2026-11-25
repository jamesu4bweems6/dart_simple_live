import 'dart:io';
import 'dart:math' as math;

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_smart_dialog/flutter_smart_dialog.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:remixicon/remixicon.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/log.dart';
import 'package:simple_live_app/app/utils/permission_handler.dart';
import 'package:simple_live_app/requests/common_request.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:url_launcher/url_launcher_string.dart';

typedef TextValidate = bool Function(String text);

class Utils {
  static late PackageInfo packageInfo;
  static DateFormat dateFormat = DateFormat("MM-dd HH:mm");
  static DateFormat dateFormatWithYear = DateFormat("yyyy-MM-dd HH:mm");
  static DateFormat timeFormat = DateFormat("HH:mm:ss");

  /// 处理时间
  static String parseTime(DateTime? dt) {
    if (dt == null) {
      return "";
    }

    var dtNow = DateTime.now();
    if (dt.year == dtNow.year && dt.month == dtNow.month && dt.day == dtNow.day) {
      return "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}";
    }

    if (dt.year == dtNow.year) {
      return dateFormat.format(dt);
    }

    return dateFormatWithYear.format(dt);
  }

  static Widget _buildGlassDialogShell({
    required Widget child,
    String? title,
    List<Widget>? actions,
    EdgeInsetsGeometry? padding,
  }) {
    return GlassDialogContainer(
      title: (title != null && title.isNotEmpty) ? title : null,
      actions: actions,
      padding: padding,
      child: child,
    );
  }

  /// 提示弹窗
  /// - `content` 内容
  /// - `title` 弹窗标题
  /// - `confirm` 确认按钮内容，留空为确定
  /// - `cancel` 取消按钮内容，留空为取消
  static Future<bool> showAlertDialog(
    String content, {
    String title = '',
    String confirm = '',
    String cancel = '',
    bool selectable = false,
    List<Widget>? actions,
  }) async {
    var result = await Get.dialog<bool>(
      _buildGlassDialogShell(
        title: title,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 380),
          child: SingleChildScrollView(
            child: selectable
                ? SelectableText(
                    content,
                    style: const TextStyle(fontSize: 14.5, height: 1.5),
                  )
                : Text(
                    content,
                    style: const TextStyle(fontSize: 14.5, height: 1.5),
                  ),
          ),
        ),
        actions: [
          ...?actions,
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text(cancel.isEmpty ? "取消" : cancel),
          ),
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: Text(confirm.isEmpty ? "确定" : confirm),
          ),
        ],
      ),
      barrierColor: Colors.black.withValues(alpha: 0.36),
    );
    return result ?? false;
  }

  /// 提示弹窗
  /// - `content` 内容
  /// - `title` 弹窗标题
  /// - `confirm` 确认按钮内容，留空为确定
  static Future<bool> showMessageDialog(
    String content, {
    String title = '',
    String confirm = '',
    bool selectable = false,
  }) async {
    var result = await Get.dialog<bool>(
      _buildGlassDialogShell(
        title: title,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 380),
          child: SingleChildScrollView(
            child: selectable
                ? SelectableText(
                    content,
                    style: const TextStyle(fontSize: 14.5, height: 1.5),
                  )
                : Text(
                    content,
                    style: const TextStyle(fontSize: 14.5, height: 1.5),
                  ),
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Get.back(result: true),
            child: Text(confirm.isEmpty ? "确定" : confirm),
          ),
        ],
      ),
      barrierColor: Colors.black.withValues(alpha: 0.36),
    );
    return result ?? false;
  }

  static void showRightDialog({
    required String title,
    Function()? onDismiss,
    required Widget child,
    double width = 320,
    bool useSystem = false,
  }) {
    SmartDialog.show(
      alignment: Alignment.centerRight,
      animationBuilder: (controller, child, animationParam) {
        final curved = CurvedAnimation(
          parent: controller,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
      useSystem: useSystem,
      maskColor: Colors.black.withValues(alpha: 0.24),
      animationTime: const Duration(milliseconds: 220),
      builder: (context) {
        final mediaPadding = MediaQuery.paddingOf(context);
        return Padding(
          padding: EdgeInsets.only(
            top: mediaPadding.top + 8,
            bottom: mediaPadding.bottom + 8,
            right: mediaPadding.right + 8,
          ),
          child: SizedBox(
            width: width,
            height: double.infinity,
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(padding: EdgeInsets.zero),
              child: GlassSheetContainer(
                title: title,
                isSideDrawer: true,
                showDragHandle: false,
                trailing: GlassButton(
                  sfSymbol: 'xmark',
                  icon: Remix.close_line,
                  size: 32,
                  iconSize: 17,
                  variant: GlassButtonVariant.regular,
                  onPressed: () {
                    SmartDialog.dismiss(status: SmartStatus.allCustom).then(
                      (_) => onDismiss?.call(),
                    );
                  },
                ),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }

  static void showScRightDialog({
    String? title,
    Function()? onDismiss,
    required Widget child,
    int? duration,
    double width = 300,
    bool useSystem = false,
  }) {
    SmartDialog.show(
      alignment: Alignment.centerRight,
      animationBuilder: (controller, child, animationParam) {
        final curved = CurvedAnimation(
          parent: controller,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        );
      },
      tag: 'sc',
      keepSingle: true,
      maskColor: duration != null ? Colors.transparent : Colors.black.withValues(alpha: 0.24),
      animationTime: const Duration(milliseconds: 220),
      displayTime: duration != null ? Duration(seconds: duration) : null,
      builder: (context) {
        final mediaPadding = MediaQuery.paddingOf(context);
        if (duration != null) {
          return Padding(
            padding: EdgeInsets.only(
              top: mediaPadding.top + 8,
              bottom: mediaPadding.bottom + 8,
              right: mediaPadding.right + 8,
            ),
            child: Material(
              color: Colors.transparent,
              child: SizedBox(
                width: width,
                height: double.infinity,
                child: child,
              ),
            ),
          );
        }
        return Padding(
          padding: EdgeInsets.only(
            top: mediaPadding.top + 8,
            bottom: mediaPadding.bottom + 8,
            right: mediaPadding.right + 8,
          ),
          child: SizedBox(
            width: width,
            height: double.infinity,
            child: MediaQuery(
              data: MediaQuery.of(context).copyWith(padding: EdgeInsets.zero),
              child: GlassSheetContainer(
                title: title,
                isSideDrawer: true,
                showDragHandle: false,
                trailing: title != null
                    ? GlassButton(
                        sfSymbol: 'xmark',
                        icon: Remix.close_line,
                        size: 32,
                        iconSize: 17,
                        variant: GlassButtonVariant.regular,
                        onPressed: () {
                          SmartDialog.dismiss(status: SmartStatus.allCustom).then(
                            (_) => onDismiss?.call(),
                          );
                        },
                      )
                    : null,
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }

  static void hideRightDialog() {
    SmartDialog.dismiss(status: SmartStatus.allCustom);
  }

  static Future showBottomSheet({
    required String title,
    required Widget child,
    double maxWidth = 600,
  }) async {
    var result = await showModalBottomSheet(
      context: Get.context!,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.36),
      elevation: 0,
      isScrollControlled: true,
      useSafeArea: true,
      constraints: BoxConstraints(
        maxWidth: maxWidth,
      ),
      builder: (ctx) {
        final size = MediaQuery.sizeOf(ctx);
        final viewInsets = MediaQuery.viewInsetsOf(ctx);
        final availableHeight = math.max(220.0, size.height - viewInsets.bottom - 96.0);
        final bodyHeight = math.min(availableHeight * 0.72, math.min(520.0, availableHeight - 72.0));
        return Padding(
          padding: EdgeInsets.only(bottom: viewInsets.bottom),
          child: GlassSheetContainer(
            title: title,
            showDragHandle: true,
            maxHeight: availableHeight,
            trailing: GlassButton(
              sfSymbol: 'xmark',
              icon: Remix.close_line,
              size: 32,
              iconSize: 17,
              variant: GlassButtonVariant.regular,
              onPressed: Get.back,
            ),
            child: SizedBox(
              height: math.max(180.0, bodyHeight),
              child: child,
            ),
          ),
        );
      },
    );
    return result;
  }

  /// 文本编辑的弹窗
  /// - `content` 编辑框默认的内容
  /// - `title` 弹窗标题
  /// - `confirm` 确认按钮内容
  /// - `cancel` 取消按钮内容
  static Future<String?> showEditTextDialog(
    String content, {
    String title = '',
    String? hintText,
    String confirm = '',
    String cancel = '',
    TextValidate? validate,
    List<Widget>? actions,
    TextEditingController? textController,
  }) async {
    final bool ownController = textController == null;
    final TextEditingController textEditingController =
        textController ?? TextEditingController(text: content);
    var result = await Get.dialog<String>(
      _buildGlassDialogShell(
        title: title,
        child: Padding(
          padding: AppStyle.edgeInsetsT4,
          child: TextFormField(
            controller: textEditingController,
            autofocus: true,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              hintText: hintText ?? title,
            ),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (text) {
              if (validate == null) return null;
              return validate(text ?? '') ? null : '内容格式不正确';
            },
          ),
        ),
        actions: [
          ...?actions,
          TextButton(
            onPressed: Get.back,
            child: Text(cancel.isEmpty ? "取消" : cancel),
          ),
          FilledButton(
            onPressed: () {
              if (validate != null && !validate(textEditingController.text)) {
                return;
              }
              Get.back(result: textEditingController.text);
            },
            child: Text(confirm.isEmpty ? "确定" : confirm),
          ),
        ],
      ),
      barrierColor: Colors.black.withValues(alpha: 0.36),
    );
    if (ownController) {
      Future.delayed(const Duration(milliseconds: 350), textEditingController.dispose);
    }
    return result;
  }

  /// 多行文本编辑的弹窗
  /// - `items` 文本项配置
  /// - `title` 弹窗标题
  /// - `confirm` 确认按钮内容
  /// - `cancel` 取消按钮内容
  static Future<Map<String, String>?> showEditTextsDialog(
    List<TextEditItem> items, {
    String title = '',
    String confirm = '',
    String cancel = '',
  }) async {
    final controllers = items.map((item) => TextEditingController(text: item.value)).toList();
    final result = await Get.dialog<Map<String, String>>(
      _buildGlassDialogShell(
        title: title,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (int i = 0; i < items.length; i++) ...[
                if (i > 0) AppStyle.vGap12,
                TextField(
                  controller: controllers[i],
                  autofocus: i == 0,
                  obscureText: items[i].obscureText,
                  keyboardType: items[i].keyboardType,
                  decoration: InputDecoration(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    labelText: items[i].label,
                    hintText: items[i].hintText,
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: Get.back,
            child: Text(cancel.isEmpty ? '取消' : cancel),
          ),
          FilledButton(
            onPressed: () {
              for (int i = 0; i < items.length; i++) {
                final validate = items[i].validate;
                if (validate != null && !validate(controllers[i].text)) {
                  return;
                }
              }
              Get.back(
                result: {
                  for (int i = 0; i < items.length; i++) items[i].key: controllers[i].text,
                },
              );
            },
            child: Text(confirm.isEmpty ? '确定' : confirm),
          ),
        ],
      ),
      barrierColor: Colors.black.withValues(alpha: 0.36),
    );
    Future.delayed(const Duration(milliseconds: 350), () {
      for (final controller in controllers) {
        controller.dispose();
      }
    });
    return result;
  }

  static Future<T?> showOptionDialog<T>(
    List<T> contents,
    T value, {
    String title = '',
  }) async {
    return await Get.dialog<T>(
      Builder(builder: (context) {
        final colorScheme = Theme.of(context).colorScheme;
        return _buildGlassDialogShell(
          title: title,
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 380),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: contents.map((e) {
                  final selected = e == value;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Material(
                      color: selected
                          ? colorScheme.primary.withValues(alpha: 0.12)
                          : Colors.transparent,
                      borderRadius: AppStyle.radius12,
                      child: InkWell(
                        borderRadius: AppStyle.radius12,
                        onTap: () => Get.back(result: e),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  e.toString(),
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        color: selected ? colorScheme.primary : colorScheme.onSurface,
                                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                                      ),
                                ),
                              ),
                              if (selected)
                                Icon(
                                  Icons.check_rounded,
                                  size: 20,
                                  color: colorScheme.primary,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        );
      }),
      barrierColor: Colors.black.withValues(alpha: 0.36),
    );
  }

  static Future<T?> showInformationHelpDialog<T>({
    required List<Widget> content,
    Widget? title,
    List<Widget>? actions,
  }) async {
    final String? titleText = title is Text ? title.data : (title == null ? "帮助" : null);
    var result = await Get.dialog<T>(
      _buildGlassDialogShell(
        title: titleText,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 420),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null && titleText == null) ...[
                  DefaultTextStyle.merge(
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    child: title,
                  ),
                  AppStyle.vGap12,
                ],
                ...content,
              ],
            ),
          ),
        ),
        actions: actions ??
            [
              FilledButton(
                onPressed: Get.back,
                child: const Text("确定"),
              ),
            ],
      ),
      barrierColor: Colors.black.withValues(alpha: 0.36),
    );
    return result;
  }

  static Future showStatement() async {
    var text = await rootBundle.loadString("assets/statement.txt");

    var result = await showAlertDialog(
      text,
      selectable: true,
      title: "免责声明",
      confirm: "已阅读并同意",
      cancel: "退出",
    );
    if (!result) {
      exit(0);
    }
  }

  static Future<T?> showMapOptionDialog<T>(
    Map<T, String> contents,
    T value, {
    String title = '',
  }) async {
    return await Get.dialog<T>(
      Builder(builder: (context) {
        final colorScheme = Theme.of(context).colorScheme;
        return _buildGlassDialogShell(
          title: title,
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 380),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: contents.keys.map((e) {
                  final selected = e == value;
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Material(
                      color: selected
                          ? colorScheme.primary.withValues(alpha: 0.12)
                          : Colors.transparent,
                      borderRadius: AppStyle.radius12,
                      child: InkWell(
                        borderRadius: AppStyle.radius12,
                        onTap: () => Get.back(result: e),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  (contents[e] ?? '-').tr,
                                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                        color: selected ? colorScheme.primary : colorScheme.onSurface,
                                        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                                      ),
                                ),
                              ),
                              if (selected)
                                Icon(
                                  Icons.check_rounded,
                                  size: 20,
                                  color: colorScheme.primary,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        );
      }),
      barrierColor: Colors.black.withValues(alpha: 0.36),
    );
  }

  static void checkUpdate({bool showMsg = false}) async {
    try {
      int currentVer = Utils.parseVersion(packageInfo.version);
      CommonRequest request = CommonRequest();
      var versionInfo = await request.checkUpdate();
      if (versionInfo.versionNum > currentVer) {
        Get.dialog(
          _buildGlassDialogShell(
            title: "发现新版本 ${versionInfo.version}",
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: SingleChildScrollView(
                child: Text(
                  versionInfo.versionDesc,
                  style: const TextStyle(fontSize: 14.5, height: 1.5),
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: Get.back,
                child: const Text("稍后再说"),
              ),
              FilledButton(
                onPressed: () {
                  launchUrlString(
                    versionInfo.downloadUrl,
                    mode: LaunchMode.externalApplication,
                  );
                },
                child: const Text("立即更新"),
              ),
            ],
          ),
          barrierColor: Colors.black.withValues(alpha: 0.36),
        );
      } else {
        if (showMsg) {
          SmartDialog.showToast("当前已经是最新版本了");
        }
      }
    } catch (e) {
      Log.logPrint(e);
      if (showMsg) {
        SmartDialog.showToast("检查更新失败");
      }
    }
  }

  static int parseVersion(String version) {
    var sp = version.split('.');
    var num = "";
    for (var item in sp) {
      num = num + item.padLeft(2, '0');
    }
    return int.parse(num);
  }

  static String onlineToString(int num) {
    if (num >= 10000) {
      return "${(num / 10000.0).toStringAsFixed(1)}万";
    }
    return num.toString();
  }

  /// 检查相册权限
  static Future<bool> checkPhotoPermission() async {
    try {
      if (!Platform.isIOS) {
        return true;
      }
      var status = await Permission.photos.status;
      if (status == PermissionStatus.granted) {
        return true;
      }
      status = await Permission.photos.request();
      if (status.isGranted) {
        return true;
      } else {
        SmartDialog.showToast(
          "请授予相册访问权限",
        );
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  static final DeviceInfoPlugin deviceInfo = DeviceInfoPlugin();

  /// 检查文件权限
  static Future<bool> checkStorgePermission() async {
    try {
      if (!Platform.isAndroid) {
        return true;
      }
      Permission permission = Permission.storage;
      var androidIndo = await deviceInfo.androidInfo;
      if (androidIndo.version.sdkInt >= 33) {
        permission = Permission.manageExternalStorage;
      }

      var status = await permission.status;
      if (status == PermissionStatus.granted) {
        return true;
      }
      status = await permission.request();
      if (status.isGranted) {
        return true;
      } else {
        SmartDialog.showToast(
          "请授予文件访问权限",
        );
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  ///16进制颜色转换
  static Color convertHexColor(String hexColor) {
    hexColor = hexColor.replaceAll("#", "");
    if (hexColor.length == 4) {
      hexColor = "00$hexColor";
    }

    if (hexColor.length == 6) {
      var R = int.parse(hexColor.substring(0, 2), radix: 16);
      var G = int.parse(hexColor.substring(2, 4), radix: 16);
      var B = int.parse(hexColor.substring(4, 6), radix: 16);
      return Color.fromARGB(255, R, G, B);
    }
    if (hexColor.length == 8) {
      var A = int.parse(hexColor.substring(0, 2), radix: 16);
      var R = int.parse(hexColor.substring(2, 4), radix: 16);
      var G = int.parse(hexColor.substring(4, 6), radix: 16);
      var B = int.parse(hexColor.substring(6, 8), radix: 16);

      return Color.fromARGB(A, R, G, B);
    }

    return Colors.white;
  }

  /// 复制内容到剪贴板
  static void copyToClipboard(String text) async {
    try {
      await Clipboard.setData(ClipboardData(text: text));
      SmartDialog.showToast("已复制到剪贴板");
    } catch (e) {
      Log.logPrint(e);
      SmartDialog.showToast("复制到剪贴板失败: $e");
    }
  }

  /// 获取剪贴板内容
  static Future<String?> getClipboard() async {
    try {
      var content = await Clipboard.getData(Clipboard.kTextPlain);
      if (content == null) {
        SmartDialog.showToast("无法读取剪贴板内容");
        return null;
      }
      return content.text;
    } catch (e) {
      Log.logPrint(e);
      SmartDialog.showToast("读取剪切板内容失败：$e");
    }
    return null;
  }

  static bool isRegexFormat(String keyword) {
    return keyword.startsWith('/') && keyword.endsWith('/') && keyword.length > 2;
  }

  static String removeRegexFormat(String keyword) {
    return keyword.substring(1, keyword.length - 1);
  }

  static String parseFileSize(int size) {
    if (size < 1024) {
      return "$size B";
    }
    if (size < 1024 * 1024) {
      return "${(size / 1024).toStringAsFixed(2)} KB";
    }
    if (size < 1024 * 1024 * 1024) {
      return "${(size / 1024 / 1024).toStringAsFixed(2)} MB";
    }
    return "${(size / 1024 / 1024 / 1024).toStringAsFixed(2)} GB";
  }

  /// 随屏幕缩放比例调整
  static double scaleValue({
    required double value,
    required double playerH,
    required double designH,
    double upSens = 0.8,
    double downSens = 0.5,
    required double minSize,
    required double maxSize,
  }) {
    if (designH <= 0 || minSize >= maxSize) {
      return value;
    }
    // 限制
    double safeUpSens = upSens.clamp(0.0, 1.5);
    double safeDownSens = downSens.clamp(0.0, 1.0);
    var ratio = playerH / designH;
    // 双向控制放缩比率
    var adjustedRatio = ratio > 1 ? math.pow(ratio, safeUpSens).toDouble() : 1 - (1 - ratio) * safeDownSens;

    var result = value * adjustedRatio;
    var clamped = result.clamp(minSize, maxSize);
    return clamped.roundToDouble();
  }
}

class TextEditItem {
  final String key;
  final String value;
  final String? label;
  final String? hintText;
  final TextValidate? validate;
  final bool obscureText;
  final TextInputType? keyboardType;

  const TextEditItem({
    required this.key,
    this.value = '',
    this.label,
    this.hintText,
    this.validate,
    this.obscureText = false,
    this.keyboardType,
  });
}
