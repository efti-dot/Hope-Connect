import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../core/constants/app_colors.dart';

class NotificationController extends GetxController {
  final isLoading = false.obs;
  // final client = BaseApiClient(); // Uncomment later when using API
  var notifications = <Event>[].obs;
  var groupedNotifications = <String, List<Event>>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    isLoading.value = true;
    await Future.delayed(const Duration(seconds: 1)); // simulate loading

    try {
      // 🔹 FAKE API RESPONSE
      final response = {
        "results": [
          {
            "headline": "Severe weather warning",
            "description":
            "Heavy rain and thunderstorms expected this afternoon. Stay safe and find a warm shelter!",
            "created_at": DateTime.now().subtract(const Duration(hours: 3)).toIso8601String(),
          },
          {
            "headline": "New food pop-up nearby!",
            "description":
            "Come grab a hot meal today at Central Park, near the East Entrance. Available until 3:00 PM!",
            "created_at": DateTime.now().subtract(const Duration(hours: 5)).toIso8601String(),
          },
          {
            "headline": "Community gathering",
            "description":
            "Join our social event this weekend at Riverside Hall to connect with your neighbors.",
            "created_at": DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
          },
          {
            "headline": "Fresh meals available!",
            "description":
            "Stop by Riverside Park near the West Pavilion today until 3:00 PM for a warm, nutritious meal.",
            "created_at": DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
          },
        ]
      };

      // Parse fake response
      final eventResponse = EventResponse.fromJson(response);
      notifications.value = eventResponse.results;
      groupNotificationsByDate();
    } catch (e) {
      Get.snackbar(
        "Error",
        "Failed to fetch notifications: $e",
        backgroundColor: AppColors.background,
        snackPosition: SnackPosition.TOP,
      );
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
        grouped[dateCategory]!.add(notification);
      } else {
        grouped[dateCategory] = [notification];
      }
    }

    groupedNotifications.value = grouped;
  }

  String getDateCategory(DateTime createdAt) {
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

// ------------------ Models ------------------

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

  Event({
    required this.headline,
    required this.description,
    required this.createdAt,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      headline: json['headline'],
      description: json['description'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }
}
