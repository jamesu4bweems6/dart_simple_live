import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_code_scanner_plus/qr_code_scanner_plus.dart';
import 'package:simple_live_app/modules/sync/local_sync/scan_qr/sync_scan_qr_controller.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';

class SyncScanQRPage extends GetView<SyncScanQRControlelr> {
  const SyncScanQRPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom + 36;

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: GlassHeaderBar(
        backgroundColor: Colors.black,
        showBackButton: false,
        leading: GlassButton(
          sfSymbol: 'chevron.left',
          icon: Icons.arrow_back_ios_new_rounded,
          variant: GlassButtonVariant.clear,
          foregroundColor: Colors.white,
          size: 38,
          iconSize: 17,
          tooltip: MaterialLocalizations.of(context).backButtonTooltip,
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          "扫描二维码",
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
        actions: [
          GlassButton(
            sfSymbol: 'bolt.fill',
            icon: Icons.flash_on_rounded,
            variant: GlassButtonVariant.clear,
            foregroundColor: Colors.white,
            size: 38,
            iconSize: 18,
            tooltip: "闪光灯",
            onPressed: () {
              controller.qrController?.toggleFlash();
            },
          ),
          GlassButton(
            sfSymbol: 'arrow.triangle.2.circlepath.camera',
            icon: Icons.flip_camera_ios_rounded,
            variant: GlassButtonVariant.clear,
            foregroundColor: Colors.white,
            size: 38,
            iconSize: 18,
            tooltip: "切换摄像头",
            onPressed: () {
              controller.qrController?.flipCamera();
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          QRView(
            key: controller.qrKey,
            onQRViewCreated: controller.onQRViewCreated,
          ),
          const ScanRectangle(),
          Positioned(
            left: 24,
            right: 24,
            bottom: bottomInset,
            child: const Center(
              child: GlassBadge(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Text(
                  "将二维码置于扫描框内即可自动识别",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ScanRectangle extends StatefulWidget {
  const ScanRectangle({super.key});

  @override
  State<ScanRectangle> createState() => _ScanRectangleState();
}

class _ScanRectangleState extends State<ScanRectangle> with SingleTickerProviderStateMixin {
  late AnimationController animeController;
  late Animation<Offset> animation;

  @override
  void initState() {
    animeController = AnimationController(duration: const Duration(seconds: 2), vsync: this);
    animeController.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        animeController.reverse();
      } else if (status == AnimationStatus.dismissed) {
        animeController.forward();
      }
    });
    animation = Tween(
      begin: const Offset(0, 0),
      end: const Offset(0, 1),
    ).animate(CurvedAnimation(parent: animeController, curve: Curves.easeInOut));
    animeController.forward();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.primary;
    return Center(
      child: Container(
        height: 248,
        width: 248,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.7),
            width: 2,
          ),
        ),
        child: SlideTransition(
          position: animation,
          child: Container(
            height: 248,
            width: 248,
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  width: 2.5,
                  color: accent,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    animeController.dispose();
    super.dispose();
  }
}
