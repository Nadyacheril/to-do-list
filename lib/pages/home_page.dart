import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/todo.dart';
import '../widgets/todo_item.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Todo> _todos = [];
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  // 🔹 Load data dari SharedPreferences
  Future<void> _loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? todoList = prefs.getStringList('todos');

    if (todoList != null) {
      setState(() {
        _todos.clear();
        _todos.addAll(
          todoList.map((e) => Todo.fromMap(jsonDecode(e))).toList(),
        );
      });
    }
  }

  // 🔹 Simpan data ke SharedPreferences
  Future<void> _saveTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> todoList =
        _todos.map((e) => jsonEncode(e.toMap())).toList();
    await prefs.setStringList('todos', todoList);
  }

  void _addTodo() {
    if (_controller.text.isNotEmpty) {
      setState(() {
        _todos.add(Todo(title: _controller.text));
        _controller.clear();
      });
      _saveTodos();
    }
  }

  void _toggleDone(int index, bool? value) {
    setState(() {
      _todos[index].isDone = value ?? false;
    });
    _saveTodos();
  }

  void _deleteTodo(int index) {
    setState(() {
      _todos.removeAt(index);
    });
    _saveTodos();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My To-do List")),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Tambah tugas...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle,
                      color: Color.fromARGB(255, 207, 137, 210), size: 35),
                  onPressed: _addTodo,
                )
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _todos.length,
              itemBuilder: (context, index) {
                return TodoItem(
                  todo: _todos[index],
                  onChanged: (value) => _toggleDone(index, value),
                  onDelete: () => _deleteTodo(index),
                );
              },
            ),
          )
        ],
      ),
    );
  }
}
