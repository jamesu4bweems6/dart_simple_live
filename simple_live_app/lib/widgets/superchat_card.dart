import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/utils.dart';
import 'package:simple_live_app/widgets/net_image.dart';
import 'package:simple_live_core/simple_live_core.dart';

class SuperChatCard extends StatefulWidget {
  final LiveSuperChatMessage message;
  const SuperChatCard(
    this.message, {
    super.key,
  });

  @override
  State<SuperChatCard> createState() => _SuperChatCardState();
}

class _SuperChatCardState extends State<SuperChatCard> {
  static const Color _darkInk = Color(0xFF14161B);
  static const Color _lightInk = Colors.white;

  int _remainSeconds() {
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final end = widget.message.endTime.millisecondsSinceEpoch ~/ 1000;
    return (end - now).clamp(0, 7200);
  }

  /// Picks whichever ink color yields higher WCAG contrast ratio against [bg].
  Color _contrastInk(Color bg) {
    final bgLum = bg.computeLuminance();
    final lightContrast = (1.0 + 0.05) / (bgLum + 0.05);
    final darkContrast = (bgLum + 0.05) / (_darkInk.computeLuminance() + 0.05);
    return darkContrast >= lightContrast ? _darkInk : _lightInk;
  }

  @override
  Widget build(BuildContext context) {
    final remain = _remainSeconds();
    final headerBg = Utils.convertHexColor(widget.message.backgroundColor);
    final bodyBg = Utils.convertHexColor(widget.message.backgroundBottomColor);
    final headerInk = _contrastInk(headerBg);
    final bodyInk = _contrastInk(bodyBg);
    final isDarkTheme = Theme.of(context).brightness == Brightness.dark;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppStyle.radius14,
        border: Border.all(
          color: (isDarkTheme ? Colors.white : Colors.black).withValues(alpha: 0.08),
          width: 0.6,
        ),
        boxShadow: isDarkTheme
            ? const []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: AppStyle.radius14,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: headerBg,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(1.5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: headerInk.withValues(alpha: 0.2),
                        width: 1,
                      ),
                    ),
                    child: NetImage(
                      widget.message.face,
                      width: 38,
                      height: 38,
                      borderRadius: 19,
                    ),
                  ),
                  AppStyle.hGap12,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.message.userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            height: 1.25,
                            color: headerInk,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "￥${widget.message.price}",
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            height: 1.2,
                            color: headerInk.withValues(alpha: 0.82),
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppStyle.hGap8,
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: headerInk.withValues(alpha: 0.12),
                      borderRadius: AppStyle.radiusFull,
                      border: Border.all(
                        color: headerInk.withValues(alpha: 0.14),
                        width: 0.6,
                      ),
                    ),
                    child: Text(
                      "${remain}s",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        height: 1.15,
                        color: headerInk,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: bodyBg,
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
              child: SelectableText(
                widget.message.message,
                style: TextStyle(
                  color: bodyInk,
                  fontSize: 14,
                  height: 1.45,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
