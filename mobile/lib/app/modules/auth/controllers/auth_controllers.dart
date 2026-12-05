import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../../../utils/app_feedback.dart';
import '../../../data/repositories/repositories.dart';
import '../../../data/services/session_service.dart';
import '../../../routes/app_routes.dart';
import '../../../../utils/app_nav.dart';

final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Decides the first screen once Supabase has restored any saved session.
class SplashController extends GetxController {
  final SessionService session;
  SplashController({required this.session});

  @override
  void onReady() {
    super.onReady();
    _route();
  }

  Future<void> _route() async {
    await Future<void>.delayed(const Duration(milliseconds: 500));
    if (session.isSignedIn) {
      try {
        final profile = await session.loadProfile();
        if (profile != null) {
          Get.offAllNamed(AppRoutes.shell);
          return;
        }
      } catch (_) {
        // fall through to login
      }
    }
    Get.offAllNamed(AppRoutes.login);
  }
}

class LoginController extends GetxController {
  final AuthRepository auth;
  final SessionService session;
  LoginController({required this.auth, required this.session});

  final email = TextEditingController();
  final password = TextEditingController();
  final obscure = true.obs;
  final loading = false.obs;
  final canSubmit = false.obs;

  @override
  void onInit() {
    super.onInit();
    email.addListener(_validate);
    password.addListener(_validate);
  }

  void _validate() => canSubmit.value = _email.hasMatch(email.text.trim()) && password.text.length >= 6;

  Future<void> submit() async {
    if (!canSubmit.value || loading.value) return;
    loading.value = true;
    try {
      await auth.signIn(email.text, password.text);
      final profile = await session.loadProfile();
      if (profile == null) throw 'Your profile could not be loaded. Please try again.';
      Get.offAllNamed(AppRoutes.shell);
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      loading.value = false;
    }
  }

  @override
  void onClose() {
    email.dispose();
    password.dispose();
    super.onClose();
  }
}

class SignupController extends GetxController {
  final AuthRepository auth;
  final SessionService session;
  SignupController({required this.auth, required this.session});

  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final obscure = true.obs;
  final loading = false.obs;
  final canSubmit = false.obs;

  @override
  void onInit() {
    super.onInit();
    for (final c in [name, email, password]) {
      c.addListener(_validate);
    }
  }

  void _validate() =>
      canSubmit.value = name.text.trim().length >= 2 && _email.hasMatch(email.text.trim()) && password.text.length >= 8;

  Future<void> submit() async {
    if (!canSubmit.value || loading.value) return;
    loading.value = true;
    try {
      final hasSession = await auth.signUp(name: name.text, email: email.text, password: password.text);
      if (hasSession && await session.loadProfile() != null) {
        Get.offAllNamed(AppRoutes.shell);
        return;
      }
      AppNav.back();
      AppFeedback.success('Account created. Check your e-mail to confirm it, then log in.');
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      loading.value = false;
    }
  }

  @override
  void onClose() {
    name.dispose();
    email.dispose();
    password.dispose();
    super.onClose();
  }
}

class ForgotPasswordController extends GetxController {
  final AuthRepository auth;
  ForgotPasswordController({required this.auth});

  final email = TextEditingController();
  final loading = false.obs;
  final sent = false.obs;
  final canSubmit = false.obs;

  @override
  void onInit() {
    super.onInit();
    email.addListener(() => canSubmit.value = _email.hasMatch(email.text.trim()));
  }

  Future<void> submit() async {
    if (!canSubmit.value || loading.value) return;
    loading.value = true;
    try {
      await auth.sendPasswordReset(email.text);
      sent.value = true; // same answer whether or not the e-mail exists
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      loading.value = false;
    }
  }

  @override
  void onClose() {
    email.dispose();
    super.onClose();
  }
}
