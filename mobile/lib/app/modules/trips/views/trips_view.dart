import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../widgets/state_views.dart';
import '../controllers/trips_controller.dart';
import '../widgets/booking_tiles.dart';

class TripsView extends GetView<TripsController> {
  const TripsView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Trips', style: AppTextStyles.appBarTitle)),
      body: Column(children: [
        Obx(() => Row(children: [
              _Tab(label: 'My trips', active: controller.tab.value == TripsTab.trips, onTap: () => controller.tab.value = TripsTab.trips),
              _Tab(
                label: controller.pendingRequests > 0 ? 'Requests (${controller.pendingRequests})' : 'Requests',
                active: controller.tab.value == TripsTab.requests,
                onTap: () => controller.tab.value = TripsTab.requests,
              ),
            ])),
        Expanded(
          child: RefreshIndicator(
            color: AppColors.textSecondary,
            onRefresh: controller.load,
            child: Obx(() {
              final isTrips = controller.tab.value == TripsTab.trips;
              final items = isTrips ? controller.trips : controller.requests;
              final busy = controller.busyId.value;
              if (controller.loading.value && items.isEmpty) {
                return ListView.builder(itemCount: 5, itemBuilder: (_, _) => const BookingTileShimmer());
              }
              if (controller.error.value != null && items.isEmpty) {
                return _Scrollable(child: ErrorState(message: controller.error.value!, onRetry: controller.load));
              }
              if (items.isEmpty) {
                return _Scrollable(
                  child: isTrips
                      ? const EmptyState(icon: FontAwesomeIcons.suitcaseRolling, title: 'No trips yet', subtitle: 'When you book a stay, it shows up here.')
                      : const EmptyState(icon: FontAwesomeIcons.inbox, title: 'No requests', subtitle: 'Booking requests for your listings appear here.'),
                );
              }
              return ListView.separated(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (_, _) => const Divider(indent: AppSpace.s4, endIndent: AppSpace.s4),
                itemBuilder: (_, i) {
                  final b = items[i];
                  return isTrips
                      ? TripTile(
                          booking: b,
                          busy: busy == b.id,
                          onOpen: () => controller.openListing(b),
                          onPay: () => controller.pay(b),
                          onCancel: () => controller.cancel(b),
                        )
                      : RequestTile(
                          booking: b,
                          busy: busy == b.id,
                          onOpen: () => controller.openListing(b),
                          onAccept: () => controller.accept(b),
                          onDecline: () => controller.decline(b),
                        );
                },
              );
            }),
          ),
        ),
      ]),
    );
  }
}

/// Lets pull-to-refresh work on empty/error states.
class _Scrollable extends StatelessWidget {
  final Widget child;
  const _Scrollable({required this.child});

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (_, c) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(height: c.maxHeight, child: child),
        ),
      );
}

class _Tab extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;
  const _Tab({required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          height: AppSizes.button,
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: active ? AppColors.textPrimary : AppColors.divider, width: active ? 1 : AppSizes.hairline)),
          ),
          child: Center(
            child: Text(label, style: active ? AppTextStyles.bodyBold : AppTextStyles.bodySecondary.copyWith(fontWeight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }
}
