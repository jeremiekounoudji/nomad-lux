import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_dimens.dart';
import '../../../data/models/property.dart';
import '../../../widgets/post/post_footer.dart';
import '../../../widgets/post/post_header.dart';
import '../../../widgets/post/post_media.dart';
import '../../../widgets/shimmer_box.dart';
import '../controllers/home_controller.dart';

/// One feed post. Only the like-dependent parts rebuild when likes change.
class FeedPost extends GetView<HomeController> {
  final Property property;
  const FeedPost({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    final p = property;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpace.s4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PostHeader(
            property: p,
            onTap: () => controller.open(p),
            actions: [
              PostMenuAction('View listing', FontAwesomeIcons.house, () => controller.open(p)),
              PostMenuAction('Share', FontAwesomeIcons.paperPlane, () => controller.share(p)),
            ],
          ),
          PostMedia(images: p.images, onDoubleTap: () => controller.likeFromDoubleTap(p), onTap: () => controller.open(p)),
          PostBookBar(property: p, onTap: () => controller.open(p)),
          Obx(() => PostActions(
                liked: controller.isLiked(p),
                onLike: () => controller.toggleLike(p),
                onComment: () => controller.open(p),
                onShare: () => controller.share(p),
              )),
          Obx(() => PostCaption(property: p, likes: controller.likesOf(p), onReviews: () => controller.open(p))),
        ],
      ),
    );
  }
}

/// Skeleton of a post while the feed loads.
class FeedPostShimmer extends StatelessWidget {
  const FeedPostShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: AppSpace.s4),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: EdgeInsets.all(AppSpace.s3),
          child: Row(children: [
            ShimmerBox(width: AppSizes.postAvatar, height: AppSizes.postAvatar, circle: true),
            SizedBox(width: AppSpace.s2),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              ShimmerBox(width: 110, height: 10),
              SizedBox(height: AppSpace.s1),
              ShimmerBox(width: 70, height: 8),
            ]),
          ]),
        ),
        AspectRatio(aspectRatio: 4 / 5, child: ShimmerBox(radius: 0)),
        Padding(
          padding: EdgeInsets.all(AppSpace.s3),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ShimmerBox(width: 90, height: 10),
            SizedBox(height: AppSpace.s2),
            ShimmerBox(width: 240, height: 10),
          ]),
        ),
      ]),
    );
  }
}
