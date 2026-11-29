import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/meal.dart';

/// Data shared by all screens: saved recipes, watch history, theme, and preferred video language.
class AppState extends ChangeNotifier {
  static const String _favoritesKey = 'favorites';
  static const String _watchHistoryKey = 'watch_history';
  static const String _themeKey = 'theme_mode';
  static const String _languageKey = 'preferred_language';

  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();
  final List<Meal> _favorites = [];
  final List<Meal> _watchHistory = [];
  ThemeMode _themeMode = ThemeMode.system;
  String _preferredLanguage = 'en';

  List<Meal> get favorites => List.unmodifiable(_favorites);
  List<Meal> get watchHistory => List.unmodifiable(_watchHistory);
  ThemeMode get themeMode => _themeMode;
  String get preferredLanguage => _preferredLanguage;

  bool isFavorite(String id) => _favorites.any((meal) => meal.id == id);

  Future<void> load() async {
    try {
      final saved = await _prefs.getStringList(_favoritesKey) ?? [];
      _favorites
        ..clear()
        ..addAll(saved.map((text) => Meal.fromJson(jsonDecode(text))));

      final history = await _prefs.getStringList(_watchHistoryKey) ?? [];
      _watchHistory
        ..clear()
        ..addAll(history.map((text) => Meal.fromJson(jsonDecode(text))));

      final themeName = await _prefs.getString(_themeKey);
      _themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.name == themeName,
        orElse: () => ThemeMode.system,
      );

      _preferredLanguage = await _prefs.getString(_languageKey) ?? 'en';
    } catch (error) {
      debugPrint('Could not load saved data: $error');
    }
    notifyListeners();
  }

  Future<void> toggleFavorite(Meal meal) async {
    if (isFavorite(meal.id)) {
      _favorites.removeWhere((item) => item.id == meal.id);
    } else {
      _favorites.add(meal);
    }
    notifyListeners();
    await _saveFavorites();
  }

  Future<void> clearFavorites() async {
    _favorites.clear();
    notifyListeners();
    await _saveFavorites();
  }

  Future<void> addToWatchHistory(Meal meal) async {
    _watchHistory.removeWhere((item) => item.id == meal.id);
    _watchHistory.insert(0, meal);
    if (_watchHistory.length > 50) {
      _watchHistory.removeLast();
    }
    notifyListeners();
    await _saveWatchHistory();
  }

  Future<void> clearWatchHistory() async {
    _watchHistory.clear();
    notifyListeners();
    await _saveWatchHistory();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _prefs.setString(_themeKey, mode.name);
  }

  Future<void> setPreferredLanguage(String lang) async {
    _preferredLanguage = lang;
    notifyListeners();
    await _prefs.setString(_languageKey, lang);
  }

  Future<void> _saveFavorites() async {
    final data = _favorites.map((meal) => jsonEncode(meal.toJson())).toList();
    await _prefs.setStringList(_favoritesKey, data);
  }

  Future<void> _saveWatchHistory() async {
    final data = _watchHistory.map((meal) => jsonEncode(meal.toJson())).toList();
    await _prefs.setStringList(_watchHistoryKey, data);
  }
}
