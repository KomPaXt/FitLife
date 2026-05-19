import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../widgets/app_scaffold.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController weightController;
  late final TextEditingController heightController;
  late final TextEditingController ageController;

  String sex = AppData.sex;
  String activity = AppData.activity;
  String goal = AppData.goal;

  @override
  void initState() {
    super.initState();

    weightController = TextEditingController(text: AppData.weight.toString());
    heightController = TextEditingController(text: AppData.height.toString());
    ageController = TextEditingController(text: AppData.age.toString());
  }

  @override
  void dispose() {
    weightController.dispose();
    heightController.dispose();
    ageController.dispose();
    super.dispose();
  }

  int calculateCalories({
    required int age,
    required int height,
    required int weight,
    required String sex,
    required String activity,
    required String goal,
  }) {
    double bmr = sex == 'Male'
        ? 10 * weight + 6.25 * height - 5 * age + 5
        : 10 * weight + 6.25 * height - 5 * age - 161;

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

  int calculateProtein(int weight, String goal) {
    double proteinPerKg = 1.6;

    if (goal == 'Lose fat') proteinPerKg = 2.2;
    if (goal == 'Build muscle') proteinPerKg = 1.8;
    if (goal == 'Body recomposition') proteinPerKg = 2.0;

    return (weight * proteinPerKg).round();
  }

  int calculateFat(int calories, int weight, String goal) {
    double fatRatio = 0.28;

    if (goal == 'Lose fat') fatRatio = 0.25;
    if (goal == 'Build muscle') fatRatio = 0.22;
    if (goal == 'Body recomposition') fatRatio = 0.25;

    final fatFromRatio = (calories * fatRatio) / 9;
    final minimumFat = weight * 0.6;

    return (fatFromRatio < minimumFat ? minimumFat : fatFromRatio).round();
  }

  int calculateCarbs(int calories, int protein, int fat) {
    final remaining = calories - (protein * 4) - (fat * 9);
    if (remaining <= 0) return 0;
    return (remaining / 4).round();
  }

  Future<void> saveChanges() async {
    final newWeight = int.tryParse(weightController.text) ?? AppData.weight;
    final newHeight = int.tryParse(heightController.text) ?? AppData.height;
    final newAge = int.tryParse(ageController.text) ?? AppData.age;

    final calories = calculateCalories(
      age: newAge,
      height: newHeight,
      weight: newWeight,
      sex: sex,
      activity: activity,
      goal: goal,
    );

    final protein = calculateProtein(newWeight, goal);
    final fat = calculateFat(calories, newWeight, goal);
    final carbs = calculateCarbs(calories, protein, fat);

    AppData.age = newAge;
    AppData.height = newHeight;
    AppData.weight = newWeight;
    AppData.sex = sex;
    AppData.activity = activity;
    AppData.goal = goal;

    AppData.dailyCalories = calories;
    AppData.dailyProtein = protein;
    AppData.dailyCarbs = carbs;
    AppData.dailyFat = fat;

    await AppData.saveData();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully')),
    );

    Navigator.pop(context);
  }

  Widget inputField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'Edit Profile',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
        children: [
          const Text(
            'Update your body info',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'FitLife will recalculate your calories and macros.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 24),

          inputField(
            label: 'Weight (kg)',
            controller: weightController,
            icon: Icons.monitor_weight,
          ),
          inputField(
            label: 'Height (cm)',
            controller: heightController,
            icon: Icons.height,
          ),
          inputField(
            label: 'Age',
            controller: ageController,
            icon: Icons.cake,
          ),

          const SizedBox(height: 8),

          DropdownButtonFormField<String>(
            initialValue: sex,
            decoration: InputDecoration(
              labelText: 'Sex',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
            items: ['Male', 'Female']
                .map((item) => DropdownMenuItem(
                      value: item,
                      child: Text(item),
                    ))
                .toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() => sex = value);
            },
          ),

          const SizedBox(height: 14),

          DropdownButtonFormField<String>(
            initialValue: activity,
            decoration: InputDecoration(
              labelText: 'Activity Level',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
            items: ['Low', 'Moderate', 'High']
                .map((item) => DropdownMenuItem(
                      value: item,
                      child: Text(item),
                    ))
                .toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() => activity = value);
            },
          ),

          const SizedBox(height: 14),

          DropdownButtonFormField<String>(
            initialValue: goal,
            decoration: InputDecoration(
              labelText: 'Goal',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
            items: [
              'Maintain weight',
              'Lose fat',
              'Build muscle',
              'Body recomposition',
              'Improve fitness',
            ]
                .map((item) => DropdownMenuItem(
                      value: item,
                      child: Text(item),
                    ))
                .toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() => goal = value);
            },
          ),

          const SizedBox(height: 26),

          SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: saveChanges,
              child: const Text(
                'Save Changes',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}