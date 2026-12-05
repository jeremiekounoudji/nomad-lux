import 'dart:async';
import 'package:get/get.dart';
import '../models/app_user.dart';
import '../models/property.dart';
import '../repositories/repositories.dart';

/// Signed-in user + liked listings, shared by every screen.
class SessionService extends GetxService {
  final AuthRepository auth;
  final PropertyRepository properties;
  SessionService({required this.auth, required this.properties});

  final user = Rxn<AppUser>();
  final likedIds = <String>{}.obs;
  StreamSubscription<String?>? _authSub;
  String? _lastAuthId;

  String? get authId => auth.currentAuthId;
  bool get isSignedIn => authId != null;
  AppUser? get me => user.value;

  @override
  void onInit() {
    super.onInit();
    _lastAuthId = authId;
    _authSub = auth.authChanges.listen(_onAuthChange);
  }

  @override
  void onClose() {
    _authSub?.cancel();
    super.onClose();
  }

  Future<void> _onAuthChange(String? id) async {
    if (id == _lastAuthId) return;
    _lastAuthId = id;
    if (id == null) {
      user.value = null;
      likedIds.clear();
    } else {
      await loadProfile();
    }
  }

  /// Loads the profile row (created by the signup trigger; retried briefly right after signup).
  Future<AppUser?> loadProfile() async {
    final id = authId;
    if (id == null) return null;
    AppUser? profile;
    for (var i = 0; i < 4 && profile == null; i++) {
      profile = await auth.profile(id);
      if (profile == null) await Future<void>.delayed(const Duration(milliseconds: 600));
    }
    user.value = profile;
    if (profile != null) {
      try {
        likedIds.assignAll(await properties.likedIds(id));
      } catch (_) {
        // likes are cosmetic on first load
      }
    }
    return profile;
  }

  void setUser(AppUser updated) => user.value = updated;

  bool isLiked(Property p) => likedIds.contains(p.id);

  /// Optimistic like/unlike, reverted if the server refuses.
  Future<void> toggleLike(Property p) async {
    final id = authId;
    if (id == null) return;
    final willLike = !likedIds.contains(p.id);
    willLike ? likedIds.add(p.id) : likedIds.remove(p.id);
    try {
      await properties.setLiked(p.id, id, willLike);
    } catch (e) {
      willLike ? likedIds.remove(p.id) : likedIds.add(p.id);
      rethrow;
    }
  }

  Future<void> signOut() async {
    await auth.signOut();
    user.value = null;
    likedIds.clear();
  }
}
