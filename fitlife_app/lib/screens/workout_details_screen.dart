import 'package:flutter/material.dart';

import '../data/workout_data.dart';
import '../models/exercise.dart';
import '../models/workout_program.dart';
import 'exercise_library_screen.dart';
import 'workout_session_screen.dart';

class WorkoutDetailsScreen extends StatefulWidget {
  final WorkoutProgram program;

  const WorkoutDetailsScreen({
    super.key,
    required this.program,
  });

  @override
  State<WorkoutDetailsScreen> createState() => _WorkoutDetailsScreenState();
}

class _WorkoutDetailsScreenState extends State<WorkoutDetailsScreen> {
  late List<Exercise> exercises;

  @override
  void initState() {
    super.initState();
    exercises = List.from(widget.program.exercises);
  }

  WorkoutProgram get currentProgram {
    return WorkoutProgram(
      title: widget.program.title,
      subtitle: widget.program.subtitle,
      difficulty: widget.program.difficulty,
      durationMinutes: widget.program.durationMinutes,
      exercises: exercises,
    );
  }

  void replaceExercise(int index, Exercise newExercise) {
    setState(() {
      exercises[index] = newExercise;
    });
  }

  Widget infoChip(IconData icon, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF7C3AED).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF7C3AED)),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget exerciseCard(int index, Exercise exercise) {

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            exercise.name,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 8),

          Text(
            exercise.description,
            style: const TextStyle(color: Colors.black54),
          ),

          const SizedBox(height: 16),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              infoChip(Icons.repeat, '${exercise.sets} sets'),
              infoChip(Icons.fitness_center, '${exercise.reps} reps'),
              infoChip(Icons.timer, '${exercise.restSeconds}s rest'),
              infoChip(Icons.build, exercise.equipment),
            ],
          ),

          const SizedBox(height: 16),

          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF7C3AED),
                side: const BorderSide(color: Color(0xFF7C3AED)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExerciseLibraryScreen(
                      exercises: exerciseLibrary,
                      initialMuscle: exercise.muscleGroup,
                      onSelect: (newExercise) {
                        replaceExercise(index, newExercise);
                      },
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.swap_horiz),
              label: const Text(
                'Replace Exercise',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: Text(widget.program.title),
        backgroundColor: const Color(0xFFF8F5FF),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
        children: [
          Text(
            widget.program.title,
            style: const TextStyle(fontSize: 34, fontWeight: FontWeight.bold),
          ),

          const SizedBox(height: 10),

          Text(
            widget.program.subtitle,
            style: const TextStyle(fontSize: 16, color: Colors.black54),
          ),

          const SizedBox(height: 28),

          ...exercises.asMap().entries.map(
                (entry) => exerciseCard(entry.key, entry.value),
              ),

          const SizedBox(height: 30),

          SizedBox(
            width: double.infinity,
            height: 58,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF7C3AED),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => WorkoutSessionScreen(
                      program: currentProgram,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.play_arrow),
              label: const Text(
                'Start Workout',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }
}