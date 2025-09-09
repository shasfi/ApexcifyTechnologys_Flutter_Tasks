import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const FitnessApp());
}

class FitnessApp extends StatelessWidget {
  const FitnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Fitness Tracker",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const DashboardPage(),
    );
  }
}


class FitnessEntry {
  final String date; 
  final int steps;
  final String type; 
  final int minutes;
  final int calories;

  FitnessEntry({
    required this.date,
    required this.steps,
    required this.type,
    required this.minutes,
    required this.calories,
  });

  Map<String, dynamic> toJson() => {
        "date": date,
        "steps": steps,
        "type": type,
        "minutes": minutes,
        "calories": calories,
      };

  factory FitnessEntry.fromJson(Map<String, dynamic> j) => FitnessEntry(
        date: j["date"],
        steps: j["steps"],
        type: j["type"],
        minutes: j["minutes"],
        calories: j["calories"],
      );
}


class FitnessRepo {
  static const _key = "fitness_entries_v1";

  Future<List<FitnessEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return list.map(FitnessEntry.fromJson).toList();
  }

  Future<void> save(List<FitnessEntry> items) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(_key, raw);
  }
}

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final repo = FitnessRepo();
  List<FitnessEntry> entries = [];

  
  int todaySteps = 0;
  int todayCalories = 0;
  int todayMinutes = 0;

  
  late List<_DayBucket> week; // length 7

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  String _fmtDate(DateTime d) {
   
    return "${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}";
  }

  Future<void> _loadAll() async {
    final data = await repo.load();
    setState(() {
      entries = data;
    });
    _recompute();
  }

  void _recompute() {
    final now = DateTime.now();
    final today = _fmtDate(now);

    todaySteps = 0;
    todayCalories = 0;
    todayMinutes = 0;

    for (final e in entries.where((e) => e.date == today)) {
      todaySteps += e.steps;
      todayCalories += e.calories;
      todayMinutes += e.minutes;
    }

   
    final last7 = List.generate(7, (i) => now.subtract(Duration(days: 6 - i)));
    final labels = ["M", "T", "W", "T", "F", "S", "S"];
    week = List.generate(7, (i) => _DayBucket(label: labels[i], steps: 0, calories: 0, minutes: 0));

    for (int i = 0; i < 7; i++) {
      final dStr = _fmtDate(last7[i]);
      for (final e in entries.where((x) => x.date == dStr)) {
        week[i] = week[i].copyWith(
          steps: week[i].steps + e.steps,
          calories: week[i].calories + e.calories,
          minutes: week[i].minutes + e.minutes,
        );
      }
    }
    setState(() {});
  }

  Future<void> _addEntryDialog() async {
    final stepsCtrl = TextEditingController();
    final calCtrl = TextEditingController();
    final minCtrl = TextEditingController();
    String type = "Running";
    final types = ["Running", "Walking", "Cycling", "Gym", "Yoga", "Other"];

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Log Fitness Activity"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: type,
                items: types.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (v) => type = v ?? "Running",
                decoration: const InputDecoration(labelText: "Exercise Type"),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: stepsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Steps (optional)", hintText: "e.g., 2500"),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: minCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Workout Minutes", hintText: "e.g., 30"),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: calCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "Calories Burned", hintText: "e.g., 200"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          FilledButton(
            onPressed: () async {
              final now = DateTime.now();

              // ✅ Null-safe parsing with clamp
              final steps = (int.tryParse(stepsCtrl.text.trim()) ?? 0).clamp(0, 100000);
              final minutes = (int.tryParse(minCtrl.text.trim()) ?? 0).clamp(0, 1440);
              final calories = (int.tryParse(calCtrl.text.trim()) ?? 0).clamp(0, 100000);

              final entry = FitnessEntry(
                date: _fmtDate(now),
                steps: steps,
                type: type,
                minutes: minutes,
                calories: calories,
              );

              final updated = [...entries, entry];
              await repo.save(updated);
              setState(() => entries = updated);
              _recompute();
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text("Save"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final goalSteps = 10000;
    final goalMinutes = 60;
    final goalCalories = 600;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Fitness Tracker"),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addEntryDialog,
        icon: const Icon(Icons.add),
        label: const Text("Log Activity"),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
           
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Today's Summary", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  _metric("Steps", todaySteps, goalSteps),
                  const SizedBox(height: 8),
                  _progress(todaySteps / goalSteps, Colors.teal),
                  const SizedBox(height: 12),
                  _metric("Workout Minutes", todayMinutes, goalMinutes),
                  const SizedBox(height: 8),
                  _progress(todayMinutes / goalMinutes, Colors.blue),
                  const SizedBox(height: 12),
                  _metric("Calories", todayCalories, goalCalories),
                  const SizedBox(height: 8),
                  _progress(todayCalories / goalCalories, Colors.orange),
                ],
              ),
            ),
            const SizedBox(height: 16),

            
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Weekly Summary (Last 7 Days)", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 12),
                  _simpleBarChart(
                    data: week.map((e) => e.steps.toDouble()).toList(),
                    labels: const ["M", "T", "W", "T", "F", "S", "S"],
                    color: Colors.teal,
                    title: "Steps",
                  ),
                  const SizedBox(height: 12),
                  _simpleBarChart(
                    data: week.map((e) => e.calories.toDouble()).toList(),
                    labels: const ["M", "T", "W", "T", "F", "S", "S"],
                    color: Colors.orange,
                    title: "Calories",
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            
            _card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Recent Entries", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  if (entries.isEmpty)
                    const Text("No entries yet. Tap 'Log Activity' to add your first."),
                  for (final e in entries.reversed.take(10))
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: Colors.teal.withOpacity(.1),
                        child: const Icon(Icons.fitness_center, color: Colors.teal),
                      ),
                      title: Text("${e.type} • ${e.minutes} min • ${e.calories} cal"),
                      subtitle: Text("${e.date} • steps: ${e.steps}"),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card({required Widget child}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(padding: const EdgeInsets.all(16), child: child),
    );
  }

  Widget _metric(String label, int value, int goal) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        Text("$value / $goal"),
      ],
    );
  }

  Widget _progress(double v, Color c) {
    final value = v.isNaN ? 0.0 : v.clamp(0.0, 1.0);
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: LinearProgressIndicator(
        value: value,
        minHeight: 10,
        backgroundColor: Colors.grey.shade300,
        color: c,
      ),
    );
  }

  Widget _simpleBarChart({
    required List<double> data,
    required List<String> labels,
    required Color color,
    required String title,
  }) {
    final maxVal = (data.isEmpty ? 0 : data.reduce((a, b) => a > b ? a : b)).clamp(0, double.infinity);
    final safeMax = maxVal == 0 ? 1 : maxVal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        SizedBox(
          height: 140,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final barWidth = constraints.maxWidth / (data.length * 2);
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(data.length, (i) {
                  final h = (data[i] / safeMax) * 110; // bar height
                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Container(
                          height: h,
                          width: barWidth,
                          decoration: BoxDecoration(
                            color: color.withOpacity(.9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(labels[i], style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  );
                }),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _DayBucket {
  final String label;
  final int steps;
  final int calories;
  final int minutes;

  _DayBucket({
    required this.label,
    required this.steps,
    required this.calories,
    required this.minutes,
  });

  _DayBucket copyWith({int? steps, int? calories, int? minutes}) => _DayBucket(
        label: label,
        steps: steps ?? this.steps,
        calories: calories ?? this.calories,
        minutes: minutes ?? this.minutes,
      );
}
