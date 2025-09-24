import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_constants.dart';
import 'package:hope_connect_ai_app/app/modules/home/models/chat_model_response.dart'
    as chat_model;
import 'package:url_launcher/url_launcher.dart';

class ChatBubbleView extends StatelessWidget {
  final chat_model.ChatMessageModel message;

  const ChatBubbleView({super.key, required this.message});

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
            width: 32.w,
            height: 32.h,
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
              width: 12.w,
              height: 12.h,
            ),
          ),
        ],

        // Chat bubble
        Flexible(
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            margin: EdgeInsets.only(
              top: 10.h,
              bottom: 10.h,
              left: message.isUser ? 50.w : 0,
              right: message.isUser ? 0 : 50.w,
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
            child: _buildContent(message.content, message.type, message.isUser),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(
    String content,
    chat_model.MessageType type,
    bool isUser,
  ) {
    final urlRegex = RegExp(r'https?://[^\s]+');

    if (type == chat_model.MessageType.map || urlRegex.hasMatch(content)) {
      // Split text and links
      List<TextSpan> spans = [];
      int start = 0;

      final matches = urlRegex.allMatches(content);
      for (final match in matches) {
        if (match.start > start) {
          spans.add(
            TextSpan(
              text: content.substring(start, match.start),
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: isUser ? Colors.white : const Color(0xFF202325),
              ),
            ),
          );
        }

        final url = content.substring(match.start, match.end);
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

      if (start < content.length) {
        spans.add(
          TextSpan(
            text: content.substring(start),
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

    // Normal text
    return Text(
      content,
      style: GoogleFonts.poppins(
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        color: isUser ? Colors.white : const Color(0xFF202325),
      ),
    );
  }
}
