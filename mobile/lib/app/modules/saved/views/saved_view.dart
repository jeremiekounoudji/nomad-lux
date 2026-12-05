import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_nav.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../widgets/property_grid.dart';
import '../../../widgets/state_views.dart';
import '../controllers/saved_controller.dart';

class SavedView extends GetView<SavedController> {
  const SavedView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: AppNav.back, icon: const FaIcon(FontAwesomeIcons.chevronLeft, size: AppSizes.iconSmall)),
        title: Text('Saved', style: AppTextStyles.screenTitle),
      ),
      body: RefreshIndicator(
        color: AppColors.textSecondary,
        onRefresh: controller.load,
        child: Obx(() {
          final items = controller.visible;
          return CustomScrollView(physics: const AlwaysScrollableScrollPhysics(), slivers: [
            if (controller.loading.value && controller.items.isEmpty)
              const PropertyGridShimmer()
            else if (controller.error.value != null && items.isEmpty)
              SliverFillRemaining(hasScrollBody: false, child: ErrorState(message: controller.error.value!, onRetry: controller.load))
            else if (items.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: EmptyState(icon: FontAwesomeIcons.bookmark, title: 'Save stays you love', subtitle: 'Tap ♡ on any listing to save it here.'),
              )
            else
              PropertyGridSliver(items: items, onTap: controller.open),
          ]);
        }),
      ),
    );
  }
}
