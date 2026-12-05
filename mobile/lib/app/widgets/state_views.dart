import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_dimens.dart';
import '../../utils/app_text_styles.dart';
import 'ig_button.dart';

/// Instagram empty state: outlined icon in a ring, title, subtitle, optional action.
class EmptyState extends StatelessWidget {
  final FaIconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  const EmptyState({super.key, required this.icon, required this.title, this.subtitle, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpace.s8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.textPrimary, width: 2)),
              child: Center(child: FaIcon(icon, size: 30, color: AppColors.textPrimary)),
            ),
            const SizedBox(height: AppSpace.s4),
            Text(title, style: AppTextStyles.appBarTitle, textAlign: TextAlign.center),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpace.s2),
              Text(subtitle!, style: AppTextStyles.bodySecondary, textAlign: TextAlign.center),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpace.s4),
              IgButton(actionLabel!, onPressed: onAction, kind: IgButtonKind.text, expand: false),
            ],
          ],
        ),
      ),
    );
  }
}

/// Error with retry.
class ErrorState extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorState({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => EmptyState(
        icon: FontAwesomeIcons.arrowsRotate,
        title: "Couldn't load",
        subtitle: message,
        actionLabel: 'Try again',
        onAction: onRetry,
      );
}

/// Instagram wordmark in the Billabong look-alike.
class Wordmark extends StatelessWidget {
  final double size;
  const Wordmark({super.key, this.size = 30});

  @override
  Widget build(BuildContext context) => Text('Nomad Lux', style: AppTextStyles.wordmark(size: size), maxLines: 1);
}

/// Grey handle at the top of Instagram bottom sheets.
class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});

  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          margin: const EdgeInsets.only(top: AppSpace.s2, bottom: AppSpace.s2),
          width: 40,
          height: 4,
          decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(AppRadius.pill)),
        ),
      );
}
