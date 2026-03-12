import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/task_controller.dart';
import '../controllers/preferences_controller.dart';
import '../models/task.dart';
import 'add_task_screen.dart';
import 'edit_task_screen.dart';
import 'preferences_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        context.read<TaskController>().loadTasks());
  }

  String _label(BuildContext ctx, String es, String en, String fr) {
    final lang = ctx.watch<PreferencesController>().language;
    return lang == 'en' ? en : lang == 'fr' ? fr : es;
  }

  @override
  Widget build(BuildContext ctx) {
    final taskCtrl = ctx.watch<TaskController>();
    final completed = taskCtrl.tasks.where((t) => t.completed).length;
    final total = taskCtrl.tasks.length;

    return Scaffold(
      appBar: AppBar(
        title: Text(_label(ctx, 'Mis Tareas', 'My Tasks', 'Mes Tâches')),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(ctx,
                MaterialPageRoute(builder: (_) => const PreferencesScreen())),
          ),
        ],
      ),
      body: Column(
        children: [
          // ── Banner de progreso ──────────────────────────
          if (total > 0)
            Container(
              color: const Color(0xFF00897B),
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$completed / $total ${_label(ctx, 'completadas', 'completed', 'complétées')}',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: total == 0 ? 0 : completed / total,
                      minHeight: 8,
                      backgroundColor: Colors.white30,
                      valueColor: const AlwaysStoppedAnimation(Colors.white),
                    ),
                  ),
                ],
              ),
            ),
          // ── Lista ───────────────────────────────────────
          Expanded(
            child: taskCtrl.tasks.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.checklist_rounded, size: 72, color: Colors.grey.shade300),
                        const SizedBox(height: 16),
                        Text(
                          _label(ctx, 'No hay tareas. ¡Añade una!',
                              'No tasks. Add one!', 'Pas de tâches. Ajoutez-en une!'),
                          style: TextStyle(fontSize: 16, color: Colors.grey.shade500),
                        ),
                      ],
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: taskCtrl.tasks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (_, i) => _TaskCard(task: taskCtrl.tasks[i]),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: Text(_label(ctx, 'Nueva tarea', 'New task', 'Nouvelle tâche')),
        onPressed: () => Navigator.push(ctx,
            MaterialPageRoute(builder: (_) => const AddTaskScreen())),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final Task task;
  const _TaskCard({required this.task});

  @override
  Widget build(BuildContext ctx) {
    final ctrl = ctx.read<TaskController>();
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            // ── Checkbox circular ──
            GestureDetector(
              onTap: () => ctrl.toggleComplete(task),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 28, height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: task.completed ? const Color(0xFF00897B) : Colors.transparent,
                  border: Border.all(
                    color: task.completed ? const Color(0xFF00897B) : Colors.grey.shade400,
                    width: 2,
                  ),
                ),
                child: task.completed
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
              ),
            ),
            const SizedBox(width: 12),
            // ── Texto ──
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      decoration: task.completed ? TextDecoration.lineThrough : null,
                      color: task.completed ? Colors.grey : null,
                    ),
                  ),
                  if (task.description.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      task.description,
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            // ── Acciones ──
            IconButton(
              icon: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFF00897B)),
              onPressed: () => Navigator.push(ctx,
                  MaterialPageRoute(builder: (_) => EditTaskScreen(task: task))),
            ),
            IconButton(
              icon: Icon(Icons.delete_outline, size: 20, color: Colors.red.shade300),
              onPressed: () => _confirmDelete(ctx, ctrl),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext ctx, TaskController ctrl) {
    showDialog(
      context: ctx,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar tarea'),
        content: Text('¿Eliminar "${task.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          TextButton(
            onPressed: () { Navigator.pop(ctx); ctrl.deleteTask(task.id!); },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}