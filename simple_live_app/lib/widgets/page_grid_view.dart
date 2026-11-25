import 'dart:io';

import 'package:easy_refresh/easy_refresh.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/controller/base_controller.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/status/app_empty_widget.dart';
import 'package:simple_live_app/widgets/status/app_error_widget.dart';
import 'package:simple_live_app/widgets/status/app_loadding_widget.dart';

class PageGridView extends StatelessWidget {
  final BasePageController pageController;
  final IndexedWidgetBuilder itemBuilder;
  final EdgeInsets? padding;
  final EdgeInsetsGeometry? contentPadding;
  final double? bottomPadding;
  final bool firstRefresh;
  final Function()? onLoginSuccess;
  final bool showPageLoadding;
  final double crossAxisSpacing, mainAxisSpacing;
  final int crossAxisCount;
  final bool showPCRefreshButton;

  const PageGridView({
    required this.itemBuilder,
    required this.pageController,
    this.padding,
    this.contentPadding,
    this.bottomPadding,
    this.firstRefresh = false,
    this.showPageLoadding = false,
    this.onLoginSuccess,
    this.crossAxisSpacing = 0.0,
    this.mainAxisSpacing = 0.0,
    this.showPCRefreshButton = true,
    required this.crossAxisCount,
    super.key,
  });

  EdgeInsets? _resolvePadding(BuildContext context) {
    final resolved = (contentPadding ?? padding)?.resolve(Directionality.of(context));
    if (bottomPadding == null) {
      return resolved;
    }
    if (resolved == null) {
      return EdgeInsets.only(bottom: bottomPadding!);
    }
    return resolved.copyWith(bottom: resolved.bottom + bottomPadding!);
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = Platform.isWindows || Platform.isLinux || Platform.isMacOS;
    final effectivePadding = _resolvePadding(context);

    return Obx(
      () => Stack(
        children: [
          EasyRefresh(
            header: GlassPlatform.isIOS
                ? const CupertinoHeader(
                    processedDuration: Duration(milliseconds: 300),
                    safeArea: true,
                  )
                : const MaterialHeader(
                    processedDuration: Duration(milliseconds: 350),
                  ),
            footer: GlassPlatform.isIOS
                ? const CupertinoFooter(
                    processedDuration: Duration(milliseconds: 300),
                  )
                : const MaterialFooter(
                    processedDuration: Duration(milliseconds: 350),
                  ),
            scrollController: pageController.scrollController,
            controller: pageController.easyRefreshController,
            refreshOnStart: firstRefresh,
            onLoad: pageController.loadData,
            onRefresh: pageController.refreshData,
            child: MasonryGridView.count(
              padding: effectivePadding,
              itemCount: pageController.list.length,
              itemBuilder: itemBuilder,
              crossAxisCount: crossAxisCount,
              crossAxisSpacing: crossAxisSpacing,
              mainAxisSpacing: mainAxisSpacing,
            ),
          ),
          if (isDesktop &&
              pageController.canLoadMore.value &&
              !pageController.pageLoadding.value &&
              !pageController.pageEmpty.value)
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: Center(
                child: GlassButton(
                  label: "加载更多",
                  onPressed: pageController.loadData,
                ),
              ),
            ),
          if (isDesktop &&
              pageController.canLoadMore.value &&
              !pageController.pageLoadding.value &&
              !pageController.pageEmpty.value &&
              showPCRefreshButton)
            Positioned(
              bottom: 16,
              right: 16,
              child: GlassButton(
                sfSymbol: 'arrow.clockwise',
                icon: Icons.refresh_rounded,
                tooltip: "刷新",
                size: 42,
                onPressed: () {
                  pageController.refreshData();
                },
              ),
            ),
          if (pageController.pageEmpty.value)
            AppEmptyWidget(
              onRefresh: () => pageController.refreshData(),
            ),
          if (showPageLoadding && pageController.pageLoadding.value)
            const AppLoaddingWidget(),
          if (pageController.pageError.value)
            AppErrorWidget(
              errorMsg: pageController.errorMsg.value,
              onRefresh: () => pageController.refreshData(),
            ),
        ],
      ),
    );
  }
}
