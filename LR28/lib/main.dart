import 'dart:async';
import 'package:flutter/material.dart';

void main() => runApp(const WorkoutApp());

/// ===== МОДЕЛЬ ДАННЫХ =====
class Workout {
  final String name;
  final String description;
  const Workout({required this.name, required this.description});
}

const workouts = [
  Workout(
    name: 'The Limb Loosener',
    description: '5 Handstand push-ups\n10 1-legged squats\n15 Pull-ups',
  ),
  Workout(
    name: 'Core Agony',
    description: '100 Pull-ups\n100 Push-ups\n100 Sit-ups\n100 Squats',
  ),
  Workout(
    name: 'The Wimp Special',
    description: '5 Pull-ups\n10 Push-ups\n15 Squats',
  ),
  Workout(
    name: 'Strength and Length',
    description:
        '500 meter run\n21 x 1.5 pood kettlebell swing\n21 x pull-ups',
  ),
];

/// ===== ОСНОВНОЕ ПРИЛОЖЕНИЕ =====
class WorkoutApp extends StatelessWidget {
  const WorkoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Workout (Dynamic Fragments)',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blueAccent,
      ),
      home: const MainPage(),
    );
  }
}

/// ===== ГЛАВНАЯ СТРАНИЦА =====
class MainPage extends StatefulWidget {
  const MainPage({super.key});
  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int? _selectedIndex;

  void _onItemSelected(int index, bool isTablet) {
    if (isTablet) {
      setState(() => _selectedIndex = index);
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => DetailPage(workoutId: index),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final isTablet = constraints.maxWidth >= 600;
      return Scaffold(
        appBar: AppBar(title: const Text('Workout')),
        body: isTablet
            ? Row(
                children: [
                  Expanded(
                    flex: 2,
                    child: WorkoutListFragment(
                      selectedIndex: _selectedIndex,
                      onItemSelected: (i) => _onItemSelected(i, true),
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    flex: 3,
                    child: _selectedIndex == null
                        ? const Center(
                            child: Text('Select a workout'),
                          )
                        : WorkoutDetailFragment(workoutId: _selectedIndex!),
                  ),
                ],
              )
            : WorkoutListFragment(
                onItemSelected: (i) => _onItemSelected(i, false),
              ),
      );
    });
  }
}

/// ===== СПИСОК ТРЕНИРОВОК =====
class WorkoutListFragment extends StatelessWidget {
  final int? selectedIndex;
  final ValueChanged<int> onItemSelected;

  const WorkoutListFragment({
    super.key,
    this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: workouts.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final w = workouts[index];
        return ListTile(
          selected: selectedIndex == index,
          title: Text(w.name),
          subtitle: Text(
            w.description.split('\n').first,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => onItemSelected(index),
        );
      },
    );
  }
}

/// ===== ДЕТАЛИ (с таймером-фрагментом) =====
class WorkoutDetailFragment extends StatefulWidget {
  final int workoutId;
  const WorkoutDetailFragment({super.key, required this.workoutId});

  @override
  State<WorkoutDetailFragment> createState() => _WorkoutDetailFragmentState();
}

class _WorkoutDetailFragmentState extends State<WorkoutDetailFragment> {
  late int workoutId;

  @override
  void initState() {
    super.initState();
    workoutId = widget.workoutId;
  }

  @override
  void didUpdateWidget(covariant WorkoutDetailFragment oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.workoutId != widget.workoutId) {
      setState(() => workoutId = widget.workoutId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final workout = workouts[workoutId];
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text(
              workout.name,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              workout.description,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 8),
            const Text(
              'Stopwatch',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            // === Динамический фрагмент (аналог StopwatchFragment) ===
            const StopwatchFragment(),
          ],
        ),
      ),
    );
  }
}

/// ===== СЕКУНДОМЕР (ДИНАМИЧЕСКИЙ ФРАГМЕНТ) =====
class StopwatchFragment extends StatefulWidget {
  const StopwatchFragment({super.key});

  @override
  State<StopwatchFragment> createState() => _StopwatchFragmentState();
}

class _StopwatchFragmentState extends State<StopwatchFragment> {
  int _seconds = 0;
  bool _running = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _startTimerLoop();
  }

  void _startTimerLoop() {
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_running) {
        setState(() => _seconds++);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onClickStart() => setState(() => _running = true);
  void _onClickStop() => setState(() => _running = false);
  void _onClickReset() => setState(() {
        _running = false;
        _seconds = 0;
      });

  String get formattedTime {
    final h = _seconds ~/ 3600;
    final m = (_seconds % 3600) ~/ 60;
    final s = _seconds % 60;
    return '${h.toString()}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
        child: Column(
          children: [
            Text(
              formattedTime,
              style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(onPressed: _onClickStart, child: const Text("Start")),
                const SizedBox(width: 12),
                ElevatedButton(onPressed: _onClickStop, child: const Text("Stop")),
                const SizedBox(width: 12),
                ElevatedButton(onPressed: _onClickReset, child: const Text("Reset")),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// ===== СТРАНИЦА ДЕТАЛЕЙ (для телефонов) =====
class DetailPage extends StatelessWidget {
  final int workoutId;
  const DetailPage({super.key, required this.workoutId});

  @override
  Widget build(BuildContext context) {
    final workout = workouts[workoutId];
    return Scaffold(
      appBar: AppBar(title: Text(workout.name)),
      body: WorkoutDetailFragment(workoutId: workoutId),
    );
  }
}
