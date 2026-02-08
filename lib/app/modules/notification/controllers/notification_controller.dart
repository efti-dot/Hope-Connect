import 'package:get/get.dart';
import 'package:hope_connect_ai_app/app/modules/notification/views/notification_view.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/http_client/client.dart';
import '../../../core/constants/api_class.dart';

class NotificationController extends GetxController {
  final isLoading = false.obs;
  final BaseApiClient client = BaseApiClient();
  var notifications = <AlertItem>[].obs;
  var groupedNotifications = <String, List<AlertItem>>{}.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }
  /// Returns the latest (most recent) notification, or null if none exist
  AlertItem? get latestNotification {
    // RxList is already reactive when accessed directly
    if (notifications.isEmpty) return null;

    // Sort by createdAt descending and return the first one
    final sorted = notifications.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return sorted.first;
  }

  /// Optional: Formatted time ago string for the latest notification
  String get latestNotificationTimeAgo {
    final latest = latestNotification;
    if (latest == null) return "No notifications";

    return DateTimeUtils.formatTimeAgo(latest.createdAt); // You'll need this helper
  }


  Future<void> fetchNotifications() async {
    isLoading.value = true;

    try {
      final response = await client.get(endPoint: ApiService.notificationEndpoint); // Adjust endpoint as needed
      final notificationResponse = AlertResponse.fromJson(response);
      if (notificationResponse.success) {
        notifications.value = notificationResponse.data.notifications;
        groupNotificationsByDate();
      } else {
        throw Exception(notificationResponse.message);
      }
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
    Map<String, List<AlertItem>> grouped = {};

    for (var notification in notifications) {
      String dateCategory = DateTimeUtils.getDateCategory(notification.createdAt);
      if (grouped.containsKey(dateCategory)) {
        grouped[dateCategory]!.add(notification);
      } else {
        grouped[dateCategory] = [notification];
      }
    }

    groupedNotifications.value = grouped;
  }
}

// ------------------ Models ------------------

class AlertResponse {
  final bool success;
  final int statusCode;
  final String message;
  final AlertData data;
  final String timestamp;

  AlertResponse({
    required this.success,
    required this.statusCode,
    required this.message,
    required this.data,
    required this.timestamp,
  });

  factory AlertResponse.fromJson(Map<String, dynamic> json) {
    return AlertResponse(
      success: json['success'] as bool,
      statusCode: json['statusCode'] as int,
      message: json['message'] as String,
      data: AlertData.fromJson(json['data'] as Map<String, dynamic>),
      timestamp: json['timestamp'] as String,
    );
  }
}

class AlertData {
  final List<AlertItem> notifications;
  final Pagination pagination;

  AlertData({
    required this.notifications,
    required this.pagination,
  });

  factory AlertData.fromJson(Map<String, dynamic> json) {
    return AlertData(
      notifications: (json['notifications'] as List)
          .map((item) => AlertItem.fromJson(item as Map<String, dynamic>))
          .toList(),
      pagination: Pagination.fromJson(json['pagination'] as Map<String, dynamic>),
    );
  }
}

class AlertItem {
  final String id;
  final String category;
  final String sourceId;
  final String event;
  final String severity;
  final String headline;
  final String description;
  final String instruction;
  final String area;
  final DateTime createdAt;
  final bool sent;

  AlertItem({
    required this.id,
    required this.category,
    required this.sourceId,
    required this.event,
    required this.severity,
    required this.headline,
    required this.description,
    required this.instruction,
    required this.area,
    required this.createdAt,
    required this.sent,
  });

  factory AlertItem.fromJson(Map<String, dynamic> json) {
    return AlertItem(
      id: json['id'] as String,
      category: json['category'] as String,
      sourceId: json['source_id'] as String,
      event: json['event'] as String,
      severity: json['severity'] as String,
      headline: json['headline'] as String,
      description: json['description'] as String,
      instruction: json['instruction'] as String,
      area: json['area'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      sent: json['sent'] as bool,
    );
  }
}

class Pagination {
  final int page;
  final int pageSize;
  final int totalCount;
  final int totalPages;

  Pagination({
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      page: json['page'] as int,
      pageSize: json['page_size'] as int,
      totalCount: json['total_count'] as int,
      totalPages: json['total_pages'] as int,
    );
  }
}