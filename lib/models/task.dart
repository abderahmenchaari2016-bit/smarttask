import 'package:flutter/material.dart';

enum Priority { low, medium, high }

extension PriorityX on Priority {
  String get label => const {
        Priority.low: 'Basse',
        Priority.medium: 'Moyenne',
        Priority.high: 'Haute',
      }[this]!;

  Color get color => const {
        Priority.low: Colors.green,
        Priority.medium: Colors.orange,
        Priority.high: Colors.red,
      }[this]!;
}

const List<String> kCategories = ['Travail', 'Études', 'Personnel', 'Courses'];

class Task {
  final String id;
  String title;
  String description;
  Priority priority;
  String category;
  DateTime? dueDate;
  bool reminder;
  bool done;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.priority = Priority.medium,
    this.category = 'Personnel',
    this.dueDate,
    this.reminder = false,
    this.done = false,
  });

  bool get isOverdue =>
      !done && dueDate != null && dueDate!.isBefore(DateTime.now());

  String get shareText =>
      '📌 $title [${priority.label}] - $category'
      '${dueDate != null ? '\nÉchéance : ${dueDate!.day}/${dueDate!.month}/${dueDate!.year}' : ''}'
      '${description.isNotEmpty ? '\n$description' : ''}';
}
