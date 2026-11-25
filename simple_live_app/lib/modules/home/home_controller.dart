import 'dart:async';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/controller/base_controller.dart';
import 'package:simple_live_app/app/event_bus.dart';
import 'package:simple_live_app/app/sites.dart';
import 'package:simple_live_app/modules/home/home_list_controller.dart';
import 'package:simple_live_app/routes/route_path.dart';

class HomeController extends GetxController with GetSingleTickerProviderStateMixin {
  late TabController tabController;
  final RxInt tabIndex = 0.obs;

  HomeController() {
    tabController = TabController(length: Sites.supportSites.length, vsync: this);
    tabController.addListener(_onTabChanged);
    tabController.animation?.addListener(_onTabAnimated);
  }

  StreamSubscription<dynamic>? streamSubscription;

  void _onTabChanged() {
    if (tabIndex.value != tabController.index) {
      tabIndex.value = tabController.index;
    }
  }

  void _onTabAnimated() {
    final rounded = (tabController.animation?.value ?? 0).round();
    if (rounded >= 0 && rounded < tabController.length && tabIndex.value != rounded) {
      tabIndex.value = rounded;
    }
  }

  void selectSite(int index) {
    if (index < 0 || index >= tabController.length) {
      return;
    }
    if (tabIndex.value == index && tabController.index == index) {
      refreshOrScrollTop();
      return;
    }
    tabIndex.value = index;
    tabController.animateTo(index);
  }

  @override
  void onInit() {
    streamSubscription = EventBus.instance.listen(
      EventBus.kBottomNavigationBarClicked,
      (index) {
        if (index == 0) {
          refreshOrScrollTop();
        }
      },
    );
    for (var site in Sites.supportSites) {
      Get.put(HomeListController(site), tag: site.id);
    }

    super.onInit();
  }

  void refreshOrScrollTop() {
    var currentIndex = tabController.index;
    BasePageController controller;
    controller = Get.find<HomeListController>(tag: Sites.supportSites[currentIndex].id);
    controller.scrollToTopOrRefresh();
  }

  void toSearch() {
    Get.toNamed(RoutePath.kSearch);
  }

  @override
  void onClose() {
    streamSubscription?.cancel();
    tabController.removeListener(_onTabChanged);
    tabController.animation?.removeListener(_onTabAnimated);
    tabController.dispose();
    super.onClose();
  }
}
