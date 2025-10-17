import 'package:flutter/material.dart';
import 'models/task.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class TaskListScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  TaskListScreen({required this.onToggleTheme});

  @override State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _controller = TextEditingController();
  String _selectedPriority = 'Medium';
  List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  void _addTask() {
    final name = _controller.text.trim();
    if (name.isEmpty) return;
    final newTask = Task(id: Uuid().v4(), name: name, priority: _selectedPriority);
    setState(() {
      _tasks.add(newTask);
      _sortByPriority();
      _controller.clear();
      _selectedPriority = 'Medium';
    });
    _saveTasks();
  }

  void _toggleComplete(String id) {
    setState(() {
      final t = _tasks.firstWhere((e) => e.id == id);
      t.completed = !t.completed;
    });
    _saveTasks();
  }

  void _deleteTask(String id) {
    setState(() {
      _tasks.removeWhere((t) => t.id == id);
    });
    _saveTasks();
  }

  void _sortByPriority() {
    final order = {'High': 0, 'Medium': 1, 'Low': 2};
    _tasks.sort((a,b) {
      final p = order[a.priority]!.compareTo(order[b.priority]!);
      if (p != 0) return p;
      return a.name.compareTo(b.name);
    });
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _tasks.map((t) => jsonEncode(t.toJson())).toList();
    await prefs.setStringList('tasks', jsonList);
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('tasks') ?? [];
    setState(() {
      _tasks = list.map((s) => Task.fromJson(jsonDecode(s))).toList();
      _sortByPriority();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Tasks'),
        actions: [
          IconButton(icon: Icon(Icons.brightness_6), onPressed: widget.onToggleTheme),
        ],
      ),
      body: Column(
        children: [
          // input row
          Padding(
            padding: EdgeInsets.all(8),
            child: Row(children: [
              Expanded(
                child: TextField(controller: _controller, decoration: InputDecoration(hintText: 'Task name')),
              ),
              SizedBox(width: 8),
              DropdownButton<String>(
                value: _selectedPriority,
                items: ['Low','Medium','High'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
                onChanged: (v) => setState(() => _selectedPriority = v!),
              ),
              ElevatedButton(onPressed: _addTask, child: Text('Add')),
            ]),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, i) {
                final t = _tasks[i];
                return ListTile(
                  leading: Checkbox(value: t.completed, onChanged: (_) => _toggleComplete(t.id)),
                  title: Text(t.name, style: t.completed ? TextStyle(decoration: TextDecoration.lineThrough) : null),
                  subtitle: Text(t.priority),
                  trailing: IconButton(icon: Icon(Icons.delete), onPressed: () => _deleteTask(t.id)),
                  onTap: () {
                    // allow changing priority after creation (extra)
                    _showEditPriorityDialog(t);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showEditPriorityDialog(Task task) {
    showDialog(context: context, builder: (context) {
      String current = task.priority;
      return AlertDialog(
        title: Text('Change priority'),
        content: DropdownButton<String>(
          value: current,
          items: ['Low','Medium','High'].map((p) => DropdownMenuItem(value: p, child: Text(p))).toList(),
          onChanged: (v) => setState(() => current = v!),
        ),
        actions: [
          TextButton(onPressed: () { Navigator.pop(context); }, child: Text('Cancel')),
          TextButton(onPressed: () {
            setState(() {
              task.priority = current;
              _sortByPriority();
            });
            _saveTasks();
            Navigator.pop(context);
          }, child: Text('Save')),
        ],
      );
    });
  }
}
