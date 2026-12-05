import 'package:get/get.dart';
import '../../explore/controllers/explore_controller.dart';
import '../../home/controllers/home_controller.dart';
import '../../profile/controllers/profile_controller.dart';
import '../../trips/controllers/trips_controller.dart';
import '../controllers/shell_controller.dart';

/// The shell owns its tab controllers: they are created with the route and
/// removed with it (no permanent/fenix controllers leaking after logout).
class ShellBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut(() => ShellController());
    Get.lazyPut(() => HomeController(properties: Get.find(), session: Get.find(), shell: Get.find()));
    Get.lazyPut(() => ExploreController(properties: Get.find(), shell: Get.find()));
    Get.lazyPut(() => TripsController(bookings: Get.find(), session: Get.find(), shell: Get.find()));
    Get.lazyPut(() => ProfileController(
          properties: Get.find(),
          profiles: Get.find(),
          session: Get.find(),
          shell: Get.find(),
        ));
  }
}
