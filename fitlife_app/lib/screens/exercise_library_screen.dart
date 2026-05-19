import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../widgets/app_scaffold.dart';

class ExerciseLibraryScreen extends StatefulWidget {
  final List<Exercise> exercises;
  final Function(Exercise) onSelect;
  final String initialMuscle;

  const ExerciseLibraryScreen({
    super.key,
    required this.exercises,
    required this.onSelect,
    required this.initialMuscle,
  });

  @override
  State<ExerciseLibraryScreen> createState() =>
      _ExerciseLibraryScreenState();
}

class _ExerciseLibraryScreenState extends State<ExerciseLibraryScreen> {
  late String selectedMuscle;

  @override
  void initState() {
    super.initState();
    final hasInitialMuscle = widget.exercises.any(
      (exercise) => exercise.muscleGroup == widget.initialMuscle,
    );
    selectedMuscle = hasInitialMuscle ? widget.initialMuscle : 'All';
  }

  @override
  Widget build(BuildContext context) {
    final muscleGroups = widget.exercises
        .map((exercise) => exercise.muscleGroup)
        .toSet()
        .toList()
      ..sort();

    final muscles = [
      'All',
      if (muscleGroups.remove(widget.initialMuscle)) widget.initialMuscle,
      ...muscleGroups,
    ];

    final filteredExercises =
        selectedMuscle == 'All'
            ? widget.exercises
            : widget.exercises
                .where(
                  (e) => e.muscleGroup == selectedMuscle,
                )
                .toList();

    return AppScaffold(
      title: 'Exercise Library',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
        children: [
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemBuilder: (_, index) {
                final muscle = muscles[index];
                final selected =
                    selectedMuscle == muscle;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      selectedMuscle = muscle;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                    ),
                    decoration: BoxDecoration(
                      color:
                          selected
                              ? const Color(0xFF7C3AED)
                              : Colors.white,
                      borderRadius:
                          BorderRadius.circular(20),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      muscle,
                      style: TextStyle(
                        color:
                            selected
                                ? Colors.white
                                : Colors.black87,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
              separatorBuilder:
                  (context, index) => const SizedBox(width: 10),
              itemCount: muscles.length,
            ),
          ),

          const SizedBox(height: 24),

          ...filteredExercises.map(
            (exercise) => Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(26),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: 0.04,
                    ),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor:
                        Color(0xFFEDE9FE),
                    child: Icon(
                      Icons.fitness_center,
                      color: Color(0xFF7C3AED),
                    ),
                  ),

                  const SizedBox(width: 16),

                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight:
                                FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 5),

                        Text(
                          '${exercise.muscleGroup} • ${exercise.reps} reps',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.black54,
                          ),
                        ),
                      ],
                    ),
                  ),

                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          const Color(0xFF7C3AED),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      widget.onSelect(exercise);
                      Navigator.pop(context);
                    },
                    child: const Text('Select'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
