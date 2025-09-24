import 'package:flutter/material.dart';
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
            return Center(child: CircularProgressIndicator());
          }

          if (controller.notifications.isEmpty) {
            return Center(child: Text('No notifications available.'));
          }

          return ListView.builder(
            itemCount: controller.notifications.length,
            itemBuilder: (context, index) {
              final notification = controller.notifications[index];
              return NotificationCard(
                /*image: notification.profilePicture != null
                    ? NetworkImage(notification.profilePicture!) // Display network image if available
                    : const AssetImage('assets/default_image.png') as ImageProvider, // Fallback image if not available*/
                image: 'assets/icons/alert_icon.png',
                title: notification.headline ?? 'No Title',
                body: notification.description ?? 'No Description',
                time: DateTimeUtils.timeDifference(notification.createdAt) ?? 'Unknown Time',
              );
            },
          );
        }),
      ),
    );
  }
}
class DateTimeUtils {
  // Function to get the difference between a given DateTime and the current DateTime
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
