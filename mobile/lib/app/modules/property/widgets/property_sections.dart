import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../../utils/formatters.dart';
import '../../../data/models/misc_models.dart';
import '../../../data/models/property.dart';
import '../../../widgets/avatar.dart';

/// "8 guests · 4 bedrooms · 3 baths" as Instagram-style highlight bubbles.
class PropertyStats extends StatelessWidget {
  final Property property;
  const PropertyStats({super.key, required this.property});

  @override
  Widget build(BuildContext context) {
    final p = property;
    final items = <(FaIconData, String)>[
      (FontAwesomeIcons.userGroup, '${p.maxGuests} guests'),
      (FontAwesomeIcons.bed, '${p.bedrooms} bedrooms'),
      (FontAwesomeIcons.bath, '${p.bathrooms} baths'),
      (FontAwesomeIcons.house, Formatters.humanize(p.propertyType)),
    ];
    return SizedBox(
      height: 84,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpace.s4),
        itemBuilder: (_, i) => SizedBox(
          width: 68,
          child: Column(children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: AppColors.divider)),
              child: Center(child: FaIcon(items[i].$1, size: 20)),
            ),
            const SizedBox(height: AppSpace.s1),
            Text(items[i].$2, style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary), maxLines: 1, overflow: TextOverflow.ellipsis),
          ]),
        ),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String text;
  const SectionTitle(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s5, AppSpace.s3, AppSpace.s2),
        child: Text(text, style: AppTextStyles.sectionTitle),
      );
}

class AmenitiesWrap extends StatelessWidget {
  final List<String> amenities;
  const AmenitiesWrap({super.key, required this.amenities});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
      child: Wrap(
        spacing: AppSpace.s2,
        runSpacing: AppSpace.s2,
        children: [
          for (final a in amenities)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s2 - 2),
              decoration: BoxDecoration(color: AppColors.fill, borderRadius: BorderRadius.circular(AppRadius.sm)),
              child: Text(Formatters.humanize(a), style: AppTextStyles.body),
            ),
        ],
      ),
    );
  }
}

class HostCard extends StatelessWidget {
  final PropertyHost? host;
  const HostCard({super.key, this.host});

  @override
  Widget build(BuildContext context) {
    final h = host;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
      child: Row(children: [
        Avatar(url: h?.avatarUrl, size: 48, ring: true),
        const SizedBox(width: AppSpace.s3),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(child: Text('Hosted by ${h?.name ?? 'a Nomad Lux host'}', style: AppTextStyles.bodyBold, maxLines: 1, overflow: TextOverflow.ellipsis)),
              if (h?.verified == true) ...[
                const SizedBox(width: AppSpace.s1),
                const FaIcon(FontAwesomeIcons.circleCheck, size: 12, color: AppColors.accent),
              ],
            ]),
            Text(h?.verified == true ? 'Identity verified' : 'Host', style: AppTextStyles.caption),
          ]),
        ),
      ]),
    );
  }
}

/// Instagram comment row used for reviews.
class ReviewTile extends StatelessWidget {
  final Review review;
  const ReviewTile({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    final r = review;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3, vertical: AppSpace.s2),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Avatar(url: r.reviewerAvatar, size: 32),
        const SizedBox(width: AppSpace.s3),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text.rich(TextSpan(children: [
              TextSpan(text: '${r.reviewerName}  ', style: AppTextStyles.username),
              TextSpan(text: r.text, style: AppTextStyles.body),
            ])),
            const SizedBox(height: 2),
            Text(
              [if (r.createdAt != null) Formatters.relative(r.createdAt!), '★' * r.rating.clamp(0, 5)].join('  '),
              style: AppTextStyles.caption,
            ),
          ]),
        ),
      ]),
    );
  }
}
