import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../utils/app_feedback.dart';
import '../../../../utils/formatters.dart';
import '../../../data/models/misc_models.dart';
import '../../../data/models/property.dart';
import '../../../data/repositories/repositories.dart';
import '../../../data/services/session_service.dart';
import '../../../routes/app_routes.dart';
import '../../shell/controllers/shell_controller.dart';

class HomeController extends GetxController {
  final PropertyRepository properties;
  final SessionService session;
  final ShellController shell;
  HomeController({required this.properties, required this.session, required this.shell});

  static const _pageSize = 8;

  final places = <PopularPlace>[].obs;
  final posts = <Property>[].obs;
  final loading = true.obs;
  final loadingMore = false.obs;
  final error = RxnString();
  final scroll = ScrollController();
  bool _hasNext = true;
  int _page = 1;
  Worker? _reselectWorker;

  @override
  void onInit() {
    super.onInit();
    _reselectWorker = ever<ShellTab?>(shell.reselect, (tab) {
      if (tab == ShellTab.home && scroll.hasClients) {
        scroll.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }
    });
    refreshFeed();
  }

  @override
  void onClose() {
    _reselectWorker?.dispose();
    scroll.dispose();
    super.onClose();
  }

  Future<void> refreshFeed() async {
    error.value = null;
    if (posts.isEmpty) loading.value = true;
    try {
      final results = await Future.wait([
        properties.popularPlaces(),
        properties.feed(page: 1, pageSize: _pageSize, authId: session.authId),
      ]);
      places.assignAll(results[0] as List<PopularPlace>);
      final page = results[1] as FeedPage<Property>;
      posts.assignAll(page.items);
      _hasNext = page.hasNext;
      _page = 1;
    } catch (e) {
      error.value = AppFeedback.readable(e);
    } finally {
      loading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (!_hasNext || loadingMore.value || loading.value) return;
    loadingMore.value = true;
    try {
      final page = await properties.feed(page: _page + 1, pageSize: _pageSize, authId: session.authId);
      final known = posts.map((p) => p.id).toSet();
      posts.addAll(page.items.where((p) => !known.contains(p.id)));
      _hasNext = page.hasNext;
      _page++;
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      loadingMore.value = false;
    }
  }

  bool get canLoadMore => _hasNext;

  bool isLiked(Property p) => session.likedIds.contains(p.id);

  /// Like count corrected for a like/unlike made in this session.
  int likesOf(Property p) {
    final now = isLiked(p);
    if (now == p.isLiked) return p.likeCount;
    return (p.likeCount + (now ? 1 : -1)).clamp(0, 1 << 31);
  }

  Future<void> toggleLike(Property p) async {
    try {
      await session.toggleLike(p);
    } catch (e) {
      AppFeedback.error(e, fallback: "Couldn't update your likes.");
    }
  }

  /// Double tap only likes (never unlikes), like Instagram.
  void likeFromDoubleTap(Property p) {
    if (!isLiked(p)) toggleLike(p);
  }

  void open(Property p) {
    properties.recordView(p.id);
    Get.toNamed(AppRoutes.property, arguments: p.id);
  }

  void openPlace(PopularPlace place) => Get.toNamed(AppRoutes.place, arguments: place.name);

  void share(Property p) => SharePlus.instance.share(ShareParams(
        text: '${p.title} · ${p.location.label}\n${Formatters.money(p.price, p.currency)} / night on Nomad Lux',
      ));

  void openActivity() => Get.toNamed(AppRoutes.activity);
  void openSaved() => Get.toNamed(AppRoutes.saved);
  void openCreate() => shell.openCreate();
}
