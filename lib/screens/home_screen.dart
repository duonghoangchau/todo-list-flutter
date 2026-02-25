import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/todo.dart';
import '../services/auth_provider.dart';
import '../services/todo_provider.dart';
import 'login_screen.dart';
import 'todo_form_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    // Tải danh sách todo ngay khi màn hình mở
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TodoProvider>().loadTodos();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    // Hỏi xác nhận trước khi logout
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc muốn đăng xuất không?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Đăng xuất', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (confirm == true && mounted) {
      context.read<TodoProvider>().reset();
      await context.read<AuthProvider>().logout();
      if (mounted) {
        Navigator.pushAndRemoveUntil(context,
          MaterialPageRoute(builder: (_) => const LoginScreen()), (_) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final todoProvider = context.watch<TodoProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6C63FF),
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Todo List',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 20)),
            Consumer<AuthProvider>(
              builder: (_, auth, __) => Text(
                'Xin chào, ${auth.user?.name ?? ''}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: () => todoProvider.loadTodos(),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: _logout,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: [
            Tab(text: 'Chưa xong (${todoProvider.pendingTodos.length})'),
            Tab(text: 'Hoàn thành (${todoProvider.completedTodos.length})'),
          ],
        ),
      ),
      body: todoProvider.isLoading
        ? const Center(child: CircularProgressIndicator(color: Color(0xFF6C63FF)))
        : TabBarView(
            controller: _tabController,
            children: [
              _buildList(todoProvider.pendingTodos, todoProvider),
              _buildList(todoProvider.completedTodos, todoProvider),
            ],
          ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => const TodoFormScreen())),
        backgroundColor: const Color(0xFF6C63FF),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Thêm việc', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  Widget _buildList(List<Todo> list, TodoProvider provider) {
    if (list.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.inbox_outlined, size: 80, color: Colors.grey[300]),
            const SizedBox(height: 16),
            Text('Không có công việc nào', style: TextStyle(color: Colors.grey[400], fontSize: 16)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      color: const Color(0xFF6C63FF),
      onRefresh: provider.loadTodos,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: list.length,
        itemBuilder: (_, i) => _TodoCard(todo: list[i], provider: provider),
      ),
    );
  }
}

// ─── Widget hiển thị từng todo card ─────────────────────────────────────────
class _TodoCard extends StatelessWidget {
  final Todo todo;
  final TodoProvider provider;
  const _TodoCard({required this.todo, required this.provider});

  // Màu theo độ ưu tiên
  Color get _priorityColor {
    switch (todo.priority) {
      case 'high':   return Colors.red;
      case 'medium': return Colors.orange;
      default:       return Colors.green;
    }
  }

  String get _priorityLabel {
    switch (todo.priority) {
      case 'high':   return 'Cao';
      case 'medium': return 'Trung bình';
      default:       return 'Thấp';
    }
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Xóa công việc'),
        content: Text('Xóa "${todo.title}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Xóa', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    if (ok == true) provider.deleteTodo(todo.id);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // Nhấn vào card → mở form chỉnh sửa
      onTap: () => Navigator.push(context,
        MaterialPageRoute(builder: (_) => TodoFormScreen(todo: todo))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2))],
        ),
        child: Row(
          children: [
            // Checkbox tùy chỉnh
            GestureDetector(
              onTap: () => provider.toggleTodo(todo.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 26, height: 26,
                decoration: BoxDecoration(
                  color: todo.isCompleted ? const Color(0xFF6C63FF) : Colors.transparent,
                  border: Border.all(
                    color: todo.isCompleted ? const Color(0xFF6C63FF) : Colors.grey.shade300,
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: todo.isCompleted
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : null,
              ),
            ),
            const SizedBox(width: 14),

            // Nội dung todo
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    todo.title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF2D3142),
                      // Gạch ngang nếu đã hoàn thành
                      decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
                      decorationColor: Colors.grey,
                    ),
                  ),
                  if (todo.description != null && todo.description!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(todo.description!,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.grey[600], fontSize: 13)),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      // Badge độ ưu tiên
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _priorityColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(_priorityLabel,
                          style: TextStyle(color: _priorityColor, fontSize: 11, fontWeight: FontWeight.w600)),
                      ),
                      // Ngày hết hạn
                      if (todo.dueDate != null) ...[
                        const SizedBox(width: 8),
                        Icon(Icons.calendar_today, size: 12, color: Colors.grey[400]),
                        const SizedBox(width: 4),
                        Text(todo.dueDate!, style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                      ],
                    ],
                  ),
                ],
              ),
            ),

            // Nút xóa
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.red, size: 22),
              onPressed: () => _confirmDelete(context),
            ),
          ],
        ),
      ),
    );
  }
}