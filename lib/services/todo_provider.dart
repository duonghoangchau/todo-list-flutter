import 'package:flutter/material.dart';
import '../models/todo.dart';
import '../services/api_service.dart';

class TodoProvider extends ChangeNotifier {
  List<Todo> _todos = [];
  bool _isLoading = false;
  String? _error;

  List<Todo> get todos => _todos;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Lọc danh sách
  List<Todo> get pendingTodos   => _todos.where((t) => !t.isCompleted).toList();
  List<Todo> get completedTodos => _todos.where((t) => t.isCompleted).toList();

  Future<void> loadTodos() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final list = await ApiService.getTodos();
      _todos = list.map((json) => Todo.fromJson(json)).toList();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createTodo({
    required String title,
    String? description,
    String? dueDate,
    required String priority,
  }) async {
    try {
      final data = await ApiService.createTodo({
        'title': title,
        'description': description,
        'due_date': dueDate,
        'priority': priority,
      });
      _todos.insert(0, Todo.fromJson(data['todo'])); // Thêm vào đầu danh sách
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTodo({
    required int id,
    required String title,
    String? description,
    String? dueDate,
    required String priority,
  }) async {
    try {
      final data = await ApiService.updateTodo(id, {
        'title': title,
        'description': description,
        'due_date': dueDate,
        'priority': priority,
      });
      // Cập nhật todo trong danh sách local
      final index = _todos.indexWhere((t) => t.id == id);
      if (index != -1) _todos[index] = Todo.fromJson(data['todo']);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<void> deleteTodo(int id) async {
    try {
      await ApiService.deleteTodo(id);
      _todos.removeWhere((t) => t.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  Future<void> toggleTodo(int id) async {
    try {
      final data = await ApiService.toggleTodo(id);
      final index = _todos.indexWhere((t) => t.id == id);
      if (index != -1) _todos[index] = Todo.fromJson(data['todo']);
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
    }
  }

  void reset() {
    _todos = [];
    _error = null;
    notifyListeners();
  }
}