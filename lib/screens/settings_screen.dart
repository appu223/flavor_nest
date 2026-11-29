import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/app_state.dart';
import '../widgets/animated_background.dart';
import '../widgets/flavor_nest_logo.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const Color _orange = Color(0xFFE8590C);
  static const Color _blue = Color(0xFF1971C2);
  static const Color _green = Color(0xFF2F9E44);
  static const Color _purple = Color(0xFF7048E8);
  static const Color _teal = Color(0xFF0C8599);
  static const Color _amber = Color(0xFFE67700);
  static const Color _red = Color(0xFFC92A2A);

  static const List<({String code, String name, String flag})> _languages = [
    (code: 'en', name: 'English', flag: '🇬🇧'),
    (code: 'es', name: 'Spanish', flag: '🇪🇸'),
    (code: 'hi', name: 'Hindi', flag: '🇮🇳'),
    (code: 'fr', name: 'French', flag: '🇫🇷'),
    (code: 'de', name: 'German', flag: '🇩🇪'),
    (code: 'ta', name: 'Tamil', flag: '🇮🇳'),
    (code: 'it', name: 'Italian', flag: '🇮🇹'),
  ];

  Future<void> _confirmClearFavorites(BuildContext context) async {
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
            child: Icon(Icons.delete_forever, color: Colors.white, size: 26),
          ),
          title: const Text('Clear saved recipes?'),
          content: const Text(
            'This will remove all saved recipes from your device.',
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

    await appState.clearFavorites();
    if (!context.mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All saved recipes cleared.')),
    );
  }

  void _openAboutDialog(BuildContext context) {
    showAboutDialog(
      context: context,
      applicationName: 'FlavorNest',
      applicationVersion: '1.0.0',
      applicationIcon: const CircleAvatar(
        radius: 22,
        backgroundColor: _orange,
        child: Icon(Icons.restaurant_menu, color: Colors.white),
      ),
      children: const [
        Text('Recipe Finder & Meal Saver.'),
        SizedBox(height: 8),
        Text('Recipe data from TheMealDB.'),
        SizedBox(height: 8),
        Text('Developed by Alphonse Niccori, MCA (Web Designer, Android DevOps).'),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final savedCount = appState.favorites.length;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            FlavorNestLogo(size: 32),
            SizedBox(width: 10),
            Text(
              'Settings',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
      body: AnimatedBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Theme Option Card
            _buildTintedCard(
              context: context,
              accent: _purple,
              title: 'Theme',
              child: Column(
                children: [
                  _buildThemeOption(
                    context: context,
                    mode: ThemeMode.system,
                    currentMode: appState.themeMode,
                    icon: Icons.brightness_auto,
                    color: _purple,
                    label: 'System',
                    subtitle: 'Match device appearance',
                    onTap: () => appState.setThemeMode(ThemeMode.system),
                  ),
                  const SizedBox(height: 8),
                  _buildThemeOption(
                    context: context,
                    mode: ThemeMode.light,
                    currentMode: appState.themeMode,
                    icon: Icons.light_mode,
                    color: _amber,
                    label: 'Light',
                    subtitle: 'Bright daytime look',
                    onTap: () => appState.setThemeMode(ThemeMode.light),
                  ),
                  const SizedBox(height: 8),
                  _buildThemeOption(
                    context: context,
                    mode: ThemeMode.dark,
                    currentMode: appState.themeMode,
                    icon: Icons.dark_mode,
                    color: _blue,
                    label: 'Dark',
                    subtitle: 'Easy on the eyes at night',
                    onTap: () => appState.setThemeMode(ThemeMode.dark),
                  ),
                ],
              ),
            ).animate().fadeIn(duration: 220.ms).slideY(begin: 0.04, end: 0),

            const SizedBox(height: 16),

            // Video Language Preference Card
            _buildTintedCard(
              context: context,
              accent: _blue,
              title: 'Preferred Video Language',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final lang in _languages)
                    ChoiceChip(
                      avatar: Text(lang.flag, style: const TextStyle(fontSize: 14)),
                      label: Text(lang.name),
                      selected: appState.preferredLanguage == lang.code,
                      onSelected: (_) => appState.setPreferredLanguage(lang.code),
                    ),
                ],
              ),
            )
                .animate()
                .fadeIn(delay: 40.ms, duration: 220.ms)
                .slideY(begin: 0.04, end: 0),

            const SizedBox(height: 16),

            // Clear Saved Recipes Card
            _buildTintedCard(
              context: context,
              accent: _red,
              title: 'Saved Recipes',
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const CircleAvatar(
                  radius: 20,
                  backgroundColor: _red,
                  child: Icon(Icons.delete_forever, color: Colors.white),
                ),
                title: const Text('Clear saved recipes'),
                subtitle: Text(
                  savedCount == 0
                      ? 'No saved recipes yet'
                      : '$savedCount saved recipe${savedCount == 1 ? '' : 's'}',
                ),
                trailing: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: savedCount == 0 ? null : _red,
                  ),
                  onPressed: savedCount == 0
                      ? null
                      : () => _confirmClearFavorites(context),
                  child: const Text('Clear'),
                ),
              ),
            )
                .animate()
                .fadeIn(delay: 80.ms, duration: 220.ms)
                .slideY(begin: 0.04, end: 0),

            const SizedBox(height: 16),

            // Developer Info Card
            _buildTintedCard(
              context: context,
              accent: _orange,
              title: 'Developer',
              child: const ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  radius: 20,
                  backgroundColor: _orange,
                  child: Icon(Icons.person, color: Colors.white),
                ),
                title: Text(
                  'Alphonse Niccori',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text('MCA • Web Designer, Android DevOps'),
              ),
            )
                .animate()
                .fadeIn(delay: 100.ms, duration: 220.ms)
                .slideY(begin: 0.04, end: 0),

            const SizedBox(height: 16),

            // About Card
            _buildTintedCard(
              context: context,
              accent: _teal,
              title: 'About',
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      radius: 20,
                      backgroundColor: _teal,
                      child: Icon(Icons.info_outline, color: Colors.white),
                    ),
                    title: const Text('About FlavorNest'),
                    subtitle: const Text('Version 1.0.0'),
                    trailing: const CircleAvatar(
                      radius: 15,
                      backgroundColor: _blue,
                      child: Icon(
                        Icons.chevron_right,
                        size: 18,
                        color: Colors.white,
                      ),
                    ),
                    onTap: () => _openAboutDialog(context),
                  ),
                  Divider(
                    color: _teal.withValues(alpha: isDark ? 0.25 : 0.18),
                  ),
                  const ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: CircleAvatar(
                      radius: 20,
                      backgroundColor: _green,
                      child: Icon(Icons.public, color: Colors.white),
                    ),
                    title: Text('Recipe data from TheMealDB'),
                    subtitle: Text('Free open recipe database'),
                  ),
                ],
              ),
            )
                .animate()
                .fadeIn(delay: 120.ms, duration: 220.ms)
                .slideY(begin: 0.04, end: 0),
          ],
        ),
      ),
    );
  }

  Widget _buildTintedCard({
    required BuildContext context,
    required Color accent,
    required String title,
    required Widget child,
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
          Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildThemeOption({
    required BuildContext context,
    required ThemeMode mode,
    required ThemeMode currentMode,
    required IconData icon,
    required Color color,
    required String label,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final isSelected = mode == currentMode;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: isDark ? 0.28 : 0.14)
              : theme.colorScheme.surface.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? color
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.35),
          ),
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 18,
              backgroundColor: color,
              child: Icon(icon, size: 19, color: Colors.white),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (isSelected)
              const Icon(Icons.check_circle, color: _green, size: 22),
          ],
        ),
      ),
    );
  }
}
