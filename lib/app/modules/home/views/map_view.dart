import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hope_connect_ai_app/app/modules/home/controllers/home_controller.dart';
// Note: Assuming shelter_controller.dart is in the correct relative path
import '../../../routes/app_pages.dart';
import '../controllers/shelter_controller.dart';

class ServicesPage extends StatelessWidget {
  const ServicesPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ShelterController controller = Get.put(ShelterController());
    final HomeController controllerHome = Get.put(HomeController());

    return Scaffold(
      backgroundColor: const Color(0xffF5F1E6),
      body: Stack(
        children: [
          // ================= Map Section =================
          Obx(() {
            // Check for both loading and if the map controller is ready
            if (controller.isLoading.value && !controller.mapController.isCompleted) {
              // Only show a loader if we are in the initial loading phase (e.g., getting location)
              return const Center(child: CircularProgressIndicator());
            }

            return GoogleMap(
              initialCameraPosition: CameraPosition(
                target: controller.userLocation.value,
                zoom: 13,
              ),
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              // Markers uses controller.shelterMarkers, which is an RxList and triggers rebuild via Obx
              markers: controller.shelterMarkers.toSet(),
              onMapCreated: (GoogleMapController mapController) {
                if (!controller.mapController.isCompleted) {
                  controller.mapController.complete(mapController);
                }
              },
              mapType: MapType.normal,
              zoomControlsEnabled: false,
              compassEnabled: true,
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).size.height * 0.15,
              ),
            );
          }),

          // ================= Search and Filter =================
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            left: 16,
            right: 16,
            child: Column(
              children: [
                _buildSearchBar(controller),
                const SizedBox(height: 12),
                _buildFilterRow(controller),
              ],
            ),
          ),

          // ================= Bottom Sheet (Google Maps Style) =================
          Obx(() {
            return DraggableScrollableSheet(
              initialChildSize: controller.hasSearched.value ? 0.35 : 0.15,
              minChildSize: 0.15,
              maxChildSize: 0.85,
              snap: true,
              snapSizes: const [0.15, 0.35, 0.85],
              builder: (context, scrollController) {
                return Container(
                  decoration: const BoxDecoration(
                    color: Color(0xffF5F1E6),
                    borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Drag Handle
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Center(
                          child: Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      ),

                      // Content Header
                      if (controller.hasSearched.value && controller.filteredShelters.isNotEmpty)
                        Builder(
                          builder: (context) {
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                              child: Row(
                                children: [
                                  Text(
                                    "We found's",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                  Text(
                                    ' ${controller.filteredShelters.length} connections ',
                                    style:  TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFFD4654E),
                                    ),
                                  ),
                                  Text(
                                    'nearby',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w500,
                                      color: Colors.grey[700],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }
                        ),

                      // Divider
                      if (controller.hasSearched.value && controller.filteredShelters.isNotEmpty)
                        Divider(height: 1, color: Colors.grey[200]),

                      // Content Area
                      Obx(() {
                        return Expanded(
                            child: _buildBottomSheetContent(controller,controllerHome, scrollController),
                          );
                        }
                      ),
                    ],
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildBottomSheetContent(ShelterController controller, HomeController homeController, ScrollController scrollController) {
    // Obx is NOT needed here because the parent DraggableScrollableSheet is already wrapped in Obx,
    // and all internal widgets rely on Rx variables which are checked in the logic below.

    if (!controller.hasSearched.value) {
      return _buildStartSearchSection(controller);
    }

    if (controller.isLoading.value && controller.filteredShelters.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.filteredShelters.isEmpty) {
      return _buildEmptyState(controller);
    }

    return ListView.separated(
      controller: scrollController,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: controller.filteredShelters.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final shelter = controller.filteredShelters[index];
        return ShelterCard(
          shelter: shelter,
          onTap: () async {
            print("place id is : ${shelter.id}");
            controller.animateToShelter(shelter);
            await homeController.fetchLocationDetails(shelter.id);
            Get.toNamed(Routes.LOCATIONDETAILS);
          }
        );
      },
    );
  }

  // ================= UI Components =================

  Widget _buildSearchBar(ShelterController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              onChanged: (value) {
                // We only update the query here. The search logic is triggered
                // either by onSubmitted or by the filter chip selection.
                // The original code immediately called searchShelters() on every change,
                // which is fine for demonstration, but inefficient for real use.
                // Keeping the original logic for now:
                controller.updateSearchQuery(value);
                // Note: Consider debouncing this call in a real app
              },
              onSubmitted: (value) => controller.searchShelters(),
              decoration: const InputDecoration(
                hintText: 'Search places...',
                prefixIcon: Icon(Icons.search, color: Colors.grey),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.my_location, color: Color(0xFFD4654E)),
            onPressed: () => controller.searchShelters(),
          ),
          const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildFilterRow(ShelterController controller) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          // Using Obx inside to avoid rebuilding the entire SingleChildScrollView
          Obx(() => _buildFilterChip('Food', Icons.restaurant, ShelterType.food, controller)),
          const SizedBox(width: 8),
          Obx(() => _buildFilterChip('Medical', Icons.local_hospital, ShelterType.medical, controller)),
          const SizedBox(width: 8),
          Obx(() => _buildFilterChip('Shelter', Icons.home, ShelterType.shelter, controller)),
        ],
      ),
    );
  }

  Widget _buildFilterChip(
      String label,
      IconData icon,
      ShelterType type,
      ShelterController controller,
      ) {
    final isSelected = controller.selectedType.value == type;
    return GestureDetector(
      onTap: () => controller.updateSelectedType(type),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFD4654E) : Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 4,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 18, color: isSelected ? Colors.white : Colors.grey[700]),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartSearchSection(ShelterController controller) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.explore_outlined, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Discover Places',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Search for food, medical services, or shelters near you',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 15,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => controller.searchShelters(),
                icon: const Icon(Icons.near_me, size: 20),
                label: const Text('Search Nearby'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFD4654E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(ShelterController controller) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.location_off, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No places found',
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search or changing filters',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[500], fontSize: 15),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                controller.searchQuery.value = '';
                controller.searchShelters();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Search Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4654E),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= Shelter Card (Google Maps Style) =================
class ShelterCard extends StatelessWidget {
  final Shelter shelter;
  final VoidCallback? onTap;

  const ShelterCard({super.key, required this.shelter, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
          

            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and status
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Icon
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _getTypeColor(shelter.type).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Image.network(
                          shelter.icon.toString(),
                          height: 25.sp,
                          width: 25.sp ,

                        ),
                      ),
                      const SizedBox(width: 12),
                      // Name and address
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              shelter.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  shelter.typeLabel,
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 13,
                                  ),
                                ),
                                if (shelter.rating != null) ...[
                                  const SizedBox(width: 8),
                                  Icon(Icons.star, size: 14, color: Colors.amber[700]),
                                  const SizedBox(width: 2),
                                  Text(
                                    shelter.rating!.toStringAsFixed(1),
                                    style: TextStyle(
                                      color: Colors.grey[700],
                                      fontSize: 13,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Open status (Completed the cut-off section)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: shelter.openNow == true
                              ? Colors.green.withOpacity(0.1)
                              : shelter.openNow == false
                              ? Colors.red.withOpacity(0.1)
                              : Colors.grey.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          shelter.openNow == true
                              ? 'Open'
                              : shelter.openNow == false
                              ? 'Closed'
                              : 'Unknown',
                          style: TextStyle(
                            color: shelter.openNow == true
                                ? Colors.green[700]
                                : shelter.openNow == false
                                ? Colors.red[700]
                                : Colors.grey[700],
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Address
                  Row(
                    children: [
                      Icon(Icons.location_on_outlined, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          shelter.address,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[700],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          ],
        ),
      ),
    );
  }

  Color _getTypeColor(ShelterType type) {
    switch (type) {
      case ShelterType.food:
        return Colors.orange;
      case ShelterType.medical:
        return Colors.red;
      case ShelterType.shelter:
        return Colors.blue;
      default:
        return Colors.green;
    }
  }

  IconData _getTypeIcon(ShelterType type) {
    switch (type) {
      case ShelterType.food:
        return Icons.restaurant;
      case ShelterType.medical:
        return Icons.local_hospital;
      case ShelterType.shelter:
        return Icons.home;
      default:
        return Icons.place;
    }
  }
}