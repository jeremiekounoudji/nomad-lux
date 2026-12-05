import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_feedback.dart';
import '../../../../utils/app_nav.dart';
import '../../../data/models/booking.dart';
import '../../../data/models/property.dart';
import '../../../data/repositories/repositories.dart';
import '../../../widgets/celebration.dart';

class BookingSheetController extends GetxController {
  final Property property;
  final String guestId;
  final PropertyRepository properties;
  final BookingRepository bookings;
  BookingSheetController({required this.property, required this.guestId, required this.properties, required this.bookings});

  final range = Rxn<DateTimeRange>();
  final guests = 1.obs;
  final submitting = false.obs;
  final notes = TextEditingController();

  int get nights => range.value == null ? 0 : range.value!.end.difference(range.value!.start).inDays;
  double get base => property.price * nights;
  double get total => nights == 0 ? 0 : base + property.cleaningFee + property.serviceFee;
  bool get canSubmit => nights >= 1 && guests.value >= 1 && !submitting.value;

  void addGuest() {
    if (guests.value < property.maxGuests) guests.value++;
  }

  void removeGuest() {
    if (guests.value > 1) guests.value--;
  }

  Future<void> pickDates() async {
    final context = Get.context;
    if (context == null) return;
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDateRangePicker(
      context: context,
      firstDate: today.add(const Duration(days: 1)),
      lastDate: today.add(const Duration(days: 365)),
      initialDateRange: range.value,
      helpText: 'Select your stay',
      saveText: 'Done',
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: Theme.of(ctx).colorScheme.copyWith(primary: AppColors.textPrimary, onPrimary: AppColors.white),
        ),
        child: child ?? const SizedBox.shrink(),
      ),
    );
    if (picked != null && picked.end.isAfter(picked.start)) range.value = picked;
  }

  Future<void> submit() async {
    final r = range.value;
    if (r == null || !canSubmit) return;
    submitting.value = true;
    try {
      // Check-in 15:00, check-out 11:00, same defaults as the web app.
      final checkIn = DateTime(r.start.year, r.start.month, r.start.day, 15);
      final checkOut = DateTime(r.end.year, r.end.month, r.end.day, 11);
      final free = await properties.isAvailable(property.id, checkIn, checkOut);
      if (!free) throw 'These dates are no longer available. Please pick other dates.';
      await bookings.create(
        guestId,
        BookingDraft(
          propertyId: property.id,
          hostId: property.hostId,
          checkIn: r.start,
          checkOut: r.end,
          guests: guests.value,
          total: total,
          cleaningFee: property.cleaningFee,
          serviceFee: property.serviceFee,
          currency: property.currency,
          specialRequests: notes.text.trim().isEmpty ? null : notes.text.trim(),
        ),
      );
      AppNav.back(); // close the sheet first, then celebrate
      await Celebration.show(title: 'Request sent!', subtitle: "You'll be notified when the host responds. Track it in Trips.");
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      if (!isClosed) submitting.value = false;
    }
  }

  @override
  void onClose() {
    notes.dispose();
    super.onClose();
  }
}
