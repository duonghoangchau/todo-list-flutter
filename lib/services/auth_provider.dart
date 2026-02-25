import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  User? _user;           // User đang đăng nhập (null = chưa đăng nhập)
  bool _isLoading = false;
  String? _error;

  // Getter: bên ngoài đọc được nhưng không sửa trực tiếp được
  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners(); // Thông báo cho UI cập nhật
  }

  // Kiểm tra đã có token lưu trên máy chưa (dùng khi mở app)
  Future<bool> checkToken() async {
    final token = await ApiService.getToken();
    return token != null;
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    _setLoading(true);
    _error = null;
    try {
      final data = await ApiService.register(
        name: name,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      await ApiService.saveToken(data['token']); // Lưu token vào máy
      _user = User.fromJson(data['user']);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> login({required String email, required String password}) async {
    _setLoading(true);
    _error = null;
    try {
      final data = await ApiService.login(email: email, password: password);
      await ApiService.saveToken(data['token']);
      _user = User.fromJson(data['user']);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      await ApiService.logout();
    } catch (_) {} // Bỏ qua lỗi khi logout (token đã hết hạn cũng không sao)
    await ApiService.clearToken(); // Xóa token khỏi máy
    _user = null;
    notifyListeners();
    _setLoading(false);
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}