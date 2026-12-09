import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/task.dart';
import 'task_form_screen.dart';

class TaskDetailScreen extends StatefulWidget {
  final Task task;
  const TaskDetailScreen({super.key, required this.task});

  @override
  State<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends State<TaskDetailScreen> {
  late Task _task = widget.task;

  Future<void> _edit() async {
    final r = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => TaskFormScreen(task: _task)),
    );
    if (r != null) setState(() => _task = r);
  }

  Future<void> _sendByEmail() async {
    final uri = Uri(
      scheme: 'mailto',
      queryParameters: {'subject': 'Tâche : ${_task.title}', 'body': _task.shareText},
    );
    await launchUrl(uri);
  }

  @override
  Widget build(BuildContext context) {
    // Retourne la tâche modifiée au retour (bouton retour système inclus)
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) Navigator.pop(context, _task);
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Détails')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_task.title, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              Wrap(spacing: 8, children: [
                Chip(label: Text(_task.category), avatar: const Icon(Icons.folder, size: 16)),
                Chip(
                  label: Text(_task.priority.label),
                  backgroundColor: _task.priority.color.withValues(alpha: 0.2),
                ),
                if (_task.reminder)
                  const Chip(label: Text('Rappel'), avatar: Icon(Icons.notifications, size: 16)),
              ]),
              const SizedBox(height: 16),
              if (_task.dueDate != null)
                Text('Échéance : ${_task.dueDate!.day}/${_task.dueDate!.month}/${_task.dueDate!.year}'),
              const SizedBox(height: 8),
              Text(_task.description.isEmpty ? 'Aucune description.' : _task.description),
              const Spacer(),
              SwitchListTile(
                title: const Text('Terminée'),
                value: _task.done,
                onChanged: (v) => setState(() => _task.done = v),
              ),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () => Share.share(_task.shareText),
                      icon: const Icon(Icons.share),
                      label: const Text('Partager'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(onPressed: _sendByEmail, icon: const Icon(Icons.email)),
                  IconButton(onPressed: _edit, icon: const Icon(Icons.edit)),
                  IconButton(
                    onPressed: () => Navigator.pop(context, 'delete'),
                    icon: const Icon(Icons.delete, color: Colors.red),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
