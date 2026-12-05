import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../widgets/ig_button.dart';
import '../../../widgets/ig_text_field.dart';
import '../../../widgets/state_views.dart';
import '../controllers/auth_controllers.dart';
import '../widgets/auth_widgets.dart';
import '../../../../utils/app_nav.dart';

class SignupView extends GetView<SignupController> {
  const SignupView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      footer: AuthFooter(prompt: 'Have an account?', action: 'Log in', onTap: AppNav.back),
      children: [
        const Wordmark(size: 50),
        const SizedBox(height: AppSpace.s3),
        Text(
          'Sign up to discover and book unique stays.',
          style: AppTextStyles.bodyBold.copyWith(fontSize: 16, color: AppTextStyles.bodySecondary.color),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpace.s6),
        AutofillGroup(
          child: Column(children: [
            IgTextField(
              controller: controller.email,
              hint: 'Email address',
              keyboardType: TextInputType.emailAddress,
              action: TextInputAction.next,
              autofill: const [AutofillHints.email],
            ),
            const SizedBox(height: AppSpace.s2),
            IgTextField(
              controller: controller.name,
              hint: 'Full name',
              action: TextInputAction.next,
              autofill: const [AutofillHints.name],
              maxLength: 80,
            ),
            const SizedBox(height: AppSpace.s2),
            PasswordField(
              controller: controller.password,
              obscure: controller.obscure,
              hint: 'Password (8+ characters)',
              onSubmitted: (_) => controller.submit(),
            ),
          ]),
        ),
        const SizedBox(height: AppSpace.s4),
        Text(
          'By signing up, you agree to our Terms and Privacy Policy.',
          style: AppTextStyles.caption,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpace.s4),
        Obx(() => IgButton(
              'Sign up',
              loading: controller.loading.value,
              onPressed: controller.canSubmit.value ? controller.submit : null,
            )),
      ],
    );
  }
}
