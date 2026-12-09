import 'package:flutter/material.dart';
import '../models/task.dart';

/// Carte d'une tâche : tap, double tap et appui long gérés ici.
class TaskTile extends StatelessWidget {
  final Task task;
  final VoidCallback onTap;
  final VoidCallback onDoubleTap;
  final VoidCallback onLongPress;
  final ValueChanged<bool?> onToggle;

  const TaskTile({
    super.key,
    required this.task,
    required this.onTap,
    required this.onDoubleTap,
    required this.onLongPress,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: onDoubleTap,
      onLongPress: onLongPress,
      child: Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 56,
                  decoration: BoxDecoration(
                    color: task.priority.color,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                Checkbox(value: task.done, onChanged: onToggle),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          decoration:
                              task.done ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${task.category} • ${task.priority.label}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (task.isOverdue)
                  const Icon(Icons.warning_amber, color: Colors.red),
                if (task.reminder) const Icon(Icons.notifications_active, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
