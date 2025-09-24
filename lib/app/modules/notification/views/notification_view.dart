import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/modules/notification/views/widgets/notification_card.dart';
import '../../../core/constants/app_colors.dart';
import '../controllers/notification_controller.dart';

class NotificationView extends GetView<NotificationController> {
  const NotificationView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: const Text('Notifications'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Obx(() {
          if (controller.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }

          if (controller.groupedNotifications.isEmpty) {
            return const Center(child: Text('No notifications available.'));
          }

          return ListView.builder(
            itemCount: controller.groupedNotifications.keys.length,
            itemBuilder: (context, index) {
              // Get the date category (e.g., Today, Yesterday, or a specific date)
              String dateCategory = controller.groupedNotifications.keys.elementAt(index);
              List<Event> events = controller.groupedNotifications[dateCategory]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Section header with date category
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8.0),
                    child: Text(
                      dateCategory,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[600]),
                    ),
                  ),
                  // Notification cards for the current date category
                  ...events.map((notification) {
                    return Padding(
                      padding: EdgeInsetsGeometry.only(bottom: 8.h),
                      child: NotificationCard(
                        image: 'assets/icons/alert_icon.png',
                        title: notification.headline,
                        body: notification.description,
                        time: DateTimeUtils.timeDifference(notification.createdAt),
                      ),
                    );
                  }).toList(),
                ],
              );
            },
          );
        }),
      ),
    );
  }
}

class DateTimeUtils {
  static String timeDifference(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 0) {
      return '${difference.inDays} day${difference.inDays > 1 ? 's' : ''} ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} hour${difference.inHours > 1 ? 's' : ''} ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''} ago';
    } else {
      return 'Just now'; // For seconds (if needed)
    }
  }
}
