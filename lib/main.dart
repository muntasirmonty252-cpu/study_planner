import 'package:material_ui/material_ui.dart';

import 'add_goal_screen.dart';
import 'database_helper.dart';

export 'add_goal_screen.dart' show AddGoalScreen;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'My Study Planner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.teal),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color.fromARGB(255, 82, 84, 84),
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

enum _Status { loading, ready, saving, loadFailed }

class _StudyPlannerState extends State<StudyPlanner> {
  List<Map<String, dynamic>> _goals = [];
  _Status _status = _Status.loading;

  int get _totalHours =>
      _goals.fold<int>(0, (sum, goal) => sum + (goal['hours'] as int));

  int get _completedGoals =>
      _goals.where((goal) => goal['done'] == true).length;

  int get _remainingGoals => _goals.length - _completedGoals;

  @override
  void initState() {
    super.initState();
    _loadGoals();
  }

  Future<void> _loadGoals() async {
    try {
      final goals = await getGoals();
      if (!mounted) return;
      setState(() {
        _goals = goals;
        _status = _Status.ready;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _status = _Status.loadFailed);
    }
  }

  void _retryLoad() {
    if (_status != _Status.loadFailed) return;
    setState(() => _status = _Status.loading);
    _loadGoals();
  }

  // Wait for SQLite before changing the list and rebuilding the summary.
  Future<void> _saveChange(Future<void> Function() change) async {
    if (_status != _Status.ready) return;
    setState(() => _status = _Status.saving);
    try {
      await change();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save the change. Try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _status = _Status.ready);
    }
  }

  Future<void> _addGoal() async {
    if (_status != _Status.ready || ModalRoute.of(context)?.isCurrent != true) {
      return;
    }

    final goal = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (context) => const AddGoalScreen()),
    );
    if (!mounted || goal == null) return;

    await _saveChange(() async {
      final id = await insertGoal(goal);
      _goals.add({...goal, 'id': id});
    });
  }

  Future<void> _toggleGoal(Map<String, dynamic> goal) async {
    final done = goal['done'] == false;
    await _saveChange(() async {
      await updateGoal(goal['id'] as int, done);
      goal['done'] = done;
    });
  }

  Future<void> _deleteGoal(Map<String, dynamic> goal) async {
    await _saveChange(() async {
      await deleteGoal(goal['id'] as int);
      _goals.remove(goal);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Study Planner')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: _buildBody(),
          ),
        ),
      ),
      floatingActionButton:
          _status == _Status.ready || _status == _Status.saving
          ? FloatingActionButton.extended(
              onPressed: _status == _Status.ready ? _addGoal : null,
              icon: const Icon(Icons.add),
              label: const Text('Add goal'),
            )
          : null,
    );
  }

  Widget _buildBody() {
    if (_status == _Status.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_status == _Status.loadFailed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Could not load your goals.'),
            TextButton(onPressed: _retryLoad, child: const Text('Try again')),
          ],
        ),
      );
    }

    final canEdit = _status == _Status.ready;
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
            onTap: canEdit ? () => _toggleGoal(goal) : null,
            leading: Checkbox(
              value: done,
              semanticLabel: 'Complete $subject',
              onChanged: canEdit ? (_) => _toggleGoal(goal) : null,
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
              onPressed: canEdit ? () => _deleteGoal(goal) : null,
            ),
          ),
        );
      },
    );
  }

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
