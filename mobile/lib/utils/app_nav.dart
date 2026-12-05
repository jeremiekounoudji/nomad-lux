import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'app_colors.dart';
import 'app_dimens.dart';

/// Navigation helpers that avoid GetX 4 pitfalls.
class AppNav {
  AppNav._();

  /// Pops the top route (page, dialog or bottom sheet).
  ///
  /// `Get.back()` in GetX 4.x only closes the visible snackbar when one is open
  /// and does NOT pop the route, so a sheet or page could stay open right after
  /// an error toast. This pops the navigator directly instead.
  static void back<T>([T? result]) {
    final nav = Get.key.currentState;
    if (nav != null && nav.canPop()) nav.pop<T>(result);
  }

  /// Instagram bottom sheet. Always use this instead of a bare `Get.bottomSheet`:
  /// GetX 4.x defaults the sheet background to `Colors.transparent` and ignores the
  /// theme's bottomSheetTheme, so sheet content would draw over the page behind it.
  static Future<T?> sheet<T>(Widget child, {bool scrollControlled = false}) => Get.bottomSheet<T>(
        child,
        backgroundColor: AppColors.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.lg))),
        clipBehavior: Clip.antiAlias,
        isScrollControlled: scrollControlled,
        isDismissible: true,
        enableDrag: true,
      );
}
