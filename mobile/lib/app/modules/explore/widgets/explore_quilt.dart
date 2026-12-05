import 'package:flutter/material.dart';
import '../../../../utils/app_dimens.dart';
import '../../../data/models/property.dart';
import '../../../widgets/property_grid.dart';
import '../../../widgets/shimmer_box.dart';

/// Instagram Explore layout: blocks of 5 tiles, one tall tile alternating sides.
class ExploreQuiltSliver extends StatelessWidget {
  final List<Property> items;
  final ValueChanged<Property> onTap;
  const ExploreQuiltSliver({super.key, required this.items, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final blocks = (items.length / 5).ceil();
    return SliverList.builder(
      itemCount: blocks,
      itemBuilder: (context, b) {
        final chunk = items.skip(b * 5).take(5).toList();
        return _Block(items: chunk, tallOnLeft: b.isOdd, onTap: onTap);
      },
    );
  }
}

class _Block extends StatelessWidget {
  final List<Property> items;
  final bool tallOnLeft;
  final ValueChanged<Property> onTap;
  const _Block({required this.items, required this.tallOnLeft, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, c) {
      const gap = AppSizes.gridGap;
      final cell = (c.maxWidth - 2 * gap) / 3;
      Widget tile(int i) => i < items.length
          ? SizedBox(width: cell, height: cell, child: PropertyGridTile(property: items[i], onTap: () => onTap(items[i])))
          : SizedBox(width: cell, height: cell);
      final tall = SizedBox(
        width: cell,
        height: cell * 2 + gap,
        child: items.isEmpty ? null : PropertyGridTile(property: items[0], onTap: () => onTap(items[0])),
      );
      final grid = Column(children: [
        Row(children: [tile(1), const SizedBox(width: gap), tile(2)]),
        const SizedBox(height: gap),
        Row(children: [tile(3), const SizedBox(width: gap), tile(4)]),
      ]);
      return Padding(
        padding: const EdgeInsets.only(bottom: gap),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: tallOnLeft ? [tall, const SizedBox(width: gap), grid] : [grid, const SizedBox(width: gap), tall],
        ),
      );
    });
  }
}

class ExploreQuiltShimmer extends StatelessWidget {
  const ExploreQuiltShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverGrid(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: AppSizes.gridGap,
        crossAxisSpacing: AppSizes.gridGap,
      ),
      delegate: SliverChildBuilderDelegate((_, _) => const ShimmerBox(radius: 0), childCount: 15),
    );
  }
}
