import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../utils/app_colors.dart';
import 'shimmer_box.dart';

/// Remote image: cached, shimmer while loading, neutral tile on error.
class NetImage extends StatelessWidget {
  final String? url;
  final BoxFit fit;
  final double? width;
  final double? height;
  const NetImage(this.url, {super.key, this.fit = BoxFit.cover, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    final u = url;
    if (u == null || u.isEmpty || !u.startsWith('http')) return _fallback();
    return CachedNetworkImage(
      imageUrl: u,
      fit: fit,
      width: width,
      height: height,
      fadeInDuration: const Duration(milliseconds: 150),
      placeholder: (_, _) => ShimmerBox(width: width, height: height, radius: 0),
      errorWidget: (_, _, _) => _fallback(),
    );
  }

  Widget _fallback() => Container(
        width: width,
        height: height,
        color: AppColors.fill,
        child: const Center(child: FaIcon(FontAwesomeIcons.image, color: AppColors.textTertiary, size: 22)),
      );
}
