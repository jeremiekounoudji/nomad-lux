import 'package:get/get.dart';
import '../controllers/place_controller.dart';

class PlaceBinding extends Bindings {
  @override
  void dependencies() {
    final city = (Get.arguments as String?) ?? '';
    Get.lazyPut(() => PlaceController(city: city, properties: Get.find()), tag: city);
  }
}

