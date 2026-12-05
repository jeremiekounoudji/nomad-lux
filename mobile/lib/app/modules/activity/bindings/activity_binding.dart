import 'package:get/get.dart';
import '../controllers/activity_controller.dart';

class ActivityBinding extends Bindings {
  @override
  void dependencies() => Get.lazyPut(() => ActivityController(notifications: Get.find(), session: Get.find()));
}
