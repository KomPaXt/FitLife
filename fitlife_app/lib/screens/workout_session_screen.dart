import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../models/workout_program.dart';
import '../widgets/app_scaffold.dart';
import 'workout_reward_screen.dart';
import 'dart:async';

class WorkoutSessionScreen extends StatefulWidget {
  final WorkoutProgram program;

  const WorkoutSessionScreen({
    super.key,
    required this.program,
  });

  @override
  State<WorkoutSessionScreen> createState() => _WorkoutSessionScreenState();
}

class _WorkoutSessionScreenState extends State<WorkoutSessionScreen> {
  int currentExerciseIndex = 0;
  int completedSets = 0;
  int restTimeLeft = 0;
  Timer? restTimer;

  void startRestTimer(int seconds) {
    restTimer?.cancel();

    setState(() {
      restTimeLeft = seconds;
    });

    restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (restTimeLeft <= 1) {
        timer.cancel();
        setState(() {
          restTimeLeft = 0;
        });
        return;
      }

      setState(() {
        restTimeLeft--;
      });
    });
  }

  @override
  void dispose() {
    restTimer?.cancel();
    super.dispose();
  }

  Future<void> completeSet() async {
    final exercise = widget.program.exercises[currentExerciseIndex];

    if (completedSets < exercise.sets - 1) {
      setState(() {
        completedSets++;
      });

      startRestTimer(exercise.restSeconds);
      return;
    }

    if (currentExerciseIndex < widget.program.exercises.length - 1) {
      setState(() {
        currentExerciseIndex++;
        completedSets = 0;
      });
      return;
    }

    await AppData.completeWorkout();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const WorkoutRewardScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final exercise = widget.program.exercises[currentExerciseIndex];
    final progress =
        (currentExerciseIndex + (completedSets / exercise.sets)) /
            widget.program.exercises.length;

    return AppScaffold(
      title: 'Workout Session',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
        children: [
          Text(
            widget.program.title,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Exercise ${currentExerciseIndex + 1} of ${widget.program.exercises.length}',
            style: const TextStyle(color: Colors.black54),
          ),

          const SizedBox(height: 18),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress.clamp(0, 1),
              minHeight: 10,
              backgroundColor: const Color(0xFFEDE9FE),
              color: const Color(0xFF7C3AED),
            ),
          ),

          const SizedBox(height: 28),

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
                const Icon(
                  Icons.fitness_center,
                  size: 70,
                  color: Colors.white,
                ),

                const SizedBox(height: 22),

                Text(
                  exercise.name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.w900,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  '${exercise.muscleGroup} • ${exercise.equipment}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              _SessionStat(
                title: 'Set',
                value: '${completedSets + 1}/${exercise.sets}',
              ),
              const SizedBox(width: 12),
              _SessionStat(
                title: 'Reps',
                value: '${exercise.reps}',
              ),
              const SizedBox(width: 12),
              _SessionStat(
                title: 'Rest',
                value: '${exercise.restSeconds}s',
              ),
            ],
          ),

          const SizedBox(height: 24),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(26),
            ),
            child: Text(
              exercise.description,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
                color: Colors.black87,
              ),
            ),
          ),

          const SizedBox(height: 30),

          if (restTimeLeft > 0) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFEDE9FE),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  Text(
                    'Rest: ${restTimeLeft}s',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF7C3AED),
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      restTimer?.cancel();

                      setState(() {
                        restTimeLeft = 0;
                      });
                    },
                    child: const Text(
                      'Skip Rest',
                      style: TextStyle(
                        color: Color(0xFF7C3AED),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
          ],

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
              onPressed: restTimeLeft > 0 ? null : completeSet,
              icon: const Icon(Icons.check),
              label: Text(
                restTimeLeft > 0
                    ? 'Resting...'
                    : currentExerciseIndex == widget.program.exercises.length - 1 &&
                            completedSets == exercise.sets - 1
                        ? 'Finish Workout'
                        : 'Complete Set',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionStat extends StatelessWidget {
  final String title;
  final String value;

  const _SessionStat({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        height: 96,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              title,
              style: const TextStyle(color: Colors.black54),
            ),
          ],
        ),
      ),
    );
  }
  
}