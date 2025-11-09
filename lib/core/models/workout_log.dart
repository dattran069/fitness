class WorkoutLog {
  final String exerciseName;
  final int sets;
  final int reps;
  final double weight;
  final double volume;
  final DateTime date;

  WorkoutLog({
    required this.exerciseName,
    required this.sets,
    required this.reps,
    required this.weight,
    required this.volume,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'exerciseName': exerciseName,
    'sets': sets,
    'reps': reps,
    'weight': weight,
    'volume': volume,
    'date': date.toIso8601String(),
  };

  factory WorkoutLog.fromJson(Map<String, dynamic> json) => WorkoutLog(
    exerciseName: json['exerciseName'],
    sets: json['sets'],
    reps: json['reps'],
    weight: (json['weight'] as num).toDouble(),
    volume: (json['volume'] as num).toDouble(),
    date: DateTime.parse(json['date']),
  );
}
