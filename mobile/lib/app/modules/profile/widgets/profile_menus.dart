import 'package:flutter/material.dart';
import 'package:flutter_popup/flutter_popup.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_nav.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../widgets/state_views.dart';
import '../controllers/profile_controller.dart';

/// "+" popover (flutter_popup), like Instagram's Create menu.
class CreatePopover extends GetView<ProfileController> {
  const CreatePopover({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPopup(
      showArrow: true,
      backgroundColor: AppColors.surface,
      arrowColor: AppColors.surface,
      contentRadius: AppRadius.md,
      contentPadding: const EdgeInsets.symmetric(vertical: AppSpace.s1),
      content: SizedBox(
        width: 200,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
            child: Text('Create', style: AppTextStyles.bodyBold),
          ),
          const Divider(),
          _PopItem(icon: FontAwesomeIcons.house, label: 'Listing', onTap: controller.openCreate),
        ]),
      ),
      child: const SizedBox(
        width: AppSizes.button,
        height: AppSizes.button,
        child: Center(child: FaIcon(FontAwesomeIcons.squarePlus, size: AppSizes.icon)),
      ),
    );
  }
}

class _PopItem extends StatelessWidget {
  final FaIconData icon;
  final String label;
  final VoidCallback onTap;
  const _PopItem({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.of(context).pop();
        onTap();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
        child: Row(children: [
          Expanded(child: Text(label, style: AppTextStyles.body)),
          FaIcon(icon, size: 16),
        ]),
      ),
    );
  }
}

/// ☰ menu as an Instagram bottom sheet (AppNav.sheet).
class ProfileMenuSheet extends GetView<ProfileController> {
  const ProfileMenuSheet({super.key});

  static void show() => AppNav.sheet<void>(const ProfileMenuSheet());

  @override
  Widget build(BuildContext context) {
    Widget item(FaIconData icon, String label, VoidCallback onTap, {Color color = AppColors.textPrimary}) => ListTile(
          leading: SizedBox(width: 28, child: Center(child: FaIcon(icon, size: 20, color: color))),
          title: Text(label, style: AppTextStyles.body.copyWith(color: color)),
          onTap: () {
            AppNav.back();
            onTap();
          },
        );
    return SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        const SheetHandle(),
        item(FontAwesomeIcons.wallet, 'Wallet & payouts', controller.openWallet),
        item(FontAwesomeIcons.heart, 'Activity', controller.openActivity),
        item(FontAwesomeIcons.bookmark, 'Saved', controller.openSaved),
        item(FontAwesomeIcons.userPen, 'Edit profile', controller.editProfile),
        const Divider(),
        item(FontAwesomeIcons.arrowRightFromBracket, 'Log out', controller.logout, color: AppColors.error),
        const SizedBox(height: AppSpace.s2),
      ]),
    );
  }
}
