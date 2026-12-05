import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../widgets/avatar.dart';
import '../../../widgets/shimmer_box.dart';
import '../controllers/home_controller.dart';

/// Stories tray: "Your listing" first, then popular cities with gradient rings.
class StoriesRow extends GetView<HomeController> {
  const StoriesRow({super.key});

  static const double _height = AppSizes.storyAvatar + 10 + 26;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: _height,
      child: Obx(() {
        if (controller.loading.value && controller.places.isEmpty) {
          return ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
            itemCount: 6,
            separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s3),
            itemBuilder: (_, _) => const Column(children: [
              ShimmerBox(width: AppSizes.storyAvatar + 8, height: AppSizes.storyAvatar + 8, circle: true),
              SizedBox(height: AppSpace.s1),
              ShimmerBox(width: 56, height: 10),
            ]),
          );
        }
        final places = controller.places;
        return ListView.separated(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
          itemCount: places.length + 1,
          separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s3),
          itemBuilder: (_, i) {
            if (i == 0) {
              return _Story(
                label: 'Your listing',
                onTap: controller.openCreate,
                child: Stack(clipBehavior: Clip.none, children: [
                  Obx(() => Avatar(url: controller.session.user.value?.avatarUrl, size: AppSizes.storyAvatar + 8)),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.background, width: 2),
                      ),
                      child: const Center(child: FaIcon(FontAwesomeIcons.plus, size: 10, color: AppColors.white)),
                    ),
                  ),
                ]),
              );
            }
            final place = places[i - 1];
            return _Story(
              label: place.name,
              onTap: () => controller.openPlace(place),
              child: Avatar(url: place.image, size: AppSizes.storyAvatar, ring: true),
            );
          },
        );
      }),
    );
  }
}

class _Story extends StatelessWidget {
  final String label;
  final Widget child;
  final VoidCallback onTap;
  const _Story({required this.label, required this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: AppSizes.storyAvatar + 10,
        child: Column(children: [
          child,
          const SizedBox(height: AppSpace.s1),
          Text(label, style: AppTextStyles.storyLabel, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
        ]),
      ),
    );
  }
}
