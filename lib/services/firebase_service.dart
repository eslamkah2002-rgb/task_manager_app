import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task_model.dart';

class FirebaseService {
  final CollectionReference _tasksCollection =
  FirebaseFirestore.instance.collection('tasks');

  Future<String> addTask(Task task) async {
    final docRef = await _tasksCollection.add({
      'title': task.title,
      'description': task.description,
      'isCompleted': task.isCompleted,
    });
    return docRef.id; // إعادة ID الفيربيز
  }

  Future<void> updateTask(Task task) async {
    if (task.firebaseId == null) return;
    await _tasksCollection.doc(task.firebaseId).update({
      'title': task.title,
      'description': task.description,
      'isCompleted': task.isCompleted,
    });
  }

  Future<void> deleteTask(Task task) async {
    if (task.firebaseId == null) return;
    await _tasksCollection.doc(task.firebaseId).delete();
  }

  Future<List<Task>> getAllTasks() async {
    final snapshot = await _tasksCollection.get();
    return snapshot.docs.map((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return Task(
        title: data['title'] ?? '',
        description: data['description'] ?? '',
        isCompleted: data['isCompleted'] ?? false,
        firebaseId: doc.id,
      );
    }).toList();
  }
}
