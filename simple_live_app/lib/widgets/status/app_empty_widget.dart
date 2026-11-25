import 'package:lottie/lottie.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';

class AppEmptyWidget extends StatelessWidget {
  final Function()? onRefresh;

  const AppEmptyWidget({this.onRefresh, super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: AppStyle.edgeInsetsA24,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: onRefresh,
              child: LottieBuilder.asset(
                'assets/lotties/empty.json',
                width: 180,
                height: 180,
                repeat: false,
              ),
            ),
            AppStyle.vGap8,
            Text(
              "这里什么都没有",
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                color: colorScheme.onSurface,
              ),
            ),
            if (onRefresh != null) ...[
              AppStyle.vGap4,
              Text(
                "下拉页面或点击下方按钮刷新",
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              AppStyle.vGap16,
              GlassButton(
                sfSymbol: 'arrow.clockwise',
                icon: Icons.refresh_rounded,
                label: "刷新",
                variant: GlassButtonVariant.regular,
                onPressed: onRefresh,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
