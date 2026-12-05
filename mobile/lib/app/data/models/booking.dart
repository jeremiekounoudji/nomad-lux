import 'json_read.dart';

enum BookingStatus {
  pending('pending', 'Requested'),
  awaitingPayment('accepted-and-waiting-for-payment', 'Accepted · pay now'),
  paymentFailed('payment-failed', 'Payment failed'),
  confirmed('confirmed', 'Confirmed'),
  completed('completed', 'Paid'),
  cancelled('cancelled', 'Cancelled'),
  rejected('rejected', 'Declined'),
  noShow('no_show', 'No show');

  final String value;
  final String label;
  const BookingStatus(this.value, this.label);

  static BookingStatus parse(String? v) => values.firstWhere((s) => s.value == v, orElse: () => BookingStatus.pending);

  bool get canPay => this == awaitingPayment || this == paymentFailed;
  bool get canGuestCancel => this == pending || this == awaitingPayment || this == paymentFailed || this == confirmed;
}

class Booking {
  final String id;
  final String propertyId;
  final String guestId;
  final String hostId;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final double totalAmount;
  final String currency;
  final BookingStatus status;
  final String? specialRequests;
  final String? rejectReason;
  final DateTime? createdAt;
  final String propertyTitle;
  final String? propertyImage;
  final String propertyCity;
  final String counterpartName;
  final String? counterpartAvatar;

  const Booking({
    required this.id,
    required this.propertyId,
    required this.guestId,
    required this.hostId,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.totalAmount,
    required this.currency,
    required this.status,
    this.specialRequests,
    this.rejectReason,
    this.createdAt,
    required this.propertyTitle,
    this.propertyImage,
    required this.propertyCity,
    required this.counterpartName,
    this.counterpartAvatar,
  });

  /// Row from `bookings` with `property:properties(...)` and an optional `guest:users(...)` embed.
  factory Booking.fromJson(Map<String, dynamic> j) {
    final p = JsonRead.map(j['property']);
    final g = JsonRead.map(j['guest']);
    final images = JsonRead.strings(p['images']);
    return Booking(
      id: JsonRead.str(j['id']),
      propertyId: JsonRead.str(j['property_id']),
      guestId: JsonRead.str(j['guest_id']),
      hostId: JsonRead.str(j['host_id']),
      checkIn: JsonRead.date(j['check_in_date']) ?? DateTime.now(),
      checkOut: JsonRead.date(j['check_out_date']) ?? DateTime.now(),
      guests: JsonRead.integer(j['guest_count'], 1),
      totalAmount: JsonRead.number(j['total_amount']),
      currency: JsonRead.str(j['currency'], 'XOF').trim().toUpperCase(),
      status: BookingStatus.parse(JsonRead.strOrNull(j['status'])),
      specialRequests: JsonRead.strOrNull(j['special_requests']),
      rejectReason: JsonRead.strOrNull(j['reject_reason']),
      createdAt: JsonRead.date(j['created_at']),
      propertyTitle: JsonRead.str(p['title'], 'Property'),
      propertyImage: images.isEmpty ? null : images.first,
      propertyCity: JsonRead.str(JsonRead.map(p['location'])['city']),
      counterpartName: JsonRead.str(g['display_name'], 'Guest'),
      counterpartAvatar: JsonRead.strOrNull(g['avatar_url']),
    );
  }

  int get nights => checkOut.difference(checkIn).inDays.clamp(1, 365);
}

/// What the booking sheet sends to create a booking request.
class BookingDraft {
  final String propertyId;
  final String hostId;
  final DateTime checkIn;
  final DateTime checkOut;
  final int guests;
  final double total;
  final double cleaningFee;
  final double serviceFee;
  final String currency;
  final String? specialRequests;
  const BookingDraft({
    required this.propertyId,
    required this.hostId,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.total,
    required this.cleaningFee,
    required this.serviceFee,
    required this.currency,
    this.specialRequests,
  });
}
