import 'package:get/get.dart';
import '../../../../utils/app_feedback.dart';
import '../../../data/models/app_user.dart';
import '../../../data/models/property.dart';
import '../../../data/repositories/repositories.dart';
import '../../../data/services/session_service.dart';
import '../../../routes/app_routes.dart';
import '../../shell/controllers/shell_controller.dart';

enum ProfileTab { listings, saved }

class ProfileController extends GetxController {
  final PropertyRepository properties;
  final ProfileRepository profiles;
  final SessionService session;
  final ShellController shell;
  ProfileController({required this.properties, required this.profiles, required this.session, required this.shell});

  final tab = ProfileTab.listings.obs;
  final listings = <Property>[].obs;
  final saved = <Property>[].obs;
  final stats = const ProfileStats().obs;
  final loading = true.obs;
  final loadingSaved = false.obs;
  final error = RxnString();
  final _workers = <Worker>[];
  bool _loadedOnce = false;
  bool _savedLoaded = false;

  AppUser? get user => session.user.value;

  @override
  void onInit() {
    super.onInit();
    _workers
      ..add(ever<ShellTab>(shell.current, (t) {
        if (t == ShellTab.profile && !_loadedOnce) load();
      }))
      ..add(ever<ShellTab?>(shell.reselect, (t) {
        if (t == ShellTab.profile) load();
      }))
      // Likes change elsewhere (feed, detail): refresh the saved grid next time it is shown.
      ..add(ever<Set<String>>(session.likedIds, (_) => _savedLoaded = false));
    if (shell.current.value == ShellTab.profile) load();
  }

  @override
  void onClose() {
    for (final w in _workers) {
      w.dispose();
    }
    super.onClose();
  }

  Future<void> load() async {
    final me = user;
    if (me == null) return;
    _loadedOnce = true;
    error.value = null;
    if (listings.isEmpty) loading.value = true;
    try {
      final results = await Future.wait<Object>([properties.hostListings(me.id), profiles.stats(me)]);
      listings.assignAll(results[0] as List<Property>);
      stats.value = results[1] as ProfileStats;
      if (tab.value == ProfileTab.saved) await _loadSaved(force: true);
    } catch (e) {
      error.value = AppFeedback.readable(e);
    } finally {
      loading.value = false;
    }
  }

  Future<void> setTab(ProfileTab t) async {
    tab.value = t;
    if (t == ProfileTab.saved) await _loadSaved();
  }

  Future<void> _loadSaved({bool force = false}) async {
    final authId = session.authId;
    if (authId == null || (_savedLoaded && !force)) return;
    loadingSaved.value = true;
    try {
      saved.assignAll(await properties.liked(authId));
      _savedLoaded = true;
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      loadingSaved.value = false;
    }
  }

  void open(Property p) => Get.toNamed(AppRoutes.property, arguments: p.id);
  void editProfile() => Get.toNamed(AppRoutes.editProfile);
  void openWallet() => Get.toNamed(AppRoutes.wallet);
  void openActivity() => Get.toNamed(AppRoutes.activity);
  void openSaved() => Get.toNamed(AppRoutes.saved);
  void openCreate() => shell.openCreate();
  void openTrips() => shell.select(ShellTab.trips);

  Future<void> logout() async {
    final ok = await AppFeedback.confirm(title: 'Log out?', message: 'You can log back in any time.', confirmLabel: 'Log out', destructive: true);
    if (!ok) return;
    try {
      await session.signOut();
      Get.offAllNamed(AppRoutes.login);
    } catch (e) {
      AppFeedback.error(e);
    }
  }
}
