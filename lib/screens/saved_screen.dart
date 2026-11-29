import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/meal.dart';
import '../providers/app_state.dart';
import '../widgets/animated_background.dart';
import '../widgets/flavor_nest_logo.dart';
import '../widgets/status_view.dart';
import 'detail_screen.dart';
import 'watched_screen.dart';

class SavedScreen extends StatefulWidget {
  const SavedScreen({super.key});

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  static const Color _orange = Color(0xFFE8590C);
  static const Color _pink = Color(0xFFD6336C);
  static const Color _blue = Color(0xFF1971C2);
  static const Color _green = Color(0xFF2F9E44);
  static const Color _purple = Color(0xFF7048E8);
  static const Color _teal = Color(0xFF0C8599);
  static const Color _amber = Color(0xFFE67700);
  static const Color _lime = Color(0xFF5C940D);
  static const Color _red = Color(0xFFC92A2A);

  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'All';
  bool _sortAlphabetical = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  ({IconData icon, Color color}) _styleForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'all':
        return (icon: Icons.favorite, color: _pink);
      case 'chicken':
        return (icon: Icons.kebab_dining, color: _orange);
      case 'seafood':
        return (icon: Icons.set_meal, color: _blue);
      case 'vegetarian':
        return (icon: Icons.grass, color: _green);
      case 'dessert':
        return (icon: Icons.cake, color: _pink);
      case 'breakfast':
        return (icon: Icons.free_breakfast, color: _amber);
      case 'pasta':
        return (icon: Icons.ramen_dining, color: _purple);
      case 'beef':
        return (icon: Icons.lunch_dining, color: _red);
      case 'vegan':
        return (icon: Icons.spa, color: _teal);
      case 'side':
        return (icon: Icons.rice_bowl, color: _lime);
      default:
        return (icon: Icons.restaurant_menu, color: _orange);
    }
  }

  void _deleteWithUndo(BuildContext context, Meal meal) {
    final appState = context.read<AppState>();
    appState.toggleFavorite(meal);

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text('Removed "${meal.name}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              if (!appState.isFavorite(meal.id)) {
                appState.toggleFavorite(meal);
              }
            },
          ),
        ),
      );
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() => _selectedCategory = 'All');
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.watch<AppState>().favorites;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final categories = <String>{'All'};
    for (final meal in favorites) {
      if (meal.category.isNotEmpty) {
        categories.add(meal.category);
      }
    }

    final activeCategory =
        categories.contains(_selectedCategory) ? _selectedCategory : 'All';
    final query = _searchController.text.trim().toLowerCase();

    final visibleMeals = favorites.where((meal) {
      final matchesCategory =
          activeCategory == 'All' || meal.category == activeCategory;
      final matchesQuery = query.isEmpty ||
          meal.name.toLowerCase().contains(query) ||
          meal.category.toLowerCase().contains(query) ||
          meal.area.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    if (_sortAlphabetical) {
      visibleMeals.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    } else {
      visibleMeals.setAll(0, visibleMeals.reversed.toList());
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const FlavorNestLogo(size: 32),
            const SizedBox(width: 10),
            Text(favorites.isEmpty ? 'Saved' : 'Saved (${favorites.length})'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Watch history',
            icon: const Icon(Icons.history, color: _teal),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const WatchedScreen()),
              );
            },
          ),
          if (favorites.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  setState(() => _sortAlphabetical = !_sortAlphabetical);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: _purple.withValues(alpha: isDark ? 0.24 : 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.sort, size: 16, color: _purple),
                      const SizedBox(width: 4),
                      Text(
                        _sortAlphabetical ? 'A–Z' : 'Recent',
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
      body: AnimatedBackground(
        child: favorites.isEmpty
            ? const StatusView(
                icon: Icons.favorite_border,
                title: 'No saved recipes yet',
                message: 'Tap the heart on any recipe to save it here.',
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                    child: Column(
                      children: [
                        TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            hintText: 'Search your saved recipes...',
                            prefixIcon: const Icon(Icons.search, color: _blue),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    tooltip: 'Clear',
                                    icon: const Icon(Icons.clear, color: _red),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() {});
                                    },
                                  )
                                : null,
                            filled: true,
                            fillColor:
                                _pink.withValues(alpha: isDark ? 0.16 : 0.08),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(22),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                        if (categories.length > 1) ...[
                          const SizedBox(height: 10),
                          SizedBox(
                            height: 42,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: categories.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 8),
                              itemBuilder: (context, index) {
                                final category = categories.elementAt(index);
                                final style = _styleForCategory(category);
                                final isSelected = activeCategory == category;

                                return InkWell(
                                  borderRadius: BorderRadius.circular(22),
                                  onTap: () {
                                    setState(() => _selectedCategory = category);
                                  },
                                  child: Container(
                                    padding:
                                        const EdgeInsets.fromLTRB(6, 4, 12, 4),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? style.color
                                          : style.color.withValues(
                                              alpha: isDark ? 0.2 : 0.12,
                                            ),
                                      borderRadius: BorderRadius.circular(22),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        CircleAvatar(
                                          radius: 14,
                                          backgroundColor: isSelected
                                              ? Colors.white
                                                  .withValues(alpha: 0.25)
                                              : style.color,
                                          child: Icon(
                                            style.icon,
                                            size: 15,
                                            color: Colors.white,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          category,
                                          style: theme.textTheme.labelLarge
                                              ?.copyWith(
                                            fontWeight: FontWeight.w600,
                                            color: isSelected
                                                ? Colors.white
                                                : null,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    child: Row(
                      children: [
                        const Icon(Icons.swipe_left, size: 16, color: _pink),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Swipe left on a recipe to remove it',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Expanded(
                    child: visibleMeals.isEmpty
                        ? StatusView(
                            icon: Icons.no_meals,
                            title: 'No matching recipes',
                            message:
                                'Try clearing your search text or category filter.',
                            onRetry: _resetFilters,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                            itemCount: visibleMeals.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              return _buildSavedCard(
                                context,
                                visibleMeals[index],
                                index,
                              );
                            },
                          ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildSavedCard(BuildContext context, Meal meal, int index) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final categoryStyle = _styleForCategory(meal.category);

    return Dismissible(
      key: ValueKey(meal.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _deleteWithUndo(context, meal),
      background: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
          color: _red,
          borderRadius: BorderRadius.circular(22),
        ),
        alignment: Alignment.centerRight,
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Delete',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(width: 8),
            Icon(Icons.delete, color: Colors.white),
          ],
        ),
      ),
      child: Material(
        color: _pink.withValues(alpha: isDark ? 0.16 : 0.08),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: _pink.withValues(alpha: 0.22)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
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
                  borderRadius: BorderRadius.circular(18),
                  child: Hero(
                    tag: 'meal-${meal.id}',
                    child: Image.network(
                      meal.thumbnail,
                      width: 78,
                      height: 78,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 78,
                          height: 78,
                          color: _purple.withValues(alpha: 0.15),
                          child: const Icon(
                            Icons.broken_image,
                            color: _purple,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        meal.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          if (meal.category.isNotEmpty)
                            _buildMiniTag(
                              context: context,
                              icon: categoryStyle.icon,
                              text: meal.category,
                              color: categoryStyle.color,
                            ),
                          if (meal.area.isNotEmpty)
                            _buildMiniTag(
                              context: context,
                              icon: Icons.public,
                              text: meal.area,
                              color: _green,
                            ),
                          if (meal.ingredients.isNotEmpty)
                            _buildMiniTag(
                              context: context,
                              icon: Icons.check_circle,
                              text: '${meal.ingredients.length} items',
                              color: _teal,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const CircleAvatar(
                  radius: 17,
                  backgroundColor: _blue,
                  child: Icon(
                    Icons.chevron_right,
                    size: 20,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (index % 6 * 45).ms, duration: 240.ms)
        .slideY(begin: 0.04, end: 0);
  }

  Widget _buildMiniTag({
    required BuildContext context,
    required IconData icon,
    required String text,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.25 : 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
