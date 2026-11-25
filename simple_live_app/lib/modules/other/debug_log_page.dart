import 'dart:io';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:simple_live_app/app/app_style.dart';
import 'package:simple_live_app/app/log.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';

class DebugLogPage extends StatelessWidget {
  const DebugLogPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final topInset = GlassPlatform.useNativeGlass ? GlassHeaderBar.topContentInset(context) : 12.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 24;

    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.useNativeGlass,
      appBar: GlassHeaderBar(
        titleText: "调试日志",
        actions: [
          GlassButton(
            sfSymbol: 'square.and.arrow.up',
            icon: Icons.share_rounded,
            size: 38,
            iconSize: 18,
            tooltip: "导出分享日志",
            onPressed: () async {
              final msg =
                  Log.debugLogs.map((x) => "${x.datetime}\r\n${x.content}").join('\r\n\r\n');
              final dir = await getApplicationDocumentsDirectory();
              final logFile = File('${dir.path}/${DateTime.now().millisecondsSinceEpoch}.log');
              await logFile.writeAsString(msg);
              SharePlus.instance.share(ShareParams(files: [XFile(logFile.path)]));
            },
          ),
          GlassButton(
            sfSymbol: 'trash',
            icon: Icons.delete_outline_rounded,
            size: 38,
            iconSize: 18,
            tooltip: "清空日志",
            onPressed: () {
              Log.debugLogs.clear();
            },
          ),
        ],
      ),
      body: Obx(() {
        if (Log.debugLogs.isEmpty) {
          return Center(
            child: Padding(
              padding: EdgeInsets.only(top: topInset, bottom: bottomInset),
              child: Text(
                "暂无调试日志",
                style: theme.textTheme.bodySmall,
              ),
            ),
          );
        }

        return ListView.separated(
          itemCount: Log.debugLogs.length,
          separatorBuilder: (_, __) => AppStyle.vGap8,
          padding: EdgeInsets.fromLTRB(16, topInset, 16, bottomInset),
          itemBuilder: (context, i) {
            final item = Log.debugLogs[i];
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: AppStyle.groupedCardColor(context),
                borderRadius: AppStyle.radius12,
                border: Border.all(
                  color: AppStyle.groupedCardBorderColor(context),
                  width: 0.75,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.datetime.toString(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  AppStyle.vGap4,
                  SelectableText(
                    item.content,
                    style: TextStyle(
                      color: item.color ?? colorScheme.onSurface,
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}
