import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/app_dimens.dart';
import '../../../../utils/app_text_styles.dart';
import '../../../widgets/state_views.dart';
import '../controllers/auth_controllers.dart';

/// Instagram-style launch screen: wordmark centered, maker at the bottom.
class SplashView extends GetView<SplashController> {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const Expanded(child: Center(child: Wordmark(size: 54))),
            Text('from', style: AppTextStyles.caption),
            const SizedBox(height: AppSpace.s1),
            Text('Merryck Studio', style: AppTextStyles.bodyBold),
            const SizedBox(height: AppSpace.s6),
          ],
        ),
      ),
    );
  }
}
