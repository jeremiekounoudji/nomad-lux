import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';

/// "Label ............ (−) 2 (+)"
class StepperRow extends StatelessWidget {
  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  const StepperRow({super.key, required this.label, required this.value, this.min = 0, this.max = 30, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    Widget btn(FaIconData icon, bool enabled, int next) => GestureDetector(
          onTap: enabled ? () => onChanged(next) : null,
          child: Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: enabled ? AppColors.textSecondary : AppColors.divider)),
            child: Center(child: FaIcon(icon, size: 12, color: enabled ? AppColors.textPrimary : AppColors.divider)),
          ),
        );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
      child: Row(children: [
        Expanded(child: Text(label, style: AppTextStyles.body)),
        btn(FontAwesomeIcons.minus, value > min, value - 1),
        SizedBox(width: 40, child: Text('$value', style: AppTextStyles.bodyBold, textAlign: TextAlign.center)),
        btn(FontAwesomeIcons.plus, value < max, value + 1),
      ]),
    );
  }
}

/// Selectable chip (amenities, currency).
class IgChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const IgChip({super.key, required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s2 - 1),
        decoration: BoxDecoration(
          color: selected ? AppColors.textPrimary : AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          border: Border.all(color: selected ? AppColors.textPrimary : AppColors.border),
        ),
        child: Text(label, style: AppTextStyles.body.copyWith(color: selected ? AppColors.white : AppColors.textPrimary)),
      ),
    );
  }
}

class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: AppSpace.s4, bottom: AppSpace.s2),
        child: Text(text, style: AppTextStyles.bodyBold),
      );
}
