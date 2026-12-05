import 'package:get/get.dart';
import '../../utils/app_transitions.dart';
import '../modules/activity/bindings/activity_binding.dart';
import '../modules/activity/views/activity_view.dart';
import '../modules/auth/bindings/auth_bindings.dart';
import '../modules/auth/views/forgot_password_view.dart';
import '../modules/auth/views/login_view.dart';
import '../modules/auth/views/signup_view.dart';
import '../modules/auth/views/splash_view.dart';
import '../modules/create/bindings/create_binding.dart';
import '../modules/create/views/create_view.dart';
import '../modules/place/bindings/place_binding.dart';
import '../modules/place/views/place_view.dart';
import '../modules/profile/bindings/profile_bindings.dart';
import '../modules/profile/views/edit_profile_view.dart';
import '../modules/property/bindings/property_binding.dart';
import '../modules/property/views/property_view.dart';
import '../modules/saved/bindings/saved_binding.dart';
import '../modules/saved/views/saved_view.dart';
import '../modules/shell/bindings/shell_binding.dart';
import '../modules/shell/views/shell_view.dart';
import '../modules/wallet/bindings/wallet_binding.dart';
import '../modules/wallet/views/wallet_view.dart';
import 'app_routes.dart';

class AppPages {
  AppPages._();

  static final pages = <GetPage<dynamic>>[
    GetPage(name: AppRoutes.splash, page: () => const SplashView(), binding: SplashBinding(), transition: AppTransitions.fade),
    GetPage(name: AppRoutes.login, page: () => const LoginView(), binding: LoginBinding(), transition: AppTransitions.fade),
    GetPage(name: AppRoutes.signup, page: () => const SignupView(), binding: SignupBinding()),
    GetPage(name: AppRoutes.forgotPassword, page: () => const ForgotPasswordView(), binding: ForgotPasswordBinding()),
    GetPage(name: AppRoutes.shell, page: () => const ShellView(), binding: ShellBinding(), transition: AppTransitions.fade),
    // Tagged screens read their argument once, when the route is created.
    GetPage(name: AppRoutes.property, page: () => PropertyView(id: Get.arguments as String), binding: PropertyBinding()),
    GetPage(name: AppRoutes.place, page: () => PlaceView(city: (Get.arguments as String?) ?? ''), binding: PlaceBinding()),
    GetPage(
      name: AppRoutes.create,
      page: () => const CreateView(),
      binding: CreateBinding(),
      transition: AppTransitions.modal,
      fullscreenDialog: true,
    ),
    GetPage(name: AppRoutes.editProfile, page: () => const EditProfileView(), binding: EditProfileBinding(), transition: AppTransitions.modal),
    GetPage(name: AppRoutes.activity, page: () => const ActivityView(), binding: ActivityBinding()),
    GetPage(name: AppRoutes.wallet, page: () => const WalletView(), binding: WalletBinding()),
    GetPage(name: AppRoutes.saved, page: () => const SavedView(), binding: SavedBinding()),
  ];
}
