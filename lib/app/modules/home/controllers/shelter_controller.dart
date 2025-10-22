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
  final String baseUrl = 'https://11f67212a1fb.ngrok-free.app';

  // Observable variables
  var isLoading = false.obs;
  var allShelters = <Shelter>[].obs;
  var filteredShelters = <Shelter>[].obs;
  var userLocation = const LatLng(36.2004113, -115.2986613).obs; // Default: Las Vegas
  var shelterMarkers = <Marker>[].obs;
  var searchQuery = ''.obs;
  var selectedType = ShelterType.shelter.obs;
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

  String _getSearchQueryForType() {
    switch (selectedType.value) {
      case ShelterType.food:
        return searchQuery.value.isEmpty
            ? 'food bank near me, restaurant near me, free food near me'
            : '${searchQuery.value} food';
      case ShelterType.medical:
        return searchQuery.value.isEmpty
            ? 'medical center near me, hospital near me, clinic near me'
            : '${searchQuery.value} medical';
      case ShelterType.shelter:
        return searchQuery.value.isEmpty
            ? 'emergency shelter near me, homeless shelter near me'
            : '${searchQuery.value} shelter';
      default:
        return searchQuery.value.isEmpty ? 'services near me' : searchQuery.value;
    }
  }

  Future<void> searchShelters() async {
    isLoading.value = true;
    hasSearched.value = true;

    try {
      final query = _getSearchQueryForType();

      final response = await http.post(
        Uri.parse('$baseUrl/api/search/smart-search/'),
        headers: {
          'Content-Type': 'application/json',
        },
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

          print('Loaded ${allShelters.length} shelters from API');

          filterShelters();

          // Update camera position after loading data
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
    } finally {
      isLoading.value = false;
    }
  }

  void filterShelters() {
    if (!hasSearched.value) {
      filteredShelters.clear();
      updateMarkers();
      return;
    }

    if (searchQuery.value.isEmpty) {
      // Show all results for selected type
      filteredShelters.value = allShelters;
    } else {
      // Filter by search query
      filteredShelters.value = allShelters
          .where((shelter) =>
      shelter.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          shelter.address.toLowerCase().contains(searchQuery.value.toLowerCase()))
          .toList();
    }

    // Sort by distance
    filteredShelters.sort((a, b) => a.distanceMiles.compareTo(b.distanceMiles));

    updateMarkers();
  }

  void updateSearchQuery(String query) {
    searchQuery.value = query;
    if (hasSearched.value) {
      filterShelters();
    }
  }

  void updateSelectedType(ShelterType type) {
    selectedType.value = type;
    if (hasSearched.value) {
      // Re-search with new type
      searchShelters();
    }
  }

  void updateMarkers() {
    shelterMarkers.clear();

    for (var shelter in filteredShelters) {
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
  }

  Future<void> updateCameraPosition() async {
    if (filteredShelters.isEmpty) return;

    final GoogleMapController controller = await mapController.future;

    // Calculate bounds to show all markers including user location
    double minLat = userLocation.value.latitude;
    double maxLat = userLocation.value.latitude;
    double minLng = userLocation.value.longitude;
    double maxLng = userLocation.value.longitude;

    for (var shelter in filteredShelters) {
      if (shelter.latitude < minLat) minLat = shelter.latitude;
      if (shelter.latitude > maxLat) maxLat = shelter.latitude;
      if (shelter.longitude < minLng) minLng = shelter.longitude;
      if (shelter.longitude > maxLng) maxLng = shelter.longitude;
    }

    // Add padding to bounds
    final latPadding = (maxLat - minLat) * 0.2;
    final lngPadding = (maxLng - minLng) * 0.2;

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

// Shelter Model
class Shelter {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double distanceMiles;
  final bool? openNow;
  final ShelterType type;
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
    final distanceMiles = distanceKm * 0.621371; // Convert km to miles

    return Shelter(
      id: json['place_id'] ?? '',
      name: json['name'] ?? 'Unknown',
      latitude: (location['lat'] as num).toDouble(),
      longitude: (location['lng'] as num).toDouble(),
      distanceMiles: distanceMiles,
      openNow: json['open_now'],
      type: defaultType,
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