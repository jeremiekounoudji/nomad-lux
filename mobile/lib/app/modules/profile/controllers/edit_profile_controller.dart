import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../utils/app_feedback.dart';
import '../../../../utils/app_nav.dart';
import '../../../data/models/app_user.dart';
import '../../../data/repositories/repositories.dart';
import '../../../data/services/session_service.dart';

class EditProfileController extends GetxController {
  final ProfileRepository profiles;
  final SessionService session;
  EditProfileController({required this.profiles, required this.session});

  final name = TextEditingController();
  final username = TextEditingController();
  final bio = TextEditingController();
  final phone = TextEditingController();
  final location = TextEditingController();
  final saving = false.obs;
  final uploading = false.obs;
  final _picker = ImagePicker();

  AppUser? get user => session.user.value;

  @override
  void onInit() {
    super.onInit();
    final u = user;
    if (u == null) return;
    name.text = u.displayName;
    username.text = u.username ?? '';
    bio.text = u.bio ?? '';
    phone.text = u.phone ?? '';
    location.text = u.location ?? '';
  }

  @override
  void onClose() {
    for (final c in [name, username, bio, phone, location]) {
      c.dispose();
    }
    super.onClose();
  }

  Future<void> changePhoto() async {
    final u = user;
    final authId = session.authId;
    if (u == null || authId == null || uploading.value) return;
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 800, imageQuality: 85);
      if (file == null) return;
      uploading.value = true;
      final ext = file.name.contains('.') ? file.name.split('.').last : 'jpg';
      final url = await profiles.uploadAvatar(u.id, authId, await file.readAsBytes(), ext);
      session.setUser(u.copyWith(avatarUrl: url));
      AppFeedback.success('Profile photo updated.');
    } catch (e) {
      AppFeedback.error(e, fallback: "Couldn't update your photo.");
    } finally {
      uploading.value = false;
    }
  }

  Future<void> save() async {
    final u = user;
    if (u == null || saving.value) return;
    final display = name.text.trim();
    final handle = username.text.trim();
    if (display.length < 2) return AppFeedback.error('Please enter your name.');
    if (handle.isNotEmpty && !RegExp(r'^[a-zA-Z0-9._]{3,30}$').hasMatch(handle)) {
      return AppFeedback.error('Usernames use 3-30 letters, numbers, periods and underscores.');
    }
    saving.value = true;
    try {
      final updated = await profiles.update(
        u.id,
        ProfileUpdate(
          displayName: display,
          username: handle,
          bio: bio.text.trim(),
          phone: phone.text.trim(),
          location: location.text.trim(),
        ),
      );
      session.setUser(updated);
      AppNav.back();
      AppFeedback.success('Profile saved.');
    } catch (e) {
      final msg = e.toString().contains('duplicate') ? 'That username is taken.' : e;
      AppFeedback.error(msg);
    } finally {
      if (!isClosed) saving.value = false;
    }
  }
}
