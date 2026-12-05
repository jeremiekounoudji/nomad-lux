import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../widgets/ig_button.dart';
import '../../../widgets/ig_text_field.dart';
import '../../../widgets/net_image.dart';
import '../../../widgets/shimmer_box.dart';
import '../controllers/payment_controller.dart';

/// Method list + mobile money number + Pay button.
class ChooseMethodPart extends StatelessWidget {
  final PaymentController controller;
  const ChooseMethodPart({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    return Obx(() {
      if (c.loadingMethods.value) {
        return Column(children: List.generate(3, (_) => const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpace.s2),
              child: ShimmerBox(height: 52, radius: AppRadius.md),
            )));
      }
      if (c.methods.isEmpty) {
        return Column(children: [
          Text(c.message.value ?? 'No payment method is available right now.', style: AppTextStyles.bodySecondary, textAlign: TextAlign.center),
          const SizedBox(height: AppSpace.s4),
          IgButton.secondary('Try again', onPressed: c.loadMethods, height: AppSizes.button),
        ]);
      }
      final m = c.method;
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text('Choose how to pay', style: AppTextStyles.bodyBold),
        const SizedBox(height: AppSpace.s2),
        for (final option in c.methods)
          _MethodTile(
            label: option.label,
            subtitle: option.isCard ? 'Card' : option.countryName,
            logo: option.logo,
            isCard: option.isCard,
            selected: option.code == c.selected.value,
            onTap: () => c.selected.value = option.code,
          ),
        if (m != null && !m.isCard) ...[
          const SizedBox(height: AppSpace.s3),
          IgTextField(controller: c.phone, hint: 'Mobile money number', keyboardType: TextInputType.phone),
          const SizedBox(height: AppSpace.s1),
          Text('You will get a prompt on this phone to approve the payment.', style: AppTextStyles.caption),
        ],
        if (m != null && m.isCard) ...[
          const SizedBox(height: AppSpace.s3),
          Text("You'll enter your card on Gloswitch's secure page, then come back here.", style: AppTextStyles.caption),
        ],
        if (c.message.value != null) ...[
          const SizedBox(height: AppSpace.s3),
          Text(c.message.value!, style: AppTextStyles.error),
        ],
        const SizedBox(height: AppSpace.s4),
        IgButton('Pay now', loading: c.starting.value, onPressed: c.canPay ? c.start : null),
      ]);
    });
  }
}

class _MethodTile extends StatelessWidget {
  final String label;
  final String subtitle;
  final String? logo;
  final bool isCard;
  final bool selected;
  final VoidCallback onTap;
  const _MethodTile({required this.label, required this.subtitle, this.logo, required this.isCard, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s1),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.md),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: selected ? AppColors.textPrimary : AppColors.border, width: selected ? 1.5 : 1),
          ),
          child: Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: SizedBox(
                width: 36,
                height: 36,
                child: logo != null
                    ? NetImage(logo, fit: BoxFit.contain)
                    : ColoredBox(
                        color: AppColors.fill,
                        child: Center(child: FaIcon(isCard ? FontAwesomeIcons.creditCard : FontAwesomeIcons.mobileScreen, size: 16)),
                      ),
              ),
            ),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(label, style: AppTextStyles.bodyBold, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (subtitle.isNotEmpty) Text(subtitle, style: AppTextStyles.caption, maxLines: 1, overflow: TextOverflow.ellipsis),
              ]),
            ),
            FaIcon(selected ? FontAwesomeIcons.solidCircleDot : FontAwesomeIcons.circle, size: 20,
                color: selected ? AppColors.textPrimary : AppColors.divider),
          ]),
        ),
      ),
    );
  }
}

/// Waiting for the buyer to approve on the phone / card page.
class WaitingPart extends StatelessWidget {
  final bool isCard;
  const WaitingPart({super.key, required this.isCard});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s4),
      child: Column(children: [
        const SizedBox(width: 36, height: 36, child: CircularProgressIndicator(strokeWidth: 2.5)),
        const SizedBox(height: AppSpace.s4),
        Text(isCard ? 'Complete the payment in your browser' : 'Check your phone', style: AppTextStyles.sectionTitle, textAlign: TextAlign.center),
        const SizedBox(height: AppSpace.s2),
        Text(
          isCard
              ? 'Come back to the app when you are done. This updates automatically.'
              : 'Approve the payment with your mobile money PIN. This updates automatically.',
          style: AppTextStyles.bodySecondary,
          textAlign: TextAlign.center,
        ),
      ]),
    );
  }
}
