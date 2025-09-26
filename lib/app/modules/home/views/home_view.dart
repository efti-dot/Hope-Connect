// lib/app/modules/home/views/home_view.dart

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_constants.dart';
import 'package:hope_connect_ai_app/app/modules/home/controllers/home_controller.dart';
import 'package:hope_connect_ai_app/app/modules/home/controllers/keyboard_listener.dart';
import 'package:hope_connect_ai_app/app/modules/home/views/chat_bubble_view.dart';
import 'package:hope_connect_ai_app/app/modules/home/views/initial_chat_options_view.dart';
import 'package:hope_connect_ai_app/app/modules/home/views/widgets/chat_input_field.dart';
import 'package:hope_connect_ai_app/app/modules/home/views/widgets/custom_drawer.dart';
import 'package:hope_connect_ai_app/app/routes/app_pages.dart';

import '../../../core/constants/app_colors.dart';
import '../../auth/controllers/auth_controller.dart';
import '../utils/address_utils.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});


  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        return _showExitDialog(context);
      },
      child: Scaffold(
        backgroundColor: AppColors.background,
        drawer: const CustomDrawer(),
        body: KeyboardVisibilityListener(
          onKeyboardShown: ()=>controller.scrollToBottom(),
          onKeyboardHidden: (){},
          child: Builder(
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
                            onTap: () async {
                              Scaffold.of(context).openDrawer();
                              if (controller.isLoggedIn.value) {
                                await controller.profileResponse();
                              }
                            },
                            child: Image.asset(
                              ImagePath.dropdownIcon,
                              width: 44.w,
                              height: 44.h,
                            ),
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
                            onTap: () async {
                              if (controller.isLoggedIn.value) {
                                Get.toNamed(Routes.NOTIFICATION);
                              } else {
                                AuthSnackbarUtils.showError(
                                  'Create an account to get notifications',
                                );
                              }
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
                            onTap: () async {
                              controller.userAddress = await fetchUserAddress();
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
                        if (controller.isLoading.value) {
                          return const Center(child: CircularProgressIndicator());
                        }

                        if (controller.chatMessages.isEmpty) {
                          return InitialChatOptionsView(
                            onSelect: controller.handleInitialPrompt,
                          );
                        }

                        // Scroll to bottom when new messages are added
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (controller.chatMessages.isNotEmpty) {
                            // Scroll to the bottom of the list
                            controller.scrollController.jumpTo(controller.scrollController.position.maxScrollExtent);
                          }
                        });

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
                      onSubmitted: () {
                        //hideKeyboard(context);
                        controller.sendMessage();
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
  void hideKeyboard(BuildContext context) {
    FocusScope.of(context).unfocus();
  }

  Future<bool> _showExitDialog(BuildContext context) async {
    // Show confirmation dialog to exit the app
    return await showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: Text('Exit App'),
              content: Text('Do you want to exit the app?'),
              actions: [
                TextButton(
                  onPressed: () {
                    // If the user clicks 'Cancel', don't exit the app
                    Navigator.of(context).pop(false);
                  },
                  child: Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    // If the user clicks 'Yes', exit the app
                    Navigator.of(context).pop(true);
                  },
                  child: Text('Yes'),
                ),
              ],
            );
          },
        ) ??
        false; // Default to false if dialog is dismissed
  }
}
