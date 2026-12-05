import 'package:get/get.dart';
import '../../../routes/app_routes.dart';

enum ShellTab { home, search, trips, profile }

class ShellController extends GetxController {
  final current = ShellTab.home.obs;

  /// Instagram behaviour: tapping the active tab again scrolls/refreshes it,
  /// "+" opens the creation flow full screen instead of switching tab.
  final reselect = Rxn<ShellTab>();

  void select(ShellTab tab) {
    if (current.value == tab) {
      reselect.value = tab;
      reselect.refresh();
      return;
    }
    current.value = tab;
  }

  void openCreate() => Get.toNamed(AppRoutes.create);
}
