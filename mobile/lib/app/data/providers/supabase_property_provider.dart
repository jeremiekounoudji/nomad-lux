import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/json_read.dart';
import '../models/misc_models.dart';
import '../models/property.dart';
import '../repositories/repositories.dart';

class SupabasePropertyProvider implements PropertyRepository {
  final SupabaseClient client;
  SupabasePropertyProvider(this.client);

  static const _hostEmbed = 'host:users!properties_host_id_fkey(id, display_name, avatar_url, is_identity_verified)';

  @override
  Future<FeedPage<Property>> feed({int page = 1, int pageSize = 10, String? city, String sortBy = 'relevance', String? authId}) async {
    final res = await client.rpc('get_feed_and_filter_properties', params: {
      'search_city': (city == null || city.trim().isEmpty) ? null : city.trim(),
      'sort_by': sortBy,
      'page_num': page,
      'page_size': pageSize,
      'user_id': authId,
    });
    final body = JsonRead.map(res);
    final data = (body['data'] as List? ?? const []).map((e) => Property.fromJson(Map<String, dynamic>.from(e))).toList();
    final pagination = JsonRead.map(body['pagination']);
    return FeedPage(data, hasNext: JsonRead.boolean(pagination['has_next']), total: JsonRead.integer(pagination['total_count']));
  }

  @override
  Future<List<PopularPlace>> popularPlaces() async {
    final res = await client.rpc('get_popular_places', params: {'limit_count': 12});
    return (res as List? ?? const []).map((e) => PopularPlace.fromJson(Map<String, dynamic>.from(e))).toList();
  }

  @override
  Future<Property?> byId(String id, {String? authId}) async {
    final row = await client.from('properties').select('*, $_hostEmbed').eq('id', id).maybeSingle();
    if (row == null) return null;
    final liked = authId == null ? false : (await likedIds(authId)).contains(id);
    final property = Property.fromJson(row);
    return property.copyWith(isLiked: liked, likeCount: property.likeCount + (liked && property.likeCount == 0 ? 1 : 0));
  }

  @override
  Future<List<Review>> reviews(String propertyId) async {
    final rows = await client
        .from('reviews')
        .select('id, rating, review_text, created_at, reviewer:users!reviews_reviewer_id_fkey(display_name, avatar_url)')
        .eq('property_id', propertyId)
        .order('created_at', ascending: false)
        .limit(20);
    return rows.map(Review.fromJson).toList();
  }

  @override
  Future<void> setLiked(String propertyId, String authId, bool liked) async {
    // property_likes.user_id is the auth user id; RLS only allows the caller's own rows.
    if (liked) {
      await client.from('property_likes').upsert({'property_id': propertyId, 'user_id': authId}, onConflict: 'user_id,property_id', ignoreDuplicates: true);
    } else {
      await client.from('property_likes').delete().eq('property_id', propertyId).eq('user_id', authId);
    }
  }

  @override
  Future<Set<String>> likedIds(String authId) async {
    final rows = await client.from('property_likes').select('property_id').eq('user_id', authId);
    return rows.map((r) => r['property_id'].toString()).toSet();
  }

  @override
  Future<List<Property>> liked(String authId) async {
    final res = await client.rpc('get_user_liked_properties_paginated', params: {'p_user_id': authId, 'p_page': 1, 'p_page_size': 60});
    return (res as List? ?? const []).map((e) => Property.fromJson(Map<String, dynamic>.from(e)).copyWith(isLiked: true)).toList();
  }

  @override
  Future<List<Property>> hostListings(String userId) async {
    final rows = await client.from('properties').select().eq('host_id', userId).order('created_at', ascending: false);
    return rows.map(Property.fromJson).toList();
  }

  @override
  Future<bool> isAvailable(String propertyId, DateTime checkIn, DateTime checkOut) async {
    final res = await client.rpc('check_property_availability_new', params: {
      'p_property_id': propertyId,
      'p_check_in_datetime': checkIn.toUtc().toIso8601String(),
      'p_check_out_datetime': checkOut.toUtc().toIso8601String(),
    });
    return JsonRead.boolean(JsonRead.map(res)['is_available'], true);
  }

  @override
  Future<String> uploadImage(String authId, Uint8List bytes, String extension) async {
    final ext = extension.toLowerCase().replaceAll('.', '');
    // First folder = auth uid, which is what the storage delete policy checks.
    final path = '$authId/images/${DateTime.now().microsecondsSinceEpoch}.$ext';
    await client.storage.from('properties').uploadBinary(
          path,
          bytes,
          fileOptions: FileOptions(contentType: ext == 'png' ? 'image/png' : 'image/jpeg', cacheControl: '3600'),
        );
    return client.storage.from('properties').getPublicUrl(path);
  }

  @override
  Future<void> create(Map<String, dynamic> row) => client.from('properties').insert(row);

  @override
  Future<void> recordView(String propertyId) async {
    try {
      await client.rpc('increment_property_view_count', params: {'property_id': propertyId});
    } catch (_) {
      // analytics only: never surface
    }
  }
}
