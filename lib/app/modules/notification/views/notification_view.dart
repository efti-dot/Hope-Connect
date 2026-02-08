import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hope_connect_ai_app/app/modules/notification/views/widgets/event_card.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/notification_controller.dart';

class NotificationView extends StatefulWidget {
  const NotificationView({super.key});

  @override
  State<NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends State<NotificationView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final NotificationController controller = Get.find<NotificationController>();

  final List<String> tabs = ["All", "Events", "Resources", "Safety"];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // ------------------- AppBar ------------------- //
          Container(
            padding: EdgeInsets.only(top: 10.h),
            height: 100.h,
            width: double.infinity,
            decoration: BoxDecoration(
              image: const DecorationImage(
                image: AssetImage('assets/images/status_bar.png'),
                fit: BoxFit.fitWidth,
              ),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20.r),
                bottomRight: Radius.circular(20.r),
              ),
            ),
            child: Center(
              child: Text(
                "Alerts",
                style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 20.sp,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          // ------------------- Tabs ------------------- //
          Container(
            margin: EdgeInsets.only(left: 12.w, right: 12.w, top: 16.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30.r),
              boxShadow: const [
                BoxShadow(
                  color: Color.fromRGBO(0, 0, 0, 0.1),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: TabBar(
              controller: _tabController,
              unselectedLabelColor: Colors.grey[600],
              labelStyle: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14.sp,
              ),
              unselectedLabelStyle: TextStyle(
                fontWeight: FontWeight.w400,
                fontSize: 14.sp,
              ),
              indicator: BoxDecoration(
                color: const Color(0xFFECE5D6),
                borderRadius: BorderRadius.circular(15.r),
              ),
              indicatorPadding: EdgeInsets.symmetric(horizontal: -10.w, vertical: 5.h),
              tabs: tabs.map((tab) => Tab(text: tab)).toList(),
            ),
          ),

          // ------------------- TabBarView ------------------- //
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: tabs.map((tab) {
                return Obx(() {
                  if (controller.isLoading.value) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (controller.groupedNotifications.isEmpty) {
                    return Center(
                      child: Text(
                        "No alerts available.",
                        style: TextStyle(fontSize: 15.sp),
                      ),
                    );
                  }

                  // Filter based on tab
                  final filteredNotifications = controller.notifications.where((notification) {
                    if (tab == "All") return true;
                    final categoryMap = {
                      "Events": "event",
                      "Resources": "resource", // Adjust based on actual categories
                      "Safety": "safety",
                    };
                    return notification.category == categoryMap[tab];
                  }).toList();

                  // Group filtered notifications
                  final grouped = <String, List<AlertItem>>{};
                  for (var notification in filteredNotifications) {
                    String dateCategory = DateTimeUtils.getDateCategory(notification.createdAt);
                    if (grouped.containsKey(dateCategory)) {
                      grouped[dateCategory]!.add(notification);
                    } else {
                      grouped[dateCategory] = [notification];
                    }
                  }

                  final groupedList = grouped.entries.toList();

                  return Padding(
                    padding: EdgeInsets.only(left: 20.w, right: 20.w),
                    child: RefreshIndicator(
                      onRefresh: controller.fetchNotifications,
                      child: ListView(
                        children: groupedList.map((entry) {
                          String dateCategory = entry.key;
                          List<AlertItem> alerts = entry.value;

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                dateCategory,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF3C3C3C),
                                ),
                              ),
                              SizedBox(height: 10.h),
                              ...alerts.map((notification) {
                                final time = DateTimeUtils.timeDifference(
                                  notification.createdAt,
                                );
                                return AlertCard(notification: notification, time: time);
                              }),
                              SizedBox(height: 16.h),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  );
                });
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------- DateTime Utils ---------------- //

class DateTimeUtils {
  static String timeDifference(DateTime dateTime) {
    final now = DateTime.now();
    final diff = now.difference(dateTime);

    if (diff.inDays > 0) {
      return '${diff.inDays} day${diff.inDays > 1 ? 's' : ''} ago';
    } else if (diff.inHours > 0) {
      return '${diff.inHours} hour${diff.inHours > 1 ? 's' : ''} ago';
    } else if (diff.inMinutes > 0) {
      return '${diff.inMinutes} minute${diff.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now';
    }
  }
  // Add this inside your existing DateTimeUtils class
  static String formatTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return "Just now";
    } else if (difference.inMinutes < 60) {
      return "${difference.inMinutes}m ago";
    } else if (difference.inHours < 24) {
      return "${difference.inHours}h ago";
    } else if (difference.inDays < 7) {
      return "${difference.inDays}d ago";
    } else {
      return "${dateTime.day}/${dateTime.month}/${dateTime.year}";
    }
  }

  static String getDateCategory(DateTime createdAt) {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else {
      return DateFormat('MMM dd, yyyy').format(createdAt);
    }
  }
}