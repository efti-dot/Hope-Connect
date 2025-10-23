import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:ui' as ui;
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';

enum ShelterType {
  food,
  medical,
  shelter,
  other,
}

class ShelterController extends GetxController {
  final Completer<GoogleMapController> mapController = Completer();

  // API Configuration
  // NOTE: This ngrok URL will expire. You will need to update this.
  final String baseUrl = 'https://11f67212a1fb.ngrok-free.app';

  // Observable variables
  var isLoading = false.obs;
  var allShelters = <Shelter>[].obs;
  var filteredShelters = <Shelter>[].obs;
  var userLocation = const LatLng(36.2004113, -115.2986613).obs; // Default: Las Vegas
  var shelterMarkers = <Marker>[].obs; // RxList for Markers
  var searchQuery = ''.obs;
  var selectedType = ShelterType.other.obs;
  var hasSearched = false.obs;

  // Custom marker icons
  BitmapDescriptor? foodMarkerIcon;
  BitmapDescriptor? medicalMarkerIcon;
  BitmapDescriptor? shelterMarkerIcon;
  BitmapDescriptor? defaultMarkerIcon;

  @override
  void onInit() {
    super.onInit();
    loadCustomMarkers();
    getUserLocation();
  }

  Future<void> loadCustomMarkers() async {
    foodMarkerIcon = await _createCustomMarker(Icons.restaurant, Colors.orange);
    medicalMarkerIcon = await _createCustomMarker(Icons.local_hospital, Colors.red);
    shelterMarkerIcon = await _createCustomMarker(Icons.home, Colors.blue);
    defaultMarkerIcon = await _createCustomMarker(Icons.place, Colors.green);
  }

  Future<BitmapDescriptor> _createCustomMarker(IconData icon, Color color) async {
    final pictureRecorder = ui.PictureRecorder();
    final canvas = Canvas(pictureRecorder);
    final paint = Paint()..color = color;
    const double size = 70.0;

    // Draw circle background
    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 2,
      paint,
    );

    // Draw white circle inside
    paint.color = Colors.white;
    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 2.5,
      paint,
    );

    // Draw icon
    final textPainter = TextPainter(textDirection: TextDirection.ltr);
    textPainter.text = TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        fontSize: size / 2,
        fontFamily: icon.fontFamily,
        color: color,
      ),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size - textPainter.width) / 2,
        (size - textPainter.height) / 2,
      ),
    );

    final picture = pictureRecorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);

    return BitmapDescriptor.fromBytes(bytes!.buffer.asUint8List());
  }

  Future<void> getUserLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('Location services are disabled.');
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('Location permissions are denied');
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('Location permissions are permanently denied');
        return;
      }

      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      userLocation.value = LatLng(position.latitude, position.longitude);
      print('User location updated: ${position.latitude}, ${position.longitude}');
    } catch (e) {
      print('Error getting user location: $e');
    }
  }

  // NOTE: This function was unused and is now removed.

  Future<void> searchShelters() async {
    isLoading.value = true;
    hasSearched.value = true;
    print('=== searchShelters() CALLED ===');

    try {
      // Use only the type name as keyword if search query is empty
      final query = searchQuery.value.isEmpty
          ? selectedType.value.name // "food", "medical", "shelter"
          : searchQuery.value;

      final response = await http.post(
        Uri.parse('$baseUrl/api/search/smart-search/'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'query': query,
          'lat': userLocation.value.latitude,
          'lng': userLocation.value.longitude,
          'radius': 5000,
        }),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        if (data['results'] != null && data['results'] is List) {
          allShelters.value = (data['results'] as List)
              .map((result) => Shelter.fromApiJson(result, selectedType.value))
              .toList();
          for (var shelter in allShelters) {
            print('Shelter: ${shelter.name}, Lat: ${shelter.latitude}, Lng: ${shelter.longitude}, Type: ${shelter.typeLabel}');
          }
          print('Loaded ${allShelters.length} shelters from API');

          // This calls filterShelters() -> which updates filteredShelters.value
          // AND calls updateMarkers() -> which updates shelterMarkers
          filterShelters();

          // Update camera to fit all markers
          if (filteredShelters.isNotEmpty) {
            await Future.delayed(const Duration(milliseconds: 300));
            updateCameraPosition();
          }
        } else {
          throw Exception('Invalid response format');
        }
      } else {
        throw Exception('Failed to load shelters: ${response.statusCode}');
      }
    } catch (e) {
      print('Error loading shelters: $e');
      Get.snackbar(
        'Error',
        'Failed to load shelters. Please try again.',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red[100],
        colorText: Colors.red[900],
      );
      // Clear markers if request fails
      filteredShelters.clear();
      updateMarkers(); // Still call this to clear markers from the map
    } finally {
      isLoading.value = false;
    }
  }

  /// Filters shelters by type and optional search query
  void filterShelters() {
    if (searchQuery.value.isEmpty) {
      // Show all shelters without changing their type
      filteredShelters.value = allShelters.toList();
    } else {
      final query = searchQuery.value.toLowerCase();
      filteredShelters.value = allShelters.map((s) {
        return s;
      }).toList();
    }

    updateMarkers();
  }



  /// Updates Google Map markers based on filtered shelters
  void updateMarkers() {
    print("=== updateMarkers() CALLED ===");
    shelterMarkers.clear();

    final seen = <String>{}; // track unique positions

    for (var shelter in filteredShelters) {
      final posKey = '${shelter.latitude},${shelter.longitude}';
      if (seen.contains(posKey)) continue; // skip duplicates
      if (shelter.latitude == 0 || shelter.longitude == 0) continue; // skip invalid

      seen.add(posKey);

      BitmapDescriptor icon;
      switch (shelter.type) {
        case ShelterType.food:
          icon = foodMarkerIcon ?? BitmapDescriptor.defaultMarker;
          break;
        case ShelterType.medical:
          icon = medicalMarkerIcon ?? BitmapDescriptor.defaultMarker;
          break;
        case ShelterType.shelter:
          icon = shelterMarkerIcon ?? BitmapDescriptor.defaultMarker;
          break;
        default:
          icon = defaultMarkerIcon ?? BitmapDescriptor.defaultMarker;
      }

      shelterMarkers.add(
        Marker(
          markerId: MarkerId(shelter.id),
          position: LatLng(shelter.latitude, shelter.longitude),
          infoWindow: InfoWindow(
            title: shelter.name,
            snippet: '${shelter.distanceMiles.toStringAsFixed(1)} miles away',
          ),
          icon: icon,
          onTap: () {
            Get.snackbar(
              shelter.name,
              shelter.address,
              snackPosition: SnackPosition.BOTTOM,
              duration: const Duration(seconds: 2),
              backgroundColor: Colors.white,
              colorText: Colors.black87,
            );
          },
        ),
      );
    }

    print("Markers updated: ${shelterMarkers.length}");
  }



  void updateSearchQuery(String query) {
    searchQuery.value = query;
    if (hasSearched.value) {
      // Perform a soft filter first, but if the user finishes typing,
      // it might be better to call searchShelters() to get new API results.
      // For now, we'll stick to re-running the API search on every change
      // as in the original code, but only if a search has been done before.
      searchShelters();
    }
  }

  void updateSelectedType(ShelterType type) {
    selectedType.value = type;
    if (hasSearched.value) {
      // Re-search with new type
      searchShelters();
    }
  }

  Future<void> updateCameraPosition() async {
    print("Called Update Camera position");
    if (filteredShelters.isEmpty) return;

    final GoogleMapController controller = await mapController.future;

    double minLat = userLocation.value.latitude;
    double maxLat = userLocation.value.latitude;
    double minLng = userLocation.value.longitude;
    double maxLng = userLocation.value.longitude;

    // Check if there are any shelters to include in bounds calculation besides user location
    if (filteredShelters.isNotEmpty) {
      for (var shelter in filteredShelters) {
        if (shelter.latitude < minLat) minLat = shelter.latitude;
        if (shelter.latitude > maxLat) maxLat = shelter.latitude;
        if (shelter.longitude < minLng) minLng = shelter.longitude;
        if (shelter.longitude > maxLng) maxLng = shelter.longitude;
      }
    } else {
      // If no shelters, just animate to user location
      controller.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: userLocation.value,
            zoom: 13,
          ),
        ),
      );
      return;
    }

    // Add padding to bounds
    final latPadding = ((maxLat - minLat) * 0.2).clamp(0.01, double.infinity);
    final lngPadding = ((maxLng - minLng) * 0.2).clamp(0.01, double.infinity);

    controller.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat - latPadding, minLng - lngPadding),
          northeast: LatLng(maxLat + latPadding, maxLng + lngPadding),
        ),
        50,
      ),
    );
  }

  Future<void> animateToShelter(Shelter shelter) async {
    final GoogleMapController controller = await mapController.future;
    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: LatLng(shelter.latitude, shelter.longitude),
          zoom: 16,
        ),
      ),
    );
  }

  void retry() {
    searchShelters();
  }
}

// Shelter Model (No changes needed, but included for completeness)
class Shelter {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double distanceMiles;
  final bool? openNow;
  ShelterType type;
  final String address;
  final double? rating;
  final String? icon;
  final bool isFavorite;

  Shelter({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.distanceMiles,
    this.openNow,
    required this.type,
    required this.address,
    this.rating,
    this.icon,
    this.isFavorite = false,
  });

  // Factory constructor for API response
  factory Shelter.fromApiJson(Map<String, dynamic> json, ShelterType defaultType) {
    final location = json['location'] as Map<String, dynamic>;
    final distanceKm = (json['distance_km'] as num).toDouble();
    final distanceMiles = distanceKm * 0.621371;

    // Detect type
    ShelterType type = defaultType;

    // 1. Check types array first
    if (json['types'] != null && json['types'] is List && (json['types'] as List).isNotEmpty) {
      final firstType = (json['types'] as List).first.toString().toLowerCase();
      if (firstType.contains('restaurant') || firstType.contains('food')) {
        type = ShelterType.food;
      } else if (firstType.contains('hospital') || firstType.contains('clinic') || firstType.contains('medical')) {
        type = ShelterType.medical;
      } else if (firstType.contains('shelter') || firstType.contains('homeless')) {
        type = ShelterType.shelter;
      } else {
        type = ShelterType.other;
      }
    }
    // 2. If types array is empty, check generated_keywords
    else if (json['generated_keywords'] != null && json['generated_keywords'] is String) {
      final keywords = (json['generated_keywords'] as String).toLowerCase();
      if (keywords.contains('food') || keywords.contains('restaurant')) {
        type = ShelterType.food;
      } else if (keywords.contains('medical') || keywords.contains('hospital') || keywords.contains('clinic')) {
        type = ShelterType.medical;
      } else if (keywords.contains('shelter') || keywords.contains('homeless')) {
        type = ShelterType.shelter;
      } else {
        type = ShelterType.other;
      }
    }

    return Shelter(
      id: json['place_id'] ?? '',
      name: json['name'] ?? 'Unknown',
      latitude: (location['lat'] as num).toDouble(),
      longitude: (location['lng'] as num).toDouble(),
      distanceMiles: distanceMiles,
      openNow: json['open_now'],
      type: type,
      address: json['address'] ?? '',
      rating: json['rating'] != null ? (json['rating'] as num).toDouble() : null,
      icon: json['icon'],
      isFavorite: json['is_favorite'] ?? false,
    );
  }



  // Factory constructor for local JSON (backward compatibility)
  factory Shelter.fromJson(Map<String, dynamic> json) {
    return Shelter(
      id: json['id'],
      name: json['name'],
      latitude: json['latitude'],
      longitude: json['longitude'],
      distanceMiles: json['distanceMiles'],
      openNow: json['openNow'],
      type: _getShelterType(json['type']),
      address: json['address'] ?? '',
      rating: json['rating'],
      icon: json['icon'],
      isFavorite: json['is_favorite'] ?? false,
    );
  }

  static ShelterType _getShelterType(String? type) {
    switch (type?.toLowerCase()) {
      case 'food':
      case 'restaurant':
        return ShelterType.food;
      case 'medical':
      case 'hospital':
      case 'clinic':
        return ShelterType.medical;
      case 'shelter':
        return ShelterType.shelter;
      default:
        return ShelterType.other;
    }
  }

  String get typeLabel {
    switch (type) {
      case ShelterType.food:
        return 'Food';
      case ShelterType.medical:
        return 'Medical';
      case ShelterType.shelter:
        return 'Shelter';
      default:
        return 'Other';
    }
  }

  String get ratingText {
    if (rating == null) return 'No rating';
    return '${rating!.toStringAsFixed(1)} ★';
  }
}

class Location {
  final double lat;
  final double lng;

  Location({required this.lat, required this.lng});

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      lat: json['lat'].toDouble(),
      lng: json['lng'].toDouble(),
    );
  }
}