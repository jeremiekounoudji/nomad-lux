import 'package:get/get.dart';
import '../../../../utils/app_feedback.dart';
import '../../../../utils/formatters.dart';
import '../../../data/models/misc_models.dart';
import '../../../data/repositories/repositories.dart';
import '../../../data/services/session_service.dart';

class WalletController extends GetxController {
  final WalletRepository wallets;
  final SessionService session;
  WalletController({required this.wallets, required this.session});

  final wallet = const Wallet().obs;
  final loading = true.obs;
  final requesting = false.obs;
  final error = RxnString();

  bool get canRequestPayout {
    final w = wallet.value;
    final notBefore = w.nextPayoutAllowedAt;
    return w.payoutBalance > 0 && !requesting.value && (notBefore == null || notBefore.isBefore(DateTime.now()));
  }

  @override
  void onInit() {
    super.onInit();
    load();
  }

  Future<void> load() async {
    final me = session.me;
    if (me == null) return;
    error.value = null;
    loading.value = true;
    try {
      wallet.value = await wallets.wallet(me.id);
    } catch (e) {
      error.value = AppFeedback.readable(e);
    } finally {
      loading.value = false;
    }
  }

  /// Payout of the full available balance (the server re-checks the amount).
  Future<void> requestPayout() async {
    final w = wallet.value;
    if (!canRequestPayout) return;
    final ok = await AppFeedback.confirm(
      title: 'Request payout?',
      message: 'We will send ${Formatters.money(w.payoutBalance, w.currency)} to your payout account after review.',
      confirmLabel: 'Request',
    );
    if (!ok) return;
    requesting.value = true;
    try {
      await wallets.requestPayout(w.payoutBalance);
      AppFeedback.success('Payout requested. You will be notified when it is processed.');
      await load();
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      requesting.value = false;
    }
  }
}
