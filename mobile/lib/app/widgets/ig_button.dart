import 'package:flutter/material.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_dimens.dart';
import '../../utils/app_text_styles.dart';

enum IgButtonKind { primary, secondary, text }

/// Instagram buttons: blue filled, grey filled ("Edit profile"), or blue text.
class IgButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final IgButtonKind kind;
  final bool loading;
  final bool expand;
  final double height;
  const IgButton(
    this.label, {
    super.key,
    this.onPressed,
    this.kind = IgButtonKind.primary,
    this.loading = false,
    this.expand = true,
    this.height = AppSizes.button,
  });

  const IgButton.secondary(this.label, {super.key, this.onPressed, this.loading = false, this.expand = true, this.height = AppSizes.buttonSmall})
      : kind = IgButtonKind.secondary;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !loading;
    final (bg, style) = switch (kind) {
      IgButtonKind.primary => (enabled ? AppColors.accent : AppColors.accentDisabled, AppTextStyles.buttonPrimary),
      IgButtonKind.secondary => (AppColors.fill, AppTextStyles.buttonSecondary),
      IgButtonKind.text => (Colors.transparent, AppTextStyles.link),
    };
    final spinnerColor = kind == IgButtonKind.primary ? AppColors.white : AppColors.textSecondary;
    final child = loading
        ? SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: spinnerColor))
        : Text(label, style: style, maxLines: 1, overflow: TextOverflow.ellipsis);
    return SizedBox(
      width: expand ? double.infinity : null,
      height: height,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.sm),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: enabled ? onPressed : null,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
            child: Center(child: child),
          ),
        ),
      ),
    );
  }
}
