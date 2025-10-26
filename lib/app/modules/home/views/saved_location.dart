import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/modules/home/models/favorite_model.dart';
import '../../../routes/app_pages.dart';
import '../controllers/home_controller.dart';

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
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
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
            () => ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: controller.fetchedFavoriteList.length,
          itemBuilder: (context, index) {
            final location = controller.fetchedFavoriteList[index];

            return InkWell(
                onTap: ()async{

                  await controller.fetchLocationDetails(location.placeId??'');
                  Get.toNamed(Routes.LOCATIONDETAILS);
                },
                child: _buildLocationCard(context, location, index));
          },
        ),
      ),
    );
  }

  Widget _buildLocationCard(BuildContext context, FavoriteResponse item, int index) {
    // Example: calculate distance text
    /*final distanceText = (item.distanceMiles != null)
        ? "${item.distanceMiles!.toStringAsFixed(1)} miles"
        : "Distance N/A";*/

    // Example: open status
    final isOpen = item.openingHours?.openNow ?? false;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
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
        children: [
          // Header row: Name & Open status
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  item.name ?? 'Unknown',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isOpen ? Colors.green[600] : Colors.grey,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  isOpen ? "OPEN" : "CLOSED",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Distance / walk time row
          Row(
            children: [
              const Icon(Icons.directions_walk, size: 16, color: Colors.redAccent),
              const SizedBox(width: 6),
              Text(
                "24 mins by walking ()", // you can calculate actual time if available
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ],
          ),
          const SizedBox(height: 6),

          // Accepting walk-ins / other info
          Row(
            children: [
              const Icon(Icons.access_time, size: 16, color: Colors.orangeAccent),
              const SizedBox(width: 6),
              Text(
                item.openingHours != null ? "Accepting walk-ins" : "No info available",
                style: const TextStyle(fontSize: 13, color: Colors.black54),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Type tags and delete button
          Row(
            children: [
              /*if (item.type != null)
                _buildTag(item.type!.typeLabel),*/
              const Spacer(),
              IconButton(
                onPressed: () => _showDeleteDialog(context, index),
                icon: const Icon(Icons.delete, color: Colors.redAccent),
              ),
            ],
          ),
        ],
      ),
    );
  }



  Widget _buildTag(String text) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 12, color: Colors.black87),
      ),
    );
  }
}
