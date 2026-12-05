import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../../utils/formatters.dart';
import '../../../widgets/ig_button.dart';
import '../../../widgets/state_views.dart';
import '../controllers/payment_controller.dart';
import '../widgets/payment_parts.dart';

class PaymentSheet extends GetView<PaymentController> {
  final String tagId;
  const PaymentSheet({super.key, required this.tagId});

  @override
  String? get tag => tagId;

  @override
  Widget build(BuildContext context) {
    final b = controller.booking;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.9),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, 0, AppSpace.s4, AppSpace.s4),
          child: SafeArea(
            top: false,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const SheetHandle(),
              Text('Pay for your stay', style: AppTextStyles.sectionTitle, textAlign: TextAlign.center),
              const SizedBox(height: AppSpace.s1),
              Text(
                '${b.propertyTitle} · ${Formatters.money(b.totalAmount, b.currency)}',
                style: AppTextStyles.bodySecondary,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: AppSpace.s4),
              Obx(() => switch (controller.step.value) {
                    PayStep.choose => ChooseMethodPart(controller: controller),
                    PayStep.waiting => WaitingPart(isCard: controller.method?.isCard ?? false),
                    PayStep.failed => _Result(
                        icon: FontAwesomeIcons.circleXmark,
                        title: 'Payment not completed',
                        text: controller.message.value ?? 'The payment was declined or cancelled. You can try again.',
                        action: IgButton('Try again', onPressed: controller.retry),
                      ),
                    PayStep.timeout => _Result(
                        icon: FontAwesomeIcons.clock,
                        title: 'Still waiting for confirmation',
                        text: 'If you approved the payment, your trip will update automatically within a few minutes.',
                        action: IgButton.secondary('I approved it, check again', onPressed: controller.checkAgain, height: AppSizes.button),
                      ),
                  }),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Result extends StatelessWidget {
  final FaIconData icon;
  final String title;
  final String text;
  final Widget action;
  const _Result({required this.icon, required this.title, required this.text, required this.action});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      FaIcon(icon, size: 44),
      const SizedBox(height: AppSpace.s3),
      Text(title, style: AppTextStyles.sectionTitle, textAlign: TextAlign.center),
      const SizedBox(height: AppSpace.s2),
      Text(text, style: AppTextStyles.bodySecondary, textAlign: TextAlign.center),
      const SizedBox(height: AppSpace.s5),
      action,
    ]);
  }
}
