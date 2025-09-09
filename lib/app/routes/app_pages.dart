import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/login_view.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/register_email_view.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/register_otp_view.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/register_pass_view.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/register_sucess_view.dart';
import '../modules/auth/bindings/auth_binding.dart';
import '../modules/auth/views/auth_view.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';

part 'app_routes.dart';

class AppPages {
  AppPages._();

  static const INITIAL = Routes.AUTH;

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
      name: _Paths.HOME,
      page: () => const HomeView(),
      binding: HomeBinding(),
    ),
  ];
}
