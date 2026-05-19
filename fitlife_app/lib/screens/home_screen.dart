import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/progress_card.dart';
import '../widgets/section_title.dart';
import '../widgets/stat_card.dart';
import '../widgets/premium_banner.dart';
import 'premium_screen.dart';
import '../data/workout_data.dart';
import 'workout_details_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  double progress(int eaten, int target) {
    if (target <= 0) return 0;
    return (eaten / target).clamp(0, 1);
  }

  @override
  Widget build(BuildContext context) {
    final caloriesLeft =
        (AppData.dailyCalories - AppData.caloriesEaten).clamp(0, AppData.dailyCalories);

    final proteinLeft =
        (AppData.dailyProtein - AppData.proteinEaten).clamp(0, AppData.dailyProtein);

    final carbsLeft =
        (AppData.dailyCarbs - AppData.carbsEaten).clamp(0, AppData.dailyCarbs);

    final fatLeft =
        (AppData.dailyFat - AppData.fatEaten).clamp(0, AppData.dailyFat);
    final workoutsCompleted = AppData.workoutsCompleted;
    final currentStreak = AppData.currentStreak;
    final level = AppData.level;
    final xp = AppData.xp;
    final xpToNextLevel = 500 - (xp % 500);

    return AppScaffold(
      title: 'FitLife',
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hello, ${AppData.name} 💪',
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
              ),
            ),

            const SizedBox(height: 6),

            const Text(
              'Your fitness command center for today.',
              style: TextStyle(
                fontSize: 16,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 24),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF7C3AED),
                    Color(0xFF2563EB),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7C3AED).withValues(alpha: 0.25),
                    blurRadius: 28,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Today’s Focus',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                    ),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Stay consistent, not perfect.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w900,
                    ),
                  ),

                  const SizedBox(height: 18),

                  Row(
                    children: [
                      _HeroMetric(
                        title: 'Goal',
                        value: AppData.goal,
                      ),
                      const SizedBox(width: 12),
                      _HeroMetric(
                        title: 'Weight',
                        value: '${AppData.weight} kg',
                      ),
                    ],
                  ),
                ],
              ),
            ),

            if (!AppData.canUsePremiumFeatures()) ...[
              const SizedBox(height: 18),
              PremiumBanner(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PremiumScreen(),
                    ),
                  );
                },
              ),
            ],

            const SizedBox(height: 28),

            const SectionTitle(
              title: 'Daily Progress',
              subtitle: 'Track your nutrition targets in real time',
            ),

            const SizedBox(height: 16),

            ProgressCard(
              title: 'Calories',
              value: '${AppData.caloriesEaten} / ${AppData.dailyCalories} kcal',
              progress: progress(AppData.caloriesEaten, AppData.dailyCalories),
              color: const Color(0xFF7C3AED),
            ),

            const SizedBox(height: 14),

            ProgressCard(
              title: 'Protein',
              value: '${AppData.proteinEaten} / ${AppData.dailyProtein}g',
              progress: progress(AppData.proteinEaten, AppData.dailyProtein),
              color: const Color(0xFF2563EB),
            ),

            const SizedBox(height: 28),

            const SectionTitle(
              title: 'Quick Stats',
              subtitle: 'Your remaining targets for today',
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Calories Left',
                    value: '$caloriesLeft',
                    icon: Icons.local_fire_department,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: StatCard(
                    title: 'Protein Left',
                    value: '${proteinLeft}g',
                    icon: Icons.egg_alt,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Carbs Left',
                    value: '${carbsLeft}g',
                    icon: Icons.rice_bowl,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: StatCard(
                    title: 'Fat Left',
                    value: '${fatLeft}g',
                    icon: Icons.water_drop,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            const SectionTitle(
              title: 'FitLife Rank',
              subtitle: 'Level up by completing workouts',
            ),

            const SizedBox(height: 16),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF7C3AED),
                    Color(0xFF2563EB),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.military_tech,
                    color: Colors.white,
                    size: 46,
                  ),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Level $level',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '$xp XP • $xpToNextLevel XP to next level',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            const SectionTitle(
              title: 'Training Progress',
              subtitle: 'Your consistency and workout history',
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: StatCard(
                    title: 'Workouts',
                    value: '$workoutsCompleted',
                    icon: Icons.fitness_center,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: StatCard(
                    title: 'Streak',
                    value: '$currentStreak days',
                    icon: Icons.local_fire_department,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),
            const SectionTitle(
              title: 'Today’s Program',
              subtitle: 'Recommended workout for your current goal',
            ),

            const SizedBox(height: 16),

            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WorkoutDetailsScreen(
                      program: workoutPrograms.first,
                    ),
                  ),
                );
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(26),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: Color(0xFFEDE9FE),
                      child: Icon(
                        Icons.fitness_center,
                        color: Color(0xFF7C3AED),
                      ),
                    ),

                    const SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            workoutPrograms.first.title,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 5),

                          Text(
                            '${workoutPrograms.first.durationMinutes} min • ${workoutPrograms.first.difficulty}',
                            style: const TextStyle(
                              color: Colors.black54,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Icon(Icons.arrow_forward_ios, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final String title;
  final String value;

  const _HeroMetric({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.22),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}