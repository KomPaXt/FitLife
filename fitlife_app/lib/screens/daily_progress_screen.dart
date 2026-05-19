import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../services/api_service.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/progress_card.dart';
import '../widgets/section_title.dart';

class DailyProgressScreen extends StatefulWidget {
  const DailyProgressScreen({super.key});

  @override
  State<DailyProgressScreen> createState() => _DailyProgressScreenState();
}

class _DailyProgressScreenState extends State<DailyProgressScreen> {
  List<dynamic> logs = [];
  bool isLoading = true;
  String selectedFilter = 'today';

  @override
  void initState() {
    super.initState();
    loadLogs();
  }

  Future<void> loadLogs({String filter = 'today'}) async {
    setState(() {
      isLoading = true;
      selectedFilter = filter;
    });

    final result = await ApiService.getNutritionLogs(
      userId: AppData.userId,
      filter: filter,
    );

    if (!mounted) return;

    setState(() {
      logs = result;
      isLoading = false;
    });
  }

  int total(String key) {
    return logs.fold(0, (sum, log) {
      return sum + ((log[key] ?? 0) as int);
    });
  }

  double progress(int eaten, int target) {
    if (selectedFilter == 'all') return 0;
    return AppData.cappedProgress(eaten, target);
  }

  Widget filterButton(String label, String filter) {
    final isSelected = selectedFilter == filter;

    return Expanded(
      child: GestureDetector(
        onTap: () => loadLogs(filter: filter),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF7C3AED) : Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> resetDaily() async {
    await AppData.resetDailyIntake();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Daily intake reset')),
    );

    await loadLogs(filter: selectedFilter);
  }

  int getTargetMultiplier() {
    if (selectedFilter == 'today') return 1;
    if (selectedFilter == 'week') return 7;
    if (selectedFilter == 'month') return 30;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final calories = total('calories');
    final protein = total('protein');
    final carbs = total('carbs');
    final fat = total('fat');

    final multiplier = getTargetMultiplier();

    final targetCalories = AppData.dailyCalories * multiplier;
    final targetProtein = AppData.dailyProtein * multiplier;
    final targetCarbs = AppData.dailyCarbs * multiplier;
    final targetFat = AppData.dailyFat * multiplier;

    return AppScaffold(
      title: 'Daily Progress',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
        children: [
          const SectionTitle(
            title: 'Nutrition Progress',
            subtitle: 'Detailed intake and food history',
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              filterButton('Today', 'today'),
              const SizedBox(width: 8),
              filterButton('Week', 'week'),
              const SizedBox(width: 8),
              filterButton('Month', 'month'),
              const SizedBox(width: 8),
              filterButton('All', 'all'),
            ],
          ),

          const SizedBox(height: 24),

          ProgressCard(
            title: 'Calories',
            value: multiplier == 0
                ? '$calories kcal'
                : '$calories / $targetCalories kcal',
            progress: progress(calories, targetCalories),
            color: const Color(0xFF7C3AED),
          ),

          const SizedBox(height: 14),

          ProgressCard(
            title: 'Protein',
            value: multiplier == 0
                ? '${protein}g'
                : '$protein / ${targetProtein}g',
            progress: progress(protein, targetProtein),
            color: const Color(0xFF2563EB),
          ),

          const SizedBox(height: 14),

          ProgressCard(
            title: 'Carbs',
            value: multiplier == 0
                ? '${carbs}g'
                : '$carbs / ${targetCarbs}g',
            progress: progress(carbs, targetCarbs),
            color: const Color(0xFF10B981),
          ),

          const SizedBox(height: 14),

          ProgressCard(
            title: 'Fat',
            value: multiplier == 0
                ? '${fat}g'
                : '$fat / ${targetFat}g',
            progress: progress(fat, targetFat),
            color: const Color(0xFFF59E0B),
          ),

          const SizedBox(height: 28),

          const SectionTitle(
            title: 'Food Logs',
            subtitle: 'Everything you logged in this period',
          ),

          const SizedBox(height: 16),

          if (isLoading)
            const Center(child: CircularProgressIndicator())
          else if (logs.isEmpty)
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(26),
              ),
              child: const Text(
                'No food logged yet.',
                style: TextStyle(color: Colors.black54),
              ),
            )
          else
            ...logs.map((log) {
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 14,
                      offset: const Offset(0, 7),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    const CircleAvatar(
                      backgroundColor: Color(0xFFEDE9FE),
                      child: Icon(
                        Icons.restaurant,
                        color: Color(0xFF7C3AED),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            log['foodName'] ?? 'Unknown food',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${log['calories']} kcal • ${log['protein']}g protein',
                            style: const TextStyle(color: Colors.black54),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${log['quantity']}g',
                      style: const TextStyle(
                        color: Color(0xFF7C3AED),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            height: 56,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: resetDaily,
              icon: const Icon(Icons.refresh),
              label: const Text(
                'Reset Local Home Counters',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
