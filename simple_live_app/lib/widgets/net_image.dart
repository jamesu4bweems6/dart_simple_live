import 'package:extended_image/extended_image.dart';
import 'package:material_ui/material_ui.dart';

class NetImage extends StatelessWidget {
  final String picUrl;
  final double? width;
  final double? height;
  final BoxFit? fit;
  final double borderRadius;

  const NetImage(
    this.picUrl, {
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = 0,
    super.key,
  });

  Widget _buildPlaceholder(BuildContext context, {required IconData icon}) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: width,
      height: height,
      color: isDark
          ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.45)
          : colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
      alignment: Alignment.center,
      child: Icon(
        icon,
        color: colorScheme.onSurfaceVariant.withValues(alpha: 0.45),
        size: 22,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);
    if (picUrl.isEmpty) {
      return ClipRRect(
        borderRadius: radius,
        child: Container(
          width: width,
          height: height,
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
          alignment: Alignment.center,
          child: Image.asset(
            'assets/images/logo.png',
            width: width,
            height: height,
            fit: BoxFit.contain,
          ),
        ),
      );
    }

    var pic = picUrl;
    if (pic.startsWith("//")) {
      pic = 'https:$pic';
    }

    return ClipRRect(
      borderRadius: radius,
      child: ExtendedImage.network(
        pic,
        fit: fit,
        height: height,
        width: width,
        shape: BoxShape.rectangle,
        borderRadius: radius,
        loadStateChanged: (state) {
          switch (state.extendedImageLoadState) {
            case LoadState.loading:
              return _buildPlaceholder(context, icon: Icons.image_outlined);
            case LoadState.failed:
              return _buildPlaceholder(context, icon: Icons.broken_image_outlined);
            case LoadState.completed:
              return AnimatedOpacity(
                opacity: 1.0,
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                child: state.completedWidget,
              );
          }
        },
      ),
    );
  }
}
