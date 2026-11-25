import 'package:material_ui/material_ui.dart';
import 'package:remixicon/remixicon.dart';

class Constant {
  static const String kUpdateFollow = "UpdateFollow";
  static const String kUpdateHistory = "UpdateHistory";
  static const String kUpdateDanmaku = "UpdateDanmaku";
  static const String kUpdateAccount = "UpdateAccount";

  static final Map<String, HomePageItem> allHomePages = {
    "recommend": HomePageItem(
      iconData: Remix.home_2_line,
      activeIconData: Remix.home_2_fill,
      title: "首页",
      index: 0,
      sfSymbol: "house",
      activeSfSymbol: "house.fill",
    ),
    "follow": HomePageItem(
      iconData: Remix.heart_line,
      activeIconData: Remix.heart_fill,
      title: "关注",
      index: 1,
      sfSymbol: "heart",
      activeSfSymbol: "heart.fill",
    ),
    "category": HomePageItem(
      iconData: Remix.apps_line,
      activeIconData: Remix.apps_fill,
      title: "分类",
      index: 2,
      sfSymbol: "square.grid.2x2",
      activeSfSymbol: "square.grid.2x2.fill",
    ),
    "user": HomePageItem(
      iconData: Remix.user_3_line,
      activeIconData: Remix.user_3_fill,
      title: "我的",
      index: 3,
      sfSymbol: "person",
      activeSfSymbol: "person.fill",
    ),
  };

  static const String kBiliBili = "bilibili";
  static const String kDouyu = "douyu";
  static const String kHuya = "huya";
  static const String kDouyin = "douyin";
  static const String kTwitch = "twitch";
}

class HomePageItem {
  final IconData iconData;
  final IconData activeIconData;
  final String title;
  final int index;
  final String sfSymbol;
  final String activeSfSymbol;

  HomePageItem({
    required this.iconData,
    IconData? activeIconData,
    required this.title,
    required this.index,
    required this.sfSymbol,
    String? activeSfSymbol,
  })  : activeIconData = activeIconData ?? iconData,
        activeSfSymbol = activeSfSymbol ?? sfSymbol;
}

enum DownloadState {
  notDownloaded,
  downloading,
  downloaded,
}

// 排序方法
enum SortMethod {
  watchDuration,
  siteId,
  recently,
  userNameASC,
  userNameDESC,
  tag,
}

extension SortMethodStore on SortMethod {
  String get storeValue => name;
  static SortMethod fromStore(String? v) {
    if (v == null) return SortMethod.watchDuration;
    return SortMethod.values.firstWhere(
      (e) => e.name == v,
      orElse: () => SortMethod.watchDuration,
    );
  }
}
