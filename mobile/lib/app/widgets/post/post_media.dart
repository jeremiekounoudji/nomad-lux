import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_dimens.dart';
import '../../../utils/app_text_styles.dart';
import '../net_image.dart';

/// Instagram carousel: swipeable media, "1/4" badge, dots below, double-tap heart.
/// Page index and heart animation are pure UI state, so they live in this widget.
class PostMedia extends StatefulWidget {
  final List<String> images;
  final VoidCallback? onDoubleTap;
  final VoidCallback? onTap;
  final double aspectRatio;
  const PostMedia({super.key, required this.images, this.onDoubleTap, this.onTap, this.aspectRatio = 4 / 5});

  @override
  State<PostMedia> createState() => _PostMediaState();
}

class _PostMediaState extends State<PostMedia> with SingleTickerProviderStateMixin {
  int _index = 0;
  // Starts at the end of the sequence (scale 0) so the heart is hidden until a double tap.
  late final AnimationController _heart = AnimationController(vsync: this, duration: const Duration(milliseconds: 700), value: 1);
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween(begin: 0.2, end: 1.15).chain(CurveTween(curve: Curves.easeOutBack)), weight: 35),
    TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 15),
    TweenSequenceItem(tween: ConstantTween(1.0), weight: 30),
    TweenSequenceItem(tween: Tween(begin: 1.0, end: 0.0), weight: 20),
  ]).animate(_heart);

  @override
  void dispose() {
    _heart.dispose();
    super.dispose();
  }

  void _doubleTap() {
    widget.onDoubleTap?.call();
    _heart.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images.isEmpty ? const <String>[''] : widget.images;
    return Column(
      children: [
        AspectRatio(
          aspectRatio: widget.aspectRatio,
          child: GestureDetector(
            onTap: widget.onTap,
            onDoubleTap: _doubleTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                PageView.builder(
                  itemCount: images.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (_, i) => NetImage(images[i]),
                ),
                if (images.length > 1)
                  Positioned(
                    top: AppSpace.s3,
                    right: AppSpace.s3,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s2, vertical: AppSpace.s1),
                      decoration: BoxDecoration(color: AppColors.mediaScrim, borderRadius: BorderRadius.circular(AppRadius.pill)),
                      child: Text('${_index + 1}/${images.length}', style: AppTextStyles.onMedia.copyWith(fontSize: 12)),
                    ),
                  ),
                Center(
                  child: ScaleTransition(
                    scale: _scale,
                    child: const FaIcon(FontAwesomeIcons.solidHeart, color: AppColors.white, size: 90),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (images.length > 1) _Dots(count: images.length, index: _index),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  final int count;
  final int index;
  const _Dots({required this.count, required this.index});

  @override
  Widget build(BuildContext context) {
    final visible = count.clamp(1, 7);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpace.s2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(visible, (i) {
          final active = i == index.clamp(0, visible - 1);
          return AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.symmetric(horizontal: 2),
            width: 6,
            height: 6,
            decoration: BoxDecoration(shape: BoxShape.circle, color: active ? AppColors.accent : AppColors.divider),
          );
        }),
      ),
    );
  }
}
