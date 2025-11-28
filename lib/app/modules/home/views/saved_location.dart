import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/modules/home/models/favorite_model.dart';
import '../../../routes/app_pages.dart';
import '../controllers/home_controller.dart';
import '../controllers/navbar_controller.dart';

class SavedLocation extends GetView<HomeController> {
  SavedLocation({super.key});

  void _showDeleteDialog(BuildContext context, int index) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Delete Saved Location"),
        content: const Text("Do you want to delete it?"),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            style: TextButton.styleFrom(
              foregroundColor: Colors.grey[700],
              backgroundColor: const Color(0xFFECECEC),
            ),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              controller.deleteLocation(controller.fetchedFavoriteList[index].id!);
              Get.back();
            },
            style: TextButton.styleFrom(
              backgroundColor: const Color(0xFFD9534F),
              foregroundColor: Colors.white,
            ),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: const Color(0xFFF8F3E7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.location_off_outlined,
              size: 50,
              color: Colors.brown,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            "No Saved Locations",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              "You haven't saved any locations yet.\nExplore and save your favorite places!",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 30),
          ElevatedButton(
            onPressed: () {
              final bottomNavController = Get.find<BottomNavController>();
              bottomNavController.changeIndex(1);
              Get.offNamed(Routes.NAVBAR); // Replace with your route
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.brown,
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Text(
              "Explore Locations",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.fetchFavoriteList();
    });
    return Scaffold(
      backgroundColor: const Color(0xFFF8F3E7),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F3E7),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          "Saved Locations",
          style: TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: Obx(
            () {
          // Check if list is empty
          if (controller.fetchedFavoriteList.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.fetchedFavoriteList.length,
            itemBuilder: (context, index) {
              final location = controller.fetchedFavoriteList[index];

              return InkWell(
                onTap: () async {
                  await controller.fetchLocationDetails(location.placeId ?? '');
                  Get.toNamed(Routes.LOCATIONDETAILS);
                },
                child: _buildLocationCard(context, location, index),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildLocationCard(BuildContext context, FavoriteResponse item, int index) {
    final isOpen = item.openingHours?.openNow ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: const Color(0xFFFDFBF8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.brown.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Header Row ---
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F3E7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.location_pin, color: Colors.redAccent),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    item.name ?? 'Unknown Location',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: isOpen ? const Color(0xFFDFEFE0) : const Color(0xFFEDECEC),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    isOpen ? 'Open' : 'Closed',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: isOpen ? Colors.green[800] : Colors.grey[700],
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  onPressed: () => _showDeleteDialog(context, index),
                ),
              ],
            ),

            const SizedBox(height: 10),
            Divider(color: Colors.grey.shade300, thickness: 0.6, height: 20),

            // --- Address Section ---
            if (item.formattedAddress != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.place_outlined, size: 18, color: Colors.brown),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.formattedAddress!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Colors.black87,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // --- Phone Section ---
            if (item.formattedPhoneNumber != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(Icons.phone_outlined, size: 18, color: Colors.brown),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        item.formattedPhoneNumber!,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Colors.black87,
                          height: 1.3,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),

            // --- Website Section ---
            if (item.website != null)
              Row(
                children: [
                  const Icon(Icons.language, size: 18, color: Colors.brown),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.website!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: Colors.blueGrey,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}