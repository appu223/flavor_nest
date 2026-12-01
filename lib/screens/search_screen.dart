import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/meal.dart';
import '../models/youtube_video.dart';
import '../providers/app_state.dart';
import '../services/meal_api.dart';
import '../widgets/animated_background.dart';
import '../widgets/flavor_nest_logo.dart';
import '../widgets/status_view.dart';
import '../widgets/video_card.dart';
import '../widgets/youtube_video_card.dart';
import 'tn_kitchen_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  static const Color _blue = Color(0xFF1971C2);
  static const Color _red = Color(0xFFC92A2A);

  static const List<({String label, IconData icon, Color color})> _ideas = [
    (label: 'Pasta', icon: Icons.ramen_dining, color: Color(0xFF7048E8)),
    (label: 'Chicken', icon: Icons.kebab_dining, color: Color(0xFFE8590C)),
    (label: 'Seafood', icon: Icons.set_meal, color: Color(0xFF1971C2)),
    (label: 'Cake', icon: Icons.cake, color: Color(0xFFD6336C)),
    (label: 'Salad', icon: Icons.grass, color: Color(0xFF2F9E44)),
    (label: 'Burger', icon: Icons.lunch_dining, color: Color(0xFFC92A2A)),
  ];

  static const String _allArea = 'All';

  final MealApi _api = MealApi();
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  Timer? _debounce;
  int _requestId = 0;

  // Search & Filter State
  List<Meal> _results = [];
  List<YoutubeVideo> _youtubeVideos = [];
  bool _hasSearched = false;
  bool _isLoading = false;
  String? _errorMessage;

  // Recent Searches
  final List<String> _recentSearches = [];

  // Country Chips State
  List<String> _areas = [_allArea];
  String _selectedArea = _allArea;
  bool _isLoadingAreas = false;

  // Infinite Scroll State for "All" Mode
  final Set<String> _seenMealIds = {};
  final List<Meal> _infiniteMeals = [];
  int _nextLetterIndex = 0; // 0 for 'a', 1 for 'b', etc.
  bool _hasMoreLetters = true;
  bool _isLoadingMoreLetters = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadInitialFeed();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_selectedArea != _allArea || _hasSearched) return;

    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreLetters();
    }
  }

  Future<void> _loadInitialFeed() async {
    _loadAreas();
    _loadMoreLetters();
  }

  Future<void> _loadAreas() async {
    if (_isLoadingAreas) return;
    setState(() => _isLoadingAreas = true);

    try {
      final areas = await _api.getAreas();
      if (!mounted) return;
      setState(() {
        _areas = [_allArea, ...areas];
        _isLoadingAreas = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingAreas = false);
    }
  }

  /// Loads the next 3 letters of recipes for the "All" infinite feed.
  Future<void> _loadMoreLetters() async {
    if (!_hasMoreLetters || _isLoadingMoreLetters) return;

    setState(() => _isLoadingMoreLetters = true);

    const alphabet = 'abcdefghijklmnopqrstuvwxyz';
    final startIndex = _nextLetterIndex;
    final endIndex = (startIndex + 3).clamp(0, alphabet.length);

    try {
      final newMeals = <Meal>[];

      for (var i = startIndex; i < endIndex; i++) {
        final letter = alphabet[i];
        final letterMeals = await _api.getMealsByLetter(letter);
        for (final meal in letterMeals) {
          if (_seenMealIds.add(meal.id)) {
            newMeals.add(meal);
          }
        }
      }

      if (!mounted) return;

      setState(() {
        _nextLetterIndex = endIndex;
        _hasMoreLetters = endIndex < alphabet.length;
        _infiniteMeals.addAll(newMeals);
        _isLoadingMoreLetters = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _isLoadingMoreLetters = false);
    }
  }

  void _onQueryChanged(String value) {
    _debounce?.cancel();
    setState(() {});

    if (value.trim().isEmpty) {
      _requestId++;
      setState(() {
        _results = [];
        _youtubeVideos = [];
        _hasSearched = false;
        _isLoading = false;
        _errorMessage = null;
      });
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 500), () {
      _searchMeals(value);
    });
  }

  void _clearSearch() {
    _debounce?.cancel();
    _requestId++;
    _controller.clear();
    setState(() {
      _results = [];
      _youtubeVideos = [];
      _hasSearched = false;
      _isLoading = false;
      _errorMessage = null;
    });
  }

  void _addRecentSearch(String query) {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;

    setState(() {
      _recentSearches.removeWhere(
        (s) => s.toLowerCase() == trimmed.toLowerCase(),
      );
      _recentSearches.insert(0, trimmed);
      if (_recentSearches.length > 5) {
        _recentSearches.removeLast();
      }
    });
  }

  void _pickQuery(String term) {
    _debounce?.cancel();
    _controller.text = term;
    _controller.selection = TextSelection.collapsed(offset: term.length);
    _searchMeals(term);
  }

  Future<void> _searchMeals(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.isEmpty) {
      _clearSearch();
      return;
    }

    _addRecentSearch(query);
    final currentRequest = ++_requestId;
    final lang = context.read<AppState>().preferredLanguage;

    setState(() {
      _hasSearched = true;
      _isLoading = true;
      _errorMessage = null;
      _youtubeVideos = [];
    });

    try {
      final results = await Future.wait([
        _api.searchMeals(query),
        _api.searchYoutubeVideos(query, language: lang),
      ]);

      if (!mounted || currentRequest != _requestId) return;
      setState(() {
        _results = results[0] as List<Meal>;
        _youtubeVideos = results[1] as List<YoutubeVideo>;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted || currentRequest != _requestId) return;
      setState(() {
        _errorMessage = error.message;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || currentRequest != _requestId) return;
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _selectArea(String area, {bool forceRefresh = false}) async {
    _clearSearch();
    setState(() {
      _selectedArea = area;
      _hasSearched = false;
      _errorMessage = null;
    });

    if (area == _allArea) return;

    setState(() => _isLoading = true);

    try {
      final meals =
          await _api.getMealsByArea(area, forceRefresh: forceRefresh);
      if (forceRefresh) meals.shuffle();
      if (!mounted || _selectedArea != area) return;
      setState(() {
        _results = meals;
        _isLoading = false;
      });
    } on ApiException catch (error) {
      if (!mounted || _selectedArea != area) return;
      setState(() {
        _errorMessage = error.message;
        _isLoading = false;
      });
    }
  }

  Future<void> _refreshFeed() async {
    _api.clearCache();

    if (_hasSearched) {
      await _searchMeals(_controller.text);
    } else if (_selectedArea != _allArea) {
      await _selectArea(_selectedArea, forceRefresh: true);
    } else {
      setState(() {
        _seenMealIds.clear();
        _infiniteMeals.clear();
        _nextLetterIndex = 0;
        _hasMoreLetters = true;
      });

      // Mix in fresh random dishes on refresh for discovery
      try {
        final randomMeals = await _api.getRandomMealsList(count: 6);
        if (mounted) {
          setState(() {
            for (final meal in randomMeals) {
              if (_seenMealIds.add(meal.id)) {
                _infiniteMeals.add(meal);
              }
            }
          });
        }
      } catch (_) {}

      await _loadMoreLetters();
    }
  }

  Future<void> _launchYoutubeSearch(String query) async {
    final url = Uri.parse(
      'https://www.youtube.com/results?search_query=${Uri.encodeComponent('$query recipe')}',
    );
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            FlavorNestLogo(size: 32),
            SizedBox(width: 10),
            Text(
              'Explore',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: AnimatedBackground(
        child: RefreshIndicator(
          onRefresh: _refreshFeed,
          child: Column(
            children: [
              // Search Input Field
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.search,
                  onChanged: _onQueryChanged,
                  onSubmitted: (value) {
                    _debounce?.cancel();
                    _searchMeals(value);
                  },
                  decoration: InputDecoration(
                    hintText: 'Explore recipes from around the world...',
                    prefixIcon: const Icon(Icons.search, color: _blue),
                    suffixIcon: _controller.text.isNotEmpty
                        ? IconButton(
                            tooltip: 'Clear',
                            icon: const Icon(Icons.clear, color: _red),
                            onPressed: _clearSearch,
                          )
                        : null,
                    filled: true,
                    fillColor: _blue.withValues(alpha: isDark ? 0.16 : 0.08),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(22),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              // Horizontal Country Filter Chips
              if (!_hasSearched)
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Center(
                          child: ActionChip(
                            avatar: const Icon(Icons.restaurant,
                                size: 16, color: Color(0xFFE8590C)),
                            label: const Text('TN Kitchen (தமிழ்நாட்டு)'),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      const TnKitchenScreen(),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      for (final area in _areas)
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Center(
                            child: ChoiceChip(
                              avatar: Icon(
                                area == _allArea ? Icons.public : Icons.flag,
                                size: 16,
                                color: area == _selectedArea
                                    ? theme.colorScheme.onSecondaryContainer
                                    : theme.colorScheme.primary,
                              ),
                              label: Text(area),
                              selected: area == _selectedArea,
                              onSelected: (_) => _selectArea(area),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),

              const SizedBox(height: 8),

              // Feed Content
              Expanded(child: _buildFeedBody(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeedBody(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return StatusView(
        icon: Icons.wifi_off,
        title: 'Could not load recipes',
        message: _errorMessage!,
        onRetry: _refreshFeed,
      );
    }

    // Showing search results or specific area meals
    if (_hasSearched || _selectedArea != _allArea) {
      if (_results.isEmpty && _youtubeVideos.isEmpty) {
        final query = _hasSearched
            ? _controller.text.trim()
            : '$_selectedArea food';
        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatusView(
                  icon: Icons.no_meals,
                  title: 'No recipes found',
                  message: 'No matches found for "$query".',
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => _launchYoutubeSearch(query),
                  icon: const Icon(Icons.smart_display, color: Colors.red),
                  label: const Text('Find it on YouTube'),
                ),
              ],
            ),
          ),
        );
      }

      return _buildCenteredFeed(_results);
    }

    // Default "All" Explore Feed: includes Quick Ideas, Recent Searches, and Infinite Scroll
    return ListView(
      controller: _scrollController,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
      children: [
        // Quick Ideas Chips
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Popular Ideas',
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final idea in _ideas)
                      InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => _pickQuery(idea.label),
                        child: Container(
                          padding: const EdgeInsets.fromLTRB(6, 5, 12, 5),
                          decoration: BoxDecoration(
                            color: idea.color
                                .withValues(alpha: theme.brightness == Brightness.dark ? 0.2 : 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 12,
                                backgroundColor: idea.color,
                                child: Icon(
                                  idea.icon,
                                  size: 14,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                idea.label,
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),

                // Recent Searches
                if (_recentSearches.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Recent Searches',
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      TextButton(
                        onPressed: () => setState(() => _recentSearches.clear()),
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final term in _recentSearches)
                        InputChip(
                          avatar: const Icon(Icons.history, size: 16),
                          label: Text(term),
                          onPressed: () => _pickQuery(term),
                          onDeleted: () {
                            setState(() => _recentSearches.remove(term));
                          },
                        ),
                    ],
                  ),
                ],

                const SizedBox(height: 20),
                Text(
                  'Global Dish Feed',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),

        // Infinite Video Cards Feed
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              children: [
                for (var i = 0; i < _infiniteMeals.length; i++)
                  VideoCard(meal: _infiniteMeals[i])
                      .animate()
                      .fadeIn(delay: (i % 4 * 40).ms, duration: 240.ms)
                      .slideY(begin: 0.05, end: 0),

                if (_isLoadingMoreLetters)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCenteredFeed(List<Meal> meals) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            // YouTube Video Tutorials Section
            if (_hasSearched && _youtubeVideos.isNotEmpty) ...[
              Row(
                children: [
                  const Icon(Icons.smart_display, color: Colors.red, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    'YouTube Video Tutorials',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              for (final video in _youtubeVideos)
                YoutubeVideoCard(video: video),
              const SizedBox(height: 20),
            ],

            // Related Recipes Section
            if (meals.isNotEmpty) ...[
              if (_hasSearched && _youtubeVideos.isNotEmpty) ...[
                Row(
                  children: [
                    Icon(
                      Icons.restaurant_menu,
                      color: Theme.of(context).colorScheme.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Related Recipes (${meals.length})',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
              for (var i = 0; i < meals.length; i++)
                VideoCard(meal: meals[i])
                    .animate()
                    .fadeIn(delay: (i % 4 * 40).ms, duration: 240.ms)
                    .slideY(begin: 0.05, end: 0),
            ],
          ],
        ),
      ),
    );
  }
}
