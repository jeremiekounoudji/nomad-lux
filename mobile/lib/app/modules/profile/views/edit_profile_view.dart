import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/app_colors.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_nav.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../widgets/avatar.dart';
import '../controllers/edit_profile_controller.dart';

/// Instagram "Edit profile": Cancel / Done, photo, then label + field rows.
class EditProfileView extends GetView<EditProfileController> {
  const EditProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 80,
        leading: TextButton(onPressed: AppNav.back, child: Text('Cancel', style: AppTextStyles.body)),
        centerTitle: true,
        title: Text('Edit profile', style: AppTextStyles.screenTitle),
        actions: [
          Obx(() => controller.saving.value
              ? const Padding(
                  padding: EdgeInsets.all(AppSpace.s4),
                  child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                )
              : TextButton(onPressed: controller.save, child: Text('Done', style: AppTextStyles.link))),
        ],
      ),
      body: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          const SizedBox(height: AppSpace.s4),
          Center(
            child: Obx(() => Stack(alignment: Alignment.center, children: [
                  Avatar(url: controller.user?.avatarUrl, size: 90),
                  if (controller.uploading.value)
                    const SizedBox(width: 90, height: 90, child: CircularProgressIndicator(strokeWidth: 2)),
                ])),
          ),
          Center(
            child: TextButton(
              onPressed: controller.changePhoto,
              child: Text('Edit picture', style: AppTextStyles.link),
            ),
          ),
          const Divider(),
          _Field(label: 'Name', controller: controller.name, maxLength: 80),
          _Field(label: 'Username', controller: controller.username, maxLength: 30),
          _Field(label: 'Bio', controller: controller.bio, maxLength: 150, maxLines: 3),
          _Field(label: 'Location', controller: controller.location, maxLength: 80),
          const Divider(),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpace.s4, AppSpace.s4, AppSpace.s4, AppSpace.s1),
            child: Text('Private information', style: AppTextStyles.bodyBold),
          ),
          _Field(label: 'Phone', controller: controller.phone, keyboard: TextInputType.phone, maxLength: 20),
          const SizedBox(height: AppSpace.s8),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final int maxLength;
  final int maxLines;
  final TextInputType? keyboard;
  const _Field({required this.label, required this.controller, required this.maxLength, this.maxLines = 1, this.keyboard});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpace.s4),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        SizedBox(
          width: 96,
          child: Padding(padding: const EdgeInsets.only(top: AppSpace.s3 + 2), child: Text(label, style: AppTextStyles.body)),
        ),
        Expanded(
          child: TextField(
            controller: controller,
            maxLength: maxLength,
            maxLines: maxLines,
            minLines: 1,
            keyboardType: keyboard,
            style: AppTextStyles.body,
            decoration: const InputDecoration(
              filled: false,
              counterText: '',
              contentPadding: EdgeInsets.symmetric(vertical: AppSpace.s3),
              border: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.divider, width: AppSizes.hairline)),
              enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.divider, width: AppSizes.hairline)),
              focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: AppColors.textPrimary, width: 1)),
            ),
          ),
        ),
      ]),
    );
  }
}
