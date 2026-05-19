import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../services/api_service.dart';
import '../widgets/app_scaffold.dart';
import '../widgets/macro_card.dart';
import '../widgets/section_title.dart';

class ScannedProductScreen extends StatefulWidget {
  final Map<String, dynamic> product;

  const ScannedProductScreen({
    super.key,
    required this.product,
  });

  @override
  State<ScannedProductScreen> createState() => _ScannedProductScreenState();
}

class _ScannedProductScreenState extends State<ScannedProductScreen> {
  final gramsController = TextEditingController(text: '100');

  @override
  void dispose() {
    gramsController.dispose();
    super.dispose();
  }

  int calculateValue(int per100gValue, double grams) {
    if (grams <= 0) return 0;
    return ((per100gValue * grams) / 100).round();
  }

  double? getPackageGrams() {
    final quantity = widget.product['quantity'].toString().toLowerCase();
    final match = RegExp(r'(\d+(\.\d+)?)').firstMatch(quantity);

    if (match == null) return null;

    final number = double.tryParse(match.group(1)!);
    if (number == null) return null;

    if (quantity.contains('kg')) return number * 1000;
    if (quantity.contains('g')) return number;
    if (quantity.contains('ml')) return number;
    if (quantity.contains('l')) return number * 1000;

    return null;
  }

  Future<void> addFood(double grams) async {
    if (AppData.userId == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please login first to save food logs.'),
        ),
      );
      return;
    }

    if (grams <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid portion size.')),
      );
      return;
    }

    final calories = calculateValue(widget.product['calories'], grams);
    final protein = calculateValue(widget.product['protein'], grams);
    final carbs = calculateValue(widget.product['carbs'], grams);
    final fat = calculateValue(widget.product['fat'], grams);

    final savedLog = await ApiService.addNutritionLog(
      userId: AppData.userId,
      foodName: widget.product['name'],
      calories: calories,
      protein: protein,
      carbs: carbs,
      fat: fat,
      quantity: grams.round(),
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
      SnackBar(
        content: Text(
          '${widget.product['name']} added: $calories kcal, ${protein}g protein 🔥',
        ),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return AppScaffold(
      title: 'Scanned Product',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF7C3AED),
                  Color(0xFF2563EB),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(34),
            ),
            child: Column(
              children: [
                Container(
                  width: 78,
                  height: 78,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.16),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.qr_code_scanner,
                    size: 42,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 18),

                Text(
                  product['name'],
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  product['brand'],
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),

                const SizedBox(height: 8),

                Text(
                  'Quantity: ${product['quantity'] == null || product['quantity'].toString().trim().isEmpty ? 'Unknown quantity' : product['quantity']}',
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          const SectionTitle(
            title: 'Nutrition per 100g',
            subtitle: 'Values received from OpenFoodFacts',
          ),

          const SizedBox(height: 16),

          Row(
            children: [
              MacroCard(
                title: 'Calories',
                value: '${product['calories']} kcal',
                icon: Icons.local_fire_department,
              ),
              const SizedBox(width: 12),
              MacroCard(
                title: 'Protein',
                value: '${product['protein']}g',
                icon: Icons.egg_alt,
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              MacroCard(
                title: 'Carbs',
                value: '${product['carbs']}g',
                icon: Icons.rice_bowl,
              ),
              const SizedBox(width: 12),
              MacroCard(
                title: 'Fat',
                value: '${product['fat']}g',
                icon: Icons.water_drop,
              ),
            ],
          ),

          const SizedBox(height: 28),

          const SectionTitle(
            title: 'Portion',
            subtitle: 'Choose how much you actually ate',
          ),

          const SizedBox(height: 14),

          TextField(
            controller: gramsController,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(
              labelText: 'Grams eaten',
              suffixText: 'g',
              prefixIcon: const Icon(Icons.scale),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            height: 58,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF7C3AED),
                side: const BorderSide(color: Color(0xFF7C3AED)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              onPressed: () {
                final packageGrams = getPackageGrams();

                if (packageGrams == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Package quantity not available. Enter grams manually.',
                      ),
                    ),
                  );
                  return;
                }

                addFood(packageGrams);
              },
              icon: const Icon(Icons.inventory_2_outlined),
              label: const Text(
                'I ate the whole package',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
          ),

          const SizedBox(height: 12),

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
              onPressed: () {
                final grams = double.tryParse(gramsController.text) ?? 100;
                addFood(grams);
              },
              icon: const Icon(Icons.add),
              label: const Text(
                'Add Portion to Today',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
