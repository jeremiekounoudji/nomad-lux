import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_nav.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../../utils/formatters.dart';
import '../../../data/models/misc_models.dart';
import '../../../widgets/shimmer_box.dart';
import '../../../widgets/state_views.dart';
import '../controllers/activity_controller.dart';

class ActivityView extends GetView<ActivityController> {
  const ActivityView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(onPressed: AppNav.back, icon: const FaIcon(FontAwesomeIcons.chevronLeft, size: AppSizes.iconSmall)),
        title: Text('Notifications', style: AppTextStyles.screenTitle),
        actions: [
          Obx(() => controller.hasUnread
              ? TextButton(onPressed: controller.markAllRead, child: Text('Mark all read', style: AppTextStyles.link))
              : const SizedBox.shrink()),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.textSecondary,
        onRefresh: controller.load,
        child: Obx(() {
          if (controller.loading.value && controller.items.isEmpty) {
            return ListView.builder(itemCount: 8, itemBuilder: (_, _) => const _TileShimmer());
          }
          if (controller.error.value != null && controller.items.isEmpty) {
            return ErrorState(message: controller.error.value!, onRetry: controller.load);
          }
          if (controller.items.isEmpty) {
            return const EmptyState(icon: FontAwesomeIcons.heart, title: 'Activity on your trips', subtitle: 'Booking updates and messages show up here.');
          }
          final recent = controller.recent;
          final earlier = controller.earlier;
          return ListView(physics: const AlwaysScrollableScrollPhysics(), children: [
            if (recent.isNotEmpty) ...[const _Header('This week'), for (final n in recent) _Tile(n: n, onTap: () => controller.open(n))],
            if (earlier.isNotEmpty) ...[const _Header('Earlier'), for (final n in earlier) _Tile(n: n, onTap: () => controller.open(n))],
          ]);
        }),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String text;
  const _Header(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s4, AppSpace.s2),
        child: Text(text, style: AppTextStyles.sectionTitle),
      );
}

class _Tile extends StatelessWidget {
  final AppNotification n;
  final VoidCallback onTap;
  const _Tile({required this.n, required this.onTap});

  FaIconData get _icon => switch (n.type) {
        final t when t.contains('payment') => FontAwesomeIcons.creditCard,
        final t when t.contains('payout') => FontAwesomeIcons.wallet,
        final t when t.contains('property') => FontAwesomeIcons.house,
        final t when t.contains('liked') => FontAwesomeIcons.heart,
        _ => FontAwesomeIcons.calendar,
      };

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2 + 2),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(color: AppColors.fill, shape: BoxShape.circle),
            child: Center(child: FaIcon(_icon, size: 18)),
          ),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: '${n.title} ', style: AppTextStyles.username),
                TextSpan(text: n.message, style: AppTextStyles.body),
                if (n.createdAt != null) TextSpan(text: '  ${Formatters.relative(n.createdAt!)}', style: AppTextStyles.caption),
              ]),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (!n.isRead)
            Container(
              margin: const EdgeInsets.only(left: AppSpace.s2, top: AppSpace.s2),
              width: 8,
              height: 8,
              decoration: const BoxDecoration(color: AppColors.accent, shape: BoxShape.circle),
            ),
        ]),
      ),
    );
  }
}

class _TileShimmer extends StatelessWidget {
  const _TileShimmer();

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s2 + 2),
        child: Row(children: [
          ShimmerBox(width: 44, height: 44, circle: true),
          SizedBox(width: AppSpace.s3),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ShimmerBox(height: 10),
            SizedBox(height: AppSpace.s2),
            ShimmerBox(width: 140, height: 10),
          ])),
        ]),
      );
}
