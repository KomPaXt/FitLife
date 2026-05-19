import 'package:flutter/material.dart';
import '../data/app_data.dart';
import 'chatbot_screen.dart';
import 'dashboard_screen.dart';
import 'home_screen.dart';
import 'nutrition_screen.dart';
import 'premium_screen.dart';
import 'profile_screen.dart';
import 'programs_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int currentIndex = 0;

  final screens = const [
    HomeScreen(),
    DashboardScreen(),
    ProgramsScreen(),
    NutritionScreen(),
    ChatbotScreen(),
    ProfileScreen(),
  ];

  void changeTab(int index) {
    final isCoachTab = index == 4;

    if (isCoachTab && !AppData.canUsePremiumFeatures()) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const PremiumScreen()),
      );
      return;
    }

    setState(() {
      currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: false,
      body: screens[currentIndex],

      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: NavigationBar(
            selectedIndex: currentIndex,
            height: 72,
            backgroundColor: Colors.white,
            indicatorColor:
                const Color(0xFF7C3AED).withValues(alpha: 0.12),
            elevation: 0,

            onDestinationSelected: changeTab,

            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),

              NavigationDestination(
                icon: Icon(Icons.bar_chart_outlined),
                selectedIcon: Icon(Icons.bar_chart),
                label: 'Stats',
              ),

              NavigationDestination(
                icon: Icon(Icons.fitness_center_outlined),
                selectedIcon: Icon(Icons.fitness_center),
                label: 'Train',
              ),

              NavigationDestination(
                icon: Icon(Icons.restaurant_outlined),
                selectedIcon: Icon(Icons.restaurant),
                label: 'Food',
              ),

              NavigationDestination(
                icon: Icon(Icons.smart_toy_outlined),
                selectedIcon: Icon(Icons.smart_toy),
                label: 'Coach',
              ),

              NavigationDestination(
                icon: Icon(Icons.person_outline),
                selectedIcon: Icon(Icons.person),
                label: 'Me',
              ),
            ],
          ),
        ),
      ),
    );
  }
}