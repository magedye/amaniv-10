import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'controls_list_screen.dart';
import 'dashboard_screen.dart';
import 'home_screen.dart';
import 'recommendations_screen.dart';
import 'settings_screen.dart';

// ---------------------------------------------------------------------------
// ShellScreen — Bottom Navigation with 5 tabs + animated transitions
// ---------------------------------------------------------------------------
class ShellScreen extends StatefulWidget {
  const ShellScreen({super.key});

  @override
  State<ShellScreen> createState() => _ShellScreenState();
}

class _ShellScreenState extends State<ShellScreen> {
  int _index = 0;

  final _screens = const [
    HomeScreen(),
    ControlsListScreen(),
    RecommendationsScreen(),
    DashboardScreen(),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        switchInCurve: Curves.easeInOut,
        switchOutCurve: Curves.easeInOut,
        transitionBuilder: (child, animation) {
          return FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0.04, 0),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(_index),
          child: _screens[_index],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(LucideIcons.shield, size: 22),
            selectedIcon: Icon(LucideIcons.shieldCheck, size: 22),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.listChecks, size: 22),
            label: 'الضوابط',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.zap, size: 22),
            selectedIcon: Icon(LucideIcons.flame, size: 22),
            label: 'التوصيات',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.layoutDashboard, size: 22),
            label: 'لوحة التحكم',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.settings, size: 22),
            label: 'الإعدادات',
          ),
        ],
      ),
    );
  }
}
