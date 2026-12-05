import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../data/services/session_service.dart';
import '../../../widgets/avatar.dart';
import '../controllers/shell_controller.dart';

/// Instagram tab bar: 5 icons, no labels, filled when active, profile avatar last.
class IgBottomBar extends GetView<ShellController> {
  const IgBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionService>();
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        border: Border(top: BorderSide(color: AppColors.divider, width: AppSizes.hairline)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: AppSizes.bottomBar,
          child: Obx(() {
            final tab = controller.current.value;
            return Row(children: [
              _Item(
                icon: tab == ShellTab.home ? FontAwesomeIcons.house : FontAwesomeIcons.house,
                bold: tab == ShellTab.home,
                onTap: () => controller.select(ShellTab.home),
              ),
              _Item(icon: FontAwesomeIcons.magnifyingGlass, bold: tab == ShellTab.search, onTap: () => controller.select(ShellTab.search)),
              _Item(icon: FontAwesomeIcons.squarePlus, bold: false, onTap: controller.openCreate),
              _Item(
                icon: tab == ShellTab.trips ? FontAwesomeIcons.solidCalendar : FontAwesomeIcons.calendar,
                bold: tab == ShellTab.trips,
                onTap: () => controller.select(ShellTab.trips),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () => controller.select(ShellTab.profile),
                  behavior: HitTestBehavior.opaque,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(1.5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: tab == ShellTab.profile ? AppColors.textPrimary : Colors.transparent, width: 1.5),
                      ),
                      child: Avatar(url: session.user.value?.avatarUrl, size: 24),
                    ),
                  ),
                ),
              ),
            ]);
          }),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  final FaIconData icon;
  final bool bold;
  final VoidCallback onTap;
  const _Item({required this.icon, required this.bold, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Center(
          child: FaIcon(icon, size: bold ? AppSizes.icon + 1 : AppSizes.icon, color: AppColors.textPrimary),
        ),
      ),
    );
  }
}
