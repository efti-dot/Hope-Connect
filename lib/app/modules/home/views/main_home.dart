import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:get/get_state_manager/src/simple/get_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/modules/home/controllers/navbar_controller.dart';

import '../controllers/home_controller.dart';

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
  /*  CategoryItem(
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
  ),*/
];

class MainHomeView extends GetView<HomeController> {
  const MainHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: EdgeInsetsGeometry.only(left: 15.w, right: 15.w, top: 20.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
              height: 180, // Set a fixed height for the horizontal list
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
            ),
          ],
        ),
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
      padding: const EdgeInsets.all(16.0),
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
            width: 56,
            height: 56,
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
                size: 30,
                color: item
                    .iconColor, // Icon color matches the card background hue
              ),
            ),
          ),
          // Text Title
          Padding(
            padding: const EdgeInsets.only(top: 12.0),
            child: Text(
              item.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                height: 1.3,
              ),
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
