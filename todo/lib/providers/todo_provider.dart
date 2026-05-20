import 'dart:async';
import 'package:flutter/material.dart';
import '../data/models/todo_model.dart';
import '../data/services/api_service.dart';
import '../data/services/storage_service.dart';

enum FetchStatus { initial, loading, success, error }

class TodoProvider extends ChangeNotifier {
  final ApiService _apiService;
  final StorageService _storage;

  TodoProvider(this._apiService, this._storage);

  FetchStatus _fetchStatus = FetchStatus.initial;
  List<TodoModel> _allTodos = [];
  List<TodoModel> _filtered = [];
  String _errorMessage = '';
  String _searchQuery = '';
  Timer? _debounceTimer;

  FetchStatus get fetchStatus => _fetchStatus;
  List<TodoModel> get todos => _filtered;
  String get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;

  int get totalCount => _allTodos.length;
  int get completedCount =>
      _allTodos.where((t) => t.status == TodoStatus.completed).length;
  int get pendingCount =>
      _allTodos.where((t) => t.status == TodoStatus.pending).length;

  // Future<void> init() async {
  //   final local = _storage.loadLocalTodos();
  //   await fetchTodos(existingLocal: local);
  // }

  Future<void> refreshOnLogin() async {
    final local = _storage.loadLocalTodos();

    // WHY reset to loading: ensures shimmer shows on every login
    _allTodos = [];
    _filtered = [];
    _fetchStatus = FetchStatus.loading;
    notifyListeners(); // ← triggers shimmer immediately

    // Small delay so shimmer is visible (feels more natural)
    // WHY: without delay, fast connections skip shimmer entirely
    await Future.delayed(const Duration(milliseconds: 500));

    await fetchTodos(existingLocal: local);
  }

  Future<void> init() async {
    final local = _storage.loadLocalTodos();
    if (local.isNotEmpty) {
      _allTodos = local;
      _applySearch();
      // WHY success here: local data is ready, no need to show loading
      _fetchStatus = FetchStatus.success;
      notifyListeners();
    }
    // WHY NOT fetch API here: DashboardScreen isn't built yet
    // API fetch moved to refreshOnLogin() which fires after UI is ready
  }

  Future<void> fetchTodos({List<TodoModel> existingLocal = const []}) async {
    _setFetchStatus(FetchStatus.loading);

    try {
      final apiTodos = await _apiService.fetchTodos();
      _allTodos = [...apiTodos, ...existingLocal];
      _applySearch();
      _setFetchStatus(FetchStatus.success);
    } catch (e) {
      _errorMessage = e.toString();
      print('❌ TodoProvider error: $_errorMessage');

      if (existingLocal.isNotEmpty) {
        _allTodos = existingLocal;
        _applySearch();
      }
      _setFetchStatus(FetchStatus.error);
    }
  }

  Future<void> retry() async {
    _errorMessage = '';
    final local = _storage.loadLocalTodos();
    await fetchTodos(existingLocal: local);
  }

  Future<void> addTodo({
    required String title,
    required String description,
  }) async {
    final newTodo = TodoModel(
      id: 'local_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      description: description.trim(),
      isFromApi: false,
    );
    _allTodos.insert(0, newTodo);
    _applySearch();
    await _persistLocalTodos();
    notifyListeners();
  }

  Future<void> updateTodo({
    required String id,
    required String title,
    required String description,
  }) async {
    final index = _allTodos.indexWhere((t) => t.id == id);
    if (index == -1) return;
    _allTodos[index] = _allTodos[index].copyWith(
      title: title.trim(),
      description: description.trim(),
    );
    _applySearch();
    await _persistLocalTodos();
    notifyListeners();
  }

  Future<void> deleteTodo(String id) async {
    _allTodos.removeWhere((t) => t.id == id);
    _applySearch();
    await _persistLocalTodos();
    notifyListeners();
  }

  Future<void> toggleStatus(String id) async {
    final index = _allTodos.indexWhere((t) => t.id == id);
    if (index == -1) return;
    final current = _allTodos[index].status;
    _allTodos[index] = _allTodos[index].copyWith(
      status: current == TodoStatus.completed
          ? TodoStatus.pending
          : TodoStatus.completed,
    );
    _applySearch();
    await _persistLocalTodos();
    notifyListeners();
  }

  void onSearchChanged(String query) {
    _searchQuery = query;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 300), () {
      _applySearch();
      notifyListeners();
    });
  }

  void clearSearch() {
    _searchQuery = '';
    _debounceTimer?.cancel();
    _applySearch();
    notifyListeners();
  }

  void clearAll() {
    _allTodos = [];
    _filtered = [];
    _searchQuery = '';
    _fetchStatus = FetchStatus.initial;
    _errorMessage = '';
    notifyListeners();
  }

  void _applySearch() {
    if (_searchQuery.trim().isEmpty) {
      _filtered = List.from(_allTodos);
    } else {
      final q = _searchQuery.toLowerCase();
      _filtered = _allTodos
          .where(
            (t) =>
                t.title.toLowerCase().contains(q) ||
                t.description.toLowerCase().contains(q),
          )
          .toList();
    }
  }

  Future<void> _persistLocalTodos() async {
    await _storage.saveLocalTodos(_allTodos);
  }

  void _setFetchStatus(FetchStatus status) {
    _fetchStatus = status;
    notifyListeners();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
