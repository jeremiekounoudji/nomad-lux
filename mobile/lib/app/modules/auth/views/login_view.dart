import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../routes/app_routes.dart';
import '../../../widgets/ig_button.dart';
import '../../../widgets/ig_text_field.dart';
import '../../../widgets/state_views.dart';
import '../controllers/auth_controllers.dart';
import '../widgets/auth_widgets.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      footer: AuthFooter(prompt: "Don't have an account?", action: 'Sign up', onTap: () => Get.toNamed(AppRoutes.signup)),
      children: [
        const Wordmark(size: 50),
        const SizedBox(height: AppSpace.s8),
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
            PasswordField(controller: controller.password, obscure: controller.obscure, onSubmitted: (_) => controller.submit()),
          ]),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => Get.toNamed(AppRoutes.forgotPassword),
            child: Text('Forgot password?', style: AppTextStyles.link.copyWith(fontSize: 12)),
          ),
        ),
        const SizedBox(height: AppSpace.s2),
        Obx(() => IgButton(
              'Log in',
              loading: controller.loading.value,
              onPressed: controller.canSubmit.value ? controller.submit : null,
            )),
        const OrDivider(),
        Text('Find stays you will want to share.', style: AppTextStyles.bodySecondary, textAlign: TextAlign.center),
      ],
    );
  }
}
