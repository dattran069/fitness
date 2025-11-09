import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/workout_log.dart';

class AddLogScreen extends StatefulWidget {
  final WorkoutLog? existingLog;

  const AddLogScreen({super.key, this.existingLog});

  @override
  State<AddLogScreen> createState() => _AddLogScreenState();
}

class _AddLogScreenState extends State<AddLogScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _setsController;
  late TextEditingController _repsController;
  late TextEditingController _weightController;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final log = widget.existingLog;

    _nameController = TextEditingController(text: log?.exerciseName ?? '');
    _setsController = TextEditingController(text: log?.sets.toString() ?? '');
    _repsController = TextEditingController(text: log?.reps.toString() ?? '');
    _weightController = TextEditingController(text: log?.weight.toString() ?? '');
    _selectedDate = log?.date ?? DateTime.now();
  }

  void _saveLog() {
    if (!_formKey.currentState!.validate()) return;

    final newLog = WorkoutLog(
      exerciseName: _nameController.text.trim(),
      sets: int.parse(_setsController.text),
      reps: int.parse(_repsController.text),
      weight: double.parse(_weightController.text),
      date: _selectedDate, volume: int.parse(_setsController.text) *
        int.parse(_repsController.text) *
        double.parse(_weightController.text),
    );

    final box = Hive.box('workout_logs');
    final raw = box.get('data', defaultValue: <Map<String, dynamic>>[]);

    List<Map<String, dynamic>> logs = List<Map<String, dynamic>>.from(
        (raw as List).map((e) => Map<String, dynamic>.from(e as Map))
    );

    // Nếu là chỉnh sửa
    if (widget.existingLog != null) {
      final oldDateStr = widget.existingLog!.date.toIso8601String();
      final index = logs.indexWhere((e) => e['date'] == oldDateStr);
      if (index != -1) {
        logs[index] = newLog.toJson();
      }
    } else {
      logs.add(newLog.toJson());
    }


    box.put('data', logs);
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existingLog != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Workout' : 'Add Workout'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: "Exercise Name"),
                validator: (v) => v!.isEmpty ? "Enter exercise name" : null,
              ),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _setsController,
                      decoration: const InputDecoration(labelText: "Sets"),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? "Enter sets" : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _repsController,
                      decoration: const InputDecoration(labelText: "Reps"),
                      keyboardType: TextInputType.number,
                      validator: (v) => v!.isEmpty ? "Enter reps" : null,
                    ),
                  ),
                ],
              ),
              TextFormField(
                controller: _weightController,
                decoration: const InputDecoration(labelText: "Weight (kg)"),
                keyboardType: TextInputType.number,
                validator: (v) => v!.isEmpty ? "Enter weight" : null,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text("Date: ${_selectedDate.toLocal().toString().split(' ')[0]}"),
                  TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _selectedDate,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2030),
                      );
                      if (picked != null) setState(() => _selectedDate = picked);
                    },
                    child: const Text("Pick Date"),
                  )
                ],
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _saveLog,
                icon: Icon(isEditing ? Icons.save : Icons.add),
                label: Text(isEditing ? "Save Changes" : "Add Log"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
