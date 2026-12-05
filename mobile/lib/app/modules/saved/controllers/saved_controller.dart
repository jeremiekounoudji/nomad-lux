import 'package:get/get.dart';
import '../../../../utils/app_feedback.dart';
import '../../../data/models/property.dart';
import '../../../data/repositories/repositories.dart';
import '../../../data/services/session_service.dart';
import '../../../routes/app_routes.dart';

class SavedController extends GetxController {
  final PropertyRepository properties;
  final SessionService session;
  SavedController({required this.properties, required this.session});

  final items = <Property>[].obs;
  final loading = true.obs;
  final error = RxnString();

  /// Hides stays unliked elsewhere while this screen is open.
  List<Property> get visible => items.where((p) => session.likedIds.contains(p.id)).toList();

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    final authId = session.authId;
    if (authId == null) return;
    error.value = null;
    loading.value = true;
    try {
      items.assignAll(await properties.liked(authId));
    } catch (e) {
      error.value = AppFeedback.readable(e);
    } finally {
      loading.value = false;
    }
  }

  void open(Property p) => Get.toNamed(AppRoutes.property, arguments: p.id);
}
