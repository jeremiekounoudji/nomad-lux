import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/json_read.dart';
import '../models/misc_models.dart';
import '../repositories/repositories.dart';

/// Talks only to the `gloswitch-payments` edge function. The app never sees the
/// Gloswitch API key and never decides whether a payment succeeded.
class GloswitchPaymentProvider implements PaymentRepository {
  final SupabaseClient client;
  GloswitchPaymentProvider(this.client);

  Future<Map<String, dynamic>> _call(String action, [Map<String, dynamic> body = const {}]) async {
    try {
      final res = await client.functions.invoke('gloswitch-payments', body: {'action': action, ...body});
      return JsonRead.map(res.data);
    } on FunctionException catch (e) {
      final details = e.details;
      final message = details is Map && details['error'] != null ? details['error'].toString() : 'Payment service error (${e.status}).';
      throw message;
    }
  }

  @override
  Future<List<PaymentMethodOption>> methods() async {
    final data = await _call('methods');
    return (data['methods'] as List? ?? const []).map((e) => PaymentMethodOption.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  @override
  Future<PaymentStart> start({required String bookingId, required String method, String? phone, String? phoneCountry}) async {
    final data = await _call('initiate', {
      'booking_id': bookingId,
      'payment_method': method,
      'phone': ?phone,
      'phone_country': ?phoneCountry,
    });
    return PaymentStart(
      alreadyPaid: JsonRead.boolean(data['already_paid']) || data['status'] == 'completed',
      isCard: JsonRead.boolean(data['is_card']),
      paymentUrl: JsonRead.strOrNull(data['payment_url']),
    );
  }

  @override
  Future<PaymentResult> verify(String bookingId) async {
    final data = await _call('verify', {'booking_id': bookingId});
    return PaymentResult.values.firstWhere((r) => r.name == data['status'], orElse: () => PaymentResult.pending);
  }
}
