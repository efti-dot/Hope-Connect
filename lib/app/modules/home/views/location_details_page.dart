import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/modules/home/controllers/home_controller.dart';
import 'package:hope_connect_ai_app/app/modules/home/models/favorite_model.dart';
import 'package:hope_connect_ai_app/app/modules/home/views/widgets/opening_hours_widget.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../../../core/constants/app_strings.dart';
import '../models/location_details_model.dart';

class LocationDetailsPage extends GetView<HomeController> {
  const LocationDetailsPage({super.key});


  void shareLocationDetails(LocationDetailsModel details) {
    if (details == null) return;

    // Prepare the share text
    final buffer = StringBuffer();
    buffer.writeln("Check out this place:");
    if (details.name != null) buffer.writeln("Name: ${details.name}");
    if (details.formattedAddress != null) buffer.writeln("Address: ${details.formattedAddress}");
    if (details.phoneNumber != null) buffer.writeln("Phone: ${details.phoneNumber}");
    if (details.website != null) buffer.writeln("Website: ${details.website}");
    if (details.openNow != null) {
      buffer.writeln("Open Now: ${details.openNow! ? "Yes" : "No"}");
    }
    if (details.weekdayText != null && details.weekdayText!.isNotEmpty) {
      buffer.writeln("Opening Hours:");
      details.weekdayText!.forEach((day) => buffer.writeln("  $day"));
    }
    if (details.placePhoto != null) {
      buffer.writeln("Photo URL: ${details.placePhoto}");
    }

    // Share the text
    Share.share(buffer.toString(), subject: details.name ?? "Location Details");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F3E7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F3E7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
        actions: [
          InkWell(onTap: (){
            (context as Element).markNeedsBuild();

            if(controller.fetchedFavoriteList
                .any((fav) {
                  return fav.placeId == controller.locationDetails.value.placeId;
                })){
            }else{

              controller.addFavorite();
              controller.fetchedFavoriteList.add(FavoriteResponse(placeId: controller.locationDetails.value.placeId));
            }

          }, child: Icon(
            controller.fetchedFavoriteList
                .any((fav) => fav.placeId == controller.locationDetails.value.placeId)
                ? Icons.favorite
                : Icons.favorite_border,
          ),),

            SizedBox(width: 10.w,),
          InkWell(onTap: (){
            final details = controller.locationDetails.value;
            shareLocationDetails(details);

          }, child: Icon(Icons.share)),
          SizedBox(width: 20.w,),
        ],

      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final details = controller.locationDetails.value;

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name and Status
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: details.placePhoto != null && details.placePhoto!.isNotEmpty
                    ? Image.network(
                  details.placePhoto!,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Image.asset(
                    'assets/images/placeholder.png',
                    height: 200,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                )
                    : Image.asset(
                  'assets/images/placeholder.png',
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      details.name ?? "Unknown Location",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (details.openNow != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: details.openNow!
                            ? Colors.green[600]
                            : Colors.red[400],
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        details.openNow! ? "OPEN" : "CLOSED",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  SizedBox(width: 5),
                  Image.asset('assets/icons/alert.png', width: 12, height: 12),
                  const Text(
                    "Need to contact first before visiting",
                    style: TextStyle(color: Colors.black54),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Buttons Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildIconButton(Icons.map, "Map", () {
                    _openMap(
                      controller.locationDetails.value.formattedAddress,
                      controller.locationDetails.value.name,
                    );
                  }),
                  _buildIconButton(Icons.call, "Call", () {
                    _makePhoneCall(
                      controller.locationDetails.value.phoneNumber,
                    );
                    //_makePhoneCall("70279401175");
                  }),
                  _buildIconButton(Icons.link, "Website", () {
                    _openWebsite(controller.locationDetails.value.website);
                  }),
                ],
              ),

              const SizedBox(height: 20),

              // Outline Section
              const SizedBox(height: 8),
              _buildInfoCard([
                _buildSectionTitle("Outline"),
                SizedBox(height: 10),
                _buildRowItem(
                  Icons.location_city,
                  Text(
                    details.formattedAddress ?? "Address not available",
                    style: const TextStyle(fontSize: 13, color: Colors.black87),
                  ),
                ),

                const SizedBox(height: 8),
                Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Divider()),
                const SizedBox(height: 8),

                if (details.weekdayText != null &&
                    details.weekdayText!.isNotEmpty)
                  _buildRowItem(
                    Icons.timer_outlined,
                    OpeningHoursWidget(
                      openNow: details.openNow ?? false,
                      closingTime: extractClosingTime(details.weekdayText ?? [])??'',
                      // You can dynamically compute this later
                      closingIn: extractClosingTime(details.weekdayText ?? []) != null ? getClosingIn(extractClosingTime(details.weekdayText ?? [])??'') : "No schedule",
                      // or compute from current time
                      weekdayText: details.weekdayText ?? [],
                    ),
                  ),
                const SizedBox(height: 8),
                Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Divider()),
                const SizedBox(height: 8),

                _buildRowItem(
                  Icons.next_plan_outlined,
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Next Step ',
                            style: GoogleFonts.notoSans(
                              color: Color(0xFFE74D50),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: 'Call Before Visit',
                            style: GoogleFonts.notoSans(
                              color: Color(0xFF4D5166),
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )

                ),


              ]),
              const SizedBox(height: 20),






              // Contact Section
              _buildInfoCard([
                _buildSectionTitle("Contact Information"),
                const SizedBox(height: 8),
                _buildRowItem(
                  Icons.phone,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        details.phoneNumber ?? "N/A",
                        style:  GoogleFonts.notoSans(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF0C0722), height: 1.1),
                      ),
                      SizedBox(height: 3,),
                      Text(
                        'Need to call before visit',
                        style: GoogleFonts.notoSans(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF4D5166), height: 1.5),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: Divider()),
                const SizedBox(height: 8),

                _buildRowItem(
                  Icons.link,
                  Text(
                    details.website ?? "N/A",
                    style: GoogleFonts.notoSans(fontSize: 14, fontWeight: FontWeight.w500, color: Color(0xFF0C0722)),
                  ),
                ),
              ]),

              const SizedBox(height: 20),
              SizedBox(height: 10.h),
              Text(
                'Need Emergency help?',
                style: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0C0722),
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
                onTap: ()=>_sendEmail(AppStrings.emergencyEmail),
                child: buildCard(
                  'assets/icons/phone-fill.png',
                  'Local outreach team',
                  'Connect with your local agency',
                ),
              ),
              SizedBox(height: 20.h),
            ],
          ),
        );
      }),
    );
  }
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
  String? extractClosingTime(List<String> weekdayText) {
    if (weekdayText.isEmpty) return null;

    final now = DateTime.now();
    final currentWeekday = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ][now.weekday - 1];

    // Find today's schedule line
    final todayLine = weekdayText.firstWhere(
          (text) => text.startsWith(currentWeekday),
      orElse: () => '',
    );

    if (todayLine.isEmpty) return null;

    // Extract time range: "8:00 AM – 5:00 PM"
    final parts = todayLine.split(': ');
    if (parts.length < 2) return null;

    final timeRange = parts[1];
    final times = timeRange.split('–').map((e) => e.trim()).toList();

    if (times.length < 2) return null;

    return times[1]; // return closing time (e.g., "5:00 PM")
  }
  String getClosingIn(String closingTime) {
    final now = DateTime.now();

    // Parse closing time (e.g., "5:00 PM")
    final closing = _parseTimeToDateTime(closingTime, now);

    if (closing.isBefore(now)) {
      return "Closed";
    }

    final diff = closing.difference(now);
    final hours = diff.inHours;
    final minutes = diff.inMinutes % 60;

    if (hours > 0) {
      return "Closing in ${hours}h ${minutes}m";
    } else {
      return "Closing in ${minutes} minutes";
    }
  }
  Container buildCard(String icon, String title, String detail) {
    return Container(
      height: 120.h,
      width: 344.w,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Image.asset(icon, width: 25.sp, height: 25.sp),
          SizedBox(height: 10.h),
          Text(
            title,
            style: GoogleFonts.poppins(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.black,
            ),
          ),
          SizedBox(height: 10.h),
          Text(
            detail,
            style: GoogleFonts.poppins(
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
              color: Colors.black,
            ),
          ),
        ],
      ),
    );
  }
// Helper to parse "5:00 PM" into DateTime today
  DateTime _parseTimeToDateTime(String timeStr, DateTime referenceDate) {
    final regex = RegExp(r'(\d{1,2}):(\d{2})\s*(AM|PM)', caseSensitive: false);
    final match = regex.firstMatch(timeStr);
    if (match == null) return referenceDate;

    int hour = int.parse(match.group(1)!);
    int minute = int.parse(match.group(2)!);
    final period = match.group(3)!.toUpperCase();

    if (period == 'PM' && hour != 12) hour += 12;
    if (period == 'AM' && hour == 12) hour = 0;

    return DateTime(
      referenceDate.year,
      referenceDate.month,
      referenceDate.day,
      hour,
      minute,
    );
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

  Future<void> _openWebsite(String? url) async {
    if (url == null || url.isEmpty) {
      Get.snackbar(
        "Unavailable",
        "No website available for this location",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Ensure the URL is well-formed
    String formattedUrl = url.trim();
    if (!formattedUrl.startsWith('http')) {
      formattedUrl = 'https://$formattedUrl';
    }

    final Uri uri = Uri.parse(formattedUrl);

    try {
      // First try to launch externally (browser)
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
        return;
      }

      // If no external app, try in-app webview fallback
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.inAppWebView);
      } else {
        Get.snackbar(
          "Error",
          "Could not open the website",
          snackPosition: SnackPosition.BOTTOM,
        );
      }
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to launch: $e",
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  Future<void> _openMap(String? address, String? name) async {
    if (address == null || address.isEmpty) {
      Get.snackbar(
        "Unavailable",
        "No address available for this location",
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    final query = Uri.encodeComponent(name ?? address);
    final Uri googleMapsUrl = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$query",
    );

    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar("Error", "Could not open Google Maps");
    }
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    );
  }

  Widget _buildRowItem(IconData icon, Widget content) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.black54),
        const SizedBox(width: 6),
        Expanded(child: content),
      ],
    );
  }

  Widget _buildIconButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF4D5166),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
