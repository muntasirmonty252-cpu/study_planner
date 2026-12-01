import 'package:material_ui/material_ui.dart';
import 'package:study_planner/add_goal_screen.dart';

export 'package:study_planner/add_goal_screen.dart' show AddGoalScreen;

void main() {
  runApp(const MyApp());
}

// STATIC: App setup and theme.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Study Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.teal,
        brightness: Brightness.dark,
      ),
      home: const StudyPlanner(),
    );
  }
}

class StudyPlanner extends StatefulWidget {
  const StudyPlanner({super.key});

  @override
  State<StudyPlanner> createState() => _StudyPlannerState();
}

class _StudyPlannerState extends State<StudyPlanner> {
  // LOGIC: Keep the goals in memory.
  final List<Map<String, dynamic>> _goals = [
    {'subject': 'Mathematics', 'hours': 4, 'done': false},
    {'subject': 'English', 'hours': 2, 'done': false},
    {'subject': 'Physics', 'hours': 3, 'done': true},
  ];

  // LOGIC: Calculate statistics from the current list.
  int get _totalHours =>
      _goals.fold<int>(0, (sum, goal) => sum + (goal['hours'] as int));

  int get _completedGoals =>
      _goals.where((goal) => goal['done'] == true).length;

  int get _remainingGoals => _goals.length - _completedGoals;

  // LOGIC: Open the form and add the goal it returns.
  Future<void> _addGoal() async {
    if (ModalRoute.of(context)?.isCurrent != true) return;

    final goal = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (context) => const AddGoalScreen()),
    );
    if (!mounted || goal == null) return;

    setState(() => _goals.add(goal));
  }

  // LOGIC: Flip the completion flag.
  void _toggleGoal(Map<String, dynamic> goal) {
    setState(() => goal['done'] = goal['done'] == false);
  }

  // LOGIC: Remove the selected goal.
  void _deleteGoal(Map<String, dynamic> goal) {
    setState(() => _goals.remove(goal));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // STATIC: App title.
      appBar: AppBar(title: const Text('My Study Planner')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: _buildBody(),
          ),
        ),
      ),
      // CONNECTION: The add button opens the form.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addGoal,
        icon: const Icon(Icons.add),
        label: const Text('Add goal'),
      ),
    );
  }

  Widget _buildBody() {
    // CONNECTION: Build the list from goal data and link its controls.
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 88),
      itemCount: _goals.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) return _buildHeader(context);

        final goal = _goals[index - 1];
        final subject = goal['subject'] as String;
        final hours = goal['hours'] as int;
        final done = goal['done'] as bool;

        return Card(
          child: ListTile(
            onTap: () => _toggleGoal(goal),
            leading: Checkbox(
              value: done,
              semanticLabel: 'Complete $subject',
              onChanged: (_) => _toggleGoal(goal),
            ),
            title: Text(
              subject,
              style: TextStyle(
                decoration: done ? TextDecoration.lineThrough : null,
              ),
            ),
            subtitle: Text(hours == 1 ? '1 hour' : '$hours hours'),
            trailing: IconButton(
              icon: const Icon(Icons.delete_outline),
              tooltip: 'Delete goal',
              onPressed: () => _deleteGoal(goal),
            ),
          ),
        );
      },
    );
  }

  // STATIC: The summary row, heading, and empty list message.
  Widget _buildHeader(BuildContext context) {
    final summaryCards = [
      SummaryCard(label: 'Total hours', value: _totalHours),
      SummaryCard(label: 'Completed goals', value: _completedGoals),
      SummaryCard(label: 'Remaining goals', value: _remainingGoals),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [for (final card in summaryCards) Expanded(child: card)],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
          child: Text(
            'My Goals',
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        if (_goals.isEmpty)
          const Padding(
            padding: EdgeInsets.all(4),
            child: Text('No goals yet. Tap Add goal to get started.'),
          ),
      ],
    );
  }
}

// STATIC: The same card layout is used for all three statistics.
class SummaryCard extends StatelessWidget {
  const SummaryCard({super.key, required this.label, required this.value});

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
        child: Column(
          children: [
            Text('$value', style: theme.textTheme.headlineSmall),
            Text(label, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
