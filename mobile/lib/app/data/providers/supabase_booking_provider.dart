import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../utils/formatters.dart';
import '../models/booking.dart';
import '../repositories/repositories.dart';

class SupabaseBookingProvider implements BookingRepository {
  final SupabaseClient client;
  SupabaseBookingProvider(this.client);

  static const _select = '*, property:properties!bookings_property_id_fkey(title, images, location)';
  static const _selectWithGuest = '$_select, guest:users!bookings_guest_id_fkey(display_name, avatar_url)';

  @override
  Future<void> create(String guestId, BookingDraft d) async {
    await client.from('bookings').insert({
      'property_id': d.propertyId,
      'guest_id': guestId,
      'host_id': d.hostId,
      'check_in_date': Formatters.isoDate(d.checkIn),
      'check_out_date': Formatters.isoDate(d.checkOut),
      'guest_count': d.guests,
      'total_amount': d.total,
      'cleaning_fee': d.cleaningFee,
      'service_fee': d.serviceFee,
      'currency': d.currency,
      'special_requests': d.specialRequests,
      'status': 'pending',
    });
  }

  @override
  Future<List<Booking>> trips(String guestId) async {
    final rows = await client.from('bookings').select(_select).eq('guest_id', guestId).order('created_at', ascending: false);
    return rows.map(Booking.fromJson).toList();
  }

  @override
  Future<List<Booking>> requests(String hostId) async {
    final rows = await client.from('bookings').select(_selectWithGuest).eq('host_id', hostId).order('created_at', ascending: false);
    return rows.map(Booking.fromJson).toList();
  }

  @override
  Future<void> cancel(String bookingId, String reason) => client
      .from('bookings')
      .update({'status': 'cancelled', 'cancellation_reason': reason, 'cancelled_at': DateTime.now().toUtc().toIso8601String()})
      .eq('id', bookingId);

  @override
  Future<void> accept(Booking booking) async {
    // Same rule as the web app: "pay before check-in" properties wait for payment,
    // "pay after check-in" properties are confirmed straight away.
    var timing = 'before_checkin';
    final property = await client.from('properties').select('property_settings_id').eq('id', booking.propertyId).maybeSingle();
    final settingsId = property?['property_settings_id'];
    if (settingsId != null) {
      final s = await client.from('host_property_settings').select('payment_timing').eq('id', settingsId).maybeSingle();
      timing = (s?['payment_timing'] ?? timing).toString();
    }
    await client.from('bookings').update({
      'status': timing == 'after_checkin' ? 'confirmed' : 'accepted-and-waiting-for-payment',
      'host_approved_at': DateTime.now().toUtc().toIso8601String(),
    }).eq('id', booking.id);
  }

  @override
  Future<void> reject(String bookingId, String reason) =>
      client.from('bookings').update({'status': 'rejected', 'reject_reason': reason}).eq('id', bookingId);
}
