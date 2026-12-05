import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../widgets/property_grid.dart';
import '../../../widgets/state_views.dart';
import '../controllers/place_controller.dart';
import '../../../../utils/app_nav.dart';

class PlaceView extends GetView<PlaceController> {
  final String city;
  const PlaceView({super.key, required this.city});

  // Tag captured when the route is built, so stacked place pages never share state.
  @override
  String? get tag => city;

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: AppNav.back, icon: const FaIcon(FontAwesomeIcons.chevronLeft, size: AppSizes.iconSmall)),
        title: Text(c.city, style: AppTextStyles.screenTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: RefreshIndicator(
        color: AppColors.textSecondary,
        onRefresh: c.load,
        child: Obx(() {
          final items = c.items;
          return CustomScrollView(physics: const AlwaysScrollableScrollPhysics(), slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSpace.s4),
                child: Row(children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(color: AppColors.fill, shape: BoxShape.circle),
                    child: const Center(child: FaIcon(FontAwesomeIcons.locationDot, size: 26)),
                  ),
                  const SizedBox(width: AppSpace.s4),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(c.city, style: AppTextStyles.sectionTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(c.loading.value ? 'Loading…' : '${items.length} stays', style: AppTextStyles.bodySecondary),
                    ]),
                  ),
                ]),
              ),
            ),
            if (c.loading.value && items.isEmpty)
              const PropertyGridShimmer()
            else if (c.error.value != null && items.isEmpty)
              SliverFillRemaining(hasScrollBody: false, child: ErrorState(message: c.error.value!, onRetry: c.load))
            else if (items.isEmpty)
              const SliverFillRemaining(hasScrollBody: false, child: EmptyState(icon: FontAwesomeIcons.house, title: 'No stays here yet'))
            else
              PropertyGridSliver(items: items.toList(), onTap: c.open),
          ]);
        }),
      ),
    );
  }
}
