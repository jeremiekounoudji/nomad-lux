import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/app_user.dart';
import '../repositories/repositories.dart';

class SupabaseAuthProvider implements AuthRepository {
  final SupabaseClient client;

  /// Where the reset e-mail sends the user (the web app's /reset-password page).
  /// Must be listed in Supabase Auth > URL configuration. Null = Supabase Site URL.
  final String? resetRedirect;
  SupabaseAuthProvider(this.client, {this.resetRedirect});

  @override
  String? get currentAuthId => client.auth.currentUser?.id;

  @override
  Stream<String?> get authChanges => client.auth.onAuthStateChange.map((s) => s.session?.user.id);

  @override
  Future<void> signIn(String email, String password) async {
    try {
      await client.auth.signInWithPassword(email: email.trim(), password: password);
    } on AuthException catch (e) {
      throw e.message;
    }
  }

  @override
  Future<bool> signUp({required String name, required String email, required String password}) async {
    try {
      // The public.users profile is created by the `on_auth_user_created` database trigger.
      final res = await client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'display_name': name.trim(), 'language_preference': 'en'},
      );
      return res.session != null;
    } on AuthException catch (e) {
      throw e.message;
    }
  }

  @override
  Future<void> sendPasswordReset(String email) async {
    try {
      await client.auth.resetPasswordForEmail(email.trim(), redirectTo: resetRedirect);
    } on AuthException catch (e) {
      if (e.statusCode == '429') throw e.message; // only rate limits are shown; never reveal if the e-mail exists
    }
  }

  @override
  Future<void> signOut() => client.auth.signOut();

  @override
  Future<AppUser?> profile(String authId) async {
    final row = await client.from('users').select().eq('auth_id', authId).maybeSingle();
    return row == null ? null : AppUser.fromJson(row);
  }
}
