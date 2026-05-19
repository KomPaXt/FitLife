import 'package:flutter/material.dart';

import '../widgets/app_scaffold.dart';
import '../widgets/section_title.dart';
import 'summary_screen.dart';

class GoalScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const GoalScreen({
    super.key,
    required this.userData,
  });

  @override
  State<GoalScreen> createState() => _GoalScreenState();
}

class _GoalScreenState extends State<GoalScreen> {
  String selectedGoal = 'Maintain weight';

  final List<Map<String, dynamic>> goals = const [
    {
      'title': 'Maintain weight',
      'subtitle': 'Stay balanced and consistent',
      'icon': Icons.balance,
    },
    {
      'title': 'Lose fat',
      'subtitle': 'Calorie deficit with high protein',
      'icon': Icons.local_fire_department,
    },
    {
      'title': 'Build muscle',
      'subtitle': 'Smart surplus and progressive training',
      'icon': Icons.fitness_center,
    },
    {
      'title': 'Body recomposition',
      'subtitle': 'Lose fat while building muscle',
      'icon': Icons.auto_awesome,
    },
    {
      'title': 'Improve fitness',
      'subtitle': 'Better health, energy, and discipline',
      'icon': Icons.favorite,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Your Goal',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
        children: [
          const SectionTitle(
            title: 'Choose your main goal 🎯',
            subtitle: 'FitLife will adapt your nutrition targets around this',
          ),

          const SizedBox(height: 24),

          ...goals.map((goal) {
            final isSelected = selectedGoal == goal['title'];

            return GestureDetector(
              onTap: () {
                setState(() => selectedGoal = goal['title']);
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF7C3AED) : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: isSelected
                          ? Colors.white.withValues(alpha: 0.18)
                          : const Color(0xFFEDE9FE),
                      child: Icon(
                        goal['icon'],
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF7C3AED),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            goal['title'],
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: isSelected ? Colors.white : Colors.black,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            goal['subtitle'],
                            style: TextStyle(
                              color: isSelected ? Colors.white70 : Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      isSelected
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      color: isSelected ? Colors.white : Colors.black38,
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: () {
                final updatedData = Map<String, dynamic>.from(widget.userData);
                updatedData['goal'] = selectedGoal;

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SummaryScreen(userData: updatedData),
                  ),
                );
              },
              child: const Text(
                'Generate My Plan',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}