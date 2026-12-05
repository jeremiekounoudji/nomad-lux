import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_nav.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../../utils/formatters.dart';
import '../../../widgets/ig_button.dart';
import '../../../widgets/post/post_footer.dart';
import '../../../widgets/post/post_header.dart';
import '../../../widgets/post/post_media.dart';
import '../../../widgets/state_views.dart';
import '../../home/widgets/feed_post.dart';
import '../controllers/property_controller.dart';
import '../widgets/property_sections.dart';

class PropertyView extends GetView<PropertyController> {
  final String id;
  const PropertyView({super.key, required this.id});

  // Tag captured when the route is built, so stacked listings never share a controller.
  @override
  String? get tag => id;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: AppNav.back, icon: const FaIcon(FontAwesomeIcons.chevronLeft, size: AppSizes.iconSmall)),
        title: Obx(() => Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(
                (controller.property.value?.host?.handle ?? '').toUpperCase(),
                style: AppTextStyles.caption.copyWith(fontSize: 11),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text('Listing', style: AppTextStyles.screenTitle),
            ])),
      ),
      body: Obx(() {
        final p = controller.property.value;
        if (controller.loading.value && p == null) {
          return const SingleChildScrollView(child: FeedPostShimmer());
        }
        if (p == null) {
          return ErrorState(message: controller.error.value ?? 'This listing is unavailable.', onRetry: controller.load);
        }
        return ListView(padding: const EdgeInsets.only(bottom: AppSpace.s6), children: [
          PostHeader(property: p),
          PostMedia(images: p.images, onDoubleTap: controller.likeFromDoubleTap),
          Obx(() => PostActions(
                liked: controller.liked,
                onLike: controller.toggleLike,
                onComment: () {},
                onShare: controller.share,
              )),
          Obx(() => PostCaption(property: p, likes: controller.likes, onReviews: () {})),
          const SizedBox(height: AppSpace.s3),
          PropertyStats(property: p),
          if (p.description.isNotEmpty) ...[
            const SectionTitle('About this place'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
              child: Text(p.description, style: AppTextStyles.body),
            ),
          ],
          if (p.amenities.isNotEmpty) ...[const SectionTitle('What this place offers'), AmenitiesWrap(amenities: p.amenities)],
          const SectionTitle('Your host'),
          HostCard(host: p.host),
          SectionTitle(p.reviewCount > 0 ? 'Reviews · ★ ${p.rating.toStringAsFixed(1)}' : 'Reviews'),
          Obx(() => controller.reviews.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
                  child: Text('No reviews yet.', style: AppTextStyles.bodySecondary),
                )
              : Column(children: [for (final r in controller.reviews) ReviewTile(review: r)])),
        ]);
      }),
      bottomNavigationBar: Obx(() {
        final p = controller.property.value;
        if (p == null || controller.isOwn) return const SizedBox.shrink();
        return Container(
          decoration: const BoxDecoration(border: Border(top: BorderSide(color: AppColors.divider, width: AppSizes.hairline))),
          padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s3, AppSpace.s4, AppSpace.s3),
          child: SafeArea(
            top: false,
            child: Row(children: [
              Expanded(
                child: Text.rich(
                  TextSpan(children: [
                    TextSpan(text: Formatters.money(p.price, p.currency), style: AppTextStyles.sectionTitle),
                    TextSpan(text: ' night', style: AppTextStyles.bodySecondary),
                  ]),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: AppSpace.s3),
              IgButton('Book', onPressed: controller.openBooking, expand: false),
            ]),
          ),
        );
      }),
    );
  }
}
