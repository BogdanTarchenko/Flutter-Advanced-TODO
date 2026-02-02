import 'package:flutter/material.dart';
import '../models/todo_item.dart';
import '../services/todo_service.dart';
import '../widgets/todo_item_widget.dart';
import '../widgets/add_todo_dialog.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final TodoService _todoService = TodoService();
  List<TodoItem> _todos = [];
  List<TodoItem> _filteredTodos = [];
  String _filter = 'all';
  late AnimationController _fabAnimationController;
  late Animation<double> _fabScaleAnimation;

  @override
  void initState() {
    super.initState();
    _loadTodos();

    _fabAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );

    _fabScaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _fabAnimationController,
        curve: Curves.elasticOut,
      ),
    );

    _fabAnimationController.forward();
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadTodos() async {
    final todos = await _todoService.loadTodos();
    setState(() {
      _todos = todos;
      _applyFilter();
    });
  }

  void _applyFilter() {
    setState(() {
      switch (_filter) {
        case 'active':
          _filteredTodos = _todos.where((todo) => !todo.isCompleted).toList();
          break;
        case 'completed':
          _filteredTodos = _todos.where((todo) => todo.isCompleted).toList();
          break;
        default:
          _filteredTodos = List.from(_todos);
      }
      _filteredTodos.sort((a, b) {
        if (a.isCompleted != b.isCompleted) {
          return a.isCompleted ? 1 : -1;
        }
        return b.createdAt.compareTo(a.createdAt);
      });
    });
  }

  Future<void> _addTodo() async {
    final todo = await showDialog<TodoItem>(
      context: context,
      builder: (context) => const AddTodoDialog(),
    );

    if (todo != null) {
      await _todoService.addTodo(todo);
      await _loadTodos();
    }
  }

  Future<void> _editTodo(TodoItem todo) async {
    final updatedTodo = await showDialog<TodoItem>(
      context: context,
      builder: (context) => AddTodoDialog(todo: todo),
    );

    if (updatedTodo != null) {
      await _todoService.updateTodo(updatedTodo);
      await _loadTodos();
    }
  }

  Future<void> _deleteTodo(String id) async {
    await _todoService.deleteTodo(id);
    await _loadTodos();
  }

  Future<void> _toggleTodo(String id) async {
    await _todoService.toggleTodo(id);
    await _loadTodos();
  }

  int get _activeTodosCount => _todos.where((todo) => !todo.isCompleted).length;
  int get _completedTodosCount =>
      _todos.where((todo) => todo.isCompleted).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.deepPurple.shade50,
              Colors.blue.shade50,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 600),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 20 * (1 - value)),
                            child: child,
                          ),
                        );
                      },
                      child: const Text(
                        'Мои задачи',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.0, end: 1.0),
                      duration: const Duration(milliseconds: 800),
                      curve: Curves.easeOut,
                      builder: (context, value, child) {
                        return Opacity(
                          opacity: value,
                          child: Transform.translate(
                            offset: Offset(0, 20 * (1 - value)),
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        'Активных: $_activeTodosCount • Выполнено: $_completedTodosCount',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          _buildFilterButton('all', 'Все', Icons.list),
                          _buildFilterButton('active', 'Активные', Icons.pending),
                          _buildFilterButton(
                              'completed', 'Выполнено', Icons.check_circle),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _filteredTodos.isEmpty
                    ? Center(
                        child: TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0.0, end: 1.0),
                          duration: const Duration(milliseconds: 500),
                          curve: Curves.easeOut,
                          builder: (context, value, child) {
                            return Opacity(
                              opacity: value,
                              child: Transform.scale(
                                scale: 0.8 + (value * 0.2),
                                child: child,
                              ),
                            );
                          },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.task_alt,
                                size: 80,
                                color: Colors.grey.shade400,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'Нет задач',
                                style: TextStyle(
                                  fontSize: 20,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Добавьте новую задачу',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade500,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.only(bottom: 100),
                        itemCount: _filteredTodos.length,
                        itemBuilder: (context, index) {
                          return TodoItemWidget(
                            todo: _filteredTodos[index],
                            onTap: () => _editTodo(_filteredTodos[index]),
                            onDelete: () => _deleteTodo(_filteredTodos[index].id),
                            onToggle: () => _toggleTodo(_filteredTodos[index].id),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: ScaleTransition(
        scale: _fabScaleAnimation,
        child: FloatingActionButton.extended(
          onPressed: _addTodo,
          backgroundColor: Colors.deepPurple.shade400,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.add),
          label: const Text('Добавить'),
          elevation: 8,
        ),
      ),
    );
  }

  Widget _buildFilterButton(String filter, String label, IconData icon) {
    final isSelected = _filter == filter;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _filter = filter;
            _applyFilter();
          });
        },
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.deepPurple.shade400 : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : Colors.grey.shade600,
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  color: isSelected ? Colors.white : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
