import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/stat_card.dart';

class StatsScreen extends StatelessWidget {
  final List<Task> tasks;
  const StatsScreen({super.key, required this.tasks});

  @override
  Widget build(BuildContext context) {
    final total = tasks.length;
    final done = tasks.where((t) => t.done).length;
    final overdue = tasks.where((t) => t.isOverdue).length;
    final ratio = total == 0 ? 0.0 : done / total;

    return Scaffold(
      appBar: AppBar(title: const Text('Statistiques')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 220,
              child: GridView.count(
                crossAxisCount: 2,
                childAspectRatio: 1.8,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  StatCard(label: 'Total', value: total, icon: Icons.list_alt),
                  StatCard(label: 'Terminées', value: done, icon: Icons.check_circle, color: Colors.green),
                  StatCard(label: 'En cours', value: total - done, icon: Icons.timelapse, color: Colors.orange),
                  StatCard(label: 'En retard', value: overdue, icon: Icons.warning, color: Colors.red),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text('Progression : ${(ratio * 100).round()} %'),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: ratio, minHeight: 10),
            const SizedBox(height: 24),
            const Text('Par catégorie', style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              child: ListView(
                children: kCategories.map((c) {
                  final n = tasks.where((t) => t.category == c).length;
                  return ListTile(
                    leading: const Icon(Icons.folder_outlined),
                    title: Text(c),
                    trailing: Text('$n'),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
