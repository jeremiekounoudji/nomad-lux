import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_nav.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../../utils/formatters.dart';
import '../../../widgets/ig_button.dart';
import '../../../widgets/shimmer_box.dart';
import '../../../widgets/state_views.dart';
import '../controllers/wallet_controller.dart';

class WalletView extends GetView<WalletController> {
  const WalletView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: AppNav.back, icon: const FaIcon(FontAwesomeIcons.chevronLeft, size: AppSizes.iconSmall)),
        title: Text('Wallet', style: AppTextStyles.screenTitle),
      ),
      body: RefreshIndicator(
        color: AppColors.textSecondary,
        onRefresh: controller.load,
        child: Obx(() {
          final w = controller.wallet.value;
          if (controller.error.value != null && !controller.loading.value) {
            return ErrorState(message: controller.error.value!, onRetry: controller.load);
          }
          final loading = controller.loading.value;
          return ListView(physics: const AlwaysScrollableScrollPhysics(), padding: const EdgeInsets.all(AppSpace.s4), children: [
            Text('Available for payout', style: AppTextStyles.bodySecondary),
            const SizedBox(height: AppSpace.s1),
            loading
                ? const Align(alignment: Alignment.centerLeft, child: ShimmerBox(width: 180, height: 30))
                : FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(Formatters.money(w.payoutBalance, w.currency), style: AppTextStyles.appBarTitle.copyWith(fontSize: 32)),
                  ),
            if (w.nextPayoutAllowedAt != null && w.nextPayoutAllowedAt!.isAfter(DateTime.now()))
              Padding(
                padding: const EdgeInsets.only(top: AppSpace.s1),
                child: Text('Next payout possible on ${Formatters.fullDate(w.nextPayoutAllowedAt!)}', style: AppTextStyles.caption),
              ),
            const SizedBox(height: AppSpace.s4),
            Obx(() => IgButton('Request payout', loading: controller.requesting.value, onPressed: controller.canRequestPayout ? controller.requestPayout : null)),
            const SizedBox(height: AppSpace.s6),
            const Divider(),
            _Line(icon: FontAwesomeIcons.circleCheck, label: 'Paid by guests', value: loading ? null : Formatters.money(w.successfulAmount, w.currency)),
            _Line(icon: FontAwesomeIcons.hourglassHalf, label: 'Pending payments', value: loading ? null : Formatters.money(w.pendingAmount, w.currency)),
            _Line(icon: FontAwesomeIcons.wallet, label: 'Total earned', value: loading ? null : Formatters.money(w.totalBalance, w.currency)),
            const SizedBox(height: AppSpace.s4),
            Text('Guest payments become available for payout after the stay starts, per your cancellation policy.', style: AppTextStyles.caption),
          ]);
        }),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final FaIconData icon;
  final String label;
  final String? value;
  const _Line({required this.icon, required this.label, this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
      child: Row(children: [
        SizedBox(width: 28, child: Center(child: FaIcon(icon, size: 18))),
        const SizedBox(width: AppSpace.s3),
        Expanded(child: Text(label, style: AppTextStyles.body)),
        value == null ? const ShimmerBox(width: 90, height: 12) : Flexible(child: Text(value!, style: AppTextStyles.bodyBold, textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis)),
      ]),
    );
  }
}
