import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';

class DesktopRefreshButton extends StatelessWidget {
  final bool refreshing;
  final Function()? onPressed;

  const DesktopRefreshButton({
    required this.refreshing,
    this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (refreshing) {
      return GlassSurface(
        isCapsule: true,
        width: 42,
        height: 42,
        child: Center(
          child: GlassPlatform.isIOS
              ? const CupertinoActivityIndicator(radius: 9)
              : const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
        ),
      );
    }

    return GlassButton(
      sfSymbol: 'arrow.clockwise',
      icon: Icons.refresh_rounded,
      tooltip: "刷新",
      size: 42,
      iconSize: 20,
      onPressed: onPressed,
    );
  }
}
