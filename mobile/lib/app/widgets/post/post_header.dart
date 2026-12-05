import 'package:flutter/material.dart';
import 'package:flutter_popup/flutter_popup.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/app_dimens.dart';
import '../../../utils/app_text_styles.dart';
import '../../data/models/property.dart';
import '../avatar.dart';

class PostMenuAction {
  final String label;
  final FaIconData icon;
  final VoidCallback onTap;
  const PostMenuAction(this.label, this.icon, this.onTap);
}

/// "avatar  host.handle ✓ / City, Country        ⋯" with a flutter_popup menu.
class PostHeader extends StatelessWidget {
  final Property property;
  final List<PostMenuAction> actions;
  final VoidCallback? onTap;
  const PostHeader({super.key, required this.property, this.actions = const [], this.onTap});

  @override
  Widget build(BuildContext context) {
    final host = property.host;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s2, AppSpace.s1, AppSpace.s2),
      child: Row(
        children: [
          GestureDetector(onTap: onTap, child: Avatar(url: host?.avatarUrl, size: AppSizes.postAvatar, ring: true)),
          const SizedBox(width: AppSpace.s2 + 2),
          Expanded(
            child: GestureDetector(
              onTap: onTap,
              behavior: HitTestBehavior.opaque,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Flexible(
                      child: Text(host?.handle.isNotEmpty == true ? host!.handle : 'nomadlux.host',
                          style: AppTextStyles.username, maxLines: 1, overflow: TextOverflow.ellipsis),
                    ),
                    if (host?.verified == true) ...[
                      const SizedBox(width: AppSpace.s1),
                      const FaIcon(FontAwesomeIcons.circleCheck, size: 12, color: AppColors.accent),
                    ],
                  ]),
                  if (property.location.label.isNotEmpty)
                    Text(property.location.label, style: AppTextStyles.caption.copyWith(color: AppColors.textPrimary),
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ),
          if (actions.isNotEmpty) _Menu(actions: actions),
        ],
      ),
    );
  }
}

class _Menu extends StatelessWidget {
  final List<PostMenuAction> actions;
  const _Menu({required this.actions});

  @override
  Widget build(BuildContext context) {
    return CustomPopup(
      showArrow: false,
      backgroundColor: AppColors.surface,
      contentPadding: const EdgeInsets.symmetric(vertical: AppSpace.s1),
      contentRadius: AppRadius.md,
      content: IntrinsicWidth(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final a in actions)
              InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                  a.onTap();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
                  child: Row(children: [
                    SizedBox(width: 20, child: Center(child: FaIcon(a.icon, size: 16))),
                    const SizedBox(width: AppSpace.s3),
                    Text(a.label, style: AppTextStyles.body),
                  ]),
                ),
              ),
          ],
        ),
      ),
      child: const SizedBox(
        width: AppSizes.button,
        height: AppSizes.button,
        child: Center(child: FaIcon(FontAwesomeIcons.ellipsis, size: 18)),
      ),
    );
  }
}
