import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskFormScreen extends StatefulWidget {
  final Task? task; // null = création
  const TaskFormScreen({super.key, this.task});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  late final TextEditingController _title;
  late final TextEditingController _desc;
  late Priority _priority;
  late String _category;
  late bool _reminder;
  DateTime? _due;
  String? _error;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _title = TextEditingController(text: t?.title ?? '');
    _desc = TextEditingController(text: t?.description ?? '');
    _priority = t?.priority ?? Priority.medium;
    _category = t?.category ?? kCategories.first;
    _reminder = t?.reminder ?? false;
    _due = t?.dueDate;
  }

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _due ?? DateTime.now(),
      firstDate: DateTime(2024),
      lastDate: DateTime(2035),
    );
    if (d != null) setState(() => _due = d);
  }

  void _save() {
    if (_title.text.trim().isEmpty) {
      setState(() => _error = 'Le titre est obligatoire');
      return;
    }
    Navigator.pop(
      context,
      Task(
        id: widget.task?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        title: _title.text.trim(),
        description: _desc.text.trim(),
        priority: _priority,
        category: _category,
        dueDate: _due,
        reminder: _reminder,
        done: widget.task?.done ?? false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.task == null ? 'Nouvelle tâche' : 'Modifier')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _title,
            decoration: InputDecoration(
              labelText: 'Titre',
              border: const OutlineInputBorder(),
              errorText: _error,
            ),
            onChanged: (_) => setState(() => _error = null),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _desc,
            maxLines: 3,
            decoration: const InputDecoration(
                labelText: 'Description', border: OutlineInputBorder()),
          ),
          const SizedBox(height: 16),
          const Text('Priorité', style: TextStyle(fontWeight: FontWeight.bold)),
          RadioGroup<Priority>(
            groupValue: _priority,
            onChanged: (value) => setState(() => _priority = value!),
            child: Row(
              children: Priority.values
                  .map((p) => Expanded(
                        child: Row(children: [
                          Radio<Priority>(value: p),
                          Flexible(child: Text(p.label)),
                        ]),
                      ))
                  .toList(),
            ),
          ),
          DropdownButtonFormField<String>(
            initialValue: _category,
            decoration: const InputDecoration(
                labelText: 'Catégorie', border: OutlineInputBorder()),
            items: kCategories
                .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                .toList(),
            onChanged: (v) => setState(() => _category = v!),
          ),
          const SizedBox(height: 8),
          CheckboxListTile(
            value: _reminder,
            title: const Text('Activer un rappel'),
            onChanged: (v) => setState(() => _reminder = v ?? false),
          ),
          TextButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.event),
            label: Text(_due == null
                ? 'Choisir une échéance'
                : 'Échéance : ${_due!.day}/${_due!.month}/${_due!.year}'),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save),
            label: const Text('Enregistrer'),
          ),
        ],
      ),
    );
  }
}
