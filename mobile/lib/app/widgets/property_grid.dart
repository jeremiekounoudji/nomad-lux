import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_dimens.dart';
import '../../utils/app_text_styles.dart';
import '../data/models/property.dart';
import 'net_image.dart';
import 'shimmer_box.dart';

/// Instagram profile grid tile: square cover, carousel icon, optional status badge.
class PropertyGridTile extends StatelessWidget {
  final Property property;
  final VoidCallback onTap;
  final bool showStatus;
  const PropertyGridTile({super.key, required this.property, required this.onTap, this.showStatus = false});

  @override
  Widget build(BuildContext context) {
    final status = property.status;
    return GestureDetector(
      onTap: onTap,
      child: Stack(fit: StackFit.expand, children: [
        NetImage(property.cover),
        if (property.images.length > 1)
          const Positioned(
            top: AppSpace.s2,
            right: AppSpace.s2,
            child: FaIcon(FontAwesomeIcons.clone, size: 14, color: AppColors.white, shadows: [Shadow(blurRadius: 4, color: AppColors.mediaScrim)]),
          ),
        if (showStatus && status != 'approved')
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: Container(
              color: AppColors.mediaScrim,
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(_label(status), textAlign: TextAlign.center, style: AppTextStyles.onMedia.copyWith(fontSize: 11)),
            ),
          ),
      ]),
    );
  }

  static String _label(String s) => switch (s) {
        'pending' => 'In review',
        'rejected' => 'Rejected',
        'paused' => 'Paused',
        'suspended' => 'Suspended',
        _ => s,
      };
}

/// 3-column square grid as a sliver (profile, saved, places).
class PropertyGridSliver extends StatelessWidget {
  final List<Property> items;
  final ValueChanged<Property> onTap;
  final bool showStatus;
  const PropertyGridSliver({super.key, required this.items, required this.onTap, this.showStatus = false});

  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: AppSizes.gridGap,
        crossAxisSpacing: AppSizes.gridGap,
      ),
      delegate: SliverChildBuilderDelegate(
        (_, i) => PropertyGridTile(property: items[i], onTap: () => onTap(items[i]), showStatus: showStatus),
        childCount: items.length,
      ),
    );
  }
}

/// Shimmer version of the grid.
class PropertyGridShimmer extends StatelessWidget {
  final int count;
  const PropertyGridShimmer({super.key, this.count = 12});

  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: AppSizes.gridGap,
        crossAxisSpacing: AppSizes.gridGap,
      ),
      delegate: SliverChildBuilderDelegate((_, _) => const ShimmerBox(radius: 0), childCount: count),
    );
  }
}
