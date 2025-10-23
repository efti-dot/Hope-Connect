import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/modules/home/controllers/home_controller.dart';
import 'package:url_launcher/url_launcher.dart';


class LocationDetailsPage extends GetView<HomeController> {
  const LocationDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F3E7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F3E7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          "Location Details",
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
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
                          horizontal: 10, vertical: 4),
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
                  SizedBox(width: 5,),
                  Image.asset('assets/icons/alert.png', width: 12, height: 12,),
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
                    _makePhoneCall(controller.locationDetails.value.phoneNumber);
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
                SizedBox(height: 10,),
                _buildRowItem(Icons.location_city,
                    details.formattedAddress ?? "Address not available"),
                const SizedBox(height: 10),
                if (details.weekdayText != null &&
                    details.weekdayText!.isNotEmpty)
                  Column(
                    children: [
                      Text(
                        details.weekdayText!.join("\n"),
                        style: const TextStyle(fontSize: 13, color: Colors.black54),
                      ),
                    ],
                  ),
              ]),
              const SizedBox(height: 20),

              // Contact Section
              _buildSectionTitle("Contact Information"),
              const SizedBox(height: 8),
              _buildInfoCard([
                _buildRowItem(Icons.phone, details.phoneNumber ?? "N/A"),
                _buildRowItem(Icons.link, details.website ?? "N/A"),
              ]),

              const SizedBox(height: 20),

              // Suggest Button
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD9534F),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25)),
                  padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                ),
                onPressed: () {},
                child: const Center(
                  child: Text(
                    "Suggest New Information",
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        );
      }),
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
      Get.snackbar("Unavailable", "No website available for this location",
          snackPosition: SnackPosition.BOTTOM);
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
        Get.snackbar("Error", "Could not open the website",
            snackPosition: SnackPosition.BOTTOM);
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to launch: $e",
          snackPosition: SnackPosition.BOTTOM);
    }
  }


  Future<void> _openMap(String? address, String? name) async {
    if (address == null || address.isEmpty) {
      Get.snackbar("Unavailable", "No address available for this location",
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final query = Uri.encodeComponent(name ?? address);
    final Uri googleMapsUrl =
    Uri.parse("https://www.google.com/maps/search/?api=1&query=$query");

    if (await canLaunchUrl(googleMapsUrl)) {
      await launchUrl(googleMapsUrl, mode: LaunchMode.externalApplication);
    } else {
      Get.snackbar("Error", "Could not open Google Maps");
    }
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget _buildRowItem(IconData icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: Colors.black54),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 13, color: Colors.black87),
          ),
        ),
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
            Text(label,
                style: const TextStyle(fontSize: 12, color: Colors.white)),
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
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }
}
