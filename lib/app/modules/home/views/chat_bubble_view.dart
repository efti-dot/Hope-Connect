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
  final FavoritesController favoritesController = Get.find<FavoritesController>();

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
                child: _buildContent(message.content, message.type, message.isUser),
              ),

              // Show location cards instead of raw data in content
              if (!message.isUser && message.extractedLocations != null && message.extractedLocations!.isNotEmpty)
                ...message.extractedLocations!.map((location) =>
                    _buildLocationCard(location)
                ).toList(),
            ],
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

    // Clean the content by removing URLs and location-specific details
    String cleanContent = _getCleanContent(content);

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

  // Method to clean content by removing location details and URLs
  String _getCleanContent(String content) {
    String cleanContent = content;

    // Remove Google Maps URLs
    cleanContent = cleanContent.replaceAll(
        RegExp(r'https://www\.google\.com/maps/search/\?[^\s]+'),
        ''
    );

    // Remove empty lines and extra whitespace
    cleanContent = cleanContent
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .map((line) => line.trim())
        .join('\n');

    // If the content has location data, provide a cleaner summary
    if (message.extractedLocations != null && message.extractedLocations!.isNotEmpty) {
      final locations = message.extractedLocations!;

      // Extract the intro text (before the numbered list)
      final lines = content.split('\n');
      List<String> introLines = [];

      for (String line in lines) {
        if (RegExp(r'^\d+\.').hasMatch(line.trim())) {
          break; // Stop when we hit the numbered list
        }
        if (line.trim().isNotEmpty && !line.contains('https://')) {
          introLines.add(line.trim());
        }
      }

      String intro = introLines.join(' ').trim();

      // If we have intro text, use it. Otherwise, create a summary
      if (intro.isNotEmpty) {
        return intro;
      } else {
        // Create a summary
        String summary = "I found ${locations.length} location${locations.length > 1 ? 's' : ''} near you";
        if (locations.isNotEmpty) {
          final categories = locations.map((l) => l.category).toSet().toList();
          if (categories.length == 1) {
            summary += " for ${categories.first}";
          }
        }
        summary += ". Check the details below:";
        return summary;
      }
    }

    return cleanContent;
  }

  Widget _buildLocationCard(LocationInfo location) {
    final box = GetStorage();

    // Read inside build → always fresh
    final token = box.read('access');
    final firstTime = box.read('isFirstTime');

    final loggedIn = token != null;
    final isFirstTime = firstTime == null || firstTime == "true";
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      margin: EdgeInsets.only(
        top: 10.h,
        bottom: 4.h, // Reduced bottom margin for location cards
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _getCategoryIcon(location.category),
              SizedBox(width: 12),

              Expanded(
                child: Text(
                  location.name,
                  style: GoogleFonts.poppins(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF202325),
                  ),
                ),
              ),
            ],
          ),

          SizedBox(height: 6.h),

          // Address
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.location_on,
                size: 14.w,
                color: const Color(0xFF666666),
              ),
              SizedBox(width: 4.w),
              Expanded(
                child: Text(
                  location.address,
                  style: GoogleFonts.poppins(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                    color: const Color(0xFF666666),
                  ),
                ),
              ),
            ],
          ),



          SizedBox(height: 12.h),

          // Action buttons
          Row(
            children: [
              // Directions button
              Expanded(
                child: GestureDetector(
                  onTap: () => _launchMaps(location.googleMapsUrl),
                  child: Container(
                    height: 32.h,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0B054C),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.directions,
                          size: 14.w,
                          color: Colors.white,
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          'Directions',
                          style: GoogleFonts.poppins(
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              SizedBox(width: 8.w),

              if (loggedIn && isFirstTime)
              Expanded(
                child: Obx(() {
                  final isFavorite = favoritesController.isFavorite(location.name);
                  return GestureDetector(
                    onTap: () => _handleFavoriteToggle(location, isFavorite),
                    child: Container(
                      height: 32.h,
                      decoration: BoxDecoration(
                        color: isFavorite ? const Color(0xFF4CAF50) : Colors.white,
                        border: Border.all(
                          color: isFavorite ? const Color(0xFF4CAF50) : const Color(0xFF0B054C),
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            size: 14.w,
                            color: isFavorite ? Colors.white : const Color(0xFF0B054C),
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            isFavorite ? 'Saved' : 'Save',
                            style: GoogleFonts.poppins(
                              fontSize: 11.sp,
                              fontWeight: FontWeight.w500,
                              color: isFavorite ? Colors.white : const Color(0xFF0B054C),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),


        ],
      ),
    );
  }

  Widget _getCategoryIcon(String category) {
    IconData icon;
    Color color;

    switch (category.toLowerCase()) {
      case 'shelter':
        icon = Icons.home_outlined;
        color = const Color(0xFF4CAF50);
        break;
      case 'food':
        icon = Icons.restaurant_outlined;
        color = const Color(0xFFF57C00);
        break;
      case 'medical':
        icon = Icons.local_hospital_outlined;
        color = const Color(0xFFE53935);
        break;
      default:
        icon = Icons.place_outlined;
        color = const Color(0xFF0B054C);
    }

    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Icon(
        icon,
        color: color,
        size: 16.w,
      ),
    );
  }

  void _launchMaps(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  void _launchPhone(String phone) async {
    // Remove any non-numeric characters except + and -
    String cleanPhone = phone.replaceAll(RegExp(r'[^\d+\-\(\)\s]'), '');
    final uri = Uri.parse('tel:$cleanPhone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _handleFavoriteToggle(LocationInfo location, bool isFavorite) {
    if (isFavorite) {
      // Find and remove from favorites
      final favorite = favoritesController.favorites.firstWhere(
            (fav) => fav.name.toLowerCase() == location.name.toLowerCase(),
      );
      favoritesController.removeFromFavorites(favorite.id);
    } else {
      // Add to favorites
      favoritesController.addToFavorites(location);
    }
  }
}