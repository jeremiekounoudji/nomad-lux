import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../widgets/state_views.dart';
import '../controllers/explore_controller.dart';
import '../../../../utils/app_nav.dart';

/// Rounded grey search field + filter button / Cancel, like Instagram search.
class ExploreSearchBar extends GetView<ExploreController> {
  const ExploreSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpace.s3, AppSpace.s2, AppSpace.s1, AppSpace.s2),
      child: Row(children: [
        Expanded(
          child: SizedBox(
            height: 38,
            child: TextField(
              controller: controller.query,
              focusNode: controller.focus,
              textInputAction: TextInputAction.search,
              style: AppTextStyles.body,
              decoration: InputDecoration(
                hintText: 'Search a city',
                filled: true,
                fillColor: AppColors.fill,
                contentPadding: EdgeInsets.zero,
                prefixIcon: const SizedBox(
                  width: 40,
                  child: Center(child: FaIcon(FontAwesomeIcons.magnifyingGlass, size: 15, color: AppColors.textSecondary)),
                ),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: BorderSide.none),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: BorderSide.none),
                focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadius.md), borderSide: BorderSide.none),
              ),
            ),
          ),
        ),
        Obx(() => controller.searching.value
            ? TextButton(onPressed: controller.cancelSearch, child: Text('Cancel', style: AppTextStyles.bodyBold))
            : IconButton(
                onPressed: () => AppNav.sheet<void>(const _SortSheet()),
                icon: const FaIcon(FontAwesomeIcons.sliders, size: AppSizes.iconSmall),
              )),
      ]),
    );
  }
}

class _SortSheet extends GetView<ExploreController> {
  const _SortSheet();

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SheetHandle(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpace.s2),
            child: Text('Sort by', style: AppTextStyles.sectionTitle),
          ),
          const Divider(),
          for (final s in ExploreController.sorts)
            Obx(() => ListTile(
                  title: Text(s.label, style: AppTextStyles.body),
                  trailing: controller.sort.value == s.value
                      ? const FaIcon(FontAwesomeIcons.circleCheck, size: 20, color: AppColors.accent)
                      : const FaIcon(FontAwesomeIcons.circle, size: 20, color: AppColors.divider),
                  onTap: () => controller.setSort(s.value),
                )),
          const SizedBox(height: AppSpace.s2),
        ],
      ),
    );
  }
}
