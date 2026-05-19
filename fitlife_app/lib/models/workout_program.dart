import 'exercise.dart';

class WorkoutProgram {
  final String title;
  final String subtitle;
  final String difficulty;
  final int durationMinutes;
  final List<Exercise> exercises;

  WorkoutProgram({
    required this.title,
    required this.subtitle,
    required this.difficulty,
    required this.durationMinutes,
    required this.exercises,
  });
}