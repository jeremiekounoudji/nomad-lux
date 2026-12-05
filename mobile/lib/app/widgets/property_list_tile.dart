import 'package:flutter/material.dart';
import '../../utils/app_dimens.dart';
import '../../utils/app_text_styles.dart';
import '../../utils/formatters.dart';
import '../data/models/property.dart';
import 'net_image.dart';
import 'shimmer_box.dart';

/// Search-result row (Instagram account row shape: thumbnail, bold title, grey subtitle).
class PropertyListTile extends StatelessWidget {
  final Property property;
  final VoidCallback onTap;
  const PropertyListTile({super.key, required this.property, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final p = property;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.sm),
            child: NetImage(p.cover, width: 52, height: 52),
          ),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(p.title, style: AppTextStyles.username, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 2),
              Text(
                '${p.location.label} · ${Formatters.money(p.price, p.currency)}/night',
                style: AppTextStyles.bodySecondary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class PropertyListTileShimmer extends StatelessWidget {
  const PropertyListTileShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2),
      child: Row(children: [
        ShimmerBox(width: 52, height: 52, radius: AppRadius.sm),
        SizedBox(width: AppSpace.s3),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ShimmerBox(width: 150, height: 11),
          SizedBox(height: AppSpace.s2),
          ShimmerBox(width: 100, height: 9),
        ]),
      ]),
    );
  }
}
