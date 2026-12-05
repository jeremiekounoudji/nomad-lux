import 'package:get/get.dart';
import '../../../../utils/app_feedback.dart';
import '../../../data/models/booking.dart';
import '../../../data/repositories/repositories.dart';
import '../../../data/services/session_service.dart';
import '../../../routes/app_routes.dart';
import '../../shell/controllers/shell_controller.dart';
import '../views/payment_sheet.dart';
import '../widgets/reason_dialog.dart';
import 'payment_controller.dart';
import '../../../../utils/app_nav.dart';

enum TripsTab { trips, requests }

class TripsController extends GetxController {
  final BookingRepository bookings;
  final SessionService session;
  final ShellController shell;
  TripsController({required this.bookings, required this.session, required this.shell});

  final tab = TripsTab.trips.obs;
  final trips = <Booking>[].obs;
  final requests = <Booking>[].obs;
  final loading = true.obs;
  final error = RxnString();
  final busyId = RxnString(); // booking being accepted/declined/cancelled
  final _workers = <Worker>[];
  bool _loadedOnce = false;

  @override
  void onInit() {
    super.onInit();
    // Load lazily the first time the tab is opened, then on every reselect.
    _workers
      ..add(ever<ShellTab>(shell.current, (t) {
        if (t == ShellTab.trips && !_loadedOnce) load();
      }))
      ..add(ever<ShellTab?>(shell.reselect, (t) {
        if (t == ShellTab.trips) load();
      }));
    if (shell.current.value == ShellTab.trips) load();
  }

  @override
  void onClose() {
    for (final w in _workers) {
      w.dispose();
    }
    super.onClose();
  }

  int get pendingRequests => requests.where((b) => b.status == BookingStatus.pending).length;

  Future<void> load() async {
    final me = session.me;
    if (me == null) return;
    _loadedOnce = true;
    error.value = null;
    if (trips.isEmpty && requests.isEmpty) loading.value = true;
    try {
      final results = await Future.wait([bookings.trips(me.id), bookings.requests(me.id)]);
      trips.assignAll(results[0]);
      requests.assignAll(results[1]);
    } catch (e) {
      error.value = AppFeedback.readable(e);
    } finally {
      loading.value = false;
    }
  }

  void openListing(Booking b) => Get.toNamed(AppRoutes.property, arguments: b.propertyId);

  Future<void> cancel(Booking b) async {
    final reason = await ReasonDialog.ask(title: 'Cancel this trip?', hint: 'Why are you cancelling?', confirm: 'Cancel trip');
    if (reason == null) return;
    await _run(b.id, () => bookings.cancel(b.id, reason), 'Trip cancelled.');
  }

  Future<void> accept(Booking b) => _run(b.id, () => bookings.accept(b), 'Request accepted. The guest has been notified.');

  Future<void> decline(Booking b) async {
    final reason = await ReasonDialog.ask(title: 'Decline request?', hint: 'Let the guest know why', confirm: 'Decline');
    if (reason == null) return;
    await _run(b.id, () => bookings.reject(b.id, reason), 'Request declined.');
  }

  Future<void> _run(String id, Future<void> Function() action, String done) async {
    if (busyId.value != null) return;
    busyId.value = id;
    try {
      await action();
      AppFeedback.success(done);
      await load();
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      busyId.value = null;
    }
  }

  /// Payment sheet with its own controller, always deleted when the sheet closes.
  Future<void> pay(Booking b) async {
    final tag = 'pay-${b.id}';
    final c = Get.put(PaymentController(booking: b, payments: Get.find()), tag: tag);
    try {
      await AppNav.sheet<void>(PaymentSheet(tagId: tag), scrollControlled: true);
      if (c.paid) await load();
    } finally {
      await Get.delete<PaymentController>(tag: tag);
    }
  }
}
