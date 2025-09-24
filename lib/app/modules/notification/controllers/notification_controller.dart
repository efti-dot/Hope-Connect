import 'package:get/get.dart';

import '../../../core/constants/api_class.dart';
import '../../../core/http_client/client.dart';

class NotificationController extends GetxController {
  final isLoading = false.obs; // Loading state
  final BaseApiClient client = BaseApiClient();
  final ApiService baseUrl = ApiService();
  var notifications = <Event>[].obs; // A list to hold the notifications

  @override
  void onInit() {
    super.onInit();
    fetchNotifications(); // Fetch notifications when the controller is initialized
  }

  // Fetch notifications
  Future<void> fetchNotifications() async {
    isLoading.value = true;
    try {
      final response = await client.get(endPoint: ApiService.requestAlerts);
      print('result: ${response['results']}');
      print(response['results'][0]['id']);

      // Check if the response is successful and contains the results
      if (/*response['success'] == true && */response['results'] != null) {
        print('inside if condition');

        final eventResponse = EventResponse.fromJson(response);
        print('event response: ${eventResponse.results}');
        notifications.value = eventResponse.results; // Update the notifications list
      } else {
        Get.snackbar("Error", "Failed to fetch notifications", snackPosition: SnackPosition.TOP);
      }
    } catch (e) {
      // Handle errors and display a message
      print("Error fetching notifications: $e");
      Get.snackbar("Error", "Failed to fetch notifications", snackPosition: SnackPosition.TOP);
    } finally {
      isLoading.value = false; // End the loading state
    }
  }
}

class EventResponse {
  final int count;
  final int totalPages;
  final int currentPage;
  final int pageSize;
  final List<Event> results;

  EventResponse({
    required this.count,
    required this.totalPages,
    required this.currentPage,
    required this.pageSize,
    required this.results,
  });

  factory EventResponse.fromJson(Map<String, dynamic> json) {
    return EventResponse(
      count: json['count'],
      totalPages: json['total_pages'],
      currentPage: json['current_page'],
      pageSize: json['page_size'],
      results: List<Event>.from(json['results'].map((x) => Event.fromJson(x))),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'count': count,
      'total_pages': totalPages,
      'current_page': currentPage,
      'page_size': pageSize,
      'results': List<dynamic>.from(results.map((x) => x.toJson())),
    };
  }
}

class Event {
  final String id;
  final String sourceId;
  final String event;
  final String headline;
  final String description;
  final String severity;
  final String area;
  final DateTime createdAt;

  Event({
    required this.id,
    required this.sourceId,
    required this.event,
    required this.headline,
    required this.description,
    required this.severity,
    required this.area,
    required this.createdAt,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: json['id'],
      sourceId: json['source_id'],
      event: json['event'],
      headline: json['headline'],
      description: json['description'],
      severity: json['severity'],
      area: json['area'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'source_id': sourceId,
      'event': event,
      'headline': headline,
      'description': description,
      'severity': severity,
      'area': area,
      'created_at': createdAt.toIso8601String(),
    };
  }
}



