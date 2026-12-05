import 'dart:typed_data';
import '../models/app_user.dart';
import '../models/booking.dart';
import '../models/misc_models.dart';
import '../models/property.dart';

/// Contracts the controllers depend on. Supabase implementations live in
/// `data/providers/`; they are bound once in `InitialBinding` (same pattern as alumoo).

abstract class AuthRepository {
  String? get currentAuthId;
  Stream<String?> get authChanges; // emits the auth user id, null when signed out
  Future<void> signIn(String email, String password);
  Future<bool> signUp({required String name, required String email, required String password}); // true = has session
  Future<void> sendPasswordReset(String email);
  Future<void> signOut();
  Future<AppUser?> profile(String authId);
}

abstract class PropertyRepository {
  Future<FeedPage<Property>> feed({int page = 1, int pageSize = 10, String? city, String sortBy = 'relevance', String? authId});
  Future<List<PopularPlace>> popularPlaces();
  Future<Property?> byId(String id, {String? authId});
  Future<List<Review>> reviews(String propertyId);
  Future<void> setLiked(String propertyId, String authId, bool liked);
  Future<Set<String>> likedIds(String authId);
  Future<List<Property>> liked(String authId);
  Future<List<Property>> hostListings(String userId);
  Future<bool> isAvailable(String propertyId, DateTime checkIn, DateTime checkOut);
  Future<String> uploadImage(String authId, Uint8List bytes, String extension);
  Future<void> create(Map<String, dynamic> row);
  Future<void> recordView(String propertyId);
}

abstract class BookingRepository {
  Future<void> create(String guestId, BookingDraft draft);
  Future<List<Booking>> trips(String guestId);
  Future<List<Booking>> requests(String hostId);
  Future<void> cancel(String bookingId, String reason);
  Future<void> accept(Booking booking);
  Future<void> reject(String bookingId, String reason);
}

enum PaymentResult { completed, failed, pending, mismatch, none }

class PaymentStart {
  final bool alreadyPaid;
  final bool isCard;
  final String? paymentUrl;
  const PaymentStart({this.alreadyPaid = false, this.isCard = false, this.paymentUrl});
}

abstract class PaymentRepository {
  Future<List<PaymentMethodOption>> methods();
  Future<PaymentStart> start({required String bookingId, required String method, String? phone, String? phoneCountry});
  Future<PaymentResult> verify(String bookingId);
}

class ProfileStats {
  final int listings;
  final int trips;
  final int saved;
  const ProfileStats({this.listings = 0, this.trips = 0, this.saved = 0});
}

abstract class ProfileRepository {
  Future<AppUser> update(String userId, ProfileUpdate update);
  Future<String> uploadAvatar(String userId, String authId, Uint8List bytes, String extension);
  Future<ProfileStats> stats(AppUser user);
}

abstract class NotificationRepository {
  Future<List<AppNotification>> list(String userId);
  Future<void> markRead(String id);
  Future<void> markAllRead(String userId);
}

abstract class WalletRepository {
  Future<Wallet> wallet(String userId);
  Future<void> requestPayout(double amount);
}
