import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../../utils/formatters.dart';
import '../../../widgets/ig_text_field.dart';
import '../controllers/create_controller.dart';
import 'create_parts.dart';

class _StepScroll extends StatelessWidget {
  final List<Widget> children;
  const _StepScroll({required this.children});

  @override
  Widget build(BuildContext context) => ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s10),
        children: children,
      );
}

class DetailsStep extends GetView<CreateController> {
  const DetailsStep({super.key});

  @override
  Widget build(BuildContext context) {
    return _StepScroll(children: [
      const FieldLabel('Title'),
      IgTextField(controller: controller.title, hint: 'Cosy loft near the beach', maxLength: 80, action: TextInputAction.next),
      const FieldLabel('Description'),
      IgTextField(controller: controller.description, hint: 'What makes your place special? (20+ characters)', maxLines: 5, maxLength: 1500),
      const FieldLabel('Type of place'),
      Obx(() => Wrap(spacing: AppSpace.s2, runSpacing: AppSpace.s2, children: [
            for (final t in CreateController.types)
              IgChip(label: Formatters.humanize(t), selected: controller.type.value == t, onTap: () => controller.type.value = t),
          ])),
      const FieldLabel('Rooms'),
      Obx(() => StepperRow(label: 'Guests', value: controller.guests.value, min: 1, onChanged: (v) => controller.guests.value = v)),
      Obx(() => StepperRow(label: 'Bedrooms', value: controller.bedrooms.value, onChanged: (v) => controller.bedrooms.value = v)),
      Obx(() => StepperRow(label: 'Bathrooms', value: controller.bathrooms.value, onChanged: (v) => controller.bathrooms.value = v)),
      const FieldLabel('Amenities'),
      Obx(() => Wrap(spacing: AppSpace.s2, runSpacing: AppSpace.s2, children: [
            for (final a in CreateController.amenityOptions)
              IgChip(label: Formatters.humanize(a), selected: controller.amenities.contains(a), onTap: () => controller.toggleAmenity(a)),
          ])),
    ]);
  }
}

class LocationStep extends GetView<CreateController> {
  const LocationStep({super.key});

  @override
  Widget build(BuildContext context) {
    return _StepScroll(children: [
      Text('Where is your place?', style: AppTextStyles.appBarTitle),
      const SizedBox(height: AppSpace.s1),
      Text('Guests see the city right away and the exact address once they book.', style: AppTextStyles.bodySecondary),
      const FieldLabel('City'),
      IgTextField(controller: controller.city, hint: 'Cotonou', action: TextInputAction.next, maxLength: 60),
      const FieldLabel('Country'),
      IgTextField(controller: controller.country, hint: 'Bénin', action: TextInputAction.next, maxLength: 60),
      const FieldLabel('Address (optional)'),
      IgTextField(controller: controller.address, hint: 'Street, neighbourhood', maxLength: 160),
    ]);
  }
}

class PricingStep extends GetView<CreateController> {
  const PricingStep({super.key});

  static final _digits = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];

  @override
  Widget build(BuildContext context) {
    return _StepScroll(children: [
      Text('Set your price', style: AppTextStyles.appBarTitle),
      const FieldLabel('Currency'),
      Obx(() => Wrap(spacing: AppSpace.s2, children: [
            for (final c in CreateController.currencies)
              IgChip(label: c, selected: controller.currency.value == c, onTap: () => controller.currency.value = c),
          ])),
      const FieldLabel('Price per night'),
      IgTextField(controller: controller.price, hint: '25000', keyboardType: const TextInputType.numberWithOptions(decimal: true), formatters: _digits),
      const FieldLabel('Cleaning fee (optional)'),
      IgTextField(controller: controller.cleaningFee, hint: '0', keyboardType: const TextInputType.numberWithOptions(decimal: true), formatters: _digits),
      const FieldLabel('Service fee (optional)'),
      IgTextField(controller: controller.serviceFee, hint: '0', keyboardType: const TextInputType.numberWithOptions(decimal: true), formatters: _digits),
      const SizedBox(height: AppSpace.s4),
      Text('Your listing is reviewed before it goes live.', style: AppTextStyles.caption),
      Obx(() => controller.publishing.value
          ? Padding(
              padding: const EdgeInsets.only(top: AppSpace.s4),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Uploading photos…', style: AppTextStyles.caption),
                const SizedBox(height: AppSpace.s2),
                LinearProgressIndicator(value: controller.progress.value, minHeight: 3),
              ]),
            )
          : const SizedBox.shrink()),
    ]);
  }
}
