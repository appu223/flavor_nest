import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../widgets/animated_background.dart';
import '../widgets/flavor_nest_logo.dart';

class AiHelpDeskScreen extends StatefulWidget {
  const AiHelpDeskScreen({super.key});

  @override
  State<AiHelpDeskScreen> createState() => _AiHelpDeskScreenState();
}

class ChatMessage {
  ChatMessage({
    required this.text,
    required this.isUser,
    this.groceryItem,
    this.priceRange,
  });

  final String text;
  final bool isUser;
  final String? groceryItem;
  final String? priceRange;
}

class _AiHelpDeskScreenState extends State<AiHelpDeskScreen> {
  static const Color _purple = Color(0xFF7048E8);
  static const Color _orange = Color(0xFFE8590C);
  static const Color _green = Color(0xFF2F9E44);

  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  bool _isListening = false;
  bool _isThinking = false;

  final List<ChatMessage> _messages = [
    _createInitialMessage(),
  ];

  static ChatMessage _createInitialMessage() {
    return ChatMessage(
      text:
          "Namaste! I'm Chef Nest, your advanced Google-style AI Food & Market Assistant. Ask me about any raw vegetable, meat, spice, grocery item price in India (₹), or recipe, and I'll give you complete info along with Amazon & Flipkart grocery links!",
      isUser: false,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _handleUserQuery(String rawQuery) async {
    final query = rawQuery.trim();
    if (query.isEmpty) return;

    _controller.clear();
    setState(() {
      _messages.add(ChatMessage(text: query, isUser: true));
      _isThinking = true;
    });
    _scrollToBottom();

    // Simulate AI response generation with Indian market pricing & grocery links
    await Future.delayed(const Duration(milliseconds: 900));

    if (!mounted) return;

    final lower = query.toLowerCase();
    String reply;
    String groceryItem = query;
    String priceRange = '₹150 - ₹350';

    if (lower.contains('tomato') || lower.contains('tamatar')) {
      reply =
          'Fresh tomatoes are an essential base for Indian curries and gravies. Current Indian market price for fresh tomatoes ranges from ₹30 - ₹60 per kg.';
      priceRange = '₹30 - ₹60 / kg';
      groceryItem = 'fresh tomatoes vegetable';
    } else if (lower.contains('onion') || lower.contains('pyaaz')) {
      reply =
          'Onions form the foundation of most Indian dishes. Current Indian market price for good quality onions is ₹35 - ₹70 per kg.';
      priceRange = '₹35 - ₹70 / kg';
      groceryItem = 'fresh onions pyaz';
    } else if (lower.contains('potato') || lower.contains('aloo')) {
      reply =
          'Potatoes are widely used across curries, snacks, and side dishes. Current Indian market price is ₹25 - ₹45 per kg.';
      priceRange = '₹25 - ₹45 / kg';
      groceryItem = 'fresh potatoes aloo';
    } else if (lower.contains('chicken') || lower.contains('murgi')) {
      reply =
          'Fresh broiler chicken (skinless / curry cut) in the Indian market is currently priced between ₹210 - ₹280 per kg.';
      priceRange = '₹210 - ₹280 / kg';
      groceryItem = 'fresh chicken curry cut meat';
    } else if (lower.contains('mutton') ||
        lower.contains('goat') ||
        lower.contains('lamb')) {
      reply =
          'Fresh tender goat mutton (bone-in) in the Indian market ranges from ₹750 - ₹950 per kg.';
      priceRange = '₹750 - ₹950 / kg';
      groceryItem = 'fresh mutton goat meat';
    } else if (lower.contains('fish') ||
        lower.contains('prawns') ||
        lower.contains('surmai') ||
        lower.contains('pomfret')) {
      reply =
          'Fresh fish (like Rohu, Catla, Surmai, or Pomfret) ranges from ₹300 - ₹700 per kg based on catch and variety. Prawns range from ₹450 - ₹700 per kg.';
      priceRange = '₹300 - ₹700 / kg';
      groceryItem = 'fresh fish prawns seafood';
    } else if (lower.contains('paneer') || lower.contains('cottage cheese')) {
      reply =
          'Fresh block paneer in Indian grocery stores is priced around ₹380 - ₹450 per kg.';
      priceRange = '₹380 - ₹450 / kg';
      groceryItem = 'fresh paneer block';
    } else if (lower.contains('milk') || lower.contains('doodh')) {
      reply =
          'Fresh packet milk (Full Cream / Toned) is priced around ₹30 - ₹36 per 500ml pouch (approx ₹62 - ₹74 per litre).';
      priceRange = '₹62 - ₹74 / litre';
      groceryItem = 'fresh milk dairy';
    } else if (lower.contains('rice') || lower.contains('basmati')) {
      reply =
          'Premium Aged Basmati Rice in the Indian market ranges from ₹120 - ₹250 per kg depending on grain length and brand.';
      priceRange = '₹120 - ₹250 / kg';
      groceryItem = 'basmati rice grocery';
    } else if (lower.contains('oil') ||
        lower.contains('ghee') ||
        lower.contains('butter')) {
      reply =
          'Pure cow ghee ranges from ₹550 - ₹700 per 500ml jar. Cooking oils (Sunflower/Mustard) range from ₹130 - ₹180 per litre.';
      priceRange = '₹130 - ₹700';
      groceryItem = 'pure cow ghee cooking oil';
    } else if (lower.contains('fish fry')) {
      reply =
          'Crispy Fish Fry: Marinate fish slices with turmeric, red chili powder, ginger-garlic paste, lemon juice, and salt for 30 minutes. Shallow fry in mustard oil or coconut oil until golden and crisp. Served with mint chutney.';
      priceRange = '₹350 - ₹550 / kg (fish)';
      groceryItem = 'fresh fish spices lemon';
    } else if (lower.contains('biryani')) {
      reply =
          'Hyderabadi / Dum Biryani: Layer partially cooked basmati rice with marinated meat (chicken/mutton), fried onions (barista), mint, saffron milk, and ghee. Seal handi with dough and dum-cook on low heat for 35-40 minutes.';
      priceRange = '₹150 - ₹350 (ingredients)';
      groceryItem = 'basmati rice biryani masala ghee';
    } else {
      reply =
          'Here is your comprehensive AI search guide for "$query". You can find fresh produce, vegetables, and meats across local sabzi mandis and online grocery stores. Current estimated market price for quality ingredients is ₹150 - ₹400.';
      priceRange = '₹150 - ₹400';
      groceryItem = query;
    }

    setState(() {
      _isThinking = false;
      _messages.add(
        ChatMessage(
          text: reply,
          isUser: false,
          groceryItem: groceryItem,
          priceRange: priceRange,
        ),
      );
    });
    _scrollToBottom();
  }

  Future<void> _launchStoreSearch(String item, bool isAmazon) async {
    final encoded = Uri.encodeComponent('$item grocery online');
    final url = isAmazon
        ? Uri.parse('https://www.amazon.in/s?k=$encoded')
        : Uri.parse('https://www.flipkart.com/search?q=$encoded');

    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    } catch (_) {}
  }

  void _simulateVoiceAssistant() {
    setState(() => _isListening = true);

    Timer(const Duration(seconds: 2), () {
      if (!mounted) return;
      setState(() => _isListening = false);
      _handleUserQuery('What is the current market price for fresh chicken and tomatoes in India?');
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            FlavorNestLogo(size: 32),
            SizedBox(width: 10),
            Text(
              'AI Help Desk & Voice',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Voice Assistant',
            icon: Icon(
              _isListening ? Icons.mic : Icons.mic_none,
              color: _isListening ? Colors.red : null,
            ),
            onPressed: _simulateVoiceAssistant,
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: AnimatedBackground(
        child: Column(
          children: [
            // Voice assistant active banner
            if (_isListening)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                color: _purple.withValues(alpha: 0.15),
                child: Row(
                  children: [
                    const Icon(Icons.mic, color: _purple)
                        .animate(onPlay: (c) => c.repeat(reverse: true))
                        .scale(
                          begin: const Offset(1, 1),
                          end: const Offset(1.3, 1.3),
                          duration: 600.ms,
                        ),
                    const SizedBox(width: 12),
                    const Text(
                      'Listening to your voice command...',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _purple,
                      ),
                    ),
                  ],
                ),
              ),

            // Chat Messages List
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: _messages.length,
                itemBuilder: (context, index) {
                  final msg = _messages[index];
                  return _buildMessageBubble(context, msg);
                },
              ),
            ),

            // Thinking Indicator
            if (_isThinking)
              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Chef Nest AI is searching Indian markets & prices...',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),

            // Quick Voice / Question Prompt Chips
            SizedBox(
              height: 46,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                children: [
                  _buildPromptChip('🍗 Chicken Price'),
                  _buildPromptChip('🥩 Mutton Price'),
                  _buildPromptChip('🍅 Tomatoes & Onions'),
                  _buildPromptChip('🐟 Fresh Fish'),
                  _buildPromptChip('🧀 Paneer Price'),
                  _buildPromptChip('🍚 Basmati Rice'),
                ],
              ),
            ),

            // Input Bar
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                border: Border(
                  top: BorderSide(
                    color: theme.colorScheme.outlineVariant.withValues(alpha: 0.4),
                  ),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _handleUserQuery,
                      decoration: InputDecoration(
                        hintText: 'Ask about vegetables, meat prices, or recipes...',
                        filled: true,
                        fillColor: _purple.withValues(
                          alpha: isDark ? 0.16 : 0.08,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Send',
                    style: IconButton.styleFrom(
                      backgroundColor: _purple,
                    ),
                    icon: const Icon(Icons.send_rounded, color: Colors.white),
                    onPressed: () => _handleUserQuery(_controller.text),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPromptChip(String text) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        avatar: const Icon(Icons.lightbulb_outline, size: 16, color: _orange),
        label: Text(text),
        onPressed: () => _handleUserQuery(text),
      ),
    );
  }

  Widget _buildMessageBubble(BuildContext context, ChatMessage msg) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Align(
      alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        constraints: const BoxConstraints(maxWidth: 520),
        decoration: BoxDecoration(
          color: msg.isUser
              ? _purple
              : (isDark
                  ? theme.colorScheme.surfaceContainerHighest
                  : Colors.white),
          borderRadius: BorderRadius.circular(18).copyWith(
            bottomRight: msg.isUser ? const Radius.circular(4) : null,
            bottomLeft: !msg.isUser ? const Radius.circular(4) : null,
          ),
          boxShadow: [
            if (!msg.isUser)
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!msg.isUser)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircleAvatar(
                    radius: 12,
                    backgroundColor: _orange,
                    child: Icon(Icons.restaurant_menu, size: 14, color: Colors.white),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Chef Nest AI',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: _orange,
                    ),
                  ),
                ],
              ),
            if (!msg.isUser) const SizedBox(height: 6),
            Text(
              msg.text,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: msg.isUser ? Colors.white : null,
                height: 1.45,
              ),
            ),
            if (msg.priceRange != null) ...[
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _green.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _green.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.currency_rupee, size: 16, color: _green),
                    const SizedBox(width: 4),
                    Text(
                      'Indian Market Price: ${msg.priceRange}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _green,
                      ),
                    ),
                  ],
                ),
              ),
            ],
            if (msg.groceryItem != null) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ActionChip(
                    avatar: const Icon(Icons.shopping_bag, size: 16, color: Colors.amber),
                    label: const Text('Buy on Amazon Grocery'),
                    onPressed: () => _launchStoreSearch(msg.groceryItem!, true),
                  ),
                  ActionChip(
                    avatar: const Icon(Icons.shopping_cart, size: 16, color: Colors.blue),
                    label: const Text('Buy on Flipkart Grocery'),
                    onPressed: () => _launchStoreSearch(msg.groceryItem!, false),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    ).animate().fadeIn(duration: 200.ms).slideY(begin: 0.05, end: 0);
  }
}
