import 'package:flutter/material.dart';
import '../data/app_data.dart';
import 'barcode_scanner_screen.dart';
import '../services/open_food_facts_service.dart';
import 'scanned_product_screen.dart';
import 'manual_food_screen.dart';
import '../widgets/macro_card.dart';
import '../widgets/section_title.dart';
import 'premium_screen.dart';

class NutritionScreen extends StatelessWidget {
  const NutritionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final caloriesLeft = AppData.remainingInt(
      AppData.dailyCalories,
      AppData.caloriesEaten,
    );
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Nutrition'),
        centerTitle: true,
        backgroundColor: const Color(0xFFF8F5FF),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFF7C3AED),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Today Nutrition',
                  style: TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 8),

                Text(
                  '${AppData.caloriesEaten} / ${AppData.dailyCalories} kcal',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 14),

                LinearProgressIndicator(
                  value: AppData.dailyCalories == 0
                      ? 0
                      : AppData.cappedProgress(
                          AppData.caloriesEaten,
                          AppData.dailyCalories,
                        ),
                  backgroundColor: Colors.white24,
                  color: Colors.white,
                  minHeight: 8,
                ),

                const SizedBox(height: 18),

                Text(
                  'Protein: ${AppData.proteinEaten}/${AppData.dailyProtein}g',
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  'Carbs: ${AppData.carbsEaten}/${AppData.dailyCarbs}g',
                  style: const TextStyle(color: Colors.white),
                ),
                const SizedBox(height: 6),
                Text(
                  'Fat: ${AppData.fatEaten}/${AppData.dailyFat}g',
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const SectionTitle(
            title: 'Macros',
            subtitle: 'Your current daily nutrition balance',
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              MacroCard(
                title: 'Protein',
                value: '${AppData.proteinEaten}/${AppData.dailyProtein}g',
                icon: Icons.egg_alt,
              ),
              const SizedBox(width: 12),
              MacroCard(
                title: 'Carbs',
                value: '${AppData.carbsEaten}/${AppData.dailyCarbs}g',
                icon: Icons.rice_bowl,
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              MacroCard(
                title: 'Fat',
                value: '${AppData.fatEaten}/${AppData.dailyFat}g',
                icon: Icons.water_drop,
              ),
              const SizedBox(width: 12),
              MacroCard(
                title: 'Left',
                value: '$caloriesLeft kcal',
                icon: Icons.local_fire_department,
              ),
            ],
          ),

          const SizedBox(height: 20),

          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onPressed: () async {
                if (!AppData.canUsePremiumFeatures()) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const PremiumScreen()),
                  );
                  return;
                }
                final barcode = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BarcodeScannerScreen(),
                  ),
                );

                if (barcode == null || !context.mounted) return;

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Searching product...')),
                );

                final product = await OpenFoodFactsService.getProductByBarcode(
                  barcode,
                );

                if (!context.mounted) return;

                if (product == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Product not found')),
                  );
                  return;
                }

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ScannedProductScreen(product: product),
                  ),
                );
              },
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text(
                'Scan Barcode',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            height: 55,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF7C3AED),
                side: const BorderSide(color: Color(0xFF7C3AED)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ManualFoodScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.edit_note),
              label: const Text(
                'Add Food Manually',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 25),
        ],
      ),
    );
  }
}
