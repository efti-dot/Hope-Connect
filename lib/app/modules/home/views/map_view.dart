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
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            child: Row(
              children: [
                Text(
                  "We found",
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
                Text(
                  ' ${controller.filteredShelters.length} connections ',
                  style: TextStyle(
                    fontSize: 16.sp,
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFFD4654E),
                  ),
                ),
                Text(
                  'nearby',
                  style: TextStyle(
                    fontSize: 16.sp,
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
        borderRadius: BorderRadius.circular(30.r),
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
                controller.updateSearchQuery(value);
              },
              onSubmitted: (value) => controller.searchShelters(),
              style: TextStyle(fontSize: 15.sp),
              decoration: InputDecoration(
                hintText: 'Search places...',
                hintStyle: TextStyle(fontSize: 15.sp),
                prefixIcon: Padding(
                  padding: EdgeInsets.all(12.w),
                  child: Image.asset(
                    'assets/icons/ic_search.png',
                    width: 20.sp,
                    height: 20.sp,
                  ),
                ),
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 20.w,
                  vertical: 16.h,
                ),
              ),
            ),
          ),
          SizedBox(width: 8.w),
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
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xffB35646) : Colors.white,
          borderRadius: BorderRadius.circular(25.r),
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
              size: 16.sp,
              color: isSelected ? Colors.white : const Color(0xff4D5166),
            ),
            SizedBox(width: 6.w),
            Text(
              label,
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xff4D5166),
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
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              child: Column(
                children: [
                  Icon(
                    Icons.explore_outlined,
                    size: 48.sp,
                    color: Colors.grey[400],
                  ),
                  SizedBox(height: 12.h),
                  Text(
                    'Discover Places',
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'Search for food, medical services, or shelters near you',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 13.sp,
                      height: 1.3,
                    ),
                  ),
                  SizedBox(height: 16.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => controller.searchShelters(),
                      icon: Icon(Icons.near_me, size: 18.sp),
                      label: const Text('Search Nearby'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFD4654E),
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        textStyle: TextStyle(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.bold,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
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
              padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.location_off, size: 48.sp, color: Colors.grey[400]),
                  SizedBox(height: 12.h),
                  Text(
                    'No places found',
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'Try adjusting your search or changing filters',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey[500], fontSize: 13.sp),
                  ),
                  SizedBox(height: 16.h),
                  ElevatedButton.icon(
                    onPressed: () {
                      controller.searchQuery.value = '';
                      controller.searchShelters();
                    },
                    icon: Icon(Icons.refresh, size: 18.sp),
                    label: const Text('Search Again'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFD4654E),
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: 24.w,
                        vertical: 12.h,
                      ),
                      textStyle: TextStyle(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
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
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.all(16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and status
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name and address
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              shelter.name ?? '',
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            Row(
                              children: [
                                Text(
                                  shelter.typeLabel,
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 13.sp,
                                  ),
                                ),
                                if (shelter.rating != null) ...[
                                  SizedBox(width: 8.w),
                                  Icon(
                                    Icons.star,
                                    size: 14.sp,
                                    color: Colors.amber[700],
                                  ),
                                  SizedBox(width: 2.w),
                                  Text(
                                    shelter.rating!.toStringAsFixed(1),
                                    style: TextStyle(
                                      color: Colors.grey[700],
                                      fontSize: 13.sp,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Open status
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: shelter.openNow == true
                              ? const Color.fromRGBO(0, 128, 0, 0.1)
                              : shelter.openNow == false
                              ? const Color.fromRGBO(244, 67, 54, 0.1)
                              : const Color.fromRGBO(158, 158, 158, 0.1),
                          borderRadius: BorderRadius.circular(4.r),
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
                            fontSize: 12.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  // Address
                  Row(
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16.sp,
                        color: Colors.grey[600],
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Text(
                          shelter.address ?? '',
                          style: TextStyle(
                            fontSize: 14.sp,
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
