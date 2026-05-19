import 'package:flutter/material.dart';

import '../data/workout_data.dart';
import 'workout_details_screen.dart';

class ProgramsScreen extends StatelessWidget {
  const ProgramsScreen({super.key});

  Widget difficultyChip(String difficulty) {
    Color color;

    switch (difficulty) {
      case 'Beginner':
        color = Colors.green;
        break;

      case 'Intermediate':
        color = Colors.orange;
        break;

      default:
        color = Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        difficulty,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget programCard(BuildContext context, int index) {
    final program = workoutPrograms[index];

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => WorkoutDetailsScreen(
              program: program,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 18),
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              program.title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              program.subtitle,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 15,
              ),
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                difficultyChip(program.difficulty),

                const Spacer(),

                const Icon(
                  Icons.timer_outlined,
                  size: 20,
                  color: Colors.black54,
                ),

                const SizedBox(width: 6),

                Text(
                  '${program.durationMinutes} min',
                  style: const TextStyle(
                    color: Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                const Icon(
                  Icons.fitness_center,
                  color: Color(0xFF7C3AED),
                ),

                const SizedBox(width: 8),

                Text(
                  '${program.exercises.length} exercises',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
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
        title: const Text('Workout Programs'),
        centerTitle: true,
        backgroundColor: const Color(0xFFF8F5FF),
      ),

      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        children: [
          const Text(
            'Train like an athlete 💪',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'Choose a program and stay consistent.',
            style: TextStyle(
              fontSize: 16,
              color: Colors.black54,
            ),
          ),

          const SizedBox(height: 28),

          ...List.generate(
            workoutPrograms.length,
            (index) => programCard(context, index),
          ),
        ],
      ),
    );
  }
}
