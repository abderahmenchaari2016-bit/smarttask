import 'package:flutter/material.dart';
import '../models/task.dart';
import '../widgets/task_tile.dart';
import 'task_detail_screen.dart';
import 'task_form_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Task> _tasks = [
    Task(id: '1', title: 'Rendre le projet Flutter', category: 'Études',
        priority: Priority.high, dueDate: DateTime.now().add(const Duration(days: 5))),
    Task(id: '2', title: 'Acheter du lait', category: 'Courses', priority: Priority.low),
    Task(id: '3', title: 'Réunion équipe', category: 'Travail', reminder: true),
  ];

  String _filter = 'Toutes';
  bool _gridMode = false;

  List<Task> get _visible => _filter == 'Toutes'
      ? _tasks
      : _tasks.where((t) => t.category == _filter).toList();

  Future<void> _openForm([Task? task]) async {
    final result = await Navigator.push<Task>(
      context,
      MaterialPageRoute(builder: (_) => TaskFormScreen(task: task)),
    );
    if (result == null) return;
    setState(() {
      final i = _tasks.indexWhere((t) => t.id == result.id);
      i >= 0 ? _tasks[i] = result : _tasks.add(result);
    });
  }

  Future<void> _openDetail(Task task) async {
    final result = await Navigator.push<Object>(
      context,
      MaterialPageRoute(builder: (_) => TaskDetailScreen(task: task)),
    );
    if (result == 'delete') {
      setState(() => _tasks.removeWhere((t) => t.id == task.id));
    } else if (result is Task) {
      setState(() {
        final i = _tasks.indexWhere((t) => t.id == result.id);
        if (i >= 0) _tasks[i] = result;
      });
    }
  }

  void _toggle(Task t) => setState(() => t.done = !t.done);

  void _confirmDelete(Task t) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer ?'),
        content: Text(t.title),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () {
              setState(() => _tasks.remove(t));
              Navigator.pop(ctx);
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  Widget _tile(Task t) => TaskTile(
        task: t,
        onTap: () => _openDetail(t),
        onDoubleTap: () => _toggle(t),
        onLongPress: () => _confirmDelete(t),
        onToggle: (_) => _toggle(t),
      );

  @override
  Widget build(BuildContext context) {
    final tasks = _visible;
    return Scaffold(
      appBar: AppBar(
        title: const Text('SmartTask'),
        actions: [
          IconButton(
            icon: Icon(_gridMode ? Icons.view_list : Icons.grid_view),
            onPressed: () => setState(() => _gridMode = !_gridMode),
          ),
          IconButton(
            icon: const Icon(Icons.bar_chart),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => StatsScreen(tasks: _tasks)),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(
            height: 52,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              children: ['Toutes', ...kCategories]
                  .map((c) => Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                        child: ChoiceChip(
                          label: Text(c),
                          selected: _filter == c,
                          onSelected: (_) => setState(() => _filter = c),
                        ),
                      ))
                  .toList(),
            ),
          ),
          Expanded(
            child: tasks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset('assets/images/empty.png', width: 120),
                        const SizedBox(height: 12),
                        const Text('Aucune tâche ici'),
                      ],
                    ),
                  )
                : _gridMode
                    ? GridView.count(
                        crossAxisCount: 2,
                        padding: const EdgeInsets.all(8),
                        childAspectRatio: 1.6,
                        children: tasks.map(_tile).toList(),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: tasks.length,
                        itemBuilder: (_, i) {
                          final t = tasks[i];
                          return Dismissible(
                            key: ValueKey(t.id),
                            background: Container(
                              color: Colors.green,
                              alignment: Alignment.centerLeft,
                              padding: const EdgeInsets.only(left: 20),
                              child: const Icon(Icons.check, color: Colors.white),
                            ),
                            secondaryBackground: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            confirmDismiss: (dir) async {
                              if (dir == DismissDirection.startToEnd) {
                                _toggle(t); // balayage droite = terminée
                                return false;
                              }
                              return true; // balayage gauche = supprimer
                            },
                            onDismissed: (_) => setState(() => _tasks.remove(t)),
                            child: _tile(t),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Nouvelle tâche'),
      ),
    );
  }
}
