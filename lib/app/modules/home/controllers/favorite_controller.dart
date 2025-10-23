/*
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:geolocator/geolocator.dart';

import '../hive_database/favorite_location.dart';
import '../models/chat_model_response.dart';


class FavoritesController extends GetxController {
  static const String _boxName = 'favorites';
  late Box<FavoriteLocation> _favoritesBox;

  final favorites = <FavoriteLocation>[].obs;
  final filteredFavorites = <FavoriteLocation>[].obs;
  final isLoading = false.obs;
  final searchQuery = ''.obs;
  final selectedCategory = 'all'.obs;

  @override
  void onInit() {
    super.onInit();
    _initHive();
  }

  Future<void> _initHive() async {
    _favoritesBox = await Hive.openBox<FavoriteLocation>(_boxName);
    _loadFavorites();
  }

  void _loadFavorites() {
    favorites.clear();
    favorites.addAll(_favoritesBox.values);
    _applyFilters();
  }

  // Add location to favorites
  Future<bool> addToFavorites(LocationInfo locationInfo) async {
    try {
      // Check if already exists
      if (isFavorite(locationInfo.name)) {
        Get.snackbar('Info', 'This location is already in your favorites');
        return false;
      }

      final favorite = FavoriteLocation.fromChatResponse(
        name: locationInfo.name,
        address: locationInfo.address,
        category: locationInfo.category,
        googleMapsUrl: locationInfo.googleMapsUrl,
      );

      await _favoritesBox.put(favorite.id, favorite);
      favorites.add(favorite);
      _applyFilters();

      Get.snackbar('Success', 'Added to favorites!');
      return true;
    } catch (e) {
      Get.snackbar('Error', 'Failed to add to favorites');
      return false;
    }
  }

  // Remove from favorites
  Future<void> removeFromFavorites(String id) async {
    try {
      await _favoritesBox.delete(id);
      favorites.removeWhere((item) => item.id == id);
      _applyFilters();
      Get.snackbar('Success', 'Removed from favorites');
    } catch (e) {
      Get.snackbar('Error', 'Failed to remove from favorites');
    }
  }

  // Check if location is favorite
  bool isFavorite(String locationName) {
    return favorites.any((item) => item.name.toLowerCase() == locationName.toLowerCase());
  }

  // Search and filter
  void searchFavorites(String query) {
    searchQuery.value = query;
    _applyFilters();
  }

  void filterByCategory(String category) {
    selectedCategory.value = category;
    _applyFilters();
  }

  void _applyFilters() {
    var filtered = favorites.where((item) {
      final matchesSearch = searchQuery.value.isEmpty ||
          item.name.toLowerCase().contains(searchQuery.value.toLowerCase()) ||
          item.address.toLowerCase().contains(searchQuery.value.toLowerCase());

      final matchesCategory = selectedCategory.value == 'all' ||
          item.category.toLowerCase() == selectedCategory.value.toLowerCase();

      return matchesSearch && matchesCategory;
    }).toList();

    // Sort by distance if location permission granted
    _sortByDistance(filtered);

    filteredFavorites.assignAll(filtered);
  }

  Future<void> _sortByDistance(List<FavoriteLocation> locations) async {
    try {
      final position = await Geolocator.getCurrentPosition();

      locations.sort((a, b) {
        if (a.latitude == null || a.longitude == null) return 1;
        if (b.latitude == null || b.longitude == null) return -1;

        final distanceA = Geolocator.distanceBetween(
            position.latitude, position.longitude,
            a.latitude!, a.longitude!
        );

        final distanceB = Geolocator.distanceBetween(
            position.latitude, position.longitude,
            b.latitude!, b.longitude!
        );

        return distanceA.compareTo(distanceB);
      });
    } catch (e) {
      // Location permission not granted, keep original order
    }
  }

  // Clear all favorites
  Future<void> clearAllFavorites() async {
    try {
      await _favoritesBox.clear();
      favorites.clear();
      filteredFavorites.clear();
      Get.snackbar('Success', 'All favorites cleared');
    } catch (e) {
      Get.snackbar('Error', 'Failed to clear favorites');
    }
  }
}*/
