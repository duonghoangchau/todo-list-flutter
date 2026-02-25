import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/todo.dart';
import '../services/todo_provider.dart';

class TodoFormScreen extends StatefulWidget {
  final Todo? todo; // null = tạo mới, có giá trị = chỉnh sửa
  const TodoFormScreen({super.key, this.todo});

  @override
  State<TodoFormScreen> createState() => _TodoFormScreenState();
}

class _TodoFormScreenState extends State<TodoFormScreen> {
  final _formKey  = GlobalKey<FormState>();
  late TextEditingController _titleCtrl;
  late TextEditingController _descCtrl;
  String _priority = 'medium';
  DateTime? _dueDate;
  bool _isLoading = false;

  bool get _isEditing => widget.todo != null;

  @override
  void initState() {
    super.initState();
    // Nếu đang sửa, điền sẵn dữ liệu cũ vào form
    _titleCtrl = TextEditingController(text: widget.todo?.title ?? '');
    _descCtrl  = TextEditingController(text: widget.todo?.description ?? '');
    _priority  = widget.todo?.priority ?? 'medium';
    if (widget.todo?.dueDate != null) {
      try { _dueDate = DateTime.parse(widget.todo!.dueDate!); } catch (_) {}
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  String _formatDate(DateTime date) =>
    '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (_, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.light(primary: Color(0xFF6C63FF))),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    final provider = context.read<TodoProvider>();
    bool ok;

    if (_isEditing) {
      ok = await provider.updateTodo(
        id: widget.todo!.id,
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        dueDate: _dueDate != null ? _formatDate(_dueDate!) : null,
        priority: _priority,
      );
    } else {
      ok = await provider.createTodo(
        title: _titleCtrl.text.trim(),
        description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        dueDate: _dueDate != null ? _formatDate(_dueDate!) : null,
        priority: _priority,
      );
    }

    setState(() => _isLoading = false);
    if (!mounted) return;

    if (ok) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_isEditing ? 'Cập nhật thành công!' : 'Tạo công việc thành công!'),
        backgroundColor: const Color(0xFF6C63FF),
      ));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(provider.error ?? 'Có lỗi xảy ra'),
        backgroundColor: Colors.red,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6C63FF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEditing ? 'Chỉnh sửa công việc' : 'Thêm công việc',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // ── Card: Thông tin cơ bản ──
              _card(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Thông tin cơ bản'),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _titleCtrl,
                    decoration: _inputDeco('Tiêu đề *', Icons.title),
                    validator: (v) => (v?.isEmpty ?? true) ? 'Vui lòng nhập tiêu đề' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _descCtrl,
                    maxLines: 3,
                    decoration: _inputDeco('Mô tả (không bắt buộc)', Icons.notes)
                      .copyWith(alignLabelWithHint: true),
                  ),
                ],
              )),
              const SizedBox(height: 16),

              // ── Card: Độ ưu tiên ──
              _card(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Độ ưu tiên'),
                  const SizedBox(height: 12),
                  Row(children: [
                    _priorityBtn('low',    'Thấp',       Colors.green),
                    const SizedBox(width: 8),
                    _priorityBtn('medium', 'Trung bình', Colors.orange),
                    const SizedBox(width: 8),
                    _priorityBtn('high',   'Cao',        Colors.red),
                  ]),
                ],
              )),
              const SizedBox(height: 16),

              // ── Card: Ngày hết hạn ──
              _card(child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _label('Ngày hết hạn'),
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: _pickDate,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade200),
                        borderRadius: BorderRadius.circular(12),
                        color: const Color(0xFFF5F7FF),
                      ),
                      child: Row(children: [
                        const Icon(Icons.calendar_today, color: Color(0xFF6C63FF), size: 20),
                        const SizedBox(width: 12),
                        Text(
                          _dueDate != null ? _formatDate(_dueDate!) : 'Chọn ngày hết hạn',
                          style: TextStyle(
                            color: _dueDate != null ? const Color(0xFF2D3142) : Colors.grey[400],
                            fontSize: 15,
                          ),
                        ),
                        const Spacer(),
                        if (_dueDate != null)
                          GestureDetector(
                            onTap: () => setState(() => _dueDate = null),
                            child: const Icon(Icons.clear, color: Colors.grey, size: 18),
                          ),
                      ]),
                    ),
                  ),
                ],
              )),
              const SizedBox(height: 32),

              // ── Nút lưu ──
              SizedBox(
                width: double.infinity, height: 52,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6C63FF),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
                  child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        _isEditing ? 'Lưu thay đổi' : 'Tạo công việc',
                        style: const TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card({required Widget child}) => Container(
    width: double.infinity, padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white, borderRadius: BorderRadius.circular(16),
      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8)]),
    child: child,
  );

  Widget _label(String text) => Text(text,
    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF2D3142)));

  InputDecoration _inputDeco(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: const Color(0xFF6C63FF)),
    filled: true, fillColor: const Color(0xFFF5F7FF),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.grey.shade200)),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF6C63FF), width: 2)),
    errorBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.red)),
  );

  Widget _priorityBtn(String value, String label, Color color) {
    final selected = _priority == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _priority = value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? color.withOpacity(0.15) : Colors.grey.shade100,
            border: Border.all(color: selected ? color : Colors.transparent, width: 2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Center(child: Text(label,
            style: TextStyle(
              color: selected ? color : Colors.grey[600],
              fontWeight: selected ? FontWeight.bold : FontWeight.normal))),
        ),
      ),
    );
  }
}