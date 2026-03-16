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
      for (var day in details.weekdayText!) {
        buffer.writeln("  $day");
      }
    }
    if (details.placePhoto != null) {
      buffer.writeln("Photo URL: ${details.placePhoto}");
    }

    // Share the text using SharePlus.instance with ShareParams
    try {
      SharePlus.instance.share(ShareParams(text: buffer.toString(), subject: details.name ?? "Location Details"));
    } catch (_) {
      // Fallback to top-level API if SharePlus API differs on some versions
      Share.share(buffer.toString(), subject: details.name ?? "Location Details");
    }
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
          InkWell(
            onTap: (){
              (context as Element).markNeedsBuild();

              if(controller.fetchedFavoriteList
                  .any((fav) {
                    return fav.placeId == controller.locationDetails.value.placeId;
                  })){
              }else{
                controller.addFavorite();
                controller.fetchedFavoriteList.add(FavoriteResponse(placeId: controller.locationDetails.value.placeId));
              }
            },
            child: Icon(
              controller.fetchedFavoriteList
                  .any((fav) => fav.placeId == controller.locationDetails.value.placeId)
                  ? Icons.favorite
                  : Icons.favorite_border,
              size: 24.sp,
            ),
          ),
          SizedBox(width: 10.w),
          InkWell(
            onTap: (){
              final details = controller.locationDetails.value;
              shareLocationDetails(details);
            },
            child: Icon(Icons.share, size: 24.sp),
          ),
          SizedBox(width: 20.w),
        ],

      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        final details = controller.locationDetails.value;

        return SingleChildScrollView(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name and Status
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: details.placePhoto != null && details.placePhoto!.isNotEmpty
                    ? Image.network(
                  details.placePhoto!,
                  height: 200.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Image.asset(
                    'assets/images/placeholder.png',
                    height: 200.h,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                )
                    : Image.asset(
                  'assets/images/placeholder.png',
                  height: 200.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

              SizedBox(height: 12.h),

              Row(
                children: [
                  Expanded(
                    child: Text(
                      details.name ?? "Unknown Location",
                      style: TextStyle(
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (details.openNow != null)
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 4.h,
                      ),
                      decoration: BoxDecoration(
                        color: details.openNow!
                            ? Colors.green[600]
                            : Colors.red[400],
                        borderRadius: BorderRadius.circular(20.r),
                      ),
                      child: Text(
                        details.openNow! ? "OPEN" : "CLOSED",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              SizedBox(height: 6.h),
              Row(
                children: [
                  SizedBox(width: 5.w),
                  Image.asset('assets/icons/alert.png', width: 12.sp, height: 12.sp),
                  SizedBox(width: 4.w),
                  Text(
                    "Need to contact first before visiting",
                    style: TextStyle(color: Colors.black54, fontSize: 13.sp),
                  ),
                ],
              ),
              SizedBox(height: 16.h),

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
                  }),
                  _buildIconButton(Icons.link, "Website", () {
                    _openWebsite(context, controller.locationDetails.value.website);
                  }),
                ],
              ),

              SizedBox(height: 20.h),

              // Outline Section
              _buildInfoCard([
                _buildSectionTitle("Outline"),
                SizedBox(height: 10.h),
                _buildRowItem(
                  Icons.location_city,
                  Text(
                    details.formattedAddress ?? "Address not available",
                    style: TextStyle(fontSize: 13.sp, color: Colors.black87),
                  ),
                ),

                SizedBox(height: 8.h),
                Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: const Divider()),
                SizedBox(height: 8.h),

                if (details.weekdayText != null &&
                    details.weekdayText!.isNotEmpty)
                  _buildRowItem(
                    Icons.timer_outlined,
                    OpeningHoursWidget(
                      openNow: details.openNow ?? false,
                      closingTime: extractClosingTime(details.weekdayText ?? [])??'',
                      closingIn: extractClosingTime(details.weekdayText ?? []) != null ? getClosingIn(extractClosingTime(details.weekdayText ?? [])??'') : "No schedule",
                      weekdayText: details.weekdayText ?? [],
                    ),
                  ),
                SizedBox(height: 8.h),
                Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: const Divider()),
                SizedBox(height: 8.h),

                _buildRowItem(
                  Icons.next_plan_outlined,
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: 'Next Step ',
                            style: GoogleFonts.notoSans(
                              color: const Color(0xFFE74D50),
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          TextSpan(
                            text: 'Call Before Visit',
                            style: GoogleFonts.notoSans(
                              color: const Color(0xFF4D5166),
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    )

                ),


              ]),
              SizedBox(height: 20.h),

              // Contact Section
              _buildInfoCard([
                _buildSectionTitle("Contact Information"),
                SizedBox(height: 8.h),
                _buildRowItem(
                  Icons.phone,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        details.phoneNumber ?? "N/A",
                        style: GoogleFonts.notoSans(fontSize: 14.sp, fontWeight: FontWeight.w500, color: const Color(0xFF0C0722), height: 1.1),
                      ),
                      SizedBox(height: 3.h),
                      Text(
                        'Need to call before visit',
                        style: GoogleFonts.notoSans(fontSize: 13.sp, fontWeight: FontWeight.w500, color: const Color(0xFF4D5166), height: 1.5),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8.h),
                Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20.w),
                    child: const Divider()),
                SizedBox(height: 8.h),

                _buildRowItem(
                  Icons.link,
                  Text(
                    details.website ?? "N/A",
                    style: GoogleFonts.notoSans(fontSize: 14.sp, fontWeight: FontWeight.w500, color: const Color(0xFF0C0722)),
                  ),
                ),
              ]),

              SizedBox(height: 20.h),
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

  Future<void> _openWebsite(BuildContext context, String? url) async {
    if (url == null || url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No website available for this location')),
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
      // Try to launch externally (browser)
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
        return;
      }

      // Fallback: cannot launch
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the website')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to launch: ${e.toString()}')),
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
      style: TextStyle(fontSize: 16.sp, fontWeight: FontWeight.w600),
    );
  }

  Widget _buildRowItem(IconData icon, Widget content) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18.sp, color: Colors.black54),
        SizedBox(width: 6.w),
        Expanded(child: content),
      ],
    );
  }

  Widget _buildIconButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 10.h, horizontal: 16.w),
        decoration: BoxDecoration(
          color: const Color(0xFF4D5166),
          borderRadius: BorderRadius.circular(30.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 18.sp),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(fontSize: 13.sp, color: Colors.white, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(List<Widget> children) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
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
