import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../widgets/property_list_tile.dart';
import '../../../widgets/state_views.dart';
import '../controllers/explore_controller.dart';
import '../widgets/explore_quilt.dart';
import '../widgets/explore_search_bar.dart';

class ExploreView extends GetView<ExploreController> {
  const ExploreView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          const ExploreSearchBar(),
          Expanded(child: Obx(() => controller.searching.value ? const _Results() : const _Grid())),
        ]),
      ),
    );
  }
}

class _Grid extends GetView<ExploreController> {
  const _Grid();

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.textSecondary,
      onRefresh: controller.load,
      child: Obx(() {
        final items = controller.explore;
        final loading = controller.loading.value;
        final error = controller.error.value;
        return CustomScrollView(
          controller: controller.scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (loading && items.isEmpty)
              const ExploreQuiltShimmer()
            else if (error != null && items.isEmpty)
              SliverFillRemaining(hasScrollBody: false, child: ErrorState(message: error, onRetry: controller.load))
            else if (items.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(icon: FontAwesomeIcons.compass, title: 'Nothing to explore yet'),
              )
            else
              ExploreQuiltSliver(items: items.toList(), onTap: controller.open),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpace.s8)),
          ],
        );
      }),
    );
  }
}

class _Results extends GetView<ExploreController> {
  const _Results();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final term = controller.term.value.trim();
      if (controller.loadingResults.value) {
        return ListView.builder(itemCount: 6, itemBuilder: (_, _) => const PropertyListTileShimmer());
      }
      if (term.length < 2) {
        return const EmptyState(icon: FontAwesomeIcons.locationDot, title: 'Search by city', subtitle: 'Try "Cotonou" or "Paris".');
      }
      if (controller.results.isEmpty) {
        return EmptyState(icon: FontAwesomeIcons.magnifyingGlass, title: 'No results', subtitle: 'No stays found in "$term".');
      }
      return ListView.builder(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        itemCount: controller.results.length,
        itemBuilder: (_, i) {
          final p = controller.results[i];
          return PropertyListTile(property: p, onTap: () => controller.open(p));
        },
      );
    });
  }
}
