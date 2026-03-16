import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_strings.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/api_class.dart';
import '../../../routes/app_pages.dart';
import '../../notification/views/widgets/event_card.dart';
import '../controllers/home_controller.dart';

class FeatureModel {
  String icon;
  String title;

  FeatureModel(this.icon, this.title);
}

class MainHomeView extends GetView<HomeController> {
  MainHomeView({super.key});

  final List<FeatureModel> features = [
    FeatureModel('assets/icons/food.png', 'Searching for Food'),
    FeatureModel('assets/icons/shelther.png', 'Looking for Shelter'),
    FeatureModel('assets/icons/medical.png', 'Getting Medical help'),
    FeatureModel('assets/icons/Support.png', 'Need any Support'),
    FeatureModel('assets/icons/home-heart-fill.png', 'Getting Medical relief'),
  ];

  Future<void> _sendEmail(String? email) async {
    if (email == null || email.isEmpty) {
      Get.snackbar("Unavailable", "No email address found for this location");
      return;
    }

    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: email,
      // Optional: add default subject/body
      // queryParameters: {
      //   'subject': 'Hello',
      //   'body': 'I wanted to contact you regarding...'
      // },
    );

    try {
      // Directly try to launch without canLaunchUrl
      await launchUrl(emailUri, mode: LaunchMode.externalApplication);
    } catch (e) {
      // Fallback dialog if launching fails
      Get.defaultDialog(
        title: "Email Client Unavailable",
        middleText: "No email client found on this device.\nYou can copy this email address:\n\n$email",
        textConfirm: "Copy",
        onConfirm: () {
          Clipboard.setData(ClipboardData(text: email));
          Get.back();
          Get.snackbar("Copied", "Email address copied to clipboard");
        },
        textCancel: "Close",
      );
    }
  }
  Future<void> _makePhoneCall(String? phoneNumber) async {
    if (phoneNumber == null || phoneNumber.isEmpty) {
      Get.snackbar("Unavailable", "No phone number found for this location");
      return;
    }

    final cleanedNumber = phoneNumber.replaceAll(RegExp(r'[^0-9+]'), '');
    final Uri uri = Uri(scheme: 'tel', path: cleanedNumber);

    if (await canLaunchUrl(uri)) {
      try {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } catch (_) {
        Get.snackbar("Error", "Could not launch dialer");
      }
    } else {
      // Emulator fallback
      Get.defaultDialog(
        title: "Call Simulation",
        middleText: "Dialer not available.\nWould call: $cleanedNumber",
        textConfirm: "OK",
        onConfirm: () => Get.back(),
      );
    }
  }

  Future<void> _openWebsite(BuildContext context, String url) async {
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('URL is unavailable')),
      );
      return;
    }

    final Uri uri = Uri.tryParse(url) ?? Uri();
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Cannot open the link on this device')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to open link: ${e.toString()}')),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    if (controller.isLoading.value) {
      return const Center(child: CircularProgressIndicator());
    }
    else{
      return Obx(() {
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildTopSection(controller),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    SizedBox(height: 20.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: ()async{

                            },
                            child: Text(
                              'We are here to help',
                              style: GoogleFonts.poppins(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF0C0722),
                              ),
                            ),
                          ),
                          SizedBox(height: 12.h),
                          SizedBox(
                            height: 160.h,
                            width: double.infinity,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: features.length,
                              itemBuilder: (context, index) {
                                return Container(
                                  margin: EdgeInsets.only(right: 10.w),
                                  width: 120.w,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12.w,
                                    vertical: 16.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14.r),
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(color: const Color(0xFFD9D9D9)),
                                        ),
                                        padding: EdgeInsets.all(3.sp),
                                        height: 45.sp,
                                        width: 45.sp,
                                        child: Image.asset(features[index].icon),
                                      ),
                                      const Spacer(),
                                      Flexible(
                                        child: Text(
                                          features[index].title,
                                          style: GoogleFonts.notoSans(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 13.sp,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          SizedBox(height: 10.h),

                          Text(
                            'Alerts',
                            style: GoogleFonts.poppins(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0C0722),
                            ),
                          ),

                          SizedBox(height: 12.h),

                          WeatherAlertCard(),
                          SizedBox(height: 10.h),
                          Text(
                            'Need Emergency help?',
                            style: GoogleFonts.poppins(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.w600,
                              color: const Color(0xFF0C0722),
                            ),
                          ),
                          SizedBox(height: 10.h),
                          InkWell(
                            onTap: ()=>_makePhoneCall(AppStrings.emergencyPhoneNo),
                            child: buildCard(
                              'assets/icons/all-time.png',
                              '24/7 Hotline',
                              'Reach out anytime for support',
                            ),
                          ),
                          SizedBox(height: 10.h),
                          InkWell(
                            onTap: ()=>_openWebsite(context, 'https://helphopehome.org/get-help/'),
                            child: buildCard(
                              'assets/icons/phone-fill.png',
                              'Get Help Online',
                              'Open help page in browser',
                            ),
                          ),
                          SizedBox(height: 20.h),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

          ],
        );
      },);
    }

  }

  Container buildCard(String icon, String title, String detail) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: 110.h),
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(icon, width: 24.sp, height: 24.sp),
          SizedBox(height: 8.h),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 17.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 6.h),
          Text(
            detail,
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildTopSection(HomeController controller) {
    print('profile pic: ${ApiService.baseUrl}${controller.userProfileResponse.value?.profilePicture}');
    return Container(
      height: 195.h,
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20.r),
          bottomRight: Radius.circular(20.r),
        ),
        image: DecorationImage(
          image: AssetImage('assets/images/status_bar.png',),fit: BoxFit.fill
        ),
      ),

      child: SafeArea(
        child: Column(
          children: [
            SizedBox(height: 10.h),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Welcome Back,',
                        style: GoogleFonts.poppins(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        controller.userProfileResponse.value?.name??'',
                        style: GoogleFonts.poppins(
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
      InkWell(
        onTap: () => Get.toNamed(Routes.PROFILEVIEW),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            CircleAvatar(
              radius: 35,
              backgroundColor: Colors.grey[300],
              backgroundImage: controller.userProfileResponse.value?.profilePicture != null
                  ? NetworkImage('${ApiService.baseUrl}${controller.userProfileResponse.value?.profilePicture}')
                  : const AssetImage('assets/images/profile_pic.png') as ImageProvider,
            ),

            Positioned(
              bottom: -2,
              right: -2,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.edit,
                  size: 16,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),

      ],
            ),
            Spacer(),
            Text(
              '''“Connections are here whenever you need”''',
              style: GoogleFonts.pompiere(
                fontWeight: FontWeight.w400,
                fontSize: 25.sp,
                color: Colors.white,
              ),
            ),
            SizedBox(height: 20.h),
          ],
        ),
      ),
    );
  }
}

class WeatherAlertCard extends StatelessWidget {
  const WeatherAlertCard({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController controller = Get.find<HomeController>();

    return Obx(() {
      final latest = controller.latestAlert;

      if (latest == null) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Text(
            '\tNo alerts for the day.',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: Colors.grey[600],
            ),
          ),
        );
      }

      return AlertCard(
        notification: latest,
        time: controller.latestAlertTimeAgo,
      );
    });
  }
}
