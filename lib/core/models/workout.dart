import 'exercise.dart';

class Workout {
  final String id;
  final String name;              // ví dụ "Push Day", "Leg Day"
  final List<Exercise> exercises; // danh sách bài tập
  final DateTime? date;

  Workout({
    required this.id,
    required this.name,
    required this.exercises,
    this.date,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'date': date?.toIso8601String(),
    'exercises': exercises.map((e) => e.toJson()).toList(),
  };

  factory Workout.fromJson(Map<String, dynamic> json) => Workout(
    id: json['id'],
    name: json['name'],
    date: json['date'] != null ? DateTime.parse(json['date']) : null,
    exercises: (json['exercises'] as List)
        .map((e) => Exercise.fromJson(e))
        .toList(),
  );
}
