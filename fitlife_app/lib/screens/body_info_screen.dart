import 'package:flutter/material.dart';

import '../widgets/app_scaffold.dart';
import '../widgets/section_title.dart';
import 'goal_screen.dart';

class BodyInfoScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const BodyInfoScreen({
    super.key,
    required this.userData,
  });

  @override
  State<BodyInfoScreen> createState() => _BodyInfoScreenState();
}

class _BodyInfoScreenState extends State<BodyInfoScreen> {
  final ageController = TextEditingController();
  final heightController = TextEditingController();
  final weightController = TextEditingController();

  String selectedSex = 'Male';
  String selectedActivity = 'Moderate';

  @override
  void dispose() {
    ageController.dispose();
    heightController.dispose();
    weightController.dispose();
    super.dispose();
  }

  Widget inputField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? suffix,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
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
      title: 'Body Info',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
        children: [
          const SectionTitle(
            title: 'Tell us about your body 💪',
            subtitle: 'This helps FitLife calculate your calories and macros accurately',
          ),

          const SizedBox(height: 24),

          Container(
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
            child: const Row(
              children: [
                Icon(Icons.analytics, color: Colors.white, size: 40),
                SizedBox(width: 16),
                Expanded(
                  child: Text(
                    'More accurate info = smarter nutrition and training targets.',
                    style: TextStyle(
                      color: Colors.white,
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
            controller: ageController,
            label: 'Age',
            icon: Icons.cake_outlined,
          ),

          inputField(
            controller: heightController,
            label: 'Height',
            icon: Icons.height,
            suffix: 'cm',
          ),

          inputField(
            controller: weightController,
            label: 'Weight',
            icon: Icons.monitor_weight_outlined,
            suffix: 'kg',
          ),

          const SizedBox(height: 8),

          DropdownButtonFormField<String>(
            initialValue: selectedSex,
            decoration: InputDecoration(
              labelText: 'Sex',
              prefixIcon: const Icon(Icons.person_outline),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
            items: ['Male', 'Female']
                .map(
                  (item) => DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() => selectedSex = value);
            },
          ),

          const SizedBox(height: 14),

          DropdownButtonFormField<String>(
            initialValue: selectedActivity,
            decoration: InputDecoration(
              labelText: 'Activity Level',
              prefixIcon: const Icon(Icons.directions_run),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(18),
                borderSide: BorderSide.none,
              ),
            ),
            items: ['Low', 'Moderate', 'High']
                .map(
                  (item) => DropdownMenuItem(
                    value: item,
                    child: Text(item),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() => selectedActivity = value);
            },
          ),

          const SizedBox(height: 28),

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

                updatedData['age'] = ageController.text.trim();
                updatedData['height'] = heightController.text.trim();
                updatedData['weight'] = weightController.text.trim();
                updatedData['sex'] = selectedSex;
                updatedData['activity'] = selectedActivity;

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GoalScreen(userData: updatedData),
                  ),
                );
              },
              child: const Text(
                'Continue',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
            ),
          ),
        ],
      ),
    );
  }
}