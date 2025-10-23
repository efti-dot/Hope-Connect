import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/modules/edit_profile/views/profile_page.dart';
import 'package:hope_connect_ai_app/app/modules/home/models/location_details_model.dart';
import 'package:hope_connect_ai_app/app/modules/home/views/location_details_page.dart';
import 'package:hope_connect_ai_app/app/modules/home/views/saved_location.dart';

import '../modules/auth/bindings/auth_binding.dart';
import '../modules/auth/views/auth_view.dart';
import '../modules/auth/views/login_reg.dart';
import '../modules/auth/views/login_view.dart';
import '../modules/auth/views/register_email_view.dart';
import '../modules/auth/views/register_otp_view.dart';
import '../modules/auth/views/register_pass_view.dart';
import '../modules/auth/views/register_sucess_view.dart';
import '../modules/edit_profile/bindings/edit_profile_binding.dart';
import '../modules/edit_profile/views/edit_profile_view.dart';
import '../modules/forgot_pass/bindings/forgot_pass_binding.dart';
import '../modules/forgot_pass/views/forgot_pass_reset.dart';
import '../modules/forgot_pass/views/forgot_pass_view.dart';
import '../modules/forgot_pass/views/forot_pass_otp.dart';
import '../modules/forgot_pass/views/sucess.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/chat_history.dart';
import '../modules/home/views/chat_page_view.dart';
import '../modules/home/views/navbar_view.dart';
import '../modules/notification/bindings/notification_binding.dart';
import '../modules/notification/views/notification_view.dart';
import '../modules/onboarding/bindings/onboarding_binding.dart';
import '../modules/onboarding/views/onboarding_view.dart';
import '../modules/splash/bindings/splash_binding.dart';
import '../modules/splash/views/splash_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.NAVBAR;///todo make it splash


  static final routes = [
    //authentication section
    GetPage(
      name: _Paths.AUTH,
      page: () => const AuthView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: _Paths.LOGIN,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: _Paths.REGEMAIL,
      page: () => const RegisterEmailView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: _Paths.REGOTP,
      page: () => const RegisterOtpView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: _Paths.REGPASS,
      page: () => const RegisterPassView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: _Paths.REGSUCESS,
      page: () => const RegisterSucessView(),
      binding: AuthBinding(),
    ),

    GetPage(
      name: _Paths.CHATPAGE,
      page: () => const ChatPageView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.CHATHISTORY,
      page: () => const ChatHistory(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.SAVEDLOCATION,
      page: () => SavedLocation(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.LOCATIONDETAILS,
      page: () => LocationDetailsPage(),
      binding: HomeBinding(),
    ),

    GetPage(
      name: _Paths.ONBOARDING,
      page: () => const OnboardingView(),
      binding: OnboardingBinding(),
    ),
    GetPage(
      name: _Paths.EDIT_PROFILE,
      page: () => const EditProfileView(),
      binding: EditProfileBinding(),
    ),
    GetPage(
      name: _Paths.NOTIFICATION,
      page: () => const NotificationView(),
      binding: NotificationBinding(),
    ),
    GetPage(
      name: _Paths.FORGOT_PASS,
      page: () => const ForgotPassView(),
      binding: ForgotPassBinding(),
    ),

    GetPage(
      name: _Paths.PASSRESET_OTP,
      page: () => const ForgotPassOtpView(),
      binding: ForgotPassBinding(),
    ),
    GetPage(
      name: _Paths.PASSRESET_PASSWORD,
      page: () => const ForgotPassResetView(),
      binding: ForgotPassBinding(),
    ),
    GetPage(
      name: _Paths.PASS_RESET_SUCESS,
      page: () => const ForgotPassSuccess(),
      binding: ForgotPassBinding(),
    ),
    GetPage(
      name: _Paths.SPLASH,
      page: () => const SplashView(),
      binding: SplashBinding(),
    ),GetPage(
      name: _Paths.NAVBAR,
      page: () => const BottomNavigationView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: _Paths.LOGINREG,
      page: () => const AuthPageView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: _Paths.PROFILEVIEW,
      page: () => const ProfileScreen(),
      binding: EditProfileBinding(),
    ),

  ];
}
