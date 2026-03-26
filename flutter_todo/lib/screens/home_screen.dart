import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../models/todo.dart';
import '../services/storage_service.dart';
import '../widgets/todo_tile.dart';
import '../widgets/add_todo_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storage = StorageService();
  final Uuid _uuid = const Uuid();

  List<Todo> _todos = [];
  String _filter = 'all'; // 'all', 'active', 'done'
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTodos();
  }

  Future<void> _loadTodos() async {
    final todos = await _storage.loadTodos();
    setState(() {
      _todos = todos;
      _isLoading = false;
    });
  }

  Future<void> _saveTodos() async {
    await _storage.saveTodos(_todos);
  }

  void _addTodo(String title, String? note, String priority) {
    final todo = Todo(
      id: _uuid.v4(),
      title: title,
      note: note,
      priority: priority,
      createdAt: DateTime.now(),
    );
    setState(() => _todos.insert(0, todo));
    _saveTodos();
  }

  void _toggleTodo(String id) {
    setState(() {
      final idx = _todos.indexWhere((t) => t.id == id);
      if (idx != -1) {
        _todos[idx] = _todos[idx].copyWith(isDone: !_todos[idx].isDone);
      }
    });
    _saveTodos();
  }

  void _deleteTodo(String id) {
    setState(() => _todos.removeWhere((t) => t.id == id));
    _saveTodos();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Task deleted'),
        action: SnackBarAction(label: 'OK', onPressed: () {}),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _editTodo(Todo todo, String newTitle, String? newNote, String newPriority) {
    setState(() {
      final idx = _todos.indexWhere((t) => t.id == todo.id);
      if (idx != -1) {
        _todos[idx] = _todos[idx].copyWith(
          title: newTitle,
          note: newNote,
          priority: newPriority,
        );
      }
    });
    _saveTodos();
  }

  void _clearCompleted() {
    setState(() => _todos.removeWhere((t) => t.isDone));
    _saveTodos();
  }

  List<Todo> get _filteredTodos {
    switch (_filter) {
      case 'active':
        return _todos.where((t) => !t.isDone).toList();
      case 'done':
        return _todos.where((t) => t.isDone).toList();
      default:
        return _todos;
    }
  }

  int get _activeCount => _todos.where((t) => !t.isDone).length;
  int get _doneCount => _todos.where((t) => t.isDone).length;

  void _showAddSheet({Todo? todo}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTodoSheet(
        existingTodo: todo,
        onSave: (title, note, priority) {
          if (todo == null) {
            _addTodo(title, note, priority);
          } else {
            _editTodo(todo, title, note, priority);
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final filtered = _filteredTodos;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'My Tasks',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        Text(
                          '$_activeCount active · $_doneCount done',
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_doneCount > 0)
                    TextButton.icon(
                      onPressed: _clearCompleted,
                      icon: const Icon(Icons.cleaning_services_rounded, size: 16),
                      label: const Text('Clear done'),
                      style: TextButton.styleFrom(
                        foregroundColor: colorScheme.error,
                      ),
                    ),
                ],
              ),
            ),

            // Filter chips
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  _filterChip('All', 'all', colorScheme),
                  const SizedBox(width: 8),
                  _filterChip('Active', 'active', colorScheme),
                  const SizedBox(width: 8),
                  _filterChip('Done', 'done', colorScheme),
                ],
              ),
            ),

            // Task list
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filtered.isEmpty
                      ? _emptyState(colorScheme)
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
                          itemCount: filtered.length,
                          itemBuilder: (_, i) {
                            final todo = filtered[i];
                            return TodoTile(
                              todo: todo,
                              onToggle: () => _toggleTodo(todo.id),
                              onDelete: () => _deleteTodo(todo.id),
                              onEdit: () => _showAddSheet(todo: todo),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddSheet(),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Task'),
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
      ),
    );
  }

  Widget _filterChip(String label, String value, ColorScheme cs) {
    final selected = _filter == value;
    return FilterChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => setState(() => _filter = value),
      selectedColor: cs.primaryContainer,
      labelStyle: TextStyle(
        color: selected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
        fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
      ),
      side: BorderSide(color: selected ? cs.primary : cs.outlineVariant),
    );
  }

  Widget _emptyState(ColorScheme cs) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _filter == 'done' ? Icons.check_circle_outline : Icons.task_alt,
            size: 64,
            color: cs.outlineVariant,
          ),
          const SizedBox(height: 16),
          Text(
            _filter == 'done' ? 'No completed tasks' : 'No tasks yet!\nTap + to add one.',
            textAlign: TextAlign.center,
            style: TextStyle(color: cs.onSurfaceVariant, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
