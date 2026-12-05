import 'dart:async';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../utils/app_feedback.dart';
import '../../../../utils/app_nav.dart';
import '../../../data/models/booking.dart';
import '../../../data/models/misc_models.dart';
import '../../../data/repositories/repositories.dart';
import '../../../widgets/celebration.dart';

enum PayStep { choose, waiting, failed, timeout }

/// Gloswitch payment for one booking. The server starts and verifies the payment;
/// this controller only polls `verify` until the server says it is settled.
class PaymentController extends GetxController {
  final Booking booking;
  final PaymentRepository payments;
  PaymentController({required this.booking, required this.payments});

  static const _pollEvery = Duration(seconds: 4);
  static const _mobileTimeout = Duration(minutes: 2);
  static const _cardTimeout = Duration(minutes: 6);

  final methods = <PaymentMethodOption>[].obs;
  final loadingMethods = true.obs;
  final selected = RxnString();
  final step = PayStep.choose.obs;
  final starting = false.obs;
  final message = RxnString();
  final phone = TextEditingController();
  final phoneText = ''.obs;
  bool paid = false;
  Timer? _poll;
  DateTime? _deadline;

  PaymentMethodOption? get method => methods.firstWhereOrNull((m) => m.code == selected.value);
  bool get canPay {
    final m = method;
    if (m == null || starting.value) return false;
    return m.isCard || phoneText.value.replaceAll(RegExp(r'\D'), '').length >= 8;
  }

  @override
  void onInit() {
    super.onInit();
    phone.addListener(() => phoneText.value = phone.text);
    loadMethods();
  }

  @override
  void onClose() {
    _poll?.cancel();
    phone.dispose();
    super.onClose();
  }

  Future<void> loadMethods() async {
    loadingMethods.value = true;
    message.value = null;
    try {
      methods.assignAll(await payments.methods());
      if (methods.isNotEmpty) selected.value = methods.first.code;
    } catch (e) {
      message.value = AppFeedback.readable(e, fallback: "Couldn't load payment methods.");
    } finally {
      loadingMethods.value = false;
    }
  }

  Future<void> start() async {
    final m = method;
    if (m == null || !canPay) return;
    starting.value = true;
    message.value = null;
    try {
      final res = await payments.start(
        bookingId: booking.id,
        method: m.code,
        phone: m.isCard ? null : phone.text,
        phoneCountry: m.isCard ? null : m.country,
      );
      if (res.alreadyPaid) {
        await _success();
        return;
      }
      if (res.isCard && res.paymentUrl != null) {
        final ok = await launchUrl(Uri.parse(res.paymentUrl!), mode: LaunchMode.externalApplication);
        if (!ok) throw "Couldn't open the card payment page.";
      }
      _startPolling(res.isCard ? _cardTimeout : _mobileTimeout);
    } catch (e) {
      message.value = AppFeedback.readable(e);
      step.value = PayStep.choose;
    } finally {
      if (!isClosed) starting.value = false;
    }
  }

  void _startPolling(Duration timeout) {
    step.value = PayStep.waiting;
    _deadline = DateTime.now().add(timeout);
    _poll?.cancel();
    _poll = Timer.periodic(_pollEvery, (_) => _check());
  }

  bool _checking = false;
  Future<void> _check() async {
    if (_checking || isClosed) return;
    _checking = true;
    try {
      final result = await payments.verify(booking.id);
      if (isClosed) return;
      switch (result) {
        case PaymentResult.completed:
          await _success();
        case PaymentResult.failed:
          _poll?.cancel();
          step.value = PayStep.failed;
        case PaymentResult.mismatch:
          _poll?.cancel();
          step.value = PayStep.failed;
          message.value = 'The amount received does not match this booking. Our team will review it.';
        case PaymentResult.pending:
        case PaymentResult.none:
          if (_deadline != null && DateTime.now().isAfter(_deadline!)) {
            _poll?.cancel();
            step.value = PayStep.timeout;
          }
      }
    } catch (_) {
      // transient: keep polling until the deadline
    } finally {
      _checking = false;
    }
  }

  /// Manual "I've paid, check again" from the timeout screen.
  Future<void> checkAgain() async {
    step.value = PayStep.waiting;
    _deadline = DateTime.now().add(const Duration(seconds: 30));
    _poll?.cancel();
    _poll = Timer.periodic(_pollEvery, (_) => _check());
    await _check();
  }

  void retry() {
    message.value = null;
    step.value = PayStep.choose;
  }

  Future<void> _success() async {
    _poll?.cancel();
    paid = true;
    AppNav.back(); // close the sheet, then celebrate
    await Celebration.show(title: 'Payment complete!', subtitle: 'Your stay at ${booking.propertyTitle} is booked. Pack your bags.');
  }
}
