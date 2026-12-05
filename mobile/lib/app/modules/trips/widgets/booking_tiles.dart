import 'package:flutter/material.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../../utils/formatters.dart';
import '../../../data/models/booking.dart';
import '../../../widgets/avatar.dart';
import '../../../widgets/ig_button.dart';
import '../../../widgets/net_image.dart';
import '../../../widgets/shimmer_box.dart';

Color statusColor(BookingStatus s) => switch (s) {
      BookingStatus.completed || BookingStatus.confirmed => AppColors.success,
      BookingStatus.awaitingPayment => AppColors.accent,
      BookingStatus.pending => AppColors.warning,
      _ => AppColors.textTertiary,
    };

/// Guest trip row: square thumbnail, title, dates, status; actions under it.
class TripTile extends StatelessWidget {
  final Booking booking;
  final bool busy;
  final VoidCallback onOpen;
  final VoidCallback onPay;
  final VoidCallback onCancel;
  const TripTile({super.key, required this.booking, required this.busy, required this.onOpen, required this.onPay, required this.onCancel});

  @override
  Widget build(BuildContext context) {
    final b = booking;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        GestureDetector(
          onTap: onOpen,
          behavior: HitTestBehavior.opaque,
          child: Row(children: [
            ClipRRect(borderRadius: BorderRadius.circular(AppRadius.sm), child: NetImage(b.propertyImage, width: 64, height: 64)),
            const SizedBox(width: AppSpace.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(b.propertyTitle, style: AppTextStyles.username, maxLines: 1, overflow: TextOverflow.ellipsis),
                Text('${Formatters.dateRange(b.checkIn, b.checkOut)} · ${b.guests} guests', style: AppTextStyles.bodySecondary, maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Row(children: [
                  Container(width: 7, height: 7, decoration: BoxDecoration(color: statusColor(b.status), shape: BoxShape.circle)),
                  const SizedBox(width: AppSpace.s1 + 2),
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(text: b.status.label, style: AppTextStyles.captionBold),
                        TextSpan(text: '  ·  ${Formatters.money(b.totalAmount, b.currency)}', style: AppTextStyles.caption),
                      ]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ]),
              ]),
            ),
          ]),
        ),
        if (b.status.canPay || b.status.canGuestCancel) ...[
          const SizedBox(height: AppSpace.s3),
          Row(children: [
            if (b.status.canPay) ...[
              Expanded(child: IgButton(b.status == BookingStatus.paymentFailed ? 'Retry payment' : 'Pay now', onPressed: busy ? null : onPay, height: AppSizes.buttonSmall)),
              const SizedBox(width: AppSpace.s2),
            ],
            if (b.status.canGuestCancel)
              Expanded(child: IgButton.secondary('Cancel', loading: busy, onPressed: onCancel)),
          ]),
        ],
      ]),
    );
  }
}

/// Host request row, Instagram activity style: "guest requested to book Title".
class RequestTile extends StatelessWidget {
  final Booking booking;
  final bool busy;
  final VoidCallback onOpen;
  final VoidCallback onAccept;
  final VoidCallback onDecline;
  const RequestTile({super.key, required this.booking, required this.busy, required this.onOpen, required this.onAccept, required this.onDecline});

  @override
  Widget build(BuildContext context) {
    final b = booking;
    final pending = b.status == BookingStatus.pending;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Avatar(url: b.counterpartAvatar, size: 44),
          const SizedBox(width: AppSpace.s3),
          Expanded(
            child: Text.rich(
              TextSpan(children: [
                TextSpan(text: b.counterpartName, style: AppTextStyles.username),
                TextSpan(text: ' requested to book ', style: AppTextStyles.body),
                TextSpan(text: b.propertyTitle, style: AppTextStyles.bodyBold),
                TextSpan(
                  text: ' · ${Formatters.dateRange(b.checkIn, b.checkOut)} · ${Formatters.money(b.totalAmount, b.currency)}',
                  style: AppTextStyles.bodySecondary,
                ),
                if (b.createdAt != null) TextSpan(text: '  ${Formatters.relative(b.createdAt!)}', style: AppTextStyles.caption),
              ]),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: AppSpace.s2),
          GestureDetector(
            onTap: onOpen,
            child: ClipRRect(borderRadius: BorderRadius.circular(AppRadius.xs), child: NetImage(b.propertyImage, width: 44, height: 44)),
          ),
        ]),
        if (pending) ...[
          const SizedBox(height: AppSpace.s3),
          Row(children: [
            const SizedBox(width: 44 + AppSpace.s3),
            Expanded(child: IgButton('Accept', loading: busy, onPressed: onAccept, height: AppSizes.buttonSmall)),
            const SizedBox(width: AppSpace.s2),
            Expanded(child: IgButton.secondary('Decline', onPressed: busy ? null : onDecline)),
          ]),
        ] else
          Padding(
            padding: const EdgeInsets.only(left: 44 + AppSpace.s3, top: AppSpace.s1),
            child: Text(b.status.label, style: AppTextStyles.captionBold.copyWith(color: statusColor(b.status))),
          ),
      ]),
    );
  }
}

class BookingTileShimmer extends StatelessWidget {
  const BookingTileShimmer({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(horizontal: AppSpace.s4, vertical: AppSpace.s3),
        child: Row(children: [
          ShimmerBox(width: 64, height: 64, radius: AppRadius.sm),
          SizedBox(width: AppSpace.s3),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            ShimmerBox(width: 160, height: 11),
            SizedBox(height: AppSpace.s2),
            ShimmerBox(width: 120, height: 9),
            SizedBox(height: AppSpace.s2),
            ShimmerBox(width: 80, height: 9),
          ]),
        ]),
      );
}
