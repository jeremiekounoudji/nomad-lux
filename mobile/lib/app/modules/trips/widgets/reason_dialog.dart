import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_nav.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../widgets/ig_button.dart';
import '../../../widgets/ig_text_field.dart';

/// Get.dialog asking for a short reason. Returns null when dismissed.
/// The text controller lives in the dialog's State so it is always disposed.
class ReasonDialog extends StatefulWidget {
  final String title;
  final String hint;
  final String confirm;
  const ReasonDialog({super.key, required this.title, required this.hint, required this.confirm});

  static Future<String?> ask({required String title, required String hint, required String confirm}) =>
      Get.dialog<String>(ReasonDialog(title: title, hint: hint, confirm: confirm));

  @override
  State<ReasonDialog> createState() => _ReasonDialogState();
}

class _ReasonDialogState extends State<ReasonDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpace.s5),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(widget.title, style: AppTextStyles.sectionTitle, textAlign: TextAlign.center),
            const SizedBox(height: AppSpace.s4),
            IgTextField(controller: _text, hint: widget.hint, maxLines: 3, maxLength: 300),
            const SizedBox(height: AppSpace.s4),
            ValueListenableBuilder<TextEditingValue>(
              valueListenable: _text,
              builder: (_, v, _) => IgButton(
                widget.confirm,
                onPressed: v.text.trim().length >= 3 ? () => AppNav.back(v.text.trim()) : null,
              ),
            ),
            const SizedBox(height: AppSpace.s2),
            IgButton('Not now', kind: IgButtonKind.text, onPressed: () => AppNav.back()),
          ]),
        ),
      ),
    );
  }
}
