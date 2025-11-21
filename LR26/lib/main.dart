// lib/main.dart
import 'package:flutter/material.dart';

void main() {
  runApp(const WorkoutApp());
}

class Workout {
  final String name;
  final String description;

  const Workout({required this.name, required this.description});
}

const List<Workout> workouts = [
  Workout(
    name: 'The Limb Loosener',
    description:
        '5 Handstand push-ups\n10 1-legged squats\n15 Pull-ups',
  ),
  Workout(
    name: 'Core Agony',
    description:
        '100 Pull-ups\n100 Push-ups\n100 Sit-ups\n100 Squats',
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

class WorkoutApp extends StatelessWidget {
  const WorkoutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Workout (Flutter)',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blueAccent,
      ),
      home: const HomePage(),
      routes: {
        DetailPage.routeName: (ctx) => const DetailPage(),
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  void _onItemSelected(int index, bool isTablet) {
    if (isTablet) {
      setState(() => _selectedIndex = index);
    } else {
      Navigator.of(context).pushNamed(
        DetailPage.routeName,
        arguments: index,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final bool isTablet = constraints.maxWidth >= 600;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Workout'),
        ),
        body: isTablet
            ? Row(
                children: [
                  SizedBox(
                    width: 320, 
                    child: Material(
                      elevation: 2,
                      child: WorkoutList(
                        selectedIndex: _selectedIndex,
                        onItemSelected: (index) =>
                            _onItemSelected(index, true),
                      ),
                    ),
                  ),
                  const VerticalDivider(width: 1),
                  Expanded(
                    child: WorkoutDetail(
                      workout: workouts[_selectedIndex],
                      emptyPlaceholder: const Center(
                        child: Text('Select a workout from the list'),
                      ),
                    ),
                  ),
                ],
              )
            : WorkoutList(
                onItemSelected: (index) => _onItemSelected(index, false),
              ),
      );
    });
  }
}

class WorkoutList extends StatelessWidget {
  final int? selectedIndex;
  final ValueChanged<int> onItemSelected;

  const WorkoutList({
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
        final bool isSelected = selectedIndex != null && selectedIndex == index;
        return ListTile(
          title: Text(w.name),
          subtitle: Text(
            _oneLine(w.description),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          selected: isSelected,
          onTap: () => onItemSelected(index),
        );
      },
    );
  }

  static String _oneLine(String s) => s.replaceAll('\n', ' • ');
}

class WorkoutDetail extends StatelessWidget {
  final Workout workout;
  final Widget? emptyPlaceholder;

  const WorkoutDetail({super.key, required this.workout, this.emptyPlaceholder});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Card(
        clipBehavior: Clip.hardEdge,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                workout.name,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              const Text(
                'Description',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                workout.description,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  static const String routeName = '/detail';
  const DetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final int index;
    if (args is int) {
      index = args;
    } else if (args is String) {
      index = int.tryParse(args) ?? 0;
    } else {
      index = 0; 
    }

    final workout = workouts[index];

    return Scaffold(
      appBar: AppBar(
        title: Text(workout.name),
      ),
      body: WorkoutDetail(workout: workout),
    );
  }
}
