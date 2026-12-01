import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/animated_background.dart';
import '../widgets/flavor_nest_logo.dart';
import '../widgets/meal_card.dart';
import '../widgets/status_view.dart';
import 'detail_screen.dart';
import 'tn_kitchen_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _orange = Color(0xFFE8590C);
  static const Color _amber = Color(0xFFF59F00);
  static const Color _pink = Color(0xFFD6336C);
  static const Color _purple = Color(0xFF7048E8);

  final MealApi _api = MealApi();
  final ScrollController _categoryScroll = ScrollController();

  List<String> _categories = [];
  String _selected = 'All';
  late Future<List<Meal>> _meals;
  bool _loadingRandom = false;

  Timer? _tickerTimer;
  int _tickerIndex = 0;

  List<Meal> _notifications = [];
  bool _hasUnreadNotifications = true;

  static const List<String> _foodNews = [
    '🔥 Public Food Arrival: Crispy Fish Fry & Dum Biryani (Live)',
    '💡 Chef Tip: Marinate chicken with yogurt for extra tenderness',
    '🇮🇳 Indian Market: Fresh tomatoes & onions at best prices today',
    '✨ AI Help Desk: Check current grocery prices & Amazon/Flipkart deals',
    '🥑 Health Tip: Add fresh greens and olive oil to your salads',
  ];

  @override
  void initState() {
    super.initState();
    _meals = _loadInitialMeals();
    _loadCategories();
    _loadPublicNotifications();

    // Cycle news and tips every 1 second
    _tickerTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {
          _tickerIndex = (_tickerIndex + 1) % _foodNews.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _categoryScroll.dispose();
    _tickerTimer?.cancel();
    super.dispose();
  }

  Future<List<Meal>> _loadInitialMeals() async {
    return _api.getRandomMealsList(count: 12);
  }

  Future<void> _loadPublicNotifications() async {
    try {
      final freshMeals = await _api.getRandomMealsList(count: 4);
      if (!mounted) return;
      setState(() {
        _notifications = freshMeals;
      });
    } catch (_) {}
  }

  IconData _iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'all':
        return Icons.grid_view_rounded;
      case 'beef':
        return Icons.kebab_dining;
      case 'chicken':
        return Icons.dinner_dining;
      case 'dessert':
        return Icons.icecream;
      case 'lamb':
        return Icons.outdoor_grill;
      case 'pasta':
        return Icons.ramen_dining;
      case 'pork':
        return Icons.lunch_dining;
      case 'seafood':
        return Icons.set_meal;
      case 'side':
        return Icons.rice_bowl;
      case 'starter':
        return Icons.tapas;
      case 'vegan':
        return Icons.eco;
      case 'vegetarian':
        return Icons.soup_kitchen;
      case 'breakfast':
        return Icons.breakfast_dining;
      case 'goat':
        return Icons.local_dining;
      default:
        return Icons.restaurant_menu;
    }
  }

  void _scrollCategories(double offset) {
    if (!_categoryScroll.hasClients) return;
    final target = (_categoryScroll.offset + offset).clamp(
      0.0,
      _categoryScroll.position.maxScrollExtent,
    );
    _categoryScroll.animateTo(
      target,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOut,
    );
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await _api.getCategories();
      if (!mounted) return;
      setState(() => _categories = ['All', ...categories]);
    } on ApiException {
      // Ignored
    }
  }

  void _selectCategory(String category) {
    setState(() {
      _selected = category;
      if (category == 'All') {
        _meals = _api.getRandomMealsList(count: 12);
      } else {
        _meals = _api.getMealsByCategory(category, forceRefresh: true);
      }
    });
  }

  void _retry() {
    _selectCategory(_selected);
    _loadCategories();
  }

  Future<void> _refresh() async {
    _api.clearCache();
    _loadPublicNotifications();
    setState(() {
      if (_selected == 'All') {
        _meals = _api.getRandomMealsList(count: 12);
      } else {
        _meals = _api.getMealsByCategory(_selected, forceRefresh: true);
      }
    });
    _showMessage('Refreshed with latest live recipes & public arrivals');
  }

  Future<void> _openRandomMeal() async {
    setState(() => _loadingRandom = true);
    try {
      final meal = await _api.getRandomMeal();
      if (!mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => DetailScreen(meal: meal)),
      );
    } on ApiException catch (error) {
      _showMessage(error.message);
    } finally {
      if (mounted) setState(() => _loadingRandom = false);
    }
  }

  void _showMessage(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void _openNotificationsModal() {
    setState(() => _hasUnreadNotifications = false);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;

        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.75,
          ),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  const CircleAvatar(
                    radius: 18,
                    backgroundColor: _orange,
                    child: Icon(Icons.campaign, color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Public Food Arrivals',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'New trending public dishes just arrived worldwide!',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _notifications.isEmpty
                    ? const Center(child: Text('No new public food arrivals right now.'))
                    : ListView.separated(
                        itemCount: _notifications.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final meal = _notifications[index];
                          return Material(
                            color: _purple.withValues(alpha: isDark ? 0.18 : 0.08),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                              side: BorderSide(
                                color: _purple.withValues(alpha: 0.25),
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () {
                                Navigator.of(context).pop();
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => DetailScreen(meal: meal),
                                  ),
                                );
                              },
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(14),
                                      child: Image.network(
                                        meal.thumbnail,
                                        width: 64,
                                        height: 64,
                                        fit: BoxFit.cover,
                                        errorBuilder: (context, error, stackTrace) =>
                                            const Icon(Icons.broken_image),
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _orange,
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: const Text(
                                              'NEW ARRIVAL',
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            meal.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.textTheme.titleMedium
                                                ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          if (meal.area.isNotEmpty)
                                            Text(
                                              '${meal.area} Cuisine',
                                              style: theme.textTheme.bodySmall
                                                  ?.copyWith(
                                                color: theme.colorScheme
                                                    .onSurfaceVariant,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    const Icon(Icons.chevron_right, color: _orange),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const FlavorNestLogo(size: 34),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FlavorNest',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'Cook • Learn • Enjoy',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                tooltip: 'Public food notifications',
                icon: const Icon(Icons.notifications_outlined),
                onPressed: _openNotificationsModal,
              ),
              if (_hasUnreadNotifications)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    width: 10,
                    height: 10,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  )
                      .animate(onPlay: (c) => c.repeat(reverse: true))
                      .scale(
                        begin: const Offset(1, 1),
                        end: const Offset(1.4, 1.4),
                        duration: 600.ms,
                      ),
                ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: AnimatedBackground(
        child: Column(
          children: [
            // Smaller Top Dashboard Rotating Ticker Box (changes every 1 second)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _orange.withValues(alpha: isDark ? 0.28 : 0.15),
                      _pink.withValues(alpha: isDark ? 0.20 : 0.08),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _orange.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 14,
                      backgroundColor: _orange,
                      child: Icon(Icons.bolt, size: 16, color: Colors.white),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _foodNews[_tickerIndex],
                        key: ValueKey(_tickerIndex),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      )
                          .animate()
                          .fadeIn(duration: 400.ms)
                          .slideY(begin: 0.3, end: 0),
                    ),
                  ],
                ),
              ),
            )
                .animate()
                .fadeIn(duration: 220.ms)
                .slideY(begin: 0.04, end: 0),

            // Tamil Nadu Kitchen (தமிழ்நாட்டு சமையல்) Module Feature Banner
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
              child: Material(
                color: _orange.withValues(alpha: isDark ? 0.35 : 0.12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                  side: BorderSide(
                    color: _orange.withValues(alpha: 0.35),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const TnKitchenScreen(),
                      ),
                    );
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 20,
                          backgroundColor: _orange,
                          child: Icon(Icons.restaurant, color: Colors.white, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Tamil Nadu Kitchen · தமிழ்நாட்டு சமையல்',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: _orange,
                                ),
                              ),
                              Text(
                                '7 Regions · Festival Menus · Paati Tips · Guest Scaler',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.arrow_forward_ios, size: 16, color: _orange),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Category Filter Pills with Scroll Buttons
            if (_categories.isNotEmpty)
              Container(
                height: 54,
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Scroll left',
                      icon: const Icon(Icons.chevron_left, size: 20),
                      onPressed: () => _scrollCategories(-220),
                    ),
                    Expanded(
                      child: ListView.separated(
                        controller: _categoryScroll,
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        itemCount: _categories.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (context, index) {
                          final category = _categories[index];
                          final isSelected = category == _selected;
                          return Center(
                            child: ChoiceChip(
                              showCheckmark: false,
                              avatar: Icon(
                                _iconForCategory(category),
                                size: 16,
                                color: isSelected
                                    ? Colors.white
                                    : theme.colorScheme.primary,
                              ),
                              label: Text(
                                category,
                                style: TextStyle(
                                  fontWeight: isSelected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected ? Colors.white : null,
                                ),
                              ),
                              selectedColor: _orange,
                              selected: isSelected,
                              onSelected: (_) => _selectCategory(category),
                            ),
                          );
                        },
                      ),
                    ),
                    IconButton(
                      tooltip: 'Scroll right',
                      icon: const Icon(Icons.chevron_right, size: 20),
                      onPressed: () => _scrollCategories(220),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 6),

            // Recipe Grid Content
            Expanded(
              child: FutureBuilder<List<Meal>>(
                future: _meals,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: 12),
                          Text(
                            'Discovering recipes...',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                  if (snapshot.hasError) {
                    return StatusView(
                      icon: Icons.wifi_off,
                      title: 'Could not load recipes',
                      message: '${snapshot.error}',
                      onRetry: _retry,
                    );
                  }
                  final meals = snapshot.data ?? [];
                  if (meals.isEmpty) {
                    return StatusView(
                      icon: Icons.no_meals,
                      title: 'No recipes found',
                      onRetry: _retry,
                    );
                  }
                  return Stack(
                    children: [
                      Column(
                        children: [
                          // Recipe Count Header Badge
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 2, 16, 6),
                            child: Row(
                              children: [
                                Icon(
                                  _iconForCategory(_selected),
                                  size: 18,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _selected == 'All'
                                      ? 'Featured Dishes'
                                      : _selected,
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.secondaryContainer,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    '${meals.length} recipes',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color:
                                          theme.colorScheme.onSecondaryContainer,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: RefreshIndicator(
                              onRefresh: _refresh,
                              child: MealGrid(meals: meals),
                            ),
                          ),
                        ],
                      ),

                      // Floating Surprise Me Button Bar
                      Positioned(
                        bottom: 20,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(28),
                            onTap: _loadingRandom ? null : _openRandomMeal,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [_orange, _amber],
                                ),
                                borderRadius: BorderRadius.circular(28),
                                boxShadow: [
                                  BoxShadow(
                                    color: _orange.withValues(alpha: 0.45),
                                    blurRadius: 16,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.auto_awesome,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    _loadingRandom
                                        ? 'Finding Recipe...'
                                        : 'Surprise me',
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ).animate().scale(
                                begin: const Offset(0.95, 0.95),
                                end: const Offset(1, 1),
                                duration: 1.seconds,
                                curve: Curves.easeInOut,
                              ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
