import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../utils/app_feedback.dart';
import '../../../../utils/formatters.dart';
import '../../../data/models/misc_models.dart';
import '../../../data/models/property.dart';
import '../../../data/repositories/repositories.dart';
import '../../../data/services/session_service.dart';
import '../views/booking_sheet.dart';
import 'booking_sheet_controller.dart';
import '../../../../utils/app_nav.dart';

/// Listing detail, tagged by property id so details can stack.
class PropertyController extends GetxController {
  final String id;
  final PropertyRepository properties;
  final BookingRepository bookings;
  final SessionService session;
  PropertyController({required this.id, required this.properties, required this.bookings, required this.session});

  final property = Rxn<Property>();
  final reviews = <Review>[].obs;
  final loading = true.obs;
  final error = RxnString();

  bool get isOwn => property.value != null && property.value!.hostId == session.me?.id;
  bool get liked => session.likedIds.contains(id);

  int get likes {
    final p = property.value;
    if (p == null) return 0;
    if (liked == p.isLiked) return p.likeCount;
    return (p.likeCount + (liked ? 1 : -1)).clamp(0, 1 << 31);
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    error.value = null;
    loading.value = true;
    try {
      final p = await properties.byId(id, authId: session.authId);
      if (p == null) throw 'This listing is no longer available.';
      property.value = p;
      reviews.assignAll(await properties.reviews(id));
    } catch (e) {
      error.value = AppFeedback.readable(e);
    } finally {
      loading.value = false;
    }
  }

  Future<void> toggleLike() async {
    final p = property.value;
    if (p == null) return;
    try {
      await session.toggleLike(p);
    } catch (e) {
      AppFeedback.error(e, fallback: "Couldn't update your likes.");
    }
  }

  void likeFromDoubleTap() {
    if (!liked) toggleLike();
  }

  void share() {
    final p = property.value;
    if (p == null) return;
    SharePlus.instance.share(ShareParams(
      text: '${p.title} · ${p.location.label}\n${Formatters.money(p.price, p.currency)} / night on Nomad Lux',
    ));
  }

  /// The sheet gets its own controller, created here and always deleted when the sheet closes.
  Future<void> openBooking() async {
    final p = property.value;
    if (p == null) return;
    if (isOwn) return AppFeedback.info("You can't book your own listing.");
    final me = session.me;
    if (me == null) return AppFeedback.error('Please log in again.');
    Get.put(BookingSheetController(property: p, guestId: me.id, properties: properties, bookings: bookings), tag: id);
    try {
      await AppNav.sheet<void>(BookingSheet(tagId: id), scrollControlled: true);
    } finally {
      await Get.delete<BookingSheetController>(tag: id);
    }
  }
}
