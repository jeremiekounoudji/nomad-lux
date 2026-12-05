import 'package:get/get.dart';
import '../controllers/edit_profile_controller.dart';

/// The profile tab controller is registered by ShellBinding; this binds the edit screen.
class EditProfileBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => EditProfileController(profiles: Get.find(), session: Get.find()));
}
