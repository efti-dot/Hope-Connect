import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/core/constants/app_colors.dart';
import 'package:hope_connect_ai_app/app/modules/home/controllers/navbar_controller.dart';
import 'package:hope_connect_ai_app/app/modules/home/views/favourite_screen_view.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/favorite_controller.dart';
import '../controllers/home_controller.dart';
import '../hive_database/favorite_location.dart';

// 1. Data Model for the cards
class CategoryItem {
  final String title;
  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;

  CategoryItem({
    required this.title,
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });
}

// 2. Data Source
final List<CategoryItem> categories = [
  CategoryItem(
    title: 'Searching for Foods',
    icon: Icons.local_grocery_store,
    backgroundColor: const Color(0xFFFF9800), // Orange/Amber
    iconColor: const Color(0xFFE65100), // Darker Orange
  ),
  CategoryItem(
    title: 'Looking for Shelter',
    icon: Icons.hotel,
    backgroundColor: const Color(0xFF4CAF50), // Green
    iconColor: const Color(0xFF2E7D32), // Darker Green
  ),
  CategoryItem(
    title: 'Getting Medical helps',
    icon: Icons.medical_services,
    backgroundColor: const Color(0xFF5C6BC0), // Blue-Grey/Purple
    iconColor: const Color(0xFF3949AB), // Darker Blue-Grey
  ),
  CategoryItem(
    title: 'Finding\nClean Water',
    icon: Icons.water_drop,
    backgroundColor: const Color(0xFF26C6DA), // Cyan
    iconColor: const Color(0xFF00838F), // Darker Cyan
  ),
  CategoryItem(
    title: 'Emergency\nContact',
    icon: Icons.call,
    backgroundColor: const Color(0xFFEF5350), // Red
    iconColor: const Color(0xFFC62828), // Darker Red
  ),
];

class MainHomeView extends GetView<HomeController> {
  MainHomeView({super.key});

  final FavoritesController favoritesController = Get.put(
    FavoritesController(),
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: double.infinity,
          height: 190.h,
          child: Stack(
            children: [
              // Background image
              Positioned.fill(
                child: Image.asset(
                  'assets/mountain.jpg', // replace with your image asset
                  fit: BoxFit.cover,
                ),
              ),

              // Purple curved overlay (approximation)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 150,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color.fromARGB(90, 130, 0, 150),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 50),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Welcome Back,",
                      style: TextStyle(
                        fontSize: 22,
                        color: Colors.white,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      "Isabella",
                      style: TextStyle(
                        fontSize: 26,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Text(
                        "“Connections are here whenever you need”",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 18,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Profile photo (top right)
              Positioned(
                top: 60,
                right: 20,
                child: CircleAvatar(
                  radius: 32,
                  backgroundColor: Colors.white,
                  child: const CircleAvatar(
                    radius: 30,
                    backgroundImage: AssetImage('assets/isabella.jpg'),
                  ),
                ),
              ),
            ],
          ),
        ),
        _buildTopSection(),
        //FavoritesScreen(),
        //SizedBox(height: 45.sp),
        /*_buildHeader(),

          _buildViewToggle(),
          Expanded(child: _buildFavoritesList()),
          Text(
            'We are here for helps',
            textAlign: TextAlign.start,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w500,
              fontSize: 14.sp,
              letterSpacing: .5,
            ),
          ),
          SizedBox(height: 10.h),
          SizedBox(
            height: 110, // Set a fixed height for the horizontal list
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              // Key property for horizontal layout
              itemCount: categories.length,
              // Add padding only to the outside edges
              //padding: const EdgeInsets.symmetric(horizontal: 16.0),
              itemBuilder: (context, index) {
                return InkWell(
                  onTap: () async {
                    final nav = Get.put(BottomNavController());
                    nav.changeIndex(1);
                    await Future.delayed(const Duration(milliseconds: 50)); // let Home tab mount
                    controller.handleInitialPrompt(categories[index].title);
                  },

                  child: CategoryCard(item: categories[index]),
                );
              },
            ),
          ),*/
      ],
    );
  }

  Widget _buildTopSection() {
    return Container(
      height: 195.h,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(20.r),
          bottomRight: Radius.circular(20.r),
        ),
        image: DecorationImage(
          image: AssetImage('assets/images/status_bar.png'),
        ),
      ),
      child: SafeArea(
        child: Column(
          children: [
            Row(children: [Column(children: [])]),
          ],
        ),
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
          Obx(
            () => Text(
              '${favoritesController.filteredFavorites.length} locations',
              style: GoogleFonts.poppins(
                fontSize: 14.sp,
                color: Colors.grey[600],
              ),
            ),
          ),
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
                  _buildFilterChip(
                    'medical',
                    'Medical',
                    Icons.local_hospital_outlined,
                  ),
                  SizedBox(width: 8.w),
                  _buildFilterChip('shelter', 'Shelter', Icons.home_outlined),
                  SizedBox(width: 8.w),
                  _buildFilterChip(
                    'support',
                    'Support',
                    Icons.support_outlined,
                  ),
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
    final sortedCategories = groupedFavorites.keys.toList()
      ..sort((a, b) {
        const categoryOrder = ['food', 'medical', 'shelter', 'support'];
        final indexA = categoryOrder.contains(a)
            ? categoryOrder.indexOf(a)
            : 999;
        final indexB = categoryOrder.contains(b)
            ? categoryOrder.indexOf(b)
            : 999;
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

  Widget _buildCategorySection(
    String category,
    List<FavoriteLocation> favorites,
  ) {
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
        ...favorites.map(
          (favorite) => Container(
            margin: EdgeInsets.only(bottom: 12.h),
            child: _buildFavoriteCard(favorite),
          ),
        ),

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
          Icon(Icons.favorite_border, size: 80.w, color: Colors.grey[400]),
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
          InkWell(
            onTap: () {
              final nav = Get.put(BottomNavController());
              nav.changeIndex(1);
            },

            child: Container(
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

class CategoryCard extends StatelessWidget {
  final CategoryItem item;

  const CategoryCard({Key? key, required this.item}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width * .35,
      // Fixed width for each card in the horizontal list
      margin: const EdgeInsets.only(right: 6.0),
      padding: const EdgeInsets.all(8.0),
      decoration: BoxDecoration(
        color: item.backgroundColor,
        borderRadius: BorderRadius.circular(16.0),
        boxShadow: [
          BoxShadow(
            color: item.backgroundColor.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Icon Container (White Circle)
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.5),
                width: 2,
              ),
            ),
            child: Center(
              child: Icon(
                item.icon,
                size: 20,
                color: item
                    .iconColor, // Icon color matches the card background hue
              ),
            ),
          ),
          // Text Title
          Text(
            item.title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class HorizontalCategoryListView extends StatelessWidget {
  const HorizontalCategoryListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connect AI Categories'),
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20.0),
        child: SizedBox(
          height: 180, // Set a fixed height for the horizontal list
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            // Key property for horizontal layout
            itemCount: categories.length,
            // Add padding only to the outside edges
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            itemBuilder: (context, index) {
              return CategoryCard(item: categories[index]);
            },
          ),
        ),
      ),
    );
  }
}
