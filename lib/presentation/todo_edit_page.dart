import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/todo.dart';

class TodoEditPage extends StatefulWidget {
  final Todo? initial;
  const TodoEditPage({super.key, this.initial});

  @override
  State<TodoEditPage> createState() => _TodoEditPageState();
}

class _TodoEditPageState extends State<TodoEditPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  int _priority = 0;
  DateTime? _dueAt;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    _titleCtrl = TextEditingController(text: i?.title ?? '');
    _descCtrl = TextEditingController(text: i?.description ?? '');
    _priority = i?.priority ?? 0;
    _dueAt = i?.dueAtIso != null
        ? DateTime.parse(i!.dueAtIso!).toLocal()
        : null;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _pickDue() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _dueAt ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 5)),
    );
    if (pickedDate == null) return;
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_dueAt ?? now),
    );
    if (pickedTime == null) return;
    setState(() {
      _dueAt = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      );
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final nowEpoch = DateTime.now().millisecondsSinceEpoch;
    final result = Todo(
      id: widget.initial?.id,
      title: _titleCtrl.text.trim(),
      description: _descCtrl.text.trim(),
      done: widget.initial?.done ?? false,
      priority: _priority,
      dueAtIso: _dueAt?.toUtc().toIso8601String(),
      createdAt: widget.initial?.createdAt ?? nowEpoch,
    );
    Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final dueText = _dueAt == null
        ? 'No due date'
        : DateFormat.yMMMd().add_jm().format(_dueAt!);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.initial == null ? 'New Task' : 'Edit Task'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _titleCtrl,
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Title required' : null,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text('Priority:'),
                  const SizedBox(width: 12),
                  ChoiceChip(
                    label: const Text('Low'),
                    selected: _priority == 0,
                    onSelected: (_) => setState(() => _priority = 0),
                  ),
                  const SizedBox(width: 6),
                  ChoiceChip(
                    label: const Text('Medium'),
                    selected: _priority == 1,
                    onSelected: (_) => setState(() => _priority = 1),
                  ),
                  const SizedBox(width: 6),
                  ChoiceChip(
                    label: const Text('High'),
                    selected: _priority == 2,
                    onSelected: (_) => setState(() => _priority = 2),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Due: $dueText'),
                trailing: TextButton(
                  onPressed: _pickDue,
                  child: const Text('Pick'),
                ),
              ),
              const SizedBox(height: 20),
              FilledButton(onPressed: _save, child: const Text('Save')),
            ],
          ),
        ),
      ),
    );
  }
}
