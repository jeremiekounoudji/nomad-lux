import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../controllers/create_controller.dart';

/// Big preview of the first photo + square grid with "add" tile, like Instagram's picker.
class PhotosStep extends GetView<CreateController> {
  const PhotosStep({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final photos = controller.photos;
      return CustomScrollView(slivers: [
        SliverToBoxAdapter(
          child: AspectRatio(
            aspectRatio: 1,
            child: photos.isEmpty
                ? GestureDetector(
                    onTap: controller.addPhotos,
                    child: Container(
                      color: AppColors.surfaceAlt,
                      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                        const FaIcon(FontAwesomeIcons.images, size: 56, color: AppColors.textPrimary),
                        const SizedBox(height: AppSpace.s4),
                        Text('Add photos of your place', style: AppTextStyles.appBarTitle, textAlign: TextAlign.center),
                        const SizedBox(height: AppSpace.s2),
                        Text('At least ${CreateController.minPhotos}, up to ${CreateController.maxPhotos}.', style: AppTextStyles.bodySecondary),
                      ]),
                    ),
                  )
                : Image.memory(photos.first.bytes, fit: BoxFit.cover, gaplessPlayback: true),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
            child: Row(children: [
              Expanded(child: Text('Photos  ${photos.length}/${CreateController.maxPhotos}', style: AppTextStyles.bodyBold)),
              if (photos.length < CreateController.minPhotos)
                Text('${CreateController.minPhotos - photos.length} more needed', style: AppTextStyles.caption),
            ]),
          ),
        ),
        SliverGrid(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 4,
            mainAxisSpacing: AppSizes.gridGap,
            crossAxisSpacing: AppSizes.gridGap,
          ),
          delegate: SliverChildBuilderDelegate(
            (_, i) {
              if (i == photos.length) {
                return GestureDetector(
                  onTap: controller.addPhotos,
                  child: Container(color: AppColors.fill, child: const Center(child: FaIcon(FontAwesomeIcons.plus, size: 22))),
                );
              }
              return Stack(fit: StackFit.expand, children: [
                Image.memory(photos[i].bytes, fit: BoxFit.cover, gaplessPlayback: true),
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () => controller.removePhoto(i),
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: const BoxDecoration(color: AppColors.mediaScrim, shape: BoxShape.circle),
                      child: const Center(child: FaIcon(FontAwesomeIcons.xmark, size: 11, color: AppColors.white)),
                    ),
                  ),
                ),
              ]);
            },
            childCount: photos.length < CreateController.maxPhotos ? photos.length + 1 : photos.length,
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: AppSpace.s8)),
      ]);
    });
  }
}
