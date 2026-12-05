import 'package:get/get.dart';
import '../../../../utils/app_feedback.dart';
import '../../../data/models/property.dart';
import '../../../data/repositories/repositories.dart';
import '../../../routes/app_routes.dart';

/// A city "story": Instagram location page (title, count, grid).
class PlaceController extends GetxController {
  final String city;
  final PropertyRepository properties;
  PlaceController({required this.city, required this.properties});

  final items = <Property>[].obs;
  final loading = true.obs;
  final error = RxnString();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    error.value = null;
    loading.value = true;
    try {
      items.assignAll((await properties.feed(city: city, pageSize: 45)).items);
    } catch (e) {
      error.value = AppFeedback.readable(e);
    } finally {
      loading.value = false;
    }
  }

  void open(Property p) => Get.toNamed(AppRoutes.property, arguments: p.id);
}

