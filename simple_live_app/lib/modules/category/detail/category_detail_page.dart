import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';
import 'package:simple_live_app/modules/category/detail/category_detail_controller.dart';
import 'package:simple_live_app/widgets/glass/glass_widgets.dart';
import 'package:simple_live_app/widgets/keep_alive_wrapper.dart';
import 'package:simple_live_app/widgets/live_room_card.dart';
import 'package:simple_live_app/widgets/page_grid_view.dart';

class CategoryDetailPage extends GetView<CategoryDetailController> {
  const CategoryDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final crossAxisCount = (size.width / 220).floor().clamp(2, 6);
    final topInset = GlassPlatform.isIOS
        ? GlassHeaderBar.topContentInset(context, toolbarHeight: 56, extra: 8)
        : 12.0;
    final bottomInset = MediaQuery.paddingOf(context).bottom + 20.0;

    return Scaffold(
      extendBodyBehindAppBar: GlassPlatform.isIOS,
      appBar: GlassHeaderBar(
        titleText: controller.subCategory.name,
        centerTitle: GlassPlatform.isIOS,
      ),
      body: KeepAliveWrapper(
        child: PageGridView(
          pageController: controller,
          contentPadding: EdgeInsets.fromLTRB(14, topInset, 14, bottomInset),
          firstRefresh: true,
          mainAxisSpacing: 14,
          crossAxisSpacing: 14,
          crossAxisCount: crossAxisCount,
          itemBuilder: (_, i) {
            var item = controller.list[i];
            return LiveRoomCard(controller.site, item);
          },
        ),
      ),
    );
  }
}
