import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive/hive.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/custom_button.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/custom_text_fild.dart';
import 'package:hope_connect_ai_app/app/modules/auth/views/widgets/social_login_button.dart';
import 'package:hope_connect_ai_app/app/routes/app_pages.dart';
import 'package:hope_connect_ai_app/app/utils/validators.dart';

import '../../../core/constants/app_colors.dart';
import '../controllers/auth_controller.dart';



class AuthPageView extends GetView<AuthController> {
  const AuthPageView({super.key});

  @override
  Widget build(BuildContext context) {
    // We use DefaultTabController to manage the state of the tabs
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: Colors.white,
        resizeToAvoidBottomInset: false,
        body: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              children: [
                // Top section (Back button and Logo area)
                _buildHeader(context),

                // Main content area with tab bar and form views
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.only(topLeft: Radius.circular(40), topRight: Radius.circular(40))
                    ),
                    child: SingleChildScrollView(
                      padding: EdgeInsets.symmetric(horizontal: 24.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 32.h),

                          // Title Text
                          Text(
                            'Go Ahead and Log In\nYour Account',
                            style: GoogleFonts.poppins(
                              fontSize: 28.sp,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text,
                            ),
                          ),
                          SizedBox(height: 8.h),

                          // Subtitle
                          Text(
                            'Sign in-up to enjoy the best managing experience',
                            style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w400,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          SizedBox(height: 32.h),

                          // Tab Selector (Login/Register)
                          _buildAuthTabs(),
                          SizedBox(height: 10.h),

                          // Tab View (Contains LoginForm and RegisterForm)
                          SizedBox(
                            height: constraints.maxHeight - 300.h, // Adjusted height for content
                            child: TabBarView(
                              physics: const NeverScrollableScrollPhysics(),
                              children: [
                                _buildLoginForm(),
                                _buildRegisterForm(),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // Helper method to build the header with the back button and logo
  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(top: 40.h, bottom: 20.h),
      alignment: Alignment.center,
      child: Column(
        children: [
          Align(
            alignment: Alignment.topLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 18.0, top: 8),
              child: IconButton(
                icon: Icon(Icons.arrow_back_ios, color: Color(0xFFB35646), size: 20.sp),
                onPressed: () => Get.back(),
              ),
            ),
          ),
          SizedBox(height: 10.h),
          // Placeholder for the Nevada Homeless Alliance Logo
          // Replace with your actual Image.asset('assets/logo.png')
          Container(
            width: 150.w,
            height: 80.h,

            child:  Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 30),

              child: Image.asset("assets/images/home_image.png", fit: BoxFit.contain,),
            ),
          ),
        ],
      ),
    );
  }

  // Custom Tab Selector widget to match the image design
  Widget _buildAuthTabs() {
    return Container(
      height: 56.h,
      decoration: BoxDecoration(
        color: Colors.white, // Light off-white background
        borderRadius: BorderRadius.circular(30.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 5,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 3, vertical: 3), // outer margin for the whole tab bar
        child: TabBar(
          indicatorSize: TabBarIndicatorSize.tab,
          dividerColor: Colors.transparent,
          labelColor: AppColors.text,
          unselectedLabelColor: AppColors.textLite,
          indicatorPadding: EdgeInsets.symmetric(horizontal: 2, vertical: 2), // ✅ adds space around selected tab
          indicator: BoxDecoration(
            color: AppColors.background, // selected tab background
            borderRadius: BorderRadius.circular(30.r),
            boxShadow: [
              BoxShadow(
                color: AppColors.buttonColor.withOpacity(0.2),
                spreadRadius: 0,
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          tabs: [
            Tab(
              child: Text(
                'Login',
                style: GoogleFonts.poppins(fontSize: 16.sp, fontWeight: FontWeight.w600),
              ),
            ),
            Tab(
              child: Text(
                'Register',
                style: GoogleFonts.poppins(fontSize: 16.sp, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      )


    );
  }

  // ----------------------------------------------------------------------
  // LOGIN FORM (Based on your LoginView)
  // ----------------------------------------------------------------------
  Widget _buildLoginForm() {
    return Obx(() => Column(
      children: [
        SizedBox(height: 20.h),
        // TextFields
        Form(
          key: controller.signInKey,
          child: Column(
            children: [
              CustomTextField(
                label: 'E-mail ID', // Matching the image's label style
                hintText: 'Enter your email',
                controller: controller.loginEmailController,
                validator: Validator.email(),
                prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFFB35646),),
              ),
              SizedBox(height: 20.h),
              CustomTextField(
                isPasswordField: true,
                controller: controller.loginPasswordController,
                label: 'Password',
                hintText: '********',
                obscureText: true,
                // validator: Validator.password(),
                prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFFB35646)),
                suffixIcon: const Icon(
                  Icons.visibility_outlined,
                  color: Color(0xFF0B054C),
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: 10.h),

        // Forgot Password and Remember Me
        Padding(
          padding: EdgeInsets.only(right: 12.w),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  // Using Obx to toggle state if needed, assuming controller holds this state
                  Obx(() => Checkbox(
                    value: controller.rememberMe.value,
                    onChanged: (val) => controller.rememberMe.value = val!,
                    activeColor: AppColors.buttonColor,
                  )),
                  Text('Remember me', style: GoogleFonts.poppins(fontSize: 14.sp)),
                ],
              ),
              TextButton(
                onPressed: () {
                  Get.toNamed(Routes.FORGOT_PASS);
                },
                child: Text(
                  'Forgot Password?',
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.w500,
                    fontSize: 14.sp,
                    color: AppColors.buttonColor, // Assuming the red color from image
                  ),
                ),
              ),
            ],
          ),
        ),

        SizedBox(height: 20.h),

        // Login Button
        CustomButton(
          text: 'Login',
          bgColor: AppColors.buttonColor,
          onPressed:(){
            controller.isLoading.value ? null : () => controller.signInWithEmail();

          } ,
        ),

        SizedBox(height: 20.h),

        // OR Divider
        Text('Or login with', style: TextStyle(fontSize: 14.sp, color: Colors.grey.shade600)),

        SizedBox(height: 20.h),

        // Social Login
        SocialLoginButton(
          text: 'Google',
          assetPath: 'assets/icons/google_icon_colored.png',
          onPressed: ()=>controller.isLoading.value ? null : controller.googleLogin,

        ),
        SizedBox(height: 50.h),

        // Loading Overlay (handled via Obx and state management in controller)
        if (controller.isLoading.value)
          const Center(child: CircularProgressIndicator()),
      ],
    ));
  }

  // ----------------------------------------------------------------------
  // REGISTER FORM (Based on your RegisterEmailView)
  // ----------------------------------------------------------------------
  Widget _buildRegisterForm() {
    return Obx(() => Column(
      children: [
        SizedBox(height: 20.h),
        // TextFields
        Form(
          key: controller.regEmailKey,
          child: CustomTextField(
            label: 'Email',
            hintText: 'Enter your email',
            controller: controller.regEmailController,
            validator: Validator.email(),
            prefixIcon: const Icon(Icons.email_outlined, color: Color(0xFFB35646)),
          ),
        ),
        SizedBox(height: 30.h),

        // Register Button
        CustomButton(
          text: 'Next',
          bgColor: AppColors.buttonColor,
          onPressed:()=> controller.isLoading.value ? null : controller.signupEmail(),
        ),

        SizedBox(height: 20.h),

        // OR Divider
        Padding(
          padding: EdgeInsetsGeometry.symmetric(horizontal: 30),
          child: Row(
            children: [
              Expanded(child: Divider()),
              TextButton(
                onPressed: () {
                  /*Get.toNamed(Routes.REGEMAIL);*/
                },
                child: const Text(
                  "Or login with",
                  style: TextStyle(
                    fontSize: 16,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Expanded(child: Divider())
            ],
          ),
        ),

        SizedBox(height: 20.h),

        // Social Login (Simplified to use the same button)
        SocialLoginButton(
          text: 'Google',
          assetPath: 'assets/icons/google_icon_colored.png',
          onPressed: ()=>controller.isLoading.value ? null : controller.googleLogin,

        ),
        SizedBox(height: 50.h),

        // Loading Overlay
        if (controller.isLoading.value)
          const Center(child: CircularProgressIndicator()),
      ],
    ));
  }
}
