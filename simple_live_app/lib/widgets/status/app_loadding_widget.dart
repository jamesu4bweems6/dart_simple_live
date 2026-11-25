import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';

class AppLoaddingWidget extends StatelessWidget {
  const AppLoaddingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GlassSurface(
        isCapsule: true,
        style: GlassStyle.regular,
        width: 52,
        height: 52,
        child: Center(
          child: GlassPlatform.isIOS
              ? const CupertinoActivityIndicator(radius: 11)
              : SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.4,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
        ),
      ),
    );
  }
}
