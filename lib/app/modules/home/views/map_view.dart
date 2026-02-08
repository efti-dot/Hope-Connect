import 'package:flutter/material.dart';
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
            if (controller.isLoading.value &&
                !controller.mapController.isCompleted) {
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
            final initialSize =
                controller.hasSearched.value &&
                    controller.filteredShelters.isNotEmpty
                ? 0.4
                : 0.15;

            return DraggableScrollableSheet(
              key: ValueKey(
                controller.hasSearched.value,
              ), // Force rebuild when search state changes
              initialChildSize: initialSize,
              minChildSize: 0.15,
              maxChildSize: 0.85,
              snap: true,
              snapSizes: const [0.15, 0.4, 0.85],
              builder: (context, scrollController) {
                return Container(
                  decoration: BoxDecoration(
                    color: const Color(0xffF5F1E6),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color.fromRGBO(0, 0, 0, 0.15),
                        blurRadius: 10,
                        offset: Offset(0, -2),
                      ),
                    ],
                  ),
                  child: _buildBottomSheetContent(
                    controller,
                    controllerHome,
                    scrollController,
                  ),
                );
              },
            );
          }),
        ],
      ),
    );
  }

  Widget _buildBottomSheetContent(
    ShelterController controller,
    HomeController homeController,
    ScrollController scrollController,
  ) {
    // Initial search state - not scrollable
    if (!controller.hasSearched.value) {
      return _buildStartSearchSection(controller);
    }

    // Loading state
    if (controller.isLoading.value && controller.filteredShelters.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    // Empty state
    if (controller.filteredShelters.isEmpty) {
      return _buildEmptyState(controller);
    }

    // Results - with header and list
    return CustomScrollView(
      controller: scrollController,
      physics: const ClampingScrollPhysics(),
      slivers: [
        // Drag Handle
        SliverToBoxAdapter(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[400],
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ),

        // Header
        SliverToBoxAdapter(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              children: [
                Text(
                  "We found",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  ' ${controller.filteredShelters.length} connections ',
                  style: const TextStyle(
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
          ),
        ),

        // Divider
        SliverToBoxAdapter(
          child: Divider(height: 1, thickness: 1, color: Colors.grey[200]),
        ),

        // List of shelters
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final shelter = controller.filteredShelters[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ShelterCard(
                  shelter: shelter,
                  onTap: () async {
                    print("place id is : ${shelter.id}");
                    controller.animateToShelter(shelter);
                    await homeController.fetchLocationDetails(shelter.id ?? '');
                    Get.toNamed(Routes.LOCATIONDETAILS);
                  },
                ),
              );
            }, childCount: controller.filteredShelters.length),
          ),
        ),

        // Bottom padding for last item
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ],
    );
  }

  // ================= UI Components =================

  Widget _buildSearchBar(ShelterController controller) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(
            color: Color.fromRGBO(0, 0, 0, 0.1),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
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
              decoration: InputDecoration(
                hintText: 'Search places...',
                prefixIcon: Image.asset('assets/icons/ic_search.png'),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 14,
                ),
              ),
            ),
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
          Obx(
            () => _buildFilterChip(
              'Food',
              Icons.restaurant,
              ShelterType.food,
              controller,
            ),
          ),
          const SizedBox(width: 8),
          Obx(
            () => _buildFilterChip(
              'Medical',
              Icons.local_hospital,
              ShelterType.medical,
              controller,
            ),
          ),
          const SizedBox(width: 8),
          Obx(
            () => _buildFilterChip(
              'Shelter',
              Icons.home,
              ShelterType.shelter,
              controller,
            ),
          ),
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
          color: isSelected ? Color(0xffB35646) : Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: const [
            BoxShadow(
              color: Color.fromRGBO(0, 0, 0, 0.1),
              blurRadius: 4,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : Color(0xff4D5166),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : Color(0xff4D5166),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStartSearchSection(ShelterController controller) {
    return Column(
      children: [
        // Drag Handle
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Icon(
                    Icons.explore_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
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
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(ShelterController controller) {
    return Column(
      children: [
        // Drag Handle
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Center(
            child: Container(
              width: 40,
              height: 5,
              decoration: BoxDecoration(
                color: Colors.grey[400],
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),

        Expanded(
          child: SingleChildScrollView(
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
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 14,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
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
                      /*Container(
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
                      ),*/
                      const SizedBox(width: 12),
                      // Name and address
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              shelter.name ?? '',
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
                                  Icon(
                                    Icons.star,
                                    size: 14,
                                    color: Colors.amber[700],
                                  ),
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
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: shelter.openNow == true
                              ? const Color.fromRGBO(0, 128, 0, 0.1)
                              : shelter.openNow == false
                              ? const Color.fromRGBO(244, 67, 54, 0.1)
                              : const Color.fromRGBO(158, 158, 158, 0.1),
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
                      Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: Colors.grey[600],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          shelter.address ?? '',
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
}
