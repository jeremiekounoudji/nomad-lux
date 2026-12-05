import 'package:get/get.dart';
import '../controllers/property_controller.dart';

class PropertyBinding extends Bindings {
  @override
  void dependencies() {
    final id = Get.arguments as String;
    Get.lazyPut(
      () => PropertyController(id: id, properties: Get.find(), bookings: Get.find(), session: Get.find()),
      tag: id,
    );
  }
}
