import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/meal.dart';
import '../providers/app_state.dart';
import '../widgets/animated_background.dart';
import '../widgets/flavor_nest_logo.dart';
import '../widgets/status_view.dart';
import 'detail_screen.dart';

class WatchedScreen extends StatelessWidget {
  const WatchedScreen({super.key});

  static const Color _teal = Color(0xFF0C8599);
  static const Color _red = Color(0xFFC92A2A);
  static const Color _purple = Color(0xFF7048E8);
  static const Color _green = Color(0xFF2F9E44);
  static const Color _blue = Color(0xFF1971C2);

  Future<void> _confirmClearHistory(BuildContext context) async {
    final appState = context.read<AppState>();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          icon: const CircleAvatar(
            radius: 24,
            backgroundColor: _red,
            child: Icon(Icons.delete_sweep, color: Colors.white, size: 26),
          ),
          title: const Text('Clear watch history?'),
          content: const Text(
            'This will remove all previously viewed recipes from your watch history.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: _red),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Clear all'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    await appState.clearWatchHistory();
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Watch history cleared.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final watchHistory = context.watch<AppState>().watchHistory;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const FlavorNestLogo(size: 32),
            const SizedBox(width: 10),
            Text(watchHistory.isEmpty
                ? 'Watch History'
                : 'Watch History (${watchHistory.length})'),
          ],
        ),
        actions: [
          if (watchHistory.isNotEmpty)
            IconButton(
              tooltip: 'Clear watch history',
              icon: const Icon(Icons.delete_sweep, color: _red),
              onPressed: () => _confirmClearHistory(context),
            ),
          const SizedBox(width: 4),
        ],
      ),
      body: AnimatedBackground(
        child: watchHistory.isEmpty
            ? const StatusView(
                icon: Icons.history,
                title: 'No watch history yet',
                message: 'Recipes you view and explore will appear here automatically.',
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
                itemCount: watchHistory.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  return _buildWatchedCard(
                    context,
                    watchHistory[index],
                    index,
                  );
                },
              ),
      ),
    );
  }

  Widget _buildWatchedCard(BuildContext context, Meal meal, int index) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Material(
      color: _teal.withValues(alpha: isDark ? 0.16 : 0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: _teal.withValues(alpha: 0.22)),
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
                  tag: 'watched-${meal.id}-$index',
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
                            icon: Icons.category,
                            text: meal.category,
                            color: _purple,
                          ),
                        if (meal.area.isNotEmpty)
                          _buildMiniTag(
                            context: context,
                            icon: Icons.public,
                            text: meal.area,
                            color: _green,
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
                  Icons.history,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(delay: (index % 6 * 40).ms, duration: 240.ms)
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
