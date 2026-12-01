import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/meal.dart';
import '../models/youtube_video.dart';

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

class MealApi {
  // "1" at the end is TheMealDB's free test key for learning projects.
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';

  /// YouTube Data API key configured via --dart-define=YOUTUBE_API_KEY=... or defaulting to updated key.
  static const String youtubeApiKey = String.fromEnvironment(
    'YOUTUBE_API_KEY',
    defaultValue: 'AIzaSyCmrHv1bIhA797oTBA9vdQzyGz6RTtuGbA',
  );

  // In-memory caches to avoid repetitive network requests.
  List<String>? _cachedAreas;
  final Map<String, List<Meal>> _cachedMealsByArea = {};
  final Map<String, List<Meal>> _cachedMealsByLetter = {};
  final Map<String, List<Meal>> _cachedMealsByCategory = {};

  /// Clears all in-memory caches to allow fresh data retrieval from the API.
  void clearCache() {
    _cachedAreas = null;
    _cachedMealsByArea.clear();
    _cachedMealsByLetter.clear();
    _cachedMealsByCategory.clear();
  }

  Future<List<String>> getCategories() async {
    final items = await _get('list.php', {'c': 'list'});
    return items.map((item) => item['strCategory'].toString()).toList();
  }

  /// Fetches a list of areas (countries), removes duplicates, and sorts them.
  Future<List<String>> getAreas({bool forceRefresh = false}) async {
    if (!forceRefresh && _cachedAreas != null) return _cachedAreas!;

    final items = await _get('list.php', {'a': 'list'});
    final areas = items
        .map((item) => (item['strArea'] ?? '').toString().trim())
        .where((area) => area.isNotEmpty && area != 'Unknown')
        .toSet()
        .toList()
      ..sort();

    _cachedAreas = areas;
    return areas;
  }

  /// Returns id, name, picture and category with optional forceRefresh.
  Future<List<Meal>> getMealsByCategory(
    String category, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = _cachedMealsByCategory[category];
      if (cached != null) return cached;
    }

    final items = await _get('filter.php', {'c': category});
    final meals = items.map((item) {
      final meal = Meal.fromApi(item);
      if (meal.category.isNotEmpty) return meal;
      return Meal(
        id: meal.id,
        name: meal.name,
        thumbnail: meal.thumbnail,
        category: category,
      );
    }).toList();

    _cachedMealsByCategory[category] = meals;
    return meals;
  }

  /// Fetches meals filtered by area/country, with optional forceRefresh.
  Future<List<Meal>> getMealsByArea(
    String area, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh) {
      final cached = _cachedMealsByArea[area];
      if (cached != null) return cached;
    }

    final items = await _get('filter.php', {'a': area});
    final meals = items.map((item) {
      final meal = Meal.fromApi(item);
      if (meal.area.isNotEmpty) return meal;
      return Meal(
        id: meal.id,
        name: meal.name,
        thumbnail: meal.thumbnail,
        area: area,
      );
    }).toList();

    _cachedMealsByArea[area] = meals;
    return meals;
  }

  /// Fetches meals starting with a given letter ('a'-'z'), with optional forceRefresh.
  Future<List<Meal>> getMealsByLetter(
    String letter, {
    bool forceRefresh = false,
  }) async {
    final lowerLetter = letter.toLowerCase();
    if (!forceRefresh) {
      final cached = _cachedMealsByLetter[lowerLetter];
      if (cached != null) return cached;
    }

    final items = await _get('search.php', {'f': lowerLetter});
    final meals = items.map(Meal.fromApi).toList();

    _cachedMealsByLetter[lowerLetter] = meals;
    return meals;
  }

  /// Fetches multiple random meals in parallel for fresh food discovery.
  Future<List<Meal>> getRandomMealsList({int count = 6}) async {
    final futures = List.generate(count, (_) => getRandomMeal());
    final results = await Future.wait(
      futures.map((f) => f.then<Meal?>((meal) => meal).catchError((_) => null)),
    );

    final seenIds = <String>{};
    final uniqueMeals = <Meal>[];
    for (final meal in results) {
      if (meal != null && seenIds.add(meal.id)) {
        uniqueMeals.add(meal);
      }
    }
    return uniqueMeals;
  }

  /// Searches YouTube Data API v3 for video tutorials in the specified language.
  Future<List<YoutubeVideo>> searchYoutubeVideos(
    String query, {
    String language = 'en',
  }) async {
    if (query.trim().isEmpty) return [];

    final uri = Uri.parse('https://www.googleapis.com/youtube/v3/search')
        .replace(
      queryParameters: {
        'part': 'snippet',
        'maxResults': '5',
        'q': '$query recipe',
        'type': 'video',
        'key': youtubeApiKey,
        'relevanceLanguage': language,
        'hl': language,
      },
    );

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 12));
      if (response.statusCode != 200) return [];

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final items = body['items'];
      if (items is! List) return [];

      return items
          .cast<Map<String, dynamic>>()
          .map(YoutubeVideo.fromJson)
          .where((v) => v.id.isNotEmpty)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<Meal>> searchMeals(String query) async {
    final items = await _get('search.php', {'s': query});
    return items.map(Meal.fromApi).toList();
  }

  Future<Meal> getMealById(String id) async {
    final items = await _get('lookup.php', {'i': id});
    if (items.isEmpty) throw const ApiException('Recipe not found.');
    return Meal.fromApi(items.first);
  }

  Future<Meal> getRandomMeal() async {
    final items = await _get('random.php', {});
    if (items.isEmpty) throw const ApiException('Recipe not found.');
    return Meal.fromApi(items.first);
  }

  /// Every request goes through here, so errors are handled in one place.
  Future<List<Map<String, dynamic>>> _get(
    String path,
    Map<String, String> query,
  ) async {
    final uri = Uri.parse('$_baseUrl/$path').replace(queryParameters: query);

    try {
      final response = await http.get(uri).timeout(const Duration(seconds: 15));

      if (response.statusCode != 200) {
        throw ApiException('Server error (${response.statusCode}).');
      }

      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final meals = body['meals'];

      // The API sends null when nothing matches.
      if (meals is! List) return [];

      return meals.cast<Map<String, dynamic>>();
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('The request took too long. Try again.');
    } on FormatException {
      throw const ApiException('The server sent unreadable data.');
    } catch (_) {
      throw const ApiException('Check your internet connection.');
    }
  }
}
