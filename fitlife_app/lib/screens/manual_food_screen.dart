import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../services/api_service.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/section_title.dart';

class ManualFoodScreen extends StatefulWidget {
  const ManualFoodScreen({super.key});

  @override
  State<ManualFoodScreen> createState() => _ManualFoodScreenState();
}

class _ManualFoodScreenState extends State<ManualFoodScreen> {
  final nameController = TextEditingController();
  final caloriesController = TextEditingController();
  final proteinController = TextEditingController();
  final carbsController = TextEditingController();
  final fatController = TextEditingController();
  final quantityController = TextEditingController(text: '100');

  @override
  void dispose() {
    nameController.dispose();
    caloriesController.dispose();
    proteinController.dispose();
    carbsController.dispose();
    fatController.dispose();
    quantityController.dispose();
    super.dispose();
  }

  int parsePositiveInt(TextEditingController controller, {int fallback = 0}) {
    final value = int.tryParse(controller.text.trim()) ?? fallback;
    return value < 0 ? 0 : value;
  }

  Future<void> addManualFood() async {
    if (AppData.userId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login first to save food logs.'),
        ),
      );
      return;
    }
    final foodName = nameController.text.trim();
    final calories = parsePositiveInt(caloriesController);
    final protein = parsePositiveInt(proteinController);
    final carbs = parsePositiveInt(carbsController);
    final fat = parsePositiveInt(fatController);
    final quantity = parsePositiveInt(quantityController, fallback: 100);

    if (foodName.isEmpty || calories <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter food name and calories')),
      );
      return;
    }

    final savedLog = await ApiService.addNutritionLog(
      userId: AppData.userId,
      foodName: foodName,
      calories: calories,
      protein: protein,
      carbs: carbs,
      fat: fat,
      quantity: quantity,
    );

    if (savedLog == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save food log. Check backend.')),
      );
      return;
    }

    AppData.caloriesEaten += calories;
    AppData.proteinEaten += protein;
    AppData.carbsEaten += carbs;
    AppData.fatEaten += fat;

    await AppData.saveData();

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$foodName added successfully 🔥')),
    );

    Navigator.pop(context);
  }

  Widget inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? suffix,
    TextInputType keyboardType = TextInputType.number,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          suffixText: suffix,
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
      title: 'Manual Food',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
        children: [
          const SectionTitle(
            title: 'Add food manually 🍽️',
            subtitle: 'Log custom meals when barcode scanning is not available',
          ),

          const SizedBox(height: 24),

          Container(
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
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              children: [
                Icon(Icons.edit_note, color: Colors.white, size: 38),
                SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'Enter nutrition values for the portion you actually ate.',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          inputField(
            controller: nameController,
            label: 'Food name',
            icon: Icons.restaurant,
            keyboardType: TextInputType.text,
          ),

          inputField(
            controller: caloriesController,
            label: 'Calories',
            icon: Icons.local_fire_department,
            suffix: 'kcal',
          ),

          inputField(
            controller: proteinController,
            label: 'Protein',
            icon: Icons.egg_alt,
            suffix: 'g',
          ),

          inputField(
            controller: carbsController,
            label: 'Carbs',
            icon: Icons.rice_bowl,
            suffix: 'g',
          ),

          inputField(
            controller: fatController,
            label: 'Fat',
            icon: Icons.water_drop,
            suffix: 'g',
          ),

          inputField(
            controller: quantityController,
            label: 'Quantity',
            icon: Icons.scale,
            suffix: 'g',
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: addManualFood,
              icon: const Icon(Icons.add),
              label: const Text(
                'Add to Today',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
