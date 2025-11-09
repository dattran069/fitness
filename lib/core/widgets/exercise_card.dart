// widgets/exercise_card.dart
import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../screens/workout_log_screen.dart';
import '../utils/images.dart';

class ExerciseCard extends StatelessWidget {
  final Exercise exercise;

  const ExerciseCard({super.key, required this.exercise});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Image.asset(exercise.imageUrl ?? Images.alarm, width: 50),
        title: Text(exercise.name),
        subtitle: Text(exercise.muscleGroup),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => WorkoutLogScreen(exercise: exercise),
            ),
          );
        },
      ),
    );
  }
}
