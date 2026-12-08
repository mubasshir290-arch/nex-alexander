import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import '../services/theme_service.dart';
import 'chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  static const List<String> _titles = [
    'NEX',
    'HABITS',
    'SETTINGS',
  ];

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;

    final screens = [
      const ChatScreen(),
      const _PlaceholderScreen(label: 'HABITS'),
      _SettingsScreen(accent: accent),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: screens,
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.black,
        indicatorColor: accent.withAlpha(40),
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        destinations: [
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline, color: accent.withAlpha(150)),
            selectedIcon: Icon(Icons.chat_bubble, color: accent),
            label: 'Chat',
          ),
          NavigationDestination(
            icon: Icon(Icons.check_box_outline_blank, color: accent.withAlpha(150)),
            selectedIcon: Icon(Icons.check_box, color: accent),
            label: 'Habits',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined, color: accent.withAlpha(150)),
            selectedIcon: Icon(Icons.settings, color: accent),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}

class _PlaceholderScreen extends StatelessWidget {
  final String label;
  const _PlaceholderScreen({required this.label});

  @override
  Widget build(BuildContext context) {
    final accent = context.watch<ThemeProvider>().accent;
    return Scaffold(
      appBar: AppBar(title: Text(label)),
      body: Center(
        child: Text(
          label,
          style: TextStyle(
            color: accent,
            fontSize: 28,
            fontWeight: FontWeight.w700,
            letterSpacing: 4,
          ),
        ),
      ),
    );
  }
}

class _SettingsScreen extends StatelessWidget {
  final Color accent;
  const _SettingsScreen({required this.accent});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppBar(title: Text('SETTINGS')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              'ACCENT COLOR',
              style: TextStyle(
                color: accent,
                fontSize: 11,
                fontWeight: FontWeight.w600,
                letterSpacing: 2,
              ),
            ),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: ThemeService.availableAccents.map((color) {
              final isSelected = color.value == accent.value;
              return GestureDetector(
                onTap: () => context.read<ThemeProvider>().setAccent(color),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: isSelected
                        ? Border.all(color: Colors.white, width: 3)
                        : null,
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          Text(
            'Version 1.0.0',
            style: TextStyle(color: accent.withAlpha(120), fontSize: 12),
          ),
        ],
      ),
    );
  }
}