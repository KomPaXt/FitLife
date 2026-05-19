import 'package:flutter/material.dart';
import 'main_navigation.dart';
import '../data/app_data.dart';
import '../services/api_service.dart';

class SummaryScreen extends StatelessWidget {
  final Map<String, dynamic> userData;

  const SummaryScreen({
    super.key,
    required this.userData,
  });

  int calculateCalories() {
    final age = int.tryParse(userData['age'] ?? '20') ?? 20;
    final height = double.tryParse(userData['height'] ?? '170') ?? 170;
    final weight = double.tryParse(userData['weight'] ?? '70') ?? 70;
    final sex = userData['sex'] ?? 'Male';
    final activity = userData['activity'] ?? 'Moderate';
    final goal = userData['goal'] ?? 'Maintain weight';

    double bmr;

    if (sex == 'Male') {
      bmr = 10 * weight + 6.25 * height - 5 * age + 5;
    } else {
      bmr = 10 * weight + 6.25 * height - 5 * age - 161;
    }

    double multiplier = 1.55;

    if (activity == 'Low') multiplier = 1.2;
    if (activity == 'Moderate') multiplier = 1.55;
    if (activity == 'High') multiplier = 1.725;

    double calories = bmr * multiplier;

    if (goal == 'Lose fat') calories -= 400;
    if (goal == 'Build muscle') calories += 300;
    if (goal == 'Body recomposition') calories -= 100;

    return calories.round();
  }

  double getWeightKg() {
    return double.tryParse(userData['weight'] ?? '70') ?? 70;
  }

  String getGoal() {
    return userData['goal'] ?? 'Maintain weight';
  }

  int calculateProtein() {
    final weight = getWeightKg();
    final goal = getGoal();

    double proteinPerKg;

    if (goal == 'Lose fat') {
      proteinPerKg = 2.2;
    } else if (goal == 'Build muscle') {
      proteinPerKg = 1.8;
    } else if (goal == 'Body recomposition') {
      proteinPerKg = 2.0;
    } else if (goal == 'Improve fitness') {
      proteinPerKg = 1.6;
    } else {
      proteinPerKg = 1.6;
    }

    return (weight * proteinPerKg).round();
  }

  int calculateFat() {
    final calories = calculateCalories();
    final goal = getGoal();
    final weight = getWeightKg();

    double fatRatio;

    if (goal == 'Lose fat') {
      fatRatio = 0.25;
    } else if (goal == 'Build muscle') {
      fatRatio = 0.22;
    } else if (goal == 'Body recomposition') {
      fatRatio = 0.25;
    } else if (goal == 'Improve fitness') {
      fatRatio = 0.27;
    } else {
      fatRatio = 0.28;
    }

    final fatFromRatio = (calories * fatRatio) / 9;

    // Safety minimum: about 0.6g/kg
    final minimumFat = weight * 0.6;

    final fat = fatFromRatio < minimumFat ? minimumFat : fatFromRatio;

    return fat.round();
  }

  int calculateCarbs() {
    final calories = calculateCalories();
    final protein = calculateProtein();
    final fat = calculateFat();

    final proteinCalories = protein * 4;
    final fatCalories = fat * 9;

    final remainingCalories = calories - proteinCalories - fatCalories;

    if (remainingCalories <= 0) return 0;

    return (remainingCalories / 4).round();
  }

  @override
  Widget build(BuildContext context) {
    final calories = calculateCalories();
    final protein = calculateProtein();
    final carbs = calculateCarbs();
    final fat = calculateFat();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Your Plan'),
        backgroundColor: const Color(0xFFF8F5FF),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              'Your daily targets are ready 🔥',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 30),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                children: [
                  const Text(
                    'Daily Calories',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$calories kcal',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 25),
                  
                  const Text(
                    'Daily Protein',
                    style: TextStyle(color: Colors.white70, fontSize: 16),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '$protein g',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 25),

                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          children: [
                            const Text(
                              'Daily Carbs',
                              style: TextStyle(color: Colors.white70, fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$carbs g',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            const Text(
                              'Daily Fat',
                              style: TextStyle(color: Colors.white70, fontSize: 16),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '$fat g',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 25),

            Card(
              child: ListTile(
                leading: const Icon(Icons.flag, color: Color(0xFF7C3AED)),
                title: const Text('Selected Goal'),
                subtitle: Text(userData['goal'] ?? 'Maintain weight'),
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(Icons.directions_run, color: Color(0xFF7C3AED)),
                title: const Text('Activity Level'),
                subtitle: Text(userData['activity'] ?? 'Moderate'),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
                onPressed: () async {
                  AppData.name = userData['name'] ?? 'User';
                  AppData.weight = int.tryParse(userData['weight'] ?? '72') ?? 72;
                  AppData.goal = userData['goal'] ?? 'Maintain weight';
                  AppData.dailyCalories = calories;
                  AppData.dailyProtein = protein;
                  AppData.dailyCarbs = carbs;
                  AppData.dailyFat = fat;
                  AppData.hasProfile = true;

                  final age = int.tryParse(userData['age'] ?? '20') ?? 20;
                  final height = int.tryParse(userData['height'] ?? '170') ?? 170;
                  final sex = userData['sex'] ?? 'Male';

                  final response = await ApiService.registerUser(
                    name: AppData.name,
                    email: userData['email'] ?? 'test@gmail.com',
                    password: userData['password'] ?? '123456',
                    age: age,
                    sex: sex,
                    height: height,
                    weight: AppData.weight,
                    goal: AppData.goal,
                    dailyCalories: AppData.dailyCalories,
                    dailyProtein: AppData.dailyProtein,
                  );

                  if (response == null) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Cannot connect to backend. Check Symfony server/IP.'),
                      ),
                    );
                    return;
                  }

                  if (response['user'] == null) {
                    if (!context.mounted) return;

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(response['message'] ?? 'Registration failed'),
                      ),
                    );
                    return;
                  }

                  AppData.userId = response['user']['id'];
                  AppData.age = age;
                  AppData.height = height;
                  AppData.sex = sex;
                  AppData.activity = userData['activity'] ?? 'Moderate';
                  await AppData.saveData();

                  if (!context.mounted) return;

                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const MainNavigation(),
                    ),
                    (route) => false,
                  );
                },
                child: const Text(
                  'Start FitLife',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}