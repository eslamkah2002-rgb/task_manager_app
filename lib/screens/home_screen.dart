import 'package:flutter/material.dart';
import '../models/task_model.dart';
import '../services/sqlite_service.dart';
import '../services/firebase_service.dart';
import 'add_task_screen.dart';
import 'edit_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Task> tasks = [];
  final SQLiteService _dbService = SQLiteService();
  final FirebaseService _firebaseService = FirebaseService();

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => isLoading = true);

    try {
      final firebaseTasks = await _firebaseService.getAllTasks();
      await _dbService.syncFromFirebase(firebaseTasks);

      final localTasks = await _dbService.getTasks();
      setState(() => tasks = localTasks);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _toggleCompleted(Task task) async {
    task.isCompleted = !task.isCompleted;
    await _dbService.updateTask(task);
    await _loadTasks();
  }

  void _deleteTask(Task task) async {
    bool? confirm = await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Task'),
        content: Text('Are you sure you want to delete "${task.title}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete')),
        ],
      ),
    );

    if (confirm == true) {
      await _dbService.deleteTask(task.id!);
      await _loadTasks();
    }
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.task_alt, size: 90, color: Colors.blue.shade300),
          const SizedBox(height: 16),
          const Text(
            'No tasks yet',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap + to create your first task',
            style: TextStyle(color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCard(Task task) {
    return Card(
      elevation: 6,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: task.isCompleted
                ? Colors.green.withOpacity(0.15)
                : const Color(0xFF4A90E2).withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            task.isCompleted ? Icons.check_rounded : Icons.access_time_rounded,
            color: task.isCompleted ? Colors.green : const Color(0xFF4A90E2),
          ),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 17,
            decoration:
            task.isCompleted ? TextDecoration.lineThrough : null,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            task.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.edit, color: Color(0xFF4A90E2)),
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => EditTaskScreen(task: task)),
                );
                await _loadTasks();
              },
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.black54),
              onPressed: () => _deleteTask(task),
            ),
          ],
        ),
        onTap: () => _toggleCompleted(task),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Tasks',
            style: TextStyle(fontWeight: FontWeight.bold,
              color: Colors.white
            )
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: const Color(0xFF4A90E2),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF8EC5FC), Color(0xFFE0F7FA)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: isLoading
              ? const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF4A90E2),
            ),
          )
              : tasks.isEmpty
              ? _buildEmptyState()
              : ListView.builder(
            itemCount: tasks.length,
            itemBuilder: (context, index) =>
                _buildTaskCard(tasks[index]),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AddTaskScreen()));
          await _loadTasks();
        },
        backgroundColor: const Color(0xFF4A90E2),
        child: const Icon(Icons.add, size: 28,
          color: Colors.white,
        ),
      ),
    );
  }
}
