import 'package:flutter_test/flutter_test.dart';
import 'package:nomad_lux/app/data/models/booking.dart';
import 'package:nomad_lux/app/data/models/property.dart';
import 'package:nomad_lux/utils/app_feedback.dart';
import 'package:nomad_lux/utils/formatters.dart';

void main() {
  group('Formatters', () {
    test('money uses no decimals for XOF and a symbol for USD', () {
      expect(Formatters.money(63184.67, 'XOF'), endsWith('XOF'));
      expect(Formatters.money(63184.67, 'XOF'), isNot(contains(',')));
      expect(Formatters.money(380, 'usd'), r'$380.00');
    });

    test('compact counts like Instagram', () {
      expect(Formatters.compact(950), '950');
      expect(Formatters.compact(1200), '1.2K');
    });

    test('relative time', () {
      final now = DateTime(2026, 1, 10, 12);
      expect(Formatters.relative(now.subtract(const Duration(seconds: 20)), now: now), 'now');
      expect(Formatters.relative(now.subtract(const Duration(minutes: 5)), now: now), '5m');
      expect(Formatters.relative(now.subtract(const Duration(hours: 3)), now: now), '3h');
      expect(Formatters.relative(now.subtract(const Duration(days: 2)), now: now), '2d');
      expect(Formatters.relative(now.subtract(const Duration(days: 15)), now: now), '2w');
    });

    test('humanize', () => expect(Formatters.humanize('smart_home'), 'Smart home'));
  });

  group('Property.fromJson', () {
    test('reads the feed RPC shape (price, review_count, host)', () {
      final p = Property.fromJson({
        'id': 'p1',
        'title': 'Loft',
        'price': '380.00',
        'currency': 'usd ',
        'location': {'city': 'Austin', 'country': 'USA', 'coordinates': {'lat': 30.2, 'lng': -97.7}},
        'images': ['https://a', null],
        'review_count': 2,
        'rating': 4.5,
        'host': {'id': 'h1', 'display_name': 'Jane Doe', 'is_identity_verified': true},
      });
      expect(p.price, 380);
      expect(p.currency, 'USD');
      expect(p.images, ['https://a']);
      expect(p.reviewCount, 2);
      expect(p.hostId, 'h1');
      expect(p.host!.handle, 'jane.doe');
      expect(p.location.label, 'Austin, USA');
    });

    test('reads the table shape (price_per_night, rating_count)', () {
      final p = Property.fromJson({'id': 'p2', 'host_id': 'h2', 'price_per_night': 25000, 'rating_count': 3});
      expect(p.price, 25000);
      expect(p.reviewCount, 3);
      expect(p.currency, 'XOF');
    });
  });

  group('Booking', () {
    test('status parsing and actions', () {
      expect(BookingStatus.parse('accepted-and-waiting-for-payment'), BookingStatus.awaitingPayment);
      expect(BookingStatus.parse('weird'), BookingStatus.pending);
      expect(BookingStatus.awaitingPayment.canPay, isTrue);
      expect(BookingStatus.completed.canPay, isFalse);
      expect(BookingStatus.rejected.canGuestCancel, isFalse);
    });

    test('nights never below 1', () {
      final b = Booking.fromJson({'id': 'b', 'check_in_date': '2026-03-01', 'check_out_date': '2026-03-01'});
      expect(b.nights, 1);
    });
  });

  group('AppFeedback.readable', () {
    test('strips exception prefixes and hides network noise', () {
      expect(AppFeedback.readable(Exception('Dates taken')), 'Dates taken');
      expect(AppFeedback.readable('SocketException: Failed host lookup'), 'No internet connection.');
    });
  });
}
