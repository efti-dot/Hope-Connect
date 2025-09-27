import 'package:hive/hive.dart';

part 'favorite_location.g.dart';

@HiveType(typeId: 0)
class FavoriteLocation extends HiveObject {
  @HiveField(0)
  late String id;

  @HiveField(1)
  late String name;

  @HiveField(2)
  late String address;

  @HiveField(3)
  late String category; // shelter, food, medical

  @HiveField(4)
  late String googleMapsUrl;

  @HiveField(5)
  late DateTime createdAt;

  @HiveField(6)
  String? phone;

  @HiveField(7)
  String? hours;

  @HiveField(8)
  double? latitude;

  @HiveField(9)
  double? longitude;

  FavoriteLocation({
    required this.name,
    required this.address,
    required this.category,
    required this.googleMapsUrl,
    this.phone,
    this.hours,
    this.latitude,
    this.longitude,
  }) {
    id = DateTime.now().millisecondsSinceEpoch.toString();
    createdAt = DateTime.now();
  }

  // Create from chat response
  factory FavoriteLocation.fromChatResponse({
    required String name,
    required String address,
    required String category,
    required String googleMapsUrl,
  }) {
    return FavoriteLocation(
      name: name,
      address: address,
      category: category,
      googleMapsUrl: googleMapsUrl,
    );
  }
}