import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../models/meal.dart';
import '../services/meal_api.dart';
import '../widgets/animated_background.dart';
import '../widgets/flavor_nest_logo.dart';
import '../widgets/meal_card.dart';
import '../widgets/status_view.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _orange = Color(0xFFE8590C);
  static const Color _amber = Color(0xFFF59F00);
  static const Color _pink = Color(0xFFD6336C);

  final MealApi _api = MealApi();
  final ScrollController _categoryScroll = ScrollController();

  List<String> _categories = [];
  String _selected = 'All';
  late Future<List<Meal>> _meals;
  bool _loadingRandom = false;

  @override
  void initState() {
    super.initState();
    _meals = _loadInitialMeals();
    _loadCategories();
  }

  @override
  void dispose() {
    _categoryScroll.dispose();
    super.dispose();
  }

  Future<List<Meal>> _loadInitialMeals() async {
    return _api.getMealsByCategory('Chicken');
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
        _meals = _api.getMealsByCategory(category);
      }
    });
  }

  void _retry() {
    _selectCategory(_selected);
    _loadCategories();
  }

  Future<void> _refresh() async {
    _api.clearCache();
    _selectCategory(_selected);
    _showMessage('Refreshed recipes');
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
                tooltip: 'Notifications',
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {
                  _showMessage('No new notifications');
                },
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Container(
                  width: 9,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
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
            // Hello Foodie Greeting Banner
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      _orange.withValues(alpha: isDark ? 0.35 : 0.18),
                      _pink.withValues(alpha: isDark ? 0.25 : 0.10),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(
                    color: _orange.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                'Hello Foodie!',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Text('👋', style: TextStyle(fontSize: 18)),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Discover delicious recipes made just for you!',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: _openRandomMeal,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                color: _orange,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    'Explore Recipes',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(width: 4),
                                  Icon(
                                    Icons.arrow_forward,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Chef Emoji / Graphic Badge
                    Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        color: _orange.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Center(
                        child: Text(
                          '👨‍🍳',
                          style: TextStyle(fontSize: 36),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
                .animate()
                .fadeIn(duration: 220.ms)
                .slideY(begin: 0.04, end: 0),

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
                      RefreshIndicator(
                        onRefresh: _refresh,
                        child: MealGrid(meals: meals),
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
