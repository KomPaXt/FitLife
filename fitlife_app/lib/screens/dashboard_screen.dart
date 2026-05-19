import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../services/api_service.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/progress_card.dart';
import '../widgets/section_title.dart';
import '../widgets/stat_card.dart';
import 'daily_progress_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<dynamic> weekLogs = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadDashboardData();
  }

  Future<void> loadDashboardData() async {
    final result = await ApiService.getNutritionLogs(
      userId: AppData.userId,
      filter: 'week',
    );

    if (!mounted) return;

    setState(() {
      weekLogs = result;
      isLoading = false;
    });
  }

  int total(String key) {
    return weekLogs.fold(0, (sum, log) {
      return sum + ((log[key] ?? 0) as int);
    });
  }

  double progress(int value, int target) {
    if (target <= 0) return 0;
    return (value / target).clamp(0, 1);
  }

  List<FlSpot> getCaloriesSpots() {
    final caloriesByDay = {
      1: 0,
      2: 0,
      3: 0,
      4: 0,
      5: 0,
      6: 0,
      7: 0,
    };

    for (final log in weekLogs) {
      final date = DateTime.tryParse(log['logDate'] ?? '');
      if (date == null) continue;

      caloriesByDay[date.weekday] =
          caloriesByDay[date.weekday]! + ((log['calories'] ?? 0) as int);
    }

    return caloriesByDay.entries
        .map((e) => FlSpot(e.key.toDouble(), e.value.toDouble()))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final totalCalories = total('calories');
    final totalProtein = total('protein');
    final totalCarbs = total('carbs');
    final totalFat = total('fat');

    final weeklyTargetCalories = AppData.dailyCalories * 7;
    final weeklyTargetProtein = AppData.dailyProtein * 7;

    return AppScaffold(
      title: 'Stats',
      child: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
              children: [
                const SectionTitle(
                  title: 'Weekly Analytics',
                  subtitle: 'Nutrition and training overview',
                ),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: 'Workouts',
                        value: '${AppData.workoutsCompleted}',
                        icon: Icons.fitness_center,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: StatCard(
                        title: 'Streak',
                        value: '${AppData.currentStreak} days',
                        icon: Icons.local_fire_department,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: 'Calories',
                        value: '$totalCalories',
                        icon: Icons.local_fire_department,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: StatCard(
                        title: 'Protein',
                        value: '${totalProtein}g',
                        icon: Icons.egg_alt,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                ProgressCard(
                  title: 'Weekly Calories',
                  value: '$totalCalories / $weeklyTargetCalories kcal',
                  progress: progress(totalCalories, weeklyTargetCalories),
                  color: const Color(0xFF7C3AED),
                ),

                const SizedBox(height: 14),

                ProgressCard(
                  title: 'Weekly Protein',
                  value: '$totalProtein / ${weeklyTargetProtein}g',
                  progress: progress(totalProtein, weeklyTargetProtein),
                  color: const Color(0xFF2563EB),
                ),

                const SizedBox(height: 28),

                const SectionTitle(
                  title: 'Calories Trend',
                  subtitle: 'Your calories logged by day this week',
                ),

                const SizedBox(height: 16),

                Container(
                  height: 280,
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.04),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: LineChart(
                    LineChartData(
                      minX: 1,
                      maxX: 7,
                      minY: 0,
                      gridData: const FlGridData(show: true),
                      borderData: FlBorderData(show: false),
                      titlesData: FlTitlesData(
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 28,
                            getTitlesWidget: (value, meta) {
                              const days = {
                                1: 'Mon',
                                2: 'Tue',
                                3: 'Wed',
                                4: 'Thu',
                                5: 'Fri',
                                6: 'Sat',
                                7: 'Sun',
                              };

                              return Text(days[value.toInt()] ?? '');
                            },
                          ),
                        ),
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: getCaloriesSpots(),
                          isCurved: true,
                          barWidth: 4,
                          dotData: const FlDotData(show: true),
                          color: const Color(0xFF7C3AED),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DailyProgressScreen(),
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF7C3AED),
                          Color(0xFF2563EB),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(28),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.analytics, color: Colors.white, size: 32),
                        SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            'Open detailed daily progress',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Icon(Icons.arrow_forward_ios, color: Colors.white),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  'Carbs: ${totalCarbs}g • Fat: ${totalFat}g',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),
    );
  }
}