import 'package:flutter/material.dart';

void main() {
  runApp(const WorkoutApp());
}

/// ====== МОДЕЛЬ ДАННЫХ ======
class Workout {
  final String name;
  final String description;

  const Workout({required this.name, required this.description});
}

const List<Workout> workouts = [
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

/// ====== ПРИЛОЖЕНИЕ ======
class WorkoutApp extends StatelessWidget {
  const WorkoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Workout Adaptive App',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blueAccent,
      ),
      home: const MainPage(),
    );
  }
}

/// ====== ОСНОВНОЙ ЭКРАН (АНАЛОГ MainActivity) ======
class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int? _selectedIndex;

  // Эмуляция “замены фрагмента” через стек навигации
  void _onItemSelected(int index, bool isTablet) {
    if (isTablet) {
      setState(() => _selectedIndex = index);
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => DetailPage(workoutId: index),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final bool isTablet = constraints.maxWidth >= 600;

      return Scaffold(
        appBar: AppBar(title: const Text('Workout')),
        body: isTablet
            ? Row(
                children: [
                  // "WorkoutListFragment"
                  Expanded(
                    flex: 2,
                    child: WorkoutListFragment(
                      selectedIndex: _selectedIndex,
                      onItemSelected: (index) =>
                          _onItemSelected(index, true), // планшет
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  // "WorkoutDetailFragment"
                  Expanded(
                    flex: 3,
                    child: Navigator(
                      key: GlobalKey<NavigatorState>(),
                      onGenerateRoute: (settings) {
                        if (_selectedIndex == null) {
                          // пустой экран
                          return MaterialPageRoute(
                            builder: (_) => const Center(
                              child: Text('Select a workout from the list'),
                            ),
                          );
                        }
                        // "замена фрагмента" — переход на новый detail
                        return MaterialPageRoute(
                          builder: (_) => WorkoutDetailFragment(
                            workoutId: _selectedIndex!,
                            key: ValueKey(_selectedIndex),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              )
            : WorkoutListFragment(
                onItemSelected: (index) => _onItemSelected(index, false),
              ),
      );
    });
  }
}

/// ====== СПИСОК (WorkoutListFragment) ======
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
        final workout = workouts[index];
        final bool selected = selectedIndex == index;
        return ListTile(
          selected: selected,
          title: Text(workout.name),
          subtitle: Text(
            workout.description.split('\n').first,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          onTap: () => onItemSelected(index),
        );
      },
    );
  }
}

/// ====== ДЕТАЛИ (WorkoutDetailFragment) ======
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
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  // Сохранение состояния (аналог onSaveInstanceState)
  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final workout = workouts[workoutId];
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 3,
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: ListView(
              children: [
                Text(
                  workout.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Text(
                  workout.description,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ====== ОТДЕЛЬНАЯ СТРАНИЦА ДЕТАЛЕЙ (DetailActivity аналог) ======
class DetailPage extends StatelessWidget {
  final int workoutId;
  const DetailPage({super.key, required this.workoutId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(workouts[workoutId].name)),
      body: WorkoutDetailFragment(workoutId: workoutId),
    );
  }
}
