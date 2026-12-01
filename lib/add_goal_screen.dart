import 'package:material_ui/material_ui.dart';

class AddGoalScreen extends StatefulWidget {
  const AddGoalScreen({super.key});

  @override
  State<AddGoalScreen> createState() => _AddGoalScreenState();
}

class _AddGoalScreenState extends State<AddGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _hoursController = TextEditingController();

  void _saveGoal() {
    if (ModalRoute.of(context)?.isCurrent != true ||
        _formKey.currentState?.validate() != true) {
      return;
    }

    Navigator.pop<Map<String, dynamic>>(context, {
      'subject': _subjectController.text.trim(),
      'hours': int.parse(_hoursController.text.trim(), radix: 10),
      'done': false,
    });
  }

  @override
  void dispose() {
    _subjectController.dispose();
    _hoursController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add goal')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _subjectController,
                      autovalidateMode: AutovalidateMode.onUnfocus,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Subject',
                        border: OutlineInputBorder(),
                      ),
                      validator: (text) {
                        final subject = text?.trim() ?? '';
                        return subject.isEmpty ? 'Enter a subject.' : null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _hoursController,
                      autovalidateMode: AutovalidateMode.onUnfocus,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Hours',
                        errorMaxLines: 3,
                        border: OutlineInputBorder(),
                      ),
                      validator: (text) {
                        final hours = int.tryParse(
                          text?.trim() ?? '',
                          radix: 10,
                        );
                        return hours != null && hours > 0
                            ? null
                            : 'Enter a whole number greater than 0.';
                      },
                      onFieldSubmitted: (_) => _saveGoal(),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _saveGoal,
                      child: const Text('Save'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
