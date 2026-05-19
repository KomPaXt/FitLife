import 'package:flutter/material.dart';
import '../data/app_data.dart';

class FoodDetailsScreen extends StatelessWidget {
  final Map<String, dynamic> food;

  const FoodDetailsScreen({
    super.key,
    required this.food,
  });

  Widget macroCard(String title, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Icon(icon, color: const Color(0xFF7C3AED)),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Text(title, style: const TextStyle(color: Colors.black54)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: Text(food['name']),
        backgroundColor: const Color(0xFFF8F5FF),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: const Color(0xFF7C3AED),
                borderRadius: BorderRadius.circular(28),
              ),
              child: Column(
                children: [
                  Icon(food['icon'], size: 80, color: Colors.white),
                  const SizedBox(height: 18),
                  Text(
                    food['name'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    food['calories'],
                    style: const TextStyle(color: Colors.white70, fontSize: 18),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 25),
            Row(
              children: [
                macroCard('Protein', food['protein'], Icons.egg_alt),
                const SizedBox(width: 12),
                macroCard('Carbs', food['carbs'], Icons.rice_bowl),
                const SizedBox(width: 12),
                macroCard('Fat', food['fat'], Icons.water_drop),
              ],
            ),
            const Spacer(),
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
                  AppData.caloriesEaten += int.parse(
                    food['calories'].replaceAll(' kcal', ''),
                  );

                  AppData.proteinEaten += int.parse(
                    food['protein'].replaceAll('g', ''),
                  );

                  await AppData.saveData();
                  
                  if (!context.mounted) return;

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('${food['name']} added to today 🔥'),
                    ),
                  );

                  Navigator.pop(context);
                },
                child: const Text(
                  'Add to Today',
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