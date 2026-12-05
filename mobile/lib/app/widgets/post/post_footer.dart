import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_dimens.dart';
import '../../../utils/app_text_styles.dart';
import '../../../utils/formatters.dart';
import '../../data/models/property.dart';

/// Shopping-style "Book now" bar shown under the media (like Instagram's "View shop").
class PostBookBar extends StatelessWidget {
  final Property property;
  final VoidCallback onTap;
  const PostBookBar({super.key, required this.property, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: AppSizes.button,
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.divider, width: AppSizes.hairline))),
        child: Row(children: [
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: Formatters.money(property.price, property.currency), style: AppTextStyles.bodyBold),
                TextSpan(text: ' / night', style: AppTextStyles.bodySecondary),
              ]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text('Book now', style: AppTextStyles.link),
          const SizedBox(width: AppSpace.s1),
          const FaIcon(FontAwesomeIcons.chevronRight, size: 12, color: AppColors.accent),
        ]),
      ),
    );
  }
}

/// ♡ 💬 ✈ row.
class PostActions extends StatelessWidget {
  final bool liked;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  const PostActions({super.key, required this.liked, required this.onLike, required this.onComment, required this.onShare});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s1),
      child: Row(children: [
        _ActionIcon(
          icon: liked ? FontAwesomeIcons.solidHeart : FontAwesomeIcons.heart,
          color: liked ? AppColors.like : AppColors.textPrimary,
          onTap: onLike,
        ),
        _ActionIcon(icon: FontAwesomeIcons.comment, onTap: onComment),
        _ActionIcon(icon: FontAwesomeIcons.paperPlane, onTap: onShare),
      ]),
    );
  }
}

class _ActionIcon extends StatelessWidget {
  final FaIconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionIcon({required this.icon, required this.onTap, this.color = AppColors.textPrimary});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: AppSizes.button,
        height: AppSizes.button,
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
            child: FaIcon(icon, key: ValueKey(icon), size: AppSizes.icon, color: color),
          ),
        ),
      ),
    );
  }
}

/// Likes, caption with "more", reviews link and time.
class PostCaption extends StatelessWidget {
  final Property property;
  final int likes;
  final VoidCallback onReviews;
  const PostCaption({super.key, required this.property, required this.likes, required this.onReviews});

  @override
  Widget build(BuildContext context) {
    final handle = property.host?.handle ?? '';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s3),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (likes > 0) Text('${Formatters.compact(likes)} ${likes == 1 ? 'like' : 'likes'}', style: AppTextStyles.bodyBold),
          const SizedBox(height: AppSpace.s1),
          Text.rich(
            TextSpan(children: [
              if (handle.isNotEmpty) TextSpan(text: '$handle ', style: AppTextStyles.username),
              TextSpan(text: property.title, style: AppTextStyles.bodyBold.copyWith(fontWeight: FontWeight.w500)),
              if (property.description.isNotEmpty) TextSpan(text: ' · ${property.description}', style: AppTextStyles.body),
            ]),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          if (property.reviewCount > 0)
            GestureDetector(
              onTap: onReviews,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpace.s1),
                child: Text(
                  'View all ${property.reviewCount} reviews · ★ ${property.rating.toStringAsFixed(1)}',
                  style: AppTextStyles.bodySecondary,
                ),
              ),
            ),
          if (property.createdAt != null)
            Padding(
              padding: const EdgeInsets.only(top: AppSpace.s1),
              child: Text(Formatters.relative(property.createdAt!), style: AppTextStyles.tiny),
            ),
        ],
      ),
    );
  }
}
