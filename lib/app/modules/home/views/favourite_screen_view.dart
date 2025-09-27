import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/favorite_controller.dart';
import '../hive_database/favorite_location.dart';

class FavoritesScreen extends StatelessWidget {
  final FavoritesController favoritesController = Get.put(FavoritesController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Column(
        children: [
          SizedBox(height: 45.sp),
          _buildHeader(),

          _buildViewToggle(),
          Expanded(child: _buildFavoritesList()),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          Text(
            'My Favorites',
            style: GoogleFonts.poppins(
              fontSize: 24.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF0B054C),
            ),
          ),
          Spacer(),
          Obx(() => Text(
            '${favoritesController.filteredFavorites.length} locations',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: Colors.grey[600],
            ),
          )),
          SizedBox(width: 8.w),
          IconButton(
            icon: Icon(Icons.clear_all, color: Colors.red[400]),
            onPressed: () => _showClearAllDialog(Get.context!),
          ),
        ],
      ),
    );
  }



  Widget _buildViewToggle() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Row(
        children: [
          Text(
            'View:',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              fontWeight: FontWeight.w500,
              color: Colors.grey[700],
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildFilterChip('all', 'All Categories', Icons.grid_view),
                  SizedBox(width: 8.w),
                  _buildFilterChip('food', 'Food', Icons.restaurant_outlined),
                  SizedBox(width: 8.w),
                  _buildFilterChip('medical', 'Medical', Icons.local_hospital_outlined),
                  SizedBox(width: 8.w),
                  _buildFilterChip('shelter', 'Shelter', Icons.home_outlined),
                  SizedBox(width: 8.w),
                  _buildFilterChip('support', 'Support', Icons.support_outlined),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String value, String label, IconData icon) {
    return Obx(() {
      final isSelected = favoritesController.selectedCategory.value == value;
      return FilterChip(
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16.w,
              color: isSelected ? Colors.white : Color(0xFF0B054C),
            ),
            SizedBox(width: 4.w),
            Text(
              label,
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                fontWeight: FontWeight.w500,
                color: isSelected ? Colors.white : Color(0xFF0B054C),
              ),
            ),
          ],
        ),
        selected: isSelected,
        onSelected: (_) => favoritesController.filterByCategory(value),
        backgroundColor: Colors.white,
        selectedColor: Color(0xFF0B054C),
        side: BorderSide(
          color: isSelected ? Color(0xFF0B054C) : Colors.grey[300]!,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20.r),
        ),
      );
    });
  }

  Widget _buildFavoritesList() {
    return Obx(() {
      if (favoritesController.filteredFavorites.isEmpty) {
        return _buildEmptyState();
      }

      // Check if showing all categories or filtered
      if (favoritesController.selectedCategory.value == 'all') {
        return _buildCategoryGroupedList();
      } else {
        return _buildFilteredList();
      }
    });
  }

  Widget _buildCategoryGroupedList() {
    // Group favorites by category
    final groupedFavorites = <String, List<FavoriteLocation>>{};

    for (final favorite in favoritesController.filteredFavorites) {
      final category = favorite.category.toLowerCase();
      if (!groupedFavorites.containsKey(category)) {
        groupedFavorites[category] = [];
      }
      groupedFavorites[category]!.add(favorite);
    }

    // Sort categories for consistent order
    final sortedCategories = groupedFavorites.keys.toList()..sort((a, b) {
      const categoryOrder = ['food', 'medical', 'shelter', 'support'];
      final indexA = categoryOrder.contains(a) ? categoryOrder.indexOf(a) : 999;
      final indexB = categoryOrder.contains(b) ? categoryOrder.indexOf(b) : 999;
      return indexA.compareTo(indexB);
    });

    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: sortedCategories.length,
      itemBuilder: (context, index) {
        final category = sortedCategories[index];
        final categoryFavorites = groupedFavorites[category]!;

        return _buildCategorySection(category, categoryFavorites);
      },
    );
  }

  Widget _buildCategorySection(String category, List<FavoriteLocation> favorites) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category header
        Container(
          margin: EdgeInsets.only(bottom: 12.h, top: 8.h),
          child: Row(
            children: [
              _getCategoryIcon(category),
              SizedBox(width: 12.w),
              Text(
                '${_getCategoryDisplayName(category)} (${favorites.length})',
                style: GoogleFonts.poppins(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF0B054C),
                ),
              ),
            ],
          ),
        ),

        // Category items
        ...favorites.map((favorite) => Container(
          margin: EdgeInsets.only(bottom: 12.h),
          child: _buildFavoriteCard(favorite),
        )),

        // Divider between categories (except last one)
        if (category != favorites.last.category) ...[
          SizedBox(height: 8.h),
          Divider(color: Colors.grey[300], thickness: 1),
        ],
      ],
    );
  }

  Widget _buildFilteredList() {
    return ListView.builder(
      padding: EdgeInsets.all(16.w),
      itemCount: favoritesController.filteredFavorites.length,
      itemBuilder: (context, index) {
        final favorite = favoritesController.filteredFavorites[index];
        return Container(
          margin: EdgeInsets.only(bottom: 12.h),
          child: _buildFavoriteCard(favorite),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.favorite_border,
            size: 80.w,
            color: Colors.grey[400],
          ),
          SizedBox(height: 16.h),
          Text(
            'No favorites yet',
            style: GoogleFonts.poppins(
              fontSize: 18.sp,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'Add locations from chat to see them here',
            style: GoogleFonts.poppins(
              fontSize: 14.sp,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 24.h),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 12.h),
            decoration: BoxDecoration(
              color: Color(0xFF0B054C).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              '💬 Chat with AI to find resources',
              style: GoogleFonts.poppins(
                fontSize: 12.sp,
                color: Color(0xFF0B054C),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoriteCard(FavoriteLocation favorite) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          gradient: LinearGradient(
            colors: [Colors.white, Colors.grey[50]!],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _getCategoryIcon(favorite.category),
                  SizedBox(width: 12.w),
                  Expanded(
                    child: Text(
                      favorite.name,
                      style: GoogleFonts.poppins(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0B054C),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline, color: Colors.red[400]),
                    onPressed: () => _showDeleteDialog(favorite),
                  ),
                ],
              ),
              SizedBox(height: 8.h),
              Row(
                children: [
                  Icon(Icons.location_on, size: 16.w, color: Colors.grey[600]),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: Text(
                      favorite.address,
                      style: GoogleFonts.poppins(
                        color: Colors.grey[600],
                        fontSize: 13.sp,
                      ),
                    ),
                  ),
                ],
              ),
              if (favorite.phone != null) ...[
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(Icons.phone, size: 16.w, color: Colors.grey[600]),
                    SizedBox(width: 4.w),
                    Text(
                      favorite.phone!,
                      style: GoogleFonts.poppins(
                        color: Colors.grey[600],
                        fontSize: 13.sp,
                      ),
                    ),
                  ],
                ),
              ],
              if (favorite.hours != null) ...[
                SizedBox(height: 4.h),
                Row(
                  children: [
                    Icon(Icons.schedule, size: 16.w, color: Colors.grey[600]),
                    SizedBox(width: 4.w),
                    Expanded(
                      child: Text(
                        favorite.hours!,
                        style: GoogleFonts.poppins(
                          color: Colors.grey[600],
                          fontSize: 13.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              SizedBox(height: 12.h),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => _launchMaps(favorite.googleMapsUrl),
                      icon: Icon(Icons.directions, size: 16.w),
                      label: Text(
                        'Directions',
                        style: GoogleFonts.poppins(fontSize: 12.sp),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF0B054C),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 8.h),
                      ),
                    ),
                  ),
                  if (favorite.phone != null) ...[
                    SizedBox(width: 8.w),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _launchPhone(favorite.phone!),
                        icon: Icon(Icons.call, size: 16.w),
                        label: Text(
                          'Call',
                          style: GoogleFonts.poppins(fontSize: 12.sp),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Color(0xFF0B054C),
                          side: BorderSide(color: Color(0xFF0B054C)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          padding: EdgeInsets.symmetric(vertical: 8.h),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _getCategoryIcon(String category) {
    IconData icon;
    Color color;

    switch (category.toLowerCase()) {
      case 'shelter':
        icon = Icons.home;
        color = const Color(0xFF4CAF50);
        break;
      case 'food':
        icon = Icons.restaurant;
        color = const Color(0xFFF57C00);
        break;
      case 'medical':
        icon = Icons.local_hospital;
        color = const Color(0xFFE53935);
        break;
      case 'support':
        icon = Icons.support;
        color = const Color(0xFF9C27B0);
        break;
      default:
        icon = Icons.place;
        color = const Color(0xFF0B054C);
    }

    return Container(
      padding: EdgeInsets.all(8.w),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Icon(icon, color: color, size: 20.w),
    );
  }

  String _getCategoryDisplayName(String category) {
    switch (category.toLowerCase()) {
      case 'food':
        return 'Food Assistance';
      case 'medical':
        return 'Medical Services';
      case 'shelter':
        return 'Shelter & Housing';
      case 'support':
        return 'Support Services';
      default:
        return category.capitalize ?? category;
    }
  }

  void _launchMaps(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    }
  }

  void _launchPhone(String phone) async {
    final url = 'tel:$phone';
    if (await canLaunch(url)) {
      await launch(url);
    }
  }

  void _showDeleteDialog(FavoriteLocation favorite) {
    showDialog(
      context: Get.context!,
      builder: (context) => AlertDialog(
        title: Text(
          'Remove Favorite',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Remove "${favorite.name}" from your favorites?',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: Colors.grey[600]),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              favoritesController.removeFromFavorites(favorite.id);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(
              'Remove',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showClearAllDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Clear All Favorites',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        content: Text(
          'Are you sure you want to remove all favorites? This cannot be undone.',
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: GoogleFonts.poppins(color: Colors.grey[600]),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              favoritesController.clearAllFavorites();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(
              'Clear All',
              style: GoogleFonts.poppins(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}