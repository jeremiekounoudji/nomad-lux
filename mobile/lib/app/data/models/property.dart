import 'json_read.dart';

class PropertyLocation {
  final String city;
  final String country;
  final String address;
  final double? lat;
  final double? lng;
  const PropertyLocation({this.city = '', this.country = '', this.address = '', this.lat, this.lng});

  factory PropertyLocation.fromJson(dynamic raw) {
    final j = JsonRead.map(raw);
    final c = JsonRead.map(j['coordinates']);
    return PropertyLocation(
      city: JsonRead.str(j['city']),
      country: JsonRead.str(j['country']),
      address: JsonRead.str(j['address']),
      lat: c['lat'] == null ? null : JsonRead.number(c['lat']),
      lng: c['lng'] == null ? null : JsonRead.number(c['lng']),
    );
  }

  Map<String, dynamic> toJson() => {
        'city': city,
        'country': country,
        'address': address,
        'coordinates': {'lat': lat ?? 0, 'lng': lng ?? 0},
      };

  String get label => [city, country].where((s) => s.isNotEmpty).join(', ');
}

class PropertyHost {
  final String id;
  final String name;
  final String? avatarUrl;
  final bool verified;
  const PropertyHost({required this.id, required this.name, this.avatarUrl, this.verified = false});

  factory PropertyHost.fromJson(dynamic raw) {
    final j = JsonRead.map(raw);
    final name = JsonRead.str(j['display_name'], JsonRead.str(j['name'], 'Host'));
    return PropertyHost(
      id: JsonRead.str(j['id']),
      name: name.isEmpty ? 'Host' : name,
      avatarUrl: JsonRead.strOrNull(j['avatar_url']),
      verified: JsonRead.boolean(j['is_identity_verified']),
    );
  }

  /// Instagram-like handle derived from the display name.
  String get handle => name.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '.').replaceAll(RegExp(r'^\.+|\.+$'), '');
}

/// A listing, as returned by the feed RPC, the host listing RPC or the liked RPC.
class Property {
  final String id;
  final String hostId;
  final String title;
  final String description;
  final double price;
  final String currency;
  final PropertyLocation location;
  final List<String> images;
  final String propertyType;
  final int maxGuests;
  final int bedrooms;
  final int bathrooms;
  final List<String> amenities;
  final double rating;
  final int reviewCount;
  final int likeCount;
  final bool isLiked;
  final double cleaningFee;
  final double serviceFee;
  final String status;
  final String? rejectionReason;
  final DateTime? createdAt;
  final PropertyHost? host;

  const Property({
    required this.id,
    required this.hostId,
    required this.title,
    required this.description,
    required this.price,
    required this.currency,
    required this.location,
    required this.images,
    required this.propertyType,
    required this.maxGuests,
    required this.bedrooms,
    required this.bathrooms,
    required this.amenities,
    required this.rating,
    required this.reviewCount,
    required this.likeCount,
    required this.isLiked,
    required this.cleaningFee,
    required this.serviceFee,
    required this.status,
    this.rejectionReason,
    this.createdAt,
    this.host,
  });

  factory Property.fromJson(Map<String, dynamic> j) {
    final host = j['host'] is Map ? PropertyHost.fromJson(j['host']) : null;
    return Property(
      id: JsonRead.str(j['id'] ?? j['property_id']),
      hostId: JsonRead.str(j['host_id'], host?.id ?? ''),
      title: JsonRead.str(j['title'], 'Untitled'),
      description: JsonRead.str(j['description']),
      price: JsonRead.number(j['price'] ?? j['price_per_night']),
      currency: JsonRead.str(j['currency'], 'XOF').trim().toUpperCase(),
      location: PropertyLocation.fromJson(j['location']),
      images: JsonRead.strings(j['images']),
      propertyType: JsonRead.str(j['property_type'], 'apartment'),
      maxGuests: JsonRead.integer(j['max_guests'], 1),
      bedrooms: JsonRead.integer(j['bedrooms']),
      bathrooms: JsonRead.integer(j['bathrooms']),
      amenities: JsonRead.strings(j['amenities']),
      rating: JsonRead.number(j['rating']),
      reviewCount: JsonRead.integer(j['review_count'] ?? j['rating_count']),
      likeCount: JsonRead.integer(j['like_count']),
      isLiked: JsonRead.boolean(j['is_liked']),
      cleaningFee: JsonRead.number(j['cleaning_fee']),
      serviceFee: JsonRead.number(j['service_fee']),
      status: JsonRead.str(j['status'], 'approved'),
      rejectionReason: JsonRead.strOrNull(j['rejection_reason']),
      createdAt: JsonRead.date(j['created_at']),
      host: host,
    );
  }

  String? get cover => images.isEmpty ? null : images.first;

  Property copyWith({bool? isLiked, int? likeCount}) => Property(
        id: id,
        hostId: hostId,
        title: title,
        description: description,
        price: price,
        currency: currency,
        location: location,
        images: images,
        propertyType: propertyType,
        maxGuests: maxGuests,
        bedrooms: bedrooms,
        bathrooms: bathrooms,
        amenities: amenities,
        rating: rating,
        reviewCount: reviewCount,
        likeCount: likeCount ?? this.likeCount,
        isLiked: isLiked ?? this.isLiked,
        cleaningFee: cleaningFee,
        serviceFee: serviceFee,
        status: status,
        rejectionReason: rejectionReason,
        createdAt: createdAt,
        host: host,
      );
}
