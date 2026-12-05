import 'package:get/get.dart';

class AppTransitions {
  AppTransitions._();
  static const Transition push = Transition.cupertino; // Instagram pushes like iOS
  static const Transition modal = Transition.downToUp;
  static const Transition fade = Transition.fadeIn;
  static const Duration duration = Duration(milliseconds: 280);
}
