import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_constants.dart';
import 'package:hope_connect_ai_app/app/modules/home/models/chat_model_response.dart'
as chat_model;
import 'package:url_launcher/url_launcher.dart';

// Import your controllers
import '../controllers/favorite_controller.dart';
import '../controllers/home_controller.dart';
import '../models/chat_model_response.dart';

class ChatBubbleView extends StatelessWidget {
  final chat_model.ChatMessageModel message;
  final HomeController homeController = Get.find<HomeController>();
  //final FavoritesController favoritesController = Get.find<FavoritesController>();

  ChatBubbleView({super.key, required this.message});

  @override
  Widget build(BuildContext context) {

    return Row(
      mainAxisAlignment: message.isUser
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!message.isUser) ...[
          // 👈 Avatar only for bot
          Container(

            margin: EdgeInsets.only(
              right: 8.w,
              top: 12.h,
            ), // spacing from bubble
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFFF5F4FF),
            ),
            child: Image.asset(
              ImagePath.chatBotIcon,
              width: 40.w,
              height: 40.h,
            ),
          ),
        ],

        Flexible(
          child: Column(
            crossAxisAlignment: message.isUser
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.start,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                margin: EdgeInsets.only(
                  top: 10.h,
                  bottom: 4.h,
                  left: message.isUser ? 50.w : 0,
                  right: message.isUser ? 0 : 20.w,
                ),
                decoration: BoxDecoration(
                  color: message.isUser
                      ? const Color(0xFF0B054C)
                      : const Color(0xFFEDEDED),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(message.isUser ? 18.w : 0),
                    topRight: Radius.circular(18.w),
                    bottomLeft: Radius.circular(18.w),
                    bottomRight: Radius.circular(message.isUser ? 0 : 18.w),
                  ),
                ),
                child: _buildContent(message.content, message.isUser),
              ),

            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContent(
      String content,
      bool isUser,
      ) {

    // Clean the content by removing URLs and location-specific details
    String cleanContent = content;

    // Check if there are any remaining URLs in the clean content
    final urlRegex = RegExp(r'https?://[^\s]+');

    if (urlRegex.hasMatch(cleanContent)) {
      // Handle remaining URLs (non-location URLs)
      List<TextSpan> spans = [];
      int start = 0;

      final matches = urlRegex.allMatches(cleanContent);
      for (final match in matches) {
        if (match.start > start) {
          spans.add(
            TextSpan(
              text: cleanContent.substring(start, match.start),
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: isUser ? Colors.white : const Color(0xFF202325),
              ),
            ),
          );
        }

        final url = cleanContent.substring(match.start, match.end);
        spans.add(
          TextSpan(
            text: url,
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: Colors.blue,
              decoration: TextDecoration.underline,
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () async {
                final uri = Uri.parse(url);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              },
          ),
        );

        start = match.end;
      }

      if (start < cleanContent.length) {
        spans.add(
          TextSpan(
            text: cleanContent.substring(start),
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              fontWeight: FontWeight.w400,
              color: isUser ? Colors.white : const Color(0xFF202325),
            ),
          ),
        );
      }

      return RichText(text: TextSpan(children: spans));
    }

    // Normal clean text without location details
    return Text(
      cleanContent,
      style: GoogleFonts.poppins(
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        color: isUser ? Colors.white : const Color(0xFF202325),
      ),
    );
  }

}