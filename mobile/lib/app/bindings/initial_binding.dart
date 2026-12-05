import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../data/providers/gloswitch_payment_provider.dart';
import '../data/providers/supabase_account_providers.dart';
import '../data/providers/supabase_auth_provider.dart';
import '../data/providers/supabase_booking_provider.dart';
import '../data/providers/supabase_property_provider.dart';
import '../data/repositories/repositories.dart';
import '../data/services/session_service.dart';

/// Single place where repositories and services are bound (same pattern as alumoo).
class InitialBinding extends Bindings {
  @override
  void dependencies() {
    final client = Supabase.instance.client;
    final reset = dotenv.env['PASSWORD_RESET_URL'];
    Get.put<AuthRepository>(
      SupabaseAuthProvider(client, resetRedirect: (reset == null || reset.isEmpty) ? null : reset),
      permanent: true,
    );
    Get.put<PropertyRepository>(SupabasePropertyProvider(client), permanent: true);
    Get.put<BookingRepository>(SupabaseBookingProvider(client), permanent: true);
    Get.put<PaymentRepository>(GloswitchPaymentProvider(client), permanent: true);
    Get.put<ProfileRepository>(SupabaseProfileProvider(client), permanent: true);
    Get.put<NotificationRepository>(SupabaseNotificationProvider(client), permanent: true);
    Get.put<WalletRepository>(SupabaseWalletProvider(client), permanent: true);
    if (!Get.isRegistered<SessionService>()) {
      Get.put(SessionService(auth: Get.find(), properties: Get.find()), permanent: true);
    }
  }
}
