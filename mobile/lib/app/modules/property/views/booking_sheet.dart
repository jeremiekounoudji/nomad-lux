import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../../utils/formatters.dart';
import '../../../widgets/ig_button.dart';
import '../../../widgets/ig_text_field.dart';
import '../../../widgets/state_views.dart';
import '../controllers/booking_sheet_controller.dart';

/// Booking request sheet (AppNav.sheet). Scrolls with the keyboard open.
class BookingSheet extends GetView<BookingSheetController> {
  final String tagId;
  const BookingSheet({super.key, required this.tagId});

  @override
  String? get tag => tagId;

  @override
  Widget build(BuildContext context) {
    final p = controller.property;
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
              Text('Request to book', style: AppTextStyles.sectionTitle, textAlign: TextAlign.center),
              const SizedBox(height: AppSpace.s4),
              Obx(() => _Row(
                    icon: FontAwesomeIcons.calendar,
                    title: 'Dates',
                    value: controller.range.value == null
                        ? 'Add dates'
                        : Formatters.dateRange(controller.range.value!.start, controller.range.value!.end),
                    onTap: controller.pickDates,
                  )),
              const Divider(),
              _GuestsRow(controller: controller),
              const Divider(),
              const SizedBox(height: AppSpace.s3),
              IgTextField(controller: controller.notes, hint: 'Message to the host (optional)', maxLines: 3, maxLength: 500),
              const SizedBox(height: AppSpace.s4),
              Obx(() => controller.nights == 0 ? const SizedBox.shrink() : _Breakdown(controller: controller)),
              const SizedBox(height: AppSpace.s4),
              Obx(() => IgButton(
                    controller.nights == 0 ? 'Select dates' : 'Request · ${Formatters.money(controller.total, p.currency)}',
                    loading: controller.submitting.value,
                    onPressed: controller.canSubmit ? controller.submit : null,
                  )),
              const SizedBox(height: AppSpace.s2),
              Text("You won't be charged until the host accepts.", style: AppTextStyles.caption, textAlign: TextAlign.center),
            ]),
          ),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  final FaIconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;
  const _Row({required this.icon, required this.title, required this.value, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpace.s3),
        child: Row(children: [
          SizedBox(width: 28, child: Center(child: FaIcon(icon, size: 18))),
          const SizedBox(width: AppSpace.s3),
          Text(title, style: AppTextStyles.bodyBold),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: Text(value, style: AppTextStyles.bodySecondary, textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: AppSpace.s2),
          const FaIcon(FontAwesomeIcons.chevronRight, size: 12, color: AppColors.textTertiary),
        ]),
      ),
    );
  }
}

class _GuestsRow extends StatelessWidget {
  final BookingSheetController controller;
  const _GuestsRow({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
      child: Row(children: [
        const SizedBox(width: 28, child: Center(child: FaIcon(FontAwesomeIcons.userGroup, size: 16))),
        const SizedBox(width: AppSpace.s3),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Guests', style: AppTextStyles.bodyBold),
            Text('Up to ${controller.property.maxGuests}', style: AppTextStyles.caption),
          ]),
        ),
        _StepButton(icon: FontAwesomeIcons.minus, onTap: controller.removeGuest),
        SizedBox(
          width: 36,
          child: Obx(() => Text('${controller.guests.value}', style: AppTextStyles.bodyBold, textAlign: TextAlign.center)),
        ),
        _StepButton(icon: FontAwesomeIcons.plus, onTap: controller.addGuest),
      ]),
    );
  }
}

class _StepButton extends StatelessWidget {
  final FaIconData icon;
  final VoidCallback onTap;
  const _StepButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.border)),
        child: Center(child: FaIcon(icon, size: 12)),
      ),
    );
  }
}

class _Breakdown extends StatelessWidget {
  final BookingSheetController controller;
  const _Breakdown({required this.controller});

  @override
  Widget build(BuildContext context) {
    final p = controller.property;
    Widget line(String label, double amount, {bool bold = false}) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(children: [
            Expanded(child: Text(label, style: bold ? AppTextStyles.bodyBold : AppTextStyles.body)),
            Text(Formatters.money(amount, p.currency), style: bold ? AppTextStyles.bodyBold : AppTextStyles.body),
          ]),
        );
    return Column(children: [
      line('${Formatters.money(p.price, p.currency)} × ${Formatters.nights(controller.nights)}', controller.base),
      if (p.cleaningFee > 0) line('Cleaning fee', p.cleaningFee),
      if (p.serviceFee > 0) line('Service fee', p.serviceFee),
      const Divider(),
      line('Total', controller.total, bold: true),
    ]);
  }
}
