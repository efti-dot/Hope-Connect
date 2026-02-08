// lib/app/modules/home/views/chat_page_view.dart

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

class ChatPageView extends GetView<HomeController> {
  const ChatPageView({super.key});


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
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
                  Row(
                    children: [
                      Expanded(
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 48.sp,
                              height: 48.sp,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                              ),
                              child: Image.asset(
                                ImagePath.chatBotIcon,
                                width: 48.sp,
                                height: 48.sp,
                              ),
                            ),
                            SizedBox(width: 12.w),
                            // Title and active status
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'ChatConnect',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                    height: 1.6,
                                    letterSpacing: 0,
                                    color: const Color(0xFF202325),
                                  ),
                                ),
                                Row(
                                  children: [
                                    Container(
                                      width: 8.sp,
                                      height: 8.sp,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFF7DDE86),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    SizedBox(width: 4.w),
                                    Text(
                                      'Always active',
                                      style: GoogleFonts.poppins(
                                        fontSize: 13.sp,
                                        fontWeight: FontWeight.w400,
                                        letterSpacing: 0,
                                        color: const Color(0xFF72777A),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: ()=>Get.toNamed(Routes.CHATHISTORY),
                        child: Image.asset(
                          'assets/icons/chat_history.png',
                          width: 32.sp,
                          height: 32.sp,
                        ),
                      )
                    ],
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
                      /*WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (controller.chatMessages.isNotEmpty) {
                          // Scroll to the bottom of the list
                          controller.scrollController.jumpTo(controller.scrollController.position.maxScrollExtent);
                        }
                      });*/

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
                      hideKeyboard(context);
                      controller.sendMessage();
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
  void hideKeyboard(BuildContext context) {
    FocusScope.of(context).unfocus();
  }

}
