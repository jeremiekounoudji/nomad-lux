import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app_colors.dart';
import 'app_dimens.dart';
import 'app_text_styles.dart';
import 'app_nav.dart';

/// All user messages go through here (Instagram-style dark toast via Get.snackbar).
class AppFeedback {
  AppFeedback._();

  static void info(String message) => _show(message);
  static void success(String message) => _show(message);
  static void error(Object error, {String fallback = 'Something went wrong. Please try again.'}) =>
      _show(readable(error, fallback: fallback), isError: true);

  /// Turns exceptions into a sentence a user can read.
  static String readable(Object error, {String fallback = 'Something went wrong. Please try again.'}) {
    final text = error is String ? error : error.toString();
    final cleaned = text.replaceFirst(RegExp(r'^(Exception|Error|StateError|AppException):\s*'), '').trim();
    if (cleaned.isEmpty || cleaned.contains('SocketException') || cleaned.contains('ClientException')) {
      return cleaned.isEmpty ? fallback : 'No internet connection.';
    }
    return cleaned.length > 160 ? fallback : cleaned;
  }

  static void _show(String message, {bool isError = false}) {
    if (Get.isSnackbarOpen) Get.closeCurrentSnackbar();
    Get.rawSnackbar(
      messageText: Text(message, style: AppTextStyles.toast, maxLines: 3, overflow: TextOverflow.ellipsis),
      backgroundColor: isError ? AppColors.error : AppColors.toast,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.fromLTRB(AppSpace.s3, 0, AppSpace.s3, AppSpace.s10 + AppSpace.s6),
      borderRadius: AppRadius.sm,
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
      duration: const Duration(seconds: 3),
      animationDuration: const Duration(milliseconds: 250),
    );
  }

  /// Instagram-style confirm dialog (Get.dialog). Resolves to true when confirmed.
  static Future<bool> confirm({
    required String title,
    String? message,
    String confirmLabel = 'Confirm',
    bool destructive = false,
  }) async {
    final result = await Get.dialog<bool>(
      _ConfirmDialog(title: title, message: message, confirmLabel: confirmLabel, destructive: destructive),
    );
    return result ?? false;
  }
}

class _ConfirmDialog extends StatelessWidget {
  final String title;
  final String? message;
  final String confirmLabel;
  final bool destructive;
  const _ConfirmDialog({required this.title, this.message, required this.confirmLabel, required this.destructive});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.md)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpace.s6, AppSpace.s6, AppSpace.s6, AppSpace.s4),
              child: Column(children: [
                Text(title, style: AppTextStyles.sectionTitle, textAlign: TextAlign.center),
                if (message != null) ...[
                  const SizedBox(height: AppSpace.s2),
                  Text(message!, style: AppTextStyles.bodySecondary, textAlign: TextAlign.center),
                ],
              ]),
            ),
            const Divider(height: AppSizes.hairline, thickness: AppSizes.hairline, color: AppColors.divider),
            _DialogAction(
              label: confirmLabel,
              style: AppTextStyles.bodyBold.copyWith(color: destructive ? AppColors.error : AppColors.accent),
              onTap: () => AppNav.back(true),
            ),
            const Divider(height: AppSizes.hairline, thickness: AppSizes.hairline, color: AppColors.divider),
            _DialogAction(label: 'Cancel', style: AppTextStyles.body, onTap: () => AppNav.back(false)),
          ],
        ),
      ),
    );
  }
}

class _DialogAction extends StatelessWidget {
  final String label;
  final TextStyle style;
  final VoidCallback onTap;
  const _DialogAction({required this.label, required this.style, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(height: AppSizes.button + 4, width: double.infinity, child: Center(child: Text(label, style: style))),
    );
  }
}
