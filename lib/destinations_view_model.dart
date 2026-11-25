import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'models/destination.dart';
import 'db_helper.dart';

class DestinationsViewModel extends ChangeNotifier {
  // Destination data
  List<Destination> destinations = [];

  // Favorite destinations
  Set<String> favoriteNames = {};

  // Loading and error states
  bool isLoading = true;
  String? errorMessage;

  // SharedPreferences
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  static const String _favKey = 'favorite_destinations';

  Future<void> loadFavorites() async {
    final savedFavorites = await _prefs.getStringList(_favKey);

    favoriteNames = savedFavorites?.toSet() ?? {};

    notifyListeners();
  }

  Future<void> loadCachedDestinations() async {
    final cachedDestinations = await DBHelper.getCachedDestinations();

    if (destinations.isEmpty && cachedDestinations.isNotEmpty) {
      destinations = cachedDestinations;
      notifyListeners();
    }
  }

  Future<void> fetchDestinations() async {
    try {
      final response = await Dio().get(
        'https://countries.dev/countries?fields=name,capital,region,population,alpha2Code',
      );

      final List<dynamic> data = response.data as List<dynamic>;

      final fetchedDestinations = data
          .map((json) => Destination.fromJson(json as Map<String, dynamic>))
          .toList();

      destinations = fetchedDestinations;
      isLoading = false;
      errorMessage = null;

      notifyListeners();

      await DBHelper.cacheDestinations(fetchedDestinations);
    } catch (e) {
      errorMessage = 'Could not load destinations. Please try again.';
      isLoading = false;

      notifyListeners();

      debugPrint('Error fetching destinations: $e');
    }
  }

  Future<void> toggleFavorite(String name) async {
    if (favoriteNames.contains(name)) {
      favoriteNames.remove(name);
    } else {
      favoriteNames.add(name);
    }

    notifyListeners();

    await _prefs.setStringList(_favKey, favoriteNames.toList());
  }

  Future<void> load() async {
    await loadFavorites();
    await loadCachedDestinations();
    await fetchDestinations();
  }
}
