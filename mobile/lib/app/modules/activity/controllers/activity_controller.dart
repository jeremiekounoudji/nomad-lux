import 'package:get/get.dart';
import '../../../../utils/app_feedback.dart';
import '../../../data/models/misc_models.dart';
import '../../../data/repositories/repositories.dart';
import '../../../data/services/session_service.dart';

class ActivityController extends GetxController {
  final NotificationRepository notifications;
  final SessionService session;
  ActivityController({required this.notifications, required this.session});

  final items = <AppNotification>[].obs;
  final loading = true.obs;
  final error = RxnString();

  List<AppNotification> get recent =>
      items.where((n) => n.createdAt != null && DateTime.now().difference(n.createdAt!).inDays < 7).toList();
  List<AppNotification> get earlier =>
      items.where((n) => n.createdAt == null || DateTime.now().difference(n.createdAt!).inDays >= 7).toList();
  bool get hasUnread => items.any((n) => !n.isRead);

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    final me = session.me;
    if (me == null) return;
    error.value = null;
    if (items.isEmpty) loading.value = true;
    try {
      items.assignAll(await notifications.list(me.id));
    } catch (e) {
      error.value = AppFeedback.readable(e);
    } finally {
      loading.value = false;
    }
  }

  Future<void> open(AppNotification n) async {
    if (n.isRead) return;
    final i = items.indexWhere((x) => x.id == n.id);
    if (i >= 0) items[i] = n.markRead();
    try {
      await notifications.markRead(n.id);
    } catch (_) {
      // read state is cosmetic
    }
  }

  Future<void> markAllRead() async {
    final me = session.me;
    if (me == null || !hasUnread) return;
    items.assignAll(items.map((n) => n.markRead()));
    try {
      await notifications.markAllRead(me.id);
    } catch (e) {
      AppFeedback.error(e);
    }
  }
}
