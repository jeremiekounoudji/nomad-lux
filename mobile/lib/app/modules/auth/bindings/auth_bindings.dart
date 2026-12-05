import 'package:get/get.dart';
import '../controllers/auth_controllers.dart';

class SplashBinding extends Bindings {
  // Eager on purpose: SplashView never reads `controller`, so a lazyPut would never
  // instantiate it and onReady() (which routes away from the splash) would never run.
  @override
  void dependencies() {
    Get.put(SplashController(session: Get.find()));
  }
}

class LoginBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => LoginController(auth: Get.find(), session: Get.find()));
}

class SignupBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => SignupController(auth: Get.find(), session: Get.find()));
}

class ForgotPasswordBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => ForgotPasswordController(auth: Get.find()));
}
