import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_dimens.dart';
import '../../utils/app_text_styles.dart';

/// Confetti burst for key wins only (payment completed, property published, booking sent).
/// The confetti controller lives inside a StatefulWidget so it is always disposed.
class Celebration {
  Celebration._();

  static Future<void> show({required String title, String? subtitle}) async {
    await Get.dialog<void>(
      _CelebrationOverlay(title: title, subtitle: subtitle),
      barrierColor: AppColors.scrim,
      barrierDismissible: true,
    );
  }
}

class _CelebrationOverlay extends StatefulWidget {
  final String title;
  final String? subtitle;
  const _CelebrationOverlay({required this.title, this.subtitle});

  @override
  State<_CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<_CelebrationOverlay> {
  late final ConfettiController _confetti = ConfettiController(duration: const Duration(milliseconds: 1600));

  @override
  void initState() {
    super.initState();
    _confetti.play();
    Future.delayed(const Duration(milliseconds: 2600), () {
      if (mounted && (ModalRoute.of(context)?.isCurrent ?? false)) Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: AppSpace.s8),
            padding: const EdgeInsets.all(AppSpace.s6),
            decoration: BoxDecoration(color: AppColors.surface, borderRadius: BorderRadius.circular(AppRadius.lg)),
            child: Material(
              color: Colors.transparent,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(widget.title, style: AppTextStyles.appBarTitle, textAlign: TextAlign.center),
                if (widget.subtitle != null) ...[
                  const SizedBox(height: AppSpace.s2),
                  Text(widget.subtitle!, style: AppTextStyles.bodySecondary, textAlign: TextAlign.center),
                ],
              ]),
            ),
          ),
        ),
        Align(
          alignment: Alignment.topCenter,
          child: ConfettiWidget(
            confettiController: _confetti,
            blastDirection: pi / 2,
            blastDirectionality: BlastDirectionality.explosive,
            emissionFrequency: 0.06,
            numberOfParticles: 24,
            gravity: 0.25,
            colors: AppColors.confetti,
          ),
        ),
      ],
    );
  }
}
