import 'package:material_ui/material_ui.dart';

import '../data/tn_kitchen_data.dart';
import '../models/tn_dish.dart';
import '../widgets/animated_background.dart';
import '../widgets/flavor_nest_logo.dart';
import 'tn_dish_detail_screen.dart';

class TnKitchenScreen extends StatefulWidget {
  const TnKitchenScreen({super.key});

  @override
  State<TnKitchenScreen> createState() => _TnKitchenScreenState();
}

class _TnKitchenScreenState extends State<TnKitchenScreen> {
  static const Color _orange = Color(0xFFE8590C);
  static const Color _red = Color(0xFFC92A2A);
  static const Color _purple = Color(0xFF7048E8);
  static const Color _green = Color(0xFF2F9E44);
  static const Color _teal = Color(0xFF0C8599);
  static const Color _amber = Color(0xFFE67700);

  bool _isTamil = false; // Language toggle: English | தமிழ்
  String _selectedCategory = 'All';
  String _selectedRegion = 'All';
  int _guestServingSize = 4; // 4 (Family), 10 (Guests), 20 (Function)
  final Set<String> _checkedShoppingItems = {};
  int _paatiTipIndex = 0;

  final TextEditingController _searchController = TextEditingController();

  static const List<String> _regions = [
    'All',
    'Chettinad',
    'Madurai',
    'Kongu',
    'Thanjavur',
    'Nellai',
    'Kanyakumari',
    'Chennai',
  ];

  static const List<String> _categories = [
    'All',
    'Tiffin',
    'Meals',
    'Non-veg',
    'Snacks and Sweets',
    'Drinks',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final query = _searchController.text.trim().toLowerCase();

    final visibleDishes = TnKitchenData.dishes.where((dish) {
      final matchesRegion =
          _selectedRegion == 'All' || dish.region == _selectedRegion;
      final matchesCategory =
          _selectedCategory == 'All' || dish.category == _selectedCategory;
      final matchesQuery = query.isEmpty ||
          dish.englishName.toLowerCase().contains(query) ||
          dish.tamilName.contains(query) ||
          dish.region.toLowerCase().contains(query);
      return matchesRegion && matchesCategory && matchesQuery;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const FlavorNestLogo(size: 32),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _isTamil ? 'தமிழ்நாட்டு சமையல்' : 'Tamil Nadu Kitchen',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  _isTamil ? '7 வட்டார சுவைகள்' : 'A taste in every region',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          // Language Switch Toggle: English | தமிழ்
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ChoiceChip(
              avatar: Icon(
                Icons.language,
                size: 16,
                color: _isTamil ? Colors.white : _orange,
              ),
              label: Text(
                _isTamil ? 'தமிழ்' : 'English',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _isTamil ? Colors.white : null,
                ),
              ),
              selectedColor: _orange,
              selected: _isTamil,
              onSelected: (val) {
                setState(() => _isTamil = val);
              },
            ),
          ),
        ],
      ),
      body: AnimatedBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Search Input
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: _isTamil
                    ? 'உணவை அல்லது வட்டாரத்தைத் தேடுங்கள்...'
                    : 'Search dish or region...',
                prefixIcon: const Icon(Icons.search, color: _orange),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, color: _red),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                      )
                    : null,
                filled: true,
                fillColor: _orange.withValues(alpha: isDark ? 0.16 : 0.08),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(22),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Sub-Module 1: Region Explorer (வட்டாரச் சுவைகள்)
            _buildSectionHeader(
              title: _isTamil ? 'வட்டாரச் சுவைகள்' : 'Region Explorer',
              subtitle: _isTamil ? '7 வட்டாரங்கள்' : 'Signature dishes from 7 regions',
              icon: Icons.public,
              accent: _orange,
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _regions.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final reg = _regions[index];
                  final isSelected = reg == _selectedRegion;
                  return ChoiceChip(
                    avatar: Icon(
                      Icons.location_on,
                      size: 16,
                      color: isSelected ? Colors.white : _orange,
                    ),
                    label: Text(reg),
                    selectedColor: _orange,
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() => _selectedRegion = reg);
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 16),

            // Sub-Module 2: Meal Categories
            _buildSectionHeader(
              title: _isTamil ? 'உணவு வகைகள்' : 'Meal Categories',
              subtitle: _isTamil ? 'வகைப்படுத்திப் பார்க்க' : 'Filter by meal type',
              icon: Icons.category,
              accent: _purple,
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final cat = _categories[index];
                  final isSelected = cat == _selectedCategory;
                  return ChoiceChip(
                    avatar: Icon(
                      Icons.restaurant,
                      size: 16,
                      color: isSelected ? Colors.white : _purple,
                    ),
                    label: Text(cat),
                    selectedColor: _purple,
                    selected: isSelected,
                    onSelected: (_) {
                      setState(() => _selectedCategory = cat);
                    },
                  );
                },
              ),
            ),

            const SizedBox(height: 20),

            // Dishes Grid / List
            if (visibleDishes.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Text(_isTamil
                      ? 'உணவுகள் எதுவும் கிடைக்கவில்லை'
                      : 'No dishes found in this category.'),
                ),
              )
            else
              Column(
                children: [
                  for (final dish in visibleDishes)
                    _buildDishTile(context, dish),
                ],
              ),

            const SizedBox(height: 24),

            // Sub-Module 4: Festival Menus (பண்டிகை விருந்து)
            _buildSectionHeader(
              title: _isTamil ? 'பண்டிகை விருந்து' : 'Festival Menus',
              subtitle: _isTamil ? 'சிறப்பு திருநாள் சமையல்' : 'Traditional feast menus & shopping lists',
              icon: Icons.celebration,
              accent: _red,
            ),
            const SizedBox(height: 10),
            for (final menu in TnKitchenData.festivalMenus)
              _buildFestivalCard(context, menu),

            const SizedBox(height: 24),

            // Sub-Module 5: Paati Tips (பாட்டி குறிப்புகள்)
            _buildSectionHeader(
              title: _isTamil ? 'பாட்டி குறிப்புகள்' : 'Paati Tips',
              subtitle: _isTamil ? 'பாரம்பரிய சமையல் இரகசியங்கள்' : 'Grandmother-style kitchen tips',
              icon: Icons.tips_and_updates,
              accent: _amber,
            ),
            const SizedBox(height: 10),
            _buildPaatiTipsCard(context),

            const SizedBox(height: 24),

            // Sub-Module 7: Cook for Guests (விருந்தினர் சமையல்) Calculator
            _buildSectionHeader(
              title: _isTamil ? 'விருந்தினர் சமையல்' : 'Cook for Guests',
              subtitle: _isTamil ? 'அளவுகளை எளிதாகக் கூட்டிக் கணக்கிடுங்கள்' : 'Scale recipe measurements for functions',
              icon: Icons.groups,
              accent: _teal,
            ),
            const SizedBox(height: 10),
            _buildCookForGuestsCard(context),

            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color accent,
  }) {
    final theme = Theme.of(context);

    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: accent.withValues(alpha: 0.2),
          child: Icon(icon, size: 18, color: accent),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              subtitle,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildDishTile(BuildContext context, TnDish dish) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: _orange.withValues(alpha: isDark ? 0.16 : 0.06),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: _orange.withValues(alpha: 0.2)),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => TnDishDetailScreen(
                dish: dish,
                isTamil: _isTamil,
              ),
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
                  dish.photoUrl,
                  width: 80,
                  height: 80,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 80,
                    height: 80,
                    color: _orange.withValues(alpha: 0.2),
                    child: const Icon(Icons.restaurant, color: _orange),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _isTamil ? dish.tamilName : dish.englishName,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: dish.isVeg ? _green : _red,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            dish.isVeg ? 'VEG' : 'NON-VEG',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isTamil
                          ? '${dish.englishName} · ${dish.region}'
                          : '${dish.tamilName} · ${dish.region}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.timer_outlined, size: 14, color: _orange),
                        const SizedBox(width: 4),
                        Text(
                          '${dish.timeMinutes} mins',
                          style: theme.textTheme.labelSmall,
                        ),
                        const SizedBox(width: 12),
                        const Icon(Icons.local_fire_department,
                            size: 14, color: _red),
                        const SizedBox(width: 4),
                        Text(
                          'Spice ${'●' * dish.spiceLevel}',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: _red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.chevron_right, color: _orange),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFestivalCard(BuildContext context, FestivalMenu menu) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _red.withValues(alpha: isDark ? 0.18 : 0.08),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _red.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                _isTamil ? menu.tamilTitle : menu.englishTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: _red,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: _red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  menu.monthTag,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _isTamil ? menu.descriptionTamil : menu.descriptionEnglish,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _isTamil ? 'விருந்து உணவுப் பட்டியல்:' : 'Feast Menu:',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          for (final item in menu.dishes)
            Padding(
              padding: const EdgeInsets.only(left: 8, top: 2),
              child: Row(
                children: [
                  const Icon(Icons.circle, size: 6, color: _red),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      item,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          Text(
            _isTamil ? 'தேவையான பொருட்கள் பட்டியல்:' : 'Shopping List:',
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: _red,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final shop in menu.shoppingList)
                FilterChip(
                  label: Text(shop, style: const TextStyle(fontSize: 11)),
                  selected: _checkedShoppingItems.contains(shop),
                  onSelected: (selected) {
                    setState(() {
                      if (selected) {
                        _checkedShoppingItems.add(shop);
                      } else {
                        _checkedShoppingItems.remove(shop);
                      }
                    });
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPaatiTipsCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final tips = TnKitchenData.paatiTips;
    final tip = tips[_paatiTipIndex % tips.length];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _amber.withValues(alpha: isDark ? 0.22 : 0.10),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _amber.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: _amber,
                child: Text('👵', style: TextStyle(fontSize: 18)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _isTamil ? tip.titleTamil : tip.titleEnglish,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.arrow_forward_ios, size: 16),
                onPressed: () {
                  setState(() => _paatiTipIndex++);
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _isTamil ? tip.tipTamil : tip.tipEnglish,
            style: theme.textTheme.bodyLarge?.copyWith(
              fontStyle: FontStyle.italic,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              'Tip ${_paatiTipIndex % tips.length + 1} of ${tips.length} · Tap arrow for next',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCookForGuestsCard(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    // Base recipe for Arisi paruppu sadam (4 servings):
    // Rice: 1 tumbler, Dal: 0.5 tumbler, Water: 3.5 tumblers, Small onions: 10, Garlic: 5
    final factor = _guestServingSize / 4;
    final riceTumbler = (1 * factor).toStringAsFixed(1);
    final dalTumbler = (0.5 * factor).toStringAsFixed(1);
    final waterTumbler = (3.5 * factor).toStringAsFixed(1);
    final onions = (10 * factor).round();
    final garlic = (5 * factor).round();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: _teal.withValues(alpha: isDark ? 0.22 : 0.10),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _teal.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _isTamil ? 'அரிசி பருப்பு சாதம் - அளவு கணக்கீடு' : 'Arisi paruppu sadam - Ingredient Scaler',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: _teal,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            _isTamil
                ? '1 டம்ளர் = 200 ml. 1 ஸ்பூன் = 1 tsp.'
                : '1 tumbler = 200 ml. 1 spoon = 1 tsp.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final size in [4, 10, 20])
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(size == 4
                        ? 'Family ($size)'
                        : size == 10
                            ? 'Guests ($size)'
                            : 'Function ($size)'),
                    selected: _guestServingSize == size,
                    selectedColor: _teal,
                    onSelected: (_) {
                      setState(() => _guestServingSize = size);
                    },
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                _buildIngredientRow(
                  _isTamil ? 'பச்சரிசி' : 'Raw Rice',
                  '$riceTumbler tumblers (டம்ளர்)',
                ),
                _buildIngredientRow(
                  _isTamil ? 'துவரம் பருப்பு' : 'Toor Dal',
                  '$dalTumbler tumblers (டம்ளர்)',
                ),
                _buildIngredientRow(
                  _isTamil ? 'தண்ணீர்' : 'Water',
                  '$waterTumbler tumblers (டம்ளர்)',
                ),
                _buildIngredientRow(
                  _isTamil ? 'சின்ன வெங்காயம்' : 'Small Onions',
                  '$onions nos',
                ),
                _buildIngredientRow(
                  _isTamil ? 'பூண்டு' : 'Garlic Cloves',
                  '$garlic nos',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(value, style: const TextStyle(color: _teal, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
