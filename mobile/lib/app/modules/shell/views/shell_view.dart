import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../explore/views/explore_view.dart';
import '../../home/views/home_view.dart';
import '../../profile/views/profile_view.dart';
import '../../trips/views/trips_view.dart';
import '../controllers/shell_controller.dart';
import '../widgets/ig_bottom_bar.dart';

/// Root scaffold. Tabs stay alive in an IndexedStack, like Instagram.
class ShellView extends GetView<ShellController> {
  const ShellView({super.key});

  static const _tabs = <Widget>[HomeView(), ExploreView(), TripsView(), ProfileView()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Obx(() => IndexedStack(index: controller.current.value.index, children: _tabs)),
      bottomNavigationBar: const IgBottomBar(),
    );
  }
}
