import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import '../../../../utils/app_feedback.dart';
import '../../../data/models/property.dart';
import '../../../data/repositories/repositories.dart';
import '../../../routes/app_routes.dart';
import '../../shell/controllers/shell_controller.dart';
import '../../../../utils/app_nav.dart';

class SortOption {
  final String value;
  final String label;
  const SortOption(this.value, this.label);
}

class ExploreController extends GetxController {
  final PropertyRepository properties;
  final ShellController shell;
  ExploreController({required this.properties, required this.shell});

  static const sorts = [
    SortOption('relevance', 'For you'),
    SortOption('newest', 'Newest'),
    SortOption('price_asc', 'Price: low to high'),
    SortOption('price_desc', 'Price: high to low'),
    SortOption('rating_desc', 'Top rated'),
  ];

  final query = TextEditingController();
  final focus = FocusNode();
  final scroll = ScrollController();
  final term = ''.obs;
  final searching = false.obs; // search field focused: show results list instead of the grid
  final sort = 'relevance'.obs;
  final explore = <Property>[].obs;
  final results = <Property>[].obs;
  final loading = true.obs;
  final loadingResults = false.obs;
  final error = RxnString();
  final _workers = <Worker>[];

  @override
  void onInit() {
    super.onInit();
    query.addListener(() => term.value = query.text);
    focus.addListener(() => searching.value = focus.hasFocus || term.value.isNotEmpty);
    _workers
      ..add(debounce<String>(term, _search, time: const Duration(milliseconds: 400)))
      ..add(ever<String>(sort, (_) => load()))
      ..add(ever<ShellTab?>(shell.reselect, (t) {
        if (t == ShellTab.search && scroll.hasClients) scroll.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
      }));
    load();
  }

  @override
  void onClose() {
    for (final w in _workers) {
      w.dispose();
    }
    query.dispose();
    focus.dispose();
    scroll.dispose();
    super.onClose();
  }

  Future<void> load() async {
    error.value = null;
    loading.value = true;
    try {
      explore.assignAll((await properties.feed(pageSize: 30, sortBy: sort.value)).items);
    } catch (e) {
      error.value = AppFeedback.readable(e);
    } finally {
      loading.value = false;
    }
  }

  Future<void> _search(String text) async {
    final city = text.trim();
    if (city.length < 2) {
      results.clear();
      return;
    }
    loadingResults.value = true;
    try {
      results.assignAll((await properties.feed(city: city, pageSize: 30, sortBy: sort.value)).items);
    } catch (e) {
      AppFeedback.error(e);
    } finally {
      loadingResults.value = false;
    }
  }

  void cancelSearch() {
    query.clear();
    results.clear();
    focus.unfocus();
    searching.value = false;
  }

  void setSort(String value) {
    sort.value = value;
    AppNav.back();
    if (term.value.trim().length >= 2) _search(term.value);
  }

  void open(Property p) {
    properties.recordView(p.id);
    Get.toNamed(AppRoutes.property, arguments: p.id);
  }
}
