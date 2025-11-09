class Exercise {
  final String id;
  final String name;
  final String muscleGroup; // Chest, Back, Legs...
  final String? imageUrl;
  final String? description;

  Exercise({
    required this.id,
    required this.name,
    required this.muscleGroup,
    this.imageUrl,
    this.description,
  });

  factory Exercise.fromJson(Map<String, dynamic> json) => Exercise(
    id: json['id'],
    name: json['name'],
    muscleGroup: json['muscleGroup'],
    imageUrl: json['imageUrl'],
    description: json['description'],
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'muscleGroup': muscleGroup,
    'imageUrl': imageUrl,
    'description': description,
  };
}
