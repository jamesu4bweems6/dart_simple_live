import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';

class AppErrorWidget extends StatelessWidget {
  final Function()? onRefresh;
  final String errorMsg;

  const AppErrorWidget({this.errorMsg = "", this.onRefresh, super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: AppStyle.edgeInsetsA24,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 320),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: onRefresh,
                child: LottieBuilder.asset(
                  'assets/lotties/error.json',
                  width: 200,
                  repeat: false,
                ),
              ),
              AppStyle.vGap8,
              Text(
                "加载失败",
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: colorScheme.onSurface,
                ),
              ),
              if (errorMsg.isNotEmpty) ...[
                AppStyle.vGap4,
                Text(
                  errorMsg,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
              if (onRefresh != null) ...[
                AppStyle.vGap16,
                GlassButton(
                  sfSymbol: 'arrow.clockwise',
                  icon: Icons.refresh_rounded,
                  label: "重新加载",
                  variant: GlassButtonVariant.prominent,
                  onPressed: onRefresh,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
