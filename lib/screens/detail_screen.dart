import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../models/meal.dart';
import '../providers/app_state.dart';
import '../services/meal_api.dart';
import '../widgets/status_view.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.meal});

  final Meal meal;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  static const Color _orange = Color(0xFFE8590C);
  static const Color _pink = Color(0xFFD6336C);
  static const Color _blue = Color(0xFF1971C2);
  static const Color _green = Color(0xFF2F9E44);
  static const Color _purple = Color(0xFF7048E8);
  static const Color _teal = Color(0xFF0C8599);

  final MealApi _api = MealApi();
  final Set<int> _tickedIngredients = {};

  late Meal _meal;
  bool _isLoading = false;
  String? _errorMessage;
  bool _showSuccessCelebration = false;

  YoutubePlayerController? _youtubeController;
  String? _youtubeVideoId;
  bool _showVideoPlayer = true;

  @override
  void initState() {
    super.initState();
    _meal = widget.meal;

    if (_meal.youtubeUrl.isNotEmpty) {
      _setupYoutubePlayer(_meal.youtubeUrl);
    }

    // Load full details when opened from a summary list without instructions.
    if (_meal.instructions.trim().isEmpty) {
      _loadMealDetails();
    }
  }

  @override
  void dispose() {
    _youtubeController?.close();
    super.dispose();
  }

  /// Extracts the YouTube video ID from watch, share, shorts or embed URLs.
  String? _extractYoutubeId(String rawUrl) {
    final trimmed = rawUrl.trim();
    if (trimmed.isEmpty) return null;

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return null;

    // Standard watch URL: https://www.youtube.com/watch?v=VIDEO_ID
    final vParam = uri.queryParameters['v'];
    if (vParam != null && vParam.trim().isNotEmpty) {
      return vParam.trim();
    }

    // Short URL: https://youtu.be/VIDEO_ID
    final host = uri.host.toLowerCase();
    if (host.contains('youtu.be') && uri.pathSegments.isNotEmpty) {
      final id = uri.pathSegments.first.trim();
      if (id.isNotEmpty) return id;
    }

    // Embed / shorts / live URLs: https://www.youtube.com/embed/VIDEO_ID
    if (uri.pathSegments.length >= 2 &&
        (uri.pathSegments[0] == 'embed' ||
            uri.pathSegments[0] == 'shorts' ||
            uri.pathSegments[0] == 'live')) {
      final id = uri.pathSegments[1].trim();
      if (id.isNotEmpty) return id;
    }

    return null;
  }

  void _setupYoutubePlayer(String youtubeUrl) {
    final videoId = _extractYoutubeId(youtubeUrl);
    if (videoId == null || videoId == _youtubeVideoId) return;

    _youtubeController?.close();
    _youtubeVideoId = videoId;
    _youtubeController = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        mute: false,
      ),
    );
  }

  Future<void> _loadMealDetails() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final fullMeal = await _api.getMealById(widget.meal.id);
      if (!mounted) return;
      _setupYoutubePlayer(fullMeal.youtubeUrl);
      setState(() {
        _meal = fullMeal;
        _isLoading = false;
      });
      if (mounted) {
        context.read<AppState>().addToWatchHistory(_meal);
      }
    } on ApiException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorMessage = error.message;
        _isLoading = false;
      });
    }
  }

  void _toggleFavorite() {
    context.read<AppState>().toggleFavorite(_meal);
  }

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.watch<AppState>().isFavorite(_meal.id);
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 280,
                pinned: true,
                leading: Padding(
                  padding: const EdgeInsets.all(8),
                  child: CircleAvatar(
                    backgroundColor: theme.colorScheme.surface.withValues(alpha: 0.9),
                    child: IconButton(
                      tooltip: 'Back',
                      icon: const Icon(Icons.arrow_back, color: _purple),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
                actions: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: CircleAvatar(
                      backgroundColor:
                          theme.colorScheme.surface.withValues(alpha: 0.9),
                      child: IconButton(
                        tooltip: isFavorite ? 'Remove from saved' : 'Save recipe',
                        onPressed: _toggleFavorite,
                        icon: Icon(
                          isFavorite ? Icons.favorite : Icons.favorite_border,
                          key: ValueKey(isFavorite),
                          color: _pink,
                        )
                            .animate()
                            .scale(
                              begin: const Offset(0.7, 0.7),
                              end: const Offset(1, 1),
                              duration: 220.ms,
                              curve: Curves.easeOutBack,
                            ),
                      ),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'meal-${widget.meal.id}',
                        child: Image.network(
                          _meal.thumbnail,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: _purple.withValues(alpha: 0.12),
                              child: const Icon(
                                Icons.broken_image,
                                size: 56,
                                color: _purple,
                              ),
                            );
                          },
                        ),
                      ),
                      IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.35),
                              ],
                              stops: const [0.6, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverToBoxAdapter(
                  child: _buildBody(context),
                ),
              ),
            ],
          ),

          // Celebration Success Banner Overlay (shows for 2 seconds when all ingredients are ticked off)
          if (_showSuccessCelebration)
            Positioned(
              top: 100,
              left: 16,
              right: 16,
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(20),
                color: _green,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Row(
                    children: [
                      const Icon(Icons.celebration, color: Colors.white, size: 32),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Wow, you done successfully! 🎉',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'All ${_meal.ingredients.length} ingredients prepped & ticked!',
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              )
                  .animate()
                  .fadeIn(duration: 200.ms)
                  .slideY(begin: -0.5, end: 0)
                  .shimmer(duration: 1.seconds),
            ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final theme = Theme.of(context);

    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return StatusView(
        icon: Icons.wifi_off,
        title: 'Could not load recipe',
        message: _errorMessage!,
        onRetry: _loadMealDetails,
      );
    }

    if (_meal.ingredients.isEmpty && _meal.instructions.trim().isEmpty) {
      return StatusView(
        icon: Icons.no_meals,
        title: 'No details available',
        message: 'This recipe has no ingredients or instructions listed.',
        onRetry: _loadMealDetails,
      );
    }

    final steps = _meal.instructions
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _meal.name,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        if (_meal.category.isNotEmpty || _meal.area.isNotEmpty) ...[
          const SizedBox(height: 12),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              if (_meal.category.isNotEmpty)
                _buildBadgeChip(
                  context: context,
                  icon: Icons.category,
                  label: _meal.category,
                  color: _pink,
                ),
              if (_meal.area.isNotEmpty)
                _buildBadgeChip(
                  context: context,
                  icon: Icons.public,
                  label: _meal.area,
                  color: _green,
                ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        _buildVideoCard(context),
        if (_meal.ingredients.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildTintedCard(
            context: context,
            accent: _orange,
            icon: Icons.restaurant_menu,
            title: 'Ingredients (${_meal.ingredients.length})',
            child: Column(
              children: [
                for (var i = 0; i < _meal.ingredients.length; i++) ...[
                  InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () {
                      setState(() {
                        if (_tickedIngredients.contains(i)) {
                          _tickedIngredients.remove(i);
                        } else {
                          _tickedIngredients.add(i);
                          if (_tickedIngredients.length ==
                                  _meal.ingredients.length &&
                              _meal.ingredients.isNotEmpty) {
                            _showSuccessCelebration = true;
                            Future.delayed(const Duration(seconds: 2), () {
                              if (mounted) {
                                setState(() => _showSuccessCelebration = false);
                              }
                            });
                          }
                        }
                      });
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 4,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            _tickedIngredients.contains(i)
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            size: 20,
                            color: _tickedIngredients.contains(i)
                                ? _green
                                : _orange,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _meal.ingredients[i],
                              style: theme.textTheme.bodyLarge?.copyWith(
                                decoration: _tickedIngredients.contains(i)
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (i < _meal.ingredients.length - 1)
                    const Divider(height: 1),
                ],
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 60.ms, duration: 240.ms)
              .slideY(begin: 0.04, end: 0),
        ],
        if (steps.isNotEmpty) ...[
          const SizedBox(height: 16),
          _buildTintedCard(
            context: context,
            accent: _purple,
            icon: Icons.menu_book,
            title: 'Instructions',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < steps.length; i++) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 12,
                        backgroundColor: _purple,
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          steps[i],
                          style: theme.textTheme.bodyLarge?.copyWith(
                            height: 1.55,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (i < steps.length - 1) const SizedBox(height: 12),
                ],
              ],
            ),
          )
              .animate()
              .fadeIn(delay: 120.ms, duration: 240.ms)
              .slideY(begin: 0.04, end: 0),
        ],
        const SizedBox(height: 24),
      ],
    );
  }

  Widget _buildVideoCard(BuildContext context) {
    final theme = Theme.of(context);
    final controller = _youtubeController;

    if (controller == null) {
      return _buildTintedCard(
        context: context,
        accent: _teal,
        icon: Icons.videocam_off,
        title: 'Video Tutorial',
        child: Text(
          'No YouTube video is available for this recipe. Follow the ingredients and steps below to cook it!',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ).animate().fadeIn(duration: 240.ms).slideY(begin: 0.04, end: 0);
    }

    return _buildTintedCard(
      context: context,
      accent: _blue,
      icon: Icons.ondemand_video,
      title: 'Video Tutorial',
      trailing: TextButton(
        onPressed: () {
          setState(() => _showVideoPlayer = !_showVideoPlayer);
        },
        child: Text(_showVideoPlayer ? 'Hide' : 'Watch'),
      ),
      child: _showVideoPlayer
          ? ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: YoutubePlayer(
                controller: controller,
                aspectRatio: 16 / 9,
              ),
            )
          : const SizedBox.shrink(),
    ).animate().fadeIn(duration: 240.ms).slideY(begin: 0.04, end: 0);
  }

  Widget _buildTintedCard({
    required BuildContext context,
    required Color accent,
    required IconData icon,
    required String title,
    required Widget child,
    Widget? trailing,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: isDark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: accent.withValues(alpha: 0.22)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: accent.withValues(alpha: 0.2),
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildBadgeChip({
    required BuildContext context,
    required IconData icon,
    required String label,
    required Color color,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.12),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
          ),
        ],
      ),
    );
  }
}
