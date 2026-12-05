import 'json_read.dart';

/// Row of `public.users` (the profile), not the auth user.
class AppUser {
  final String id; // public.users.id (used by bookings/properties)
  final String authId; // auth.users.id (used by likes and storage folders)
  final String email;
  final String displayName;
  final String? username;
  final String? avatarUrl;
  final String? bio;
  final String? phone;
  final String? location;
  final String role;
  final int totalProperties;
  final int totalBookings;
  final double hostRating;
  final bool identityVerified;

  const AppUser({
    required this.id,
    required this.authId,
    required this.email,
    required this.displayName,
    this.username,
    this.avatarUrl,
    this.bio,
    this.phone,
    this.location,
    this.role = 'both',
    this.totalProperties = 0,
    this.totalBookings = 0,
    this.hostRating = 0,
    this.identityVerified = false,
  });

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: JsonRead.str(j['id']),
        authId: JsonRead.str(j['auth_id']),
        email: JsonRead.str(j['email']),
        displayName: JsonRead.str(j['display_name'], 'Traveller'),
        username: JsonRead.strOrNull(j['username']),
        avatarUrl: JsonRead.strOrNull(j['avatar_url']),
        bio: JsonRead.strOrNull(j['bio']),
        phone: JsonRead.strOrNull(j['phone']),
        location: JsonRead.strOrNull(j['location']),
        role: JsonRead.str(j['user_role'], 'both'),
        totalProperties: JsonRead.integer(j['total_properties']),
        totalBookings: JsonRead.integer(j['total_bookings']),
        hostRating: JsonRead.number(j['host_rating']),
        identityVerified: JsonRead.boolean(j['is_identity_verified']),
      );

  AppUser copyWith({String? avatarUrl}) => AppUser(
        id: id,
        authId: authId,
        email: email,
        displayName: displayName,
        username: username,
        avatarUrl: avatarUrl ?? this.avatarUrl,
        bio: bio,
        phone: phone,
        location: location,
        role: role,
        totalProperties: totalProperties,
        totalBookings: totalBookings,
        hostRating: hostRating,
        identityVerified: identityVerified,
      );

  /// Instagram handle: the username if set, else derived from the e-mail.
  String get handle => (username != null && username!.isNotEmpty) ? username! : email.split('@').first;
}

/// Fields the user may edit (role, status and counters are protected server-side).
class ProfileUpdate {
  final String displayName;
  final String? username;
  final String? bio;
  final String? phone;
  final String? location;
  const ProfileUpdate({required this.displayName, this.username, this.bio, this.phone, this.location});

  Map<String, dynamic> toJson() => {
        'display_name': displayName,
        'username': (username ?? '').isEmpty ? null : username,
        'bio': bio,
        'phone': phone,
        'location': location,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };
}
