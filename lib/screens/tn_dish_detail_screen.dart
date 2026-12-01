import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';

import '../models/tn_dish.dart';
import '../widgets/animated_background.dart';

class TnDishDetailScreen extends StatefulWidget {
  const TnDishDetailScreen({
    super.key,
    required this.dish,
    this.isTamil = false,
  });

  final TnDish dish;
  final bool isTamil;

  @override
  State<TnDishDetailScreen> createState() => _TnDishDetailScreenState();
}

class _TnDishDetailScreenState extends State<TnDishDetailScreen> {
  static const Color _orange = Color(0xFFE8590C);
  static const Color _red = Color(0xFFC92A2A);
  static const Color _green = Color(0xFF2F9E44);
  static const Color _purple = Color(0xFF7048E8);

  late bool _isTamil;
  final Set<int> _checkedIngredients = {};

  // Step Cooking Timer
  Timer? _timer;
  int _timerSeconds = 20 * 60; // 20 minutes default
  bool _isTimerRunning = false;

  @override
  void initState() {
    super.initState();
    _isTamil = widget.isTamil;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleTimer() {
    if (_isTimerRunning) {
      _timer?.cancel();
      setState(() => _isTimerRunning = false);
    } else {
      setState(() => _isTimerRunning = true);
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (_timerSeconds > 0) {
          if (mounted) setState(() => _timerSeconds--);
        } else {
          t.cancel();
          if (mounted) setState(() => _isTimerRunning = false);
        }
      });
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isTimerRunning = false;
      _timerSeconds = 20 * 60;
    });
  }

  String _formatTimer(int totalSeconds) {
    final minutes = totalSeconds ~/ 60;
    final seconds = totalSeconds % 60;
    final mStr = minutes.toString().padLeft(2, '0');
    final sStr = seconds.toString().padLeft(2, '0');
    return '$mStr:$sStr';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dish = widget.dish;
    final isDark = theme.brightness == Brightness.dark;

    final ingredients =
        _isTamil ? dish.ingredientsTamil : dish.ingredientsEnglish;
    final steps = _isTamil ? dish.stepsTamil : dish.stepsEnglish;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isTamil ? dish.tamilName : dish.englishName),
        actions: [
          IconButton(
            tooltip: 'Language',
            icon: const Icon(Icons.language),
            onPressed: () {
              setState(() => _isTamil = !_isTamil);
            },
          ),
        ],
      ),
      body: AnimatedBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Photo Banner
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Image.network(
                    dish.photoUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      color: _orange.withValues(alpha: 0.2),
                      child: const Icon(Icons.restaurant, size: 56, color: _orange),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Title & Badges
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isTamil ? dish.tamilName : dish.englishName,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          _isTamil ? dish.englishName : dish.tamilName,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: dish.isVeg ? _green : _red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      dish.isVeg ? 'VEG' : 'NON-VEG',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Meta Badges: Region, Time, Spice Level
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: const Icon(Icons.location_on, size: 16, color: _orange),
                    label: Text('${dish.region} Region'),
                  ),
                  Chip(
                    avatar: const Icon(Icons.timer, size: 16, color: _orange),
                    label: Text('${dish.timeMinutes} mins'),
                  ),
                  Chip(
                    avatar: const Icon(Icons.local_fire_department,
                        size: 16, color: _red),
                    label: Text(
                      'Spice: ${'●' * dish.spiceLevel}',
                      style: const TextStyle(color: _red, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Interactive Cooking Timer Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _purple.withValues(alpha: isDark ? 0.3 : 0.12),
                      _orange.withValues(alpha: isDark ? 0.2 : 0.08),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: _purple.withValues(alpha: 0.3)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      backgroundColor: _purple,
                      child: Icon(
                        _isTimerRunning ? Icons.pause : Icons.play_arrow,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isTamil ? 'சமையல் டைமர்' : 'Step Cooking Timer',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _formatTimer(_timerSeconds),
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: _purple,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(backgroundColor: _purple),
                      onPressed: _toggleTimer,
                      child: Text(_isTimerRunning
                          ? (_isTamil ? 'நிறுத்து' : 'Pause')
                          : (_isTamil ? 'தொடங்கு' : 'Start Timer')),
                    ),
                    IconButton(
                      icon: const Icon(Icons.refresh),
                      onPressed: _resetTimer,
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 220.ms).slideY(begin: 0.04, end: 0),

              const SizedBox(height: 20),

              // Ingredients Checklist
              _buildSectionTitle(
                context,
                title: _isTamil
                    ? 'தேவையான பொருட்கள் (${ingredients.length})'
                    : 'Ingredients (${ingredients.length})',
                icon: Icons.kitchen,
                color: _orange,
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < ingredients.length; i++)
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () {
                    setState(() {
                      if (_checkedIngredients.contains(i)) {
                        _checkedIngredients.remove(i);
                      } else {
                        _checkedIngredients.add(i);
                      }
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                    child: Row(
                      children: [
                        Icon(
                          _checkedIngredients.contains(i)
                              ? Icons.check_circle
                              : Icons.radio_button_unchecked,
                          color: _checkedIngredients.contains(i) ? _green : _orange,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            ingredients[i],
                            style: theme.textTheme.bodyLarge?.copyWith(
                              decoration: _checkedIngredients.contains(i)
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 24),

              // Preparation Steps
              _buildSectionTitle(
                context,
                title: _isTamil ? 'செய்முறை' : 'Cooking Steps',
                icon: Icons.soup_kitchen,
                color: _purple,
              ),
              const SizedBox(height: 10),
              for (var i = 0; i < steps.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: _purple,
                          child: Text(
                            '${i + 1}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            steps[i],
                            style: theme.textTheme.bodyMedium?.copyWith(
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: color.withValues(alpha: 0.2),
          child: Icon(icon, size: 18, color: color),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
