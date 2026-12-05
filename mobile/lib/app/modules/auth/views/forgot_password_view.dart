import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../widgets/ig_button.dart';
import '../../../widgets/ig_text_field.dart';
import '../controllers/auth_controllers.dart';
import '../widgets/auth_widgets.dart';
import '../../../../utils/app_nav.dart';

class ForgotPasswordView extends GetView<ForgotPasswordController> {
  const ForgotPasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      showBack: true,
      footer: AuthFooter(prompt: 'Remembered it?', action: 'Back to log in', onTap: AppNav.back),
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.textPrimary, width: 2.5)),
          child: const Center(child: FaIcon(FontAwesomeIcons.lock, size: 36, color: AppColors.textPrimary)),
        ),
        const SizedBox(height: AppSpace.s4),
        Text('Trouble logging in?', style: AppTextStyles.sectionTitle, textAlign: TextAlign.center),
        const SizedBox(height: AppSpace.s2),
        Obx(() => Text(
              controller.sent.value
                  ? 'If an account exists for this e-mail, we sent a link to reset your password.'
                  : "Enter your e-mail and we'll send you a link to get back into your account.",
              style: AppTextStyles.bodySecondary,
              textAlign: TextAlign.center,
            )),
        const SizedBox(height: AppSpace.s5),
        IgTextField(
          controller: controller.email,
          hint: 'Email address',
          keyboardType: TextInputType.emailAddress,
          action: TextInputAction.send,
          onSubmitted: (_) => controller.submit(),
        ),
        const SizedBox(height: AppSpace.s4),
        Obx(() => IgButton(
              controller.sent.value ? 'Send again' : 'Send login link',
              loading: controller.loading.value,
              onPressed: controller.canSubmit.value ? controller.submit : null,
            )),
      ],
    );
  }
}
