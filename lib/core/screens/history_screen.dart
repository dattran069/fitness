import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/workout_log.dart';
import '../widgets/trend_bar_chart.dart';
import '../widgets/volume_bar_chart.dart';
import 'add_log_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

extension DateTimeExtension on DateTime {
  int dayOfYear() => difference(DateTime(year, 1, 1)).inDays + 1;
}

class _HistoryScreenState extends State<HistoryScreen> with TickerProviderStateMixin {
  List<WorkoutLog> logs = [];

  @override
  void initState() {
    super.initState();
    _loadLogs();
  }

  void _loadLogs() {
    final box = Hive.box('workout_logs');
    final raw = box.get('data', defaultValue: <Map<String, dynamic>>[]);
    logs = raw.map<WorkoutLog>(
          (e) => WorkoutLog.fromJson(Map<String, dynamic>.from(e as Map)),
    ).toList();
    setState(() {});
  }

  Map<String, double> calculateDailyVolume(List<WorkoutLog> logs) {
    final Map<String, double> dailyVolume = {};
    for (var log in logs) {
      final key =
          "${log.date.year.toString().padLeft(4, '0')}-${log.date.month.toString().padLeft(2, '0')}-${log.date.day.toString().padLeft(2, '0')}";
      final volume = log.sets * log.reps * log.weight;
      dailyVolume[key] = (dailyVolume[key] ?? 0) + volume;
    }
    return dailyVolume;
  }

  Map<String, double> calculateWeeklyVolume(List<WorkoutLog> logs) {
    final Map<String, double> weeklyVolume = {};
    for (var log in logs) {
      final weekNumber = ((log.date.dayOfYear() - log.date.weekday + 10) / 7).floor();
      final key = "${log.date.year}-W$weekNumber";
      final volume = log.sets * log.reps * log.weight;
      weeklyVolume[key] = (weeklyVolume[key] ?? 0) + volume;
    }
    return weeklyVolume;
  }

  @override
  Widget build(BuildContext context) {
    logs.sort((a, b) => b.date.compareTo(a.date));
    final dailyVolume = calculateDailyVolume(logs);
    final weeklyVolume = calculateWeeklyVolume(logs);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text("Workout History 📈"),
          bottom: const TabBar(
            tabs: [
              Tab(text: "Daily"),
              Tab(text: "Weekly"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // ---------------- DAILY TAB ----------------
            logs.isEmpty
                ? const Center(child: Text("No workouts logged yet!"))
                : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text(
                      "Total Volume by Day",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(
                    height: 300,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: VolumeBarChart(dailyVolume: dailyVolume),
                    ),
                  ),
                  const Divider(height: 20),

                  // ---------------- LOG LIST ----------------
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      "Workout Logs",
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium!
                          .copyWith(fontWeight: FontWeight.bold),
                    ),
                  ),
                  ListView.builder(
                    physics: const NeverScrollableScrollPhysics(),
                    shrinkWrap: true,
                    itemCount: logs.length,
                    itemBuilder: (context, index) {
                      final log = logs[index];
                      return Dismissible(
                        key: ValueKey("${log.exerciseName}-${log.date.toIso8601String()}"),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.redAccent,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        confirmDismiss: (_) async {
                          return await showDialog(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text("Confirm Delete"),
                              content: const Text("Are you sure you want to delete this log?"),
                              actions: [
                                TextButton(
                                    onPressed: () => Navigator.of(ctx).pop(false),
                                    child: const Text("Cancel")),
                                ElevatedButton(
                                    onPressed: () => Navigator.of(ctx).pop(true),
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
                                    child: const Text("Delete")),
                              ],
                            ),
                          );
                        },
                        onDismissed: (_) async {
                          setState(() {
                            logs.removeAt(index); // <-- Xoá khỏi danh sách hiển thị NGAY LẬP TỨC
                          });

                          // Sau đó mới cập nhật Hive (xoá khỏi database)
                          final box = Hive.box('workout_logs');
                          final raw = box.get('data', defaultValue: <Map<String, dynamic>>[]);
                          List<Map<String, dynamic>> stored = List<Map<String, dynamic>>.from(
                            (raw as List).map((e) => Map<String, dynamic>.from(e as Map)),
                          );

                          stored.removeWhere((e) =>
                          e['exerciseName'] == log.exerciseName &&
                              e['date'] == log.date.toIso8601String());

                          await box.put('data', stored);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text("Deleted ${log.exerciseName}"),
                              action: SnackBarAction(
                                label: "Undo",
                                onPressed: () async {
                                  setState(() => logs.insert(index, log));
                                  final box = Hive.box('workout_logs');
                                  final raw = box.get('data', defaultValue: <Map<String, dynamic>>[]);
                                  List<Map<String, dynamic>> stored = List<Map<String, dynamic>>.from(
                                    (raw as List).map((e) => Map<String, dynamic>.from(e as Map)),
                                  );
                                  stored.add(log.toJson());
                                  await box.put('data', stored);
                                },
                              ),
                            ),
                          );

                        },

                        child: Card(
                          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: ListTile(
                            leading: const Icon(Icons.fitness_center, color: Colors.redAccent),
                            title: Text(log.exerciseName,
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(
                              "Sets: ${log.sets} | Reps: ${log.reps} | Weight: ${log.weight}kg | "
                                  "Volume: ${log.volume.toStringAsFixed(1)} kg",
                            ),
                            trailing: Text("${log.date.day}/${log.date.month}",
                                style: const TextStyle(color: Colors.grey)),
                            onTap: () async {
                              await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => AddLogScreen(existingLog: log),
                                ),
                              );
                              _loadLogs();
                            },
                          ),
                        ),
                      );
                    },
                  )

                ],
              ),
            ),

            // ---------------- WEEKLY TAB ----------------
            logs.isEmpty
                ? const Center(child: Text("No workouts logged yet!"))
                : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Text(
                      "Weekly Trend",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  SizedBox(
                    height: 300,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: TrendBarChart(groupedVolume: weeklyVolume),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),

        // 👉 Nút thêm workout mới
        floatingActionButton: FloatingActionButton(
          onPressed: () async {
            await Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const AddLogScreen()),
            );
            _loadLogs();
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
  void _deleteLog(WorkoutLog log) {
    final box = Hive.box('workout_logs');
    final raw = box.get('data', defaultValue: <Map<String, dynamic>>[]);
    List<Map<String, dynamic>> logs = List<Map<String, dynamic>>.from(
        (raw as List).map((e) => Map<String, dynamic>.from(e as Map))
    );

    final index = logs.indexWhere((e) =>
    e['exerciseName'] == log.exerciseName &&
        e['date'] == log.date.toIso8601String());

    if (index != -1) {
      logs.removeAt(index);
      box.put('data', logs);
      setState(() {});
    }
  }

}
