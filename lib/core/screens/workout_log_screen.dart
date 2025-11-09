import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/exercise.dart';
import '../models/workout_log.dart';

class WorkoutLogScreen extends StatefulWidget {
  final Exercise exercise;

  const WorkoutLogScreen({super.key, required this.exercise});

  @override
  State<WorkoutLogScreen> createState() => _WorkoutLogScreenState();
}

class _WorkoutLogScreenState extends State<WorkoutLogScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _setsCtrl = TextEditingController();
  final TextEditingController _repsCtrl = TextEditingController();
  final TextEditingController _weightCtrl = TextEditingController();

  double? totalVolume;

  void _calculateVolume() {
    final sets = int.tryParse(_setsCtrl.text) ?? 0;
    final reps = int.tryParse(_repsCtrl.text) ?? 0;
    final weight = double.tryParse(_weightCtrl.text) ?? 0.0;
    setState(() {
      totalVolume = sets * reps * weight;
    });
  }

  void _saveLog() {
    if (_formKey.currentState!.validate()) {
      _calculateVolume();

      final log = WorkoutLog(
        exerciseName: widget.exercise.name,
        sets: int.parse(_setsCtrl.text),
        reps: int.parse(_repsCtrl.text),
        weight: double.parse(_weightCtrl.text),
        volume: totalVolume ?? 0,
        date: DateTime.now(),
      );

      final box = Hive.box('workout_logs');
      final logs = box.get('data', defaultValue: <Map<String, dynamic>>[]).cast<Map>();
      logs.add(log.toJson());
      box.put('data', logs);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved ${widget.exercise.name} log!')),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;

    return Scaffold(
      appBar: AppBar(
        title: Text(ex.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Muscle: ${ex.muscleGroup}',
                  style: const TextStyle(fontSize: 16, color: Colors.grey)),
              const SizedBox(height: 20),
              TextFormField(
                controller: _setsCtrl,
                decoration: const InputDecoration(
                  labelText: 'Sets',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.isEmpty ? 'Enter sets' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _repsCtrl,
                decoration: const InputDecoration(
                  labelText: 'Reps',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.isEmpty ? 'Enter reps' : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _weightCtrl,
                decoration: const InputDecoration(
                  labelText: 'Weight (kg)',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.isEmpty ? 'Enter weight' : null,
              ),
              const SizedBox(height: 20),
              if (totalVolume != null)
                Text(
                  'Total Volume: ${totalVolume!.toStringAsFixed(1)} kg',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Colors.blue),
                ),
              const Spacer(),
              ElevatedButton.icon(
                onPressed: _saveLog,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
                icon: const Icon(Icons.save),
                label: const Text('Save Workout Log'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
