import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../../utils/formatters.dart';
import '../../../widgets/avatar.dart';
import '../../../widgets/ig_button.dart';
import '../controllers/profile_controller.dart';

/// Avatar + 3 counters, name, bio, then "Edit profile" / "Wallet" buttons.
class ProfileHeader extends GetView<ProfileController> {
  const ProfileHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final u = controller.user;
      final s = controller.stats.value;
      return Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s2, AppSpace.s4, AppSpace.s3),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Avatar(url: u?.avatarUrl, size: AppSizes.profileAvatar),
            const SizedBox(width: AppSpace.s5),
            Expanded(
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                _Count(value: s.listings, label: 'listings', onTap: () => controller.setTab(ProfileTab.listings)),
                _Count(value: s.trips, label: 'trips', onTap: controller.openTrips),
                _Count(value: s.saved, label: 'saved', onTap: () => controller.setTab(ProfileTab.saved)),
              ]),
            ),
          ]),
          const SizedBox(height: AppSpace.s3),
          Text(u?.displayName ?? '', style: AppTextStyles.bodyBold, maxLines: 1, overflow: TextOverflow.ellipsis),
          if ((u?.bio ?? '').isNotEmpty) Text(u!.bio!, style: AppTextStyles.body, maxLines: 4, overflow: TextOverflow.ellipsis),
          if ((u?.location ?? '').isNotEmpty) Text(u!.location!, style: AppTextStyles.bodySecondary, maxLines: 1, overflow: TextOverflow.ellipsis),
          const SizedBox(height: AppSpace.s3),
          Row(children: [
            Expanded(child: IgButton.secondary('Edit profile', onPressed: controller.editProfile)),
            const SizedBox(width: AppSpace.s2),
            Expanded(child: IgButton.secondary('Wallet', onPressed: controller.openWallet)),
          ]),
        ]),
      );
    });
  }
}

class _Count extends StatelessWidget {
  final int value;
  final String label;
  final VoidCallback onTap;
  const _Count({required this.value, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Text(Formatters.compact(value), style: AppTextStyles.statNumber),
        Text(label, style: AppTextStyles.body, maxLines: 1),
      ]),
    );
  }
}
