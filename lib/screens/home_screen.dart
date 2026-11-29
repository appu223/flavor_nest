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
  final MealApi _api = MealApi();
  final ScrollController _categoryScroll = ScrollController();

  List<String> _categories = [];
  String _selected = 'Chicken';
  late Future<List<Meal>> _meals;
  bool _loadingRandom = false;

  @override
  void initState() {
    super.initState();
    _meals = _api.getMealsByCategory(_selected);
    _loadCategories();
  }

  @override
  void dispose() {
    _categoryScroll.dispose();
    super.dispose();
  }

  IconData _iconForCategory(String category) {
    switch (category.toLowerCase()) {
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
      setState(() => _categories = categories);
    } on ApiException {
      // The recipe area below already shows the error and a retry button.
    }
  }

  void _selectCategory(String category) {
    setState(() {
      _selected = category;
      _meals = _api.getMealsByCategory(category);
    });
  }

  void _retry() {
    _selectCategory(_selected);
    _loadCategories();
  }

  Future<void> _refresh() async {
    final category = _selected;
    try {
      final meals = await _api.getMealsByCategory(category);
      // Shuffle on each refresh so users discover new dishes at the top
      meals.shuffle();
      if (!mounted || category != _selected) return;
      setState(() {
        _meals = Future.value(meals);
      });
      _showMessage('Refreshed $category recipes');
    } on ApiException catch (error) {
      _showMessage(error.message);
    }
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

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            FlavorNestLogo(size: 32),
            SizedBox(width: 10),
            Text(
              'FlavorNest',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh recipes',
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _loadingRandom ? null : _openRandomMeal,
        icon: _loadingRandom
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const Icon(Icons.auto_awesome),
        label: Text(_loadingRandom ? 'Finding...' : 'Surprise me'),
      ),
      body: AnimatedBackground(
        child: Column(
          children: [
            if (_categories.isNotEmpty)
              Container(
                height: 62,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Scroll left',
                      icon: const Icon(Icons.chevron_left),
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
                                size: 18,
                                color: isSelected
                                    ? theme.colorScheme.onPrimary
                                    : theme.colorScheme.primary,
                              ),
                              label: Text(
                                category,
                                style: TextStyle(
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? theme.colorScheme.onPrimary
                                      : null,
                                ),
                              ),
                              selectedColor: theme.colorScheme.primary,
                              selected: isSelected,
                              onSelected: (_) => _selectCategory(category),
                            ),
                          );
                        },
                      ),
                    ),
                    IconButton(
                      tooltip: 'Scroll right',
                      icon: const Icon(Icons.chevron_right),
                      onPressed: () => _scrollCategories(220),
                    ),
                  ],
                ),
              ),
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
                            'Loading $_selected recipes...',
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
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
                        child: Row(
                          children: [
                            Icon(
                              _iconForCategory(_selected),
                              size: 18,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _selected,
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
                                  color: theme.colorScheme.onSecondaryContainer,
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
