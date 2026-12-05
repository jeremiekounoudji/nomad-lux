import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../controllers/create_controller.dart';
import '../widgets/form_steps.dart';
import '../widgets/photos_step.dart';

/// Instagram "New post" chrome: ✕ / ‹ on the left, title, blue Next / Share on the right.
class CreateView extends GetView<CreateController> {
  const CreateView({super.key});

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !controller.publishing.value) controller.back();
      },
      child: Scaffold(
        appBar: AppBar(
          centerTitle: true,
          leading: Obx(() => IconButton(
                onPressed: controller.publishing.value ? null : controller.back,
                icon: FaIcon(
                  controller.step.value == CreateStep.photos ? FontAwesomeIcons.xmark : FontAwesomeIcons.chevronLeft,
                  size: AppSizes.iconSmall,
                ),
              )),
          title: Obx(() => Text(controller.stepTitle, style: AppTextStyles.screenTitle)),
          actions: [
            Obx(() => TextButton(
                  onPressed: controller.canContinue ? controller.next : null,
                  child: Text(
                    controller.isLast ? 'Share' : 'Next',
                    style: AppTextStyles.link.copyWith(color: controller.canContinue ? AppColors.accent : AppColors.accentDisabled),
                  ),
                )),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(2),
            child: Obx(() => LinearProgressIndicator(
                  value: (controller.step.value.index + 1) / CreateStep.values.length,
                  minHeight: 2,
                  color: AppColors.textPrimary,
                  backgroundColor: AppColors.fill,
                )),
          ),
        ),
        body: Obx(() => IndexedStack(
              index: controller.step.value.index,
              children: const [PhotosStep(), DetailsStep(), LocationStep(), PricingStep()],
            )),
      ),
    );
  }
}
