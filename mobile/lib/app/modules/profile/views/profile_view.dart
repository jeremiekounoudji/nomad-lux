import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../widgets/property_grid.dart';
import '../../../widgets/state_views.dart';
import '../controllers/profile_controller.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_menus.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Obx(() => Row(children: [
              const FaIcon(FontAwesomeIcons.lock, size: 13),
              const SizedBox(width: AppSpace.s2),
              Flexible(
                child: Text(controller.user?.handle ?? '', style: AppTextStyles.appBarTitle, maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ])),
        actions: [
          const CreatePopover(),
          IconButton(onPressed: ProfileMenuSheet.show, icon: const FaIcon(FontAwesomeIcons.bars, size: AppSizes.icon)),
          const SizedBox(width: AppSpace.s1),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.textSecondary,
        onRefresh: controller.load,
        child: Obx(() {
          final isListings = controller.tab.value == ProfileTab.listings;
          final items = isListings ? controller.listings : controller.saved;
          final loading = isListings ? controller.loading.value : controller.loadingSaved.value;
          return CustomScrollView(physics: const AlwaysScrollableScrollPhysics(), slivers: [
            const SliverToBoxAdapter(child: ProfileHeader()),
            SliverToBoxAdapter(child: _GridTabs(isListings: isListings, onSelect: controller.setTab)),
            if (loading && items.isEmpty)
              const PropertyGridShimmer(count: 9)
            else if (controller.error.value != null && items.isEmpty && isListings)
              SliverFillRemaining(hasScrollBody: false, child: ErrorState(message: controller.error.value!, onRetry: controller.load))
            else if (items.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: isListings
                    ? EmptyState(
                        icon: FontAwesomeIcons.camera,
                        title: 'Share your place',
                        subtitle: 'When you list a property, it will appear on your profile.',
                        actionLabel: 'List your first property',
                        onAction: controller.openCreate,
                      )
                    : const EmptyState(icon: FontAwesomeIcons.bookmark, title: 'Save stays you love', subtitle: 'Tap ♡ on a listing to save it here.'),
              )
            else
              PropertyGridSliver(items: items.toList(), onTap: controller.open, showStatus: isListings),
            const SliverToBoxAdapter(child: SizedBox(height: AppSpace.s8)),
          ]);
        }),
      ),
    );
  }
}

class _GridTabs extends StatelessWidget {
  final bool isListings;
  final ValueChanged<ProfileTab> onSelect;
  const _GridTabs({required this.isListings, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    Widget tab(FaIconData icon, bool active, ProfileTab t) => Expanded(
          child: GestureDetector(
            onTap: () => onSelect(t),
            behavior: HitTestBehavior.opaque,
            child: Container(
              height: AppSizes.button,
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: active ? AppColors.textPrimary : AppColors.divider, width: active ? 1 : AppSizes.hairline)),
              ),
              child: Center(child: FaIcon(icon, size: 20, color: active ? AppColors.textPrimary : AppColors.textTertiary)),
            ),
          ),
        );
    return Row(children: [
      tab(FontAwesomeIcons.tableCells, isListings, ProfileTab.listings),
      tab(FontAwesomeIcons.bookmark, !isListings, ProfileTab.saved),
    ]);
  }
}
