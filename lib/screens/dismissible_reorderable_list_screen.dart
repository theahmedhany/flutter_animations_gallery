import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class Task {
  final String id;
  final String title;
  final String description;
  final bool isCompleted;

  const Task({
    required this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}

class DismissibleReorderableListScreen extends StatefulWidget {
  const DismissibleReorderableListScreen({super.key});

  @override
  State<DismissibleReorderableListScreen> createState() =>
      _DismissibleReorderableListScreenState();
}

class _DismissibleReorderableListScreenState
    extends State<DismissibleReorderableListScreen> {
  List<Task> tasks = [
    const Task(
      id: '1',
      title: 'Review Clean Architecture',
      description: 'Go through the clean architecture patterns and principles',
    ),
    const Task(
      id: '2',
      title: 'Complete Flutter assignment',
      description: 'Finish the dismissible and reorderable list implementation',
    ),
    const Task(
      id: '3',
      title: 'Practice widget catalog',
      description: 'Learn about different Flutter widgets and their usage',
    ),
    const Task(
      id: '4',
      title: 'Study state management',
      description:
          'Understand different state management approaches in Flutter',
    ),
    const Task(
      id: '5',
      title: 'Build animations demo',
      description: 'Create engaging animations for better user experience',
    ),
  ];

  void _reorderTasks(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final Task item = tasks.removeAt(oldIndex);
      tasks.insert(newIndex, item);
    });
  }

  Future<bool?> _showDeleteConfirmationDialog(BuildContext context, Task task) {
    return showCupertinoDialog<bool>(
      context: context,
      builder: (context) {
        return CupertinoAlertDialog(
          title: const Text('Delete Task'),
          content: Text('Are you sure you want to delete "${task.title}"?'),
          actions: [
            CupertinoDialogAction(
              onPressed: () => Navigator.of(context).pop(false),
              isDefaultAction: true,
              child: const Text('Cancel'),
            ),
            CupertinoDialogAction(
              onPressed: () => Navigator.of(context).pop(true),
              isDestructiveAction: true,
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _deleteTask(Task task) {
    final int taskIndex = tasks.indexOf(task);
    setState(() {
      tasks.removeAt(taskIndex);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${task.title}"'),
        animation: const AlwaysStoppedAnimation<double>(1.0),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(100)),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Undo',
          textColor: Colors.white,
          onPressed: () {
            setState(() {
              tasks.insert(taskIndex, task);
            });
          },
        ),
        duration: const Duration(seconds: 4),
        backgroundColor: Colors.teal[900],
      ),
    );
  }

  Future<bool> _confirmDismiss(DismissDirection direction, Task task) async {
    if (direction == DismissDirection.endToStart) {
      final bool? shouldDelete = await _showDeleteConfirmationDialog(
        context,
        task,
      );
      if (shouldDelete == true) {
        _deleteTask(task);
        return false;
      }
      return false;
    }
    return false;
  }

  void _toggleTaskCompletion(Task task) {
    setState(() {
      final index = tasks.indexOf(task);
      tasks[index] = task.copyWith(isCompleted: !task.isCompleted);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Task Manager',
          style: TextStyle(color: Colors.white),
        ),
        centerTitle: true,
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.teal.withValues(alpha: 0.9),
              Colors.teal.withValues(alpha: 0.1),
            ],
          ),
        ),
        child: tasks.isEmpty
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.task_alt, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text(
                      'No tasks available',
                      style: TextStyle(fontSize: 18, color: Colors.grey),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'All tasks completed !',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ],
                ),
              )
            : ReorderableListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                itemCount: tasks.length,
                onReorder: _reorderTasks,
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  return Dismissible(
                    key: Key(task.id),
                    direction: DismissDirection.endToStart,
                    confirmDismiss: (direction) =>
                        _confirmDismiss(direction, task),
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red.shade400,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.delete_forever,
                        color: Colors.white,
                        size: 32,
                      ),
                    ),
                    child: Card(
                      key: ValueKey(task.id),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: GestureDetector(
                          onTap: () => _toggleTaskCompletion(task),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: task.isCompleted
                                    ? Colors.green
                                    : Colors.grey.shade400,
                                width: 2,
                              ),
                              color: task.isCompleted
                                  ? Colors.green
                                  : Colors.transparent,
                            ),
                            child: task.isCompleted
                                ? const Icon(
                                    Icons.check,
                                    size: 16,
                                    color: Colors.white,
                                  )
                                : null,
                          ),
                        ),
                        title: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            decoration: task.isCompleted
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            color: task.isCompleted
                                ? Colors.grey.shade600
                                : Colors.black87,
                          ),
                          child: Text(task.title),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 200),
                            style: TextStyle(
                              fontSize: 14,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: task.isCompleted
                                  ? Colors.grey.shade500
                                  : Colors.grey.shade700,
                            ),
                            child: Text(task.description),
                          ),
                        ),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.drag_handle,
                              color: Colors.grey.shade400,
                              size: 20,
                            ),
                            const SizedBox(height: 4),
                            Icon(
                              Icons.swipe_left,
                              color: Colors.red.shade300,
                              size: 16,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final newTask = Task(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            title: 'New Task ${tasks.length + 1}',
            description: 'Description for new task ${tasks.length + 1}',
          );
          setState(() {
            tasks.add(newTask);
          });
        },
        backgroundColor: Colors.teal,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}
