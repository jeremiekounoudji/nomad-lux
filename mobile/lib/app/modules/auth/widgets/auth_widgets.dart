import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../widgets/ig_text_field.dart';
import '../../../../utils/app_nav.dart';

/// Centered, width-capped, keyboard-safe column used by every auth screen.
class AuthScaffold extends StatelessWidget {
  final List<Widget> children;
  final Widget? footer;
  final bool showBack;
  const AuthScaffold({super.key, required this.children, this.footer, this.showBack = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: showBack
          ? AppBar(
              leading: IconButton(
                onPressed: AppNav.back,
                icon: const FaIcon(FontAwesomeIcons.chevronLeft, size: AppSizes.iconSmall),
              ),
            )
          : null,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s8, vertical: AppSpace.s6),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 360),
                    child: Column(mainAxisSize: MainAxisSize.min, children: children),
                  ),
                ),
              ),
            ),
            if (footer != null) ...[const Divider(), footer!],
          ],
        ),
      ),
    );
  }
}

/// "Don't have an account? Sign up." bar pinned to the bottom.
class AuthFooter extends StatelessWidget {
  final String prompt;
  final String action;
  final VoidCallback onTap;
  const AuthFooter({super.key, required this.prompt, required this.action, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s4, horizontal: AppSpace.s4),
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          Text('$prompt ', style: AppTextStyles.bodySecondary),
          GestureDetector(onTap: onTap, child: Text(action, style: AppTextStyles.link)),
        ],
      ),
    );
  }
}

/// "—— OR ——"
class OrDivider extends StatelessWidget {
  const OrDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s5),
      child: Row(children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
          child: Text('OR', style: AppTextStyles.captionBold.copyWith(color: AppColors.textTertiary)),
        ),
        const Expanded(child: Divider()),
      ]),
    );
  }
}

/// Password field with the Instagram "Show/Hide" text toggle.
class PasswordField extends StatelessWidget {
  final TextEditingController controller;
  final RxBool obscure;
  final String hint;
  final ValueChanged<String>? onSubmitted;
  const PasswordField({super.key, required this.controller, required this.obscure, this.hint = 'Password', this.onSubmitted});

  @override
  Widget build(BuildContext context) {
    return Obx(() => IgTextField(
          controller: controller,
          hint: hint,
          obscure: obscure.value,
          action: TextInputAction.done,
          autofill: const [AutofillHints.password],
          onSubmitted: onSubmitted,
          suffix: TextButton(
            onPressed: obscure.toggle,
            child: Text(obscure.value ? 'Show' : 'Hide', style: AppTextStyles.bodyBold),
          ),
        ));
  }
}
