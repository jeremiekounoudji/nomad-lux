import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'app_colors.dart';

/// Instagram type scale.
///
/// The Instagram app renders UI text in the platform system font (Roboto on
/// Android, SF Pro on iOS), so no fontFamily is set for UI text. Instagram's
/// own fonts (Instagram Sans, Billabong) are proprietary; the wordmark uses
/// "Grand Hotel", the closest free look-alike of Billabong.
class AppTextStyles {
  AppTextStyles._();

  static TextStyle _t(double size, FontWeight weight, Color color, {double height = 1.3}) =>
      TextStyle(fontSize: size, fontWeight: weight, color: color, height: height, letterSpacing: 0);

  static TextStyle wordmark({double size = 30, Color color = AppColors.textPrimary}) =>
      GoogleFonts.grandHotel(fontSize: size, color: color, height: 1.1);

  // Titles
  static TextStyle get appBarTitle => _t(22, FontWeight.w700, AppColors.textPrimary);
  static TextStyle get screenTitle => _t(16, FontWeight.w700, AppColors.textPrimary);
  static TextStyle get sectionTitle => _t(16, FontWeight.w600, AppColors.textPrimary);
  static TextStyle get statNumber => _t(16, FontWeight.w700, AppColors.textPrimary);

  // Body
  static TextStyle get body => _t(14, FontWeight.w400, AppColors.textPrimary);
  static TextStyle get bodyBold => _t(14, FontWeight.w600, AppColors.textPrimary);
  static TextStyle get bodySecondary => _t(14, FontWeight.w400, AppColors.textSecondary);
  static TextStyle get username => _t(14, FontWeight.w600, AppColors.textPrimary);
  static TextStyle get caption => _t(12, FontWeight.w400, AppColors.textSecondary);
  static TextStyle get captionBold => _t(12, FontWeight.w600, AppColors.textPrimary);
  static TextStyle get tiny => _t(11, FontWeight.w400, AppColors.textTertiary);
  static TextStyle get storyLabel => _t(12, FontWeight.w400, AppColors.textPrimary);
  static TextStyle get link => _t(14, FontWeight.w600, AppColors.accent);
  static TextStyle get error => _t(12, FontWeight.w400, AppColors.error);

  // Buttons
  static TextStyle get buttonPrimary => _t(14, FontWeight.w600, AppColors.textOnAccent);
  static TextStyle get buttonSecondary => _t(14, FontWeight.w600, AppColors.textPrimary);

  // Media overlays
  static TextStyle get onMedia => _t(14, FontWeight.w600, AppColors.white);
  static TextStyle get toast => _t(14, FontWeight.w400, AppColors.white);
}
