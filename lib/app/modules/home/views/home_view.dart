// lib/app/modules/home/views/home_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_constants.dart';
import 'package:hope_connect_ai_app/app/modules/home/controllers/home_controller.dart';
import 'package:hope_connect_ai_app/app/modules/home/views/chat_bubble_view.dart';
import 'package:hope_connect_ai_app/app/modules/home/views/initial_chat_options_view.dart';
import 'package:hope_connect_ai_app/app/modules/home/views/widgets/chat_input_field.dart';
import 'package:hope_connect_ai_app/app/modules/home/views/widgets/custom_drawer.dart';
import 'package:hope_connect_ai_app/app/routes/app_pages.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../core/constants/app_colors.dart';
class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: const CustomDrawer(),
      body: Builder(
        builder: (context) {
          return Padding(
            padding: EdgeInsets.only(
              left: 25.w,
              right: 25.w,
              top: 36.h,
              bottom: 6.h,
            ),
            child: Column(
              children: [
                // Title bar
                SizedBox(
                  height: 44.h,
                  child: Row(
                    children: [
                      // This button will open the drawer
                      InkWell(
                        onTap: () {
                          Scaffold.of(context).openDrawer();
                        },
                        child: Image.asset(ImagePath.dropdownIcon, width: 44.w, height: 44.h,),
                      ),
                      SizedBox(width: 24.w),
                      Container(
                        width: 44.w,
                        height: 44.h,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                        ),
                        child: Image.asset(
                          ImagePath.chatBotIcon,
                          width: 24.w,
                          height: 24.h,
                        ),
                      ),
                      SizedBox(width: 12.w),
                      // Title and active status
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Connect AI',
                            style: GoogleFonts.poppins(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              height: 1.6,
                              letterSpacing: 0,
                              color: const Color(0xFF202325),
                            ),
                          ),
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Color(0xFF7DDE86),
                                  shape: BoxShape.circle,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                'Always active',
                                style: GoogleFonts.poppins(
                                  fontSize: 12.sp,
                                  fontWeight: FontWeight.w400,
                                  letterSpacing: 0,
                                  color: const Color(0xFF72777A),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Spacer(),
                      // Notification and location permission buttons
                      InkWell(
                        onTap: () {
                          Get.toNamed(Routes.NOTIFICATION);
                        },
                        child: Image.asset(
                          ImagePath.bellIcon,
                          width: 30.w,
                          height: 30.h,
                          color: Colors.black,
                        ),
                      ),
                      SizedBox(width: 4.w),
                      InkWell(
                        onTap: () async{
                          fetchUserAddress();
                        },
                        child: Image.asset(
                          ImagePath.locationIcon,
                          width: 30.w,
                          height: 30.h,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),

                // Body section
                Expanded(
                  child: Obx(() {
                    if (controller.chatMessages.isEmpty) {
                      return InitialChatOptionsView(
                        onSelect: controller.handleInitialPrompt,
                      );
                    }
                    return ListView.builder(
                      controller: controller.scrollController,
                      itemCount: controller.chatMessages.length,
                      itemBuilder: (context, index) {
                        final message = controller.chatMessages[index];
                        return ChatBubbleView(message: message);
                      },
                    );
                  }),
                ),

                // Input section
                ChatInputField(
                  controller: controller.textController,
                  onSubmitted: controller.sendMessage,
                ),
              ],
            ),
          );
        }
      ),
    );
  }
  Future<String> fetchUserAddress() async {
    try {
      Position position = await _getCurrentPosition();
      String address = await getAddressFromLatLng(position);

      print("User Address: $address");
      print("Coordinates: ${position.latitude}, ${position.longitude}");
      return address;
      // Now you can send this address or lat/lng to GPT or Google Places API
      // to suggest nearby places
    } catch (e) {
      print("Error: $e");
      return 'no address found';
      // Handle specific errors, such as location service off, permission issues, etc.
    }
  }

  Future<String> getAddressFromLatLng(Position position) async {
    try {
      List<Placemark> placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      );

      if (placemarks.isEmpty) {
        return "Address not found";
      }

      Placemark place = placemarks[0];
      return "${place.street}, ${place.locality}, ${place.administrativeArea}, ${place.country}";
    } catch (e) {
      print("Error fetching address: $e");
      return "Error fetching address";
    }
  }

  Future<Position> _getCurrentPosition() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Check if location services are enabled
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return Future.error('Location services are disabled.');
    }

    // Check permission
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return Future.error('Location permissions are denied');
      }
    }

    if (permission == LocationPermission.deniedForever) {
      return Future.error('Location permissions are permanently denied, cannot request.');
    }

    // Get current position
    return await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
  }

}
