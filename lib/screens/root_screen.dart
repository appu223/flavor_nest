import 'package:material_ui/material_ui.dart';

import 'ai_help_desk_screen.dart';
import 'home_screen.dart';
import 'saved_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

/// Holds the bottom navigation bar and the five main screens.
class RootScreen extends StatefulWidget {
  const RootScreen({super.key});

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _index = 0;

  static const List<Widget> _screens = [
    HomeScreen(),
    SearchScreen(),
    SavedScreen(),
    AiHelpDeskScreen(),
    SettingsScreen(),
  ];

  Widget _buildNavIcon({
    required IconData icon,
    required Color color,
    required bool isSelected,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isSelected ? color : color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: color.withValues(alpha: 0.4),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: Icon(
        icon,
        size: 22,
        color: isSelected ? Colors.white : color,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps each tab's scroll position and data.
      body: IndexedStack(
        index: _index,
        children: [
          for (var i = 0; i < _screens.length; i++)
            // Only the visible tab takes part in Hero animations.
            HeroMode(enabled: i == _index, child: _screens[i]),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: [
          NavigationDestination(
            icon: _buildNavIcon(
              icon: Icons.home_rounded,
              color: const Color(0xFFE8590C),
              isSelected: false,
            ),
            selectedIcon: _buildNavIcon(
              icon: Icons.home_rounded,
              color: const Color(0xFFE8590C),
              isSelected: true,
            ),
            label: 'Home',
          ),
          NavigationDestination(
            icon: _buildNavIcon(
              icon: Icons.explore_rounded,
              color: const Color(0xFFF59F00),
              isSelected: false,
            ),
            selectedIcon: _buildNavIcon(
              icon: Icons.explore_rounded,
              color: const Color(0xFFF59F00),
              isSelected: true,
            ),
            label: 'Explore',
          ),
          NavigationDestination(
            icon: _buildNavIcon(
              icon: Icons.favorite_rounded,
              color: const Color(0xFFD6336C),
              isSelected: false,
            ),
            selectedIcon: _buildNavIcon(
              icon: Icons.favorite_rounded,
              color: const Color(0xFFD6336C),
              isSelected: true,
            ),
            label: 'Saved',
          ),
          NavigationDestination(
            icon: _buildNavIcon(
              icon: Icons.smart_toy_rounded,
              color: const Color(0xFF7048E8),
              isSelected: false,
            ),
            selectedIcon: _buildNavIcon(
              icon: Icons.smart_toy_rounded,
              color: const Color(0xFF7048E8),
              isSelected: true,
            ),
            label: 'AI Help',
          ),
          NavigationDestination(
            icon: _buildNavIcon(
              icon: Icons.settings_rounded,
              color: const Color(0xFF5c544d),
              isSelected: false,
            ),
            selectedIcon: _buildNavIcon(
              icon: Icons.settings_rounded,
              color: const Color(0xFF5c544d),
              isSelected: true,
            ),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
