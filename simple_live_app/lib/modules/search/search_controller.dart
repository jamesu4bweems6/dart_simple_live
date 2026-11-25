import 'dart:async';

import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/app/sites.dart';
import 'package:simple_live_app/modules/search/search_list_controller.dart';

class AppSearchController extends GetxController with GetSingleTickerProviderStateMixin {
  late TabController tabController;
  int index = 0;
  final RxInt tabIndex = 0.obs;
  final RxInt searchMode = 0.obs;

  StreamSubscription<dynamic>? streamSubscription;
  final TextEditingController searchController = TextEditingController();

  AppSearchController() {
    tabController = TabController(length: Sites.supportSites.length, vsync: this);
    tabController.addListener(_onTabChanged);
    tabController.animation?.addListener(_onTabAnimated);
  }

  void _onTabChanged() {
    _handleSiteSwitch(tabController.index);
  }

  void _onTabAnimated() {
    final rounded = (tabController.animation?.value ?? 0).round();
    if (rounded >= 0 && rounded < tabController.length) {
      _handleSiteSwitch(rounded);
    }
  }

  void _handleSiteSwitch(int currentIndex) {
    if (tabIndex.value != currentIndex) {
      tabIndex.value = currentIndex;
    }
    if (index == currentIndex) {
      return;
    }
    index = currentIndex;
    if (!Get.isRegistered<SearchListController>(tag: Sites.supportSites[index].id)) {
      return;
    }
    final listController = Get.find<SearchListController>(tag: Sites.supportSites[index].id);
    if (listController.list.isEmpty && !listController.pageEmpty.value && listController.keyword.isNotEmpty) {
      listController.refreshData();
    }
  }

  void selectSite(int targetIndex) {
    if (targetIndex < 0 || targetIndex >= tabController.length) {
      return;
    }
    tabIndex.value = targetIndex;
    tabController.animateTo(targetIndex);
    _handleSiteSwitch(targetIndex);
  }

  void setSearchMode(int mode) {
    if (searchMode.value == mode) {
      return;
    }
    searchMode.value = mode;
    doSearch();
  }

  @override
  void onInit() {
    for (var site in Sites.supportSites) {
      Get.put(
        SearchListController(site),
        tag: site.id,
      );
    }
    super.onInit();
  }

  void doSearch() {
    final keyword = searchController.text.trim();
    if (keyword.isEmpty) {
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    for (var site in Sites.supportSites) {
      final listController = Get.find<SearchListController>(tag: site.id);
      listController.clear();
      listController.keyword = keyword;
      listController.searchMode.value = searchMode.value;
    }
    final current = Get.find<SearchListController>(tag: Sites.supportSites[index].id);
    current.refreshData();
  }

  @override
  void onClose() {
    streamSubscription?.cancel();
    tabController.removeListener(_onTabChanged);
    tabController.animation?.removeListener(_onTabAnimated);
    tabController.dispose();
    searchController.dispose();
    super.onClose();
  }
}
