import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_user.dart';
import '../models/misc_models.dart';
import '../models/json_read.dart';
import '../repositories/repositories.dart';

class SupabaseProfileProvider implements ProfileRepository {
  final SupabaseClient client;
  SupabaseProfileProvider(this.client);

  @override
  Future<AppUser> update(String userId, ProfileUpdate update) async {
    final row = await client.from('users').update(update.toJson()).eq('id', userId).select().single();
    return AppUser.fromJson(row);
  }

  @override
  Future<String> uploadAvatar(String userId, String authId, Uint8List bytes, String extension) async {
    final ext = extension.toLowerCase().replaceAll('.', '');
    // Storage policy: first folder must be the auth uid.
    final path = '$authId/avatar-${DateTime.now().millisecondsSinceEpoch}.$ext';
    await client.storage.from('profile-images').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: ext == 'png' ? 'image/png' : 'image/jpeg', upsert: false),
        );
    final url = client.storage.from('profile-images').getPublicUrl(path);
    await client.from('users').update({'avatar_url': url}).eq('id', userId);
    return url;
  }

  @override
  Future<ProfileStats> stats(AppUser user) async {
    final results = await Future.wait<int>([
      client.from('properties').count().eq('host_id', user.id),
      client.from('bookings').count().eq('guest_id', user.id),
      client.from('property_likes').count().eq('user_id', user.authId),
    ]);
    return ProfileStats(listings: results[0], trips: results[1], saved: results[2]);
  }
}

class SupabaseNotificationProvider implements NotificationRepository {
  final SupabaseClient client;
  SupabaseNotificationProvider(this.client);

  @override
  Future<List<AppNotification>> list(String userId) async {
    final rows = await client.from('notifications').select().eq('user_id', userId).order('created_at', ascending: false).limit(60);
    return rows.map(AppNotification.fromJson).toList();
  }

  @override
  Future<void> markRead(String id) => client.from('notifications').update({'is_read': true}).eq('id', id);

  @override
  Future<void> markAllRead(String userId) =>
      client.from('notifications').update({'is_read': true}).eq('user_id', userId).eq('is_read', false);
}

class SupabaseWalletProvider implements WalletRepository {
  final SupabaseClient client;
  SupabaseWalletProvider(this.client);

  @override
  Future<Wallet> wallet(String userId) async {
    final row = await client.from('user_wallets').select().eq('user_id', userId).maybeSingle();
    return row == null ? const Wallet() : Wallet.fromJson(row);
  }

  @override
  Future<void> requestPayout(double amount) async {
    try {
      final res = await client.functions.invoke('requestPayout', body: {'amount': amount});
      final data = JsonRead.map(res.data);
      if (data['success'] != true) throw (data['error'] ?? 'Payout request failed').toString();
    } on FunctionException catch (e) {
      final d = e.details;
      throw d is Map && d['error'] != null ? d['error'].toString() : 'Payout request failed';
    }
  }
}
