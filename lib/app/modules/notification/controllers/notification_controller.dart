import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/core/http_client/client.dart';
import '../../../core/constants/api_class.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';

class NotificationController extends GetxController {
  final isLoading = false.obs;
  final client = BaseApiClient();
  var notifications = <Event>[].obs;
  var groupedNotifications = <String, List<Event>>{}.obs; // To hold grouped notifications

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    isLoading.value = true;
    try {
      final response = await client.get(endPoint: ApiService.requestAlerts);
      if (response['results'] != null) {
        final eventResponse = EventResponse.fromJson(response);
        notifications.value = eventResponse.results;
        groupNotificationsByDate(); // Group notifications by date
      } else {
        Get.snackbar(
          backgroundColor: AppColors.background,"Error", "Failed to fetch notifications", snackPosition: SnackPosition.TOP);
      }
    } catch (e) {
      Get.snackbar(
          backgroundColor: AppColors.background,"Error", "Failed to fetch notifications", snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false;
    }
  }

  // Group notifications by date
  void groupNotificationsByDate() {
    Map<String, List<Event>> grouped = {};

    for (var notification in notifications) {
      String dateCategory = getDateCategory(notification.createdAt);
      if (grouped.containsKey(dateCategory)) {
        grouped[dateCategory]?.add(notification);
      } else {
        grouped[dateCategory] = [notification];
      }
    }

    groupedNotifications.value = grouped; // Update grouped notifications
  }

  // Function to categorize dates
  String getDateCategory(DateTime createdAt) {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else {
      return DateFormat('MMM dd, yyyy').format(createdAt); // e.g., Sep 23, 2025
    }
  }
}

class EventResponse {
  final List<Event> results;

  EventResponse({required this.results});

  factory EventResponse.fromJson(Map<String, dynamic> json) {
    return EventResponse(
      results: List<Event>.from(json['results'].map((x) => Event.fromJson(x))),
    );
  }
}

class Event {
  final String headline;
  final String description;
  final DateTime createdAt;

  Event({required this.headline, required this.description, required this.createdAt});

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      headline: json['headline'],
      description: json['description'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
