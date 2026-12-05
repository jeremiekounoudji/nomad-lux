import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../utils/app_colors.dart';

/// Circular avatar with optional Instagram story ring (gradient, white gap).
class Avatar extends StatelessWidget {
  final String? url;
  final double size;
  final bool ring;
  final bool seen;
  const Avatar({super.key, this.url, required this.size, this.ring = false, this.seen = false});

  @override
  Widget build(BuildContext context) {
    final inner = ClipOval(
      child: SizedBox(
        width: size,
        height: size,
        child: (url ?? '').startsWith('http')
            ? CachedNetworkImage(
                imageUrl: url!,
                fit: BoxFit.cover,
                placeholder: (_, _) => const ColoredBox(color: AppColors.fill),
                errorWidget: (_, _, _) => _placeholder(),
              )
            : _placeholder(),
      ),
    );
    if (!ring) return inner;
    final ringWidth = size > 50 ? 2.5 : 2.0;
    return Container(
      padding: EdgeInsets.all(ringWidth),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: seen ? AppColors.storySeen : null,
        gradient: seen
            ? null
            : const LinearGradient(colors: AppColors.storyGradient, begin: Alignment.bottomLeft, end: Alignment.topRight),
      ),
      child: Container(
        padding: EdgeInsets.all(ringWidth),
        decoration: const BoxDecoration(color: AppColors.background, shape: BoxShape.circle),
        child: inner,
      ),
    );
  }

  Widget _placeholder() => Container(
        color: AppColors.fill,
        child: Center(child: FaIcon(FontAwesomeIcons.solidUser, size: size * 0.45, color: AppColors.textTertiary)),
      );
}
