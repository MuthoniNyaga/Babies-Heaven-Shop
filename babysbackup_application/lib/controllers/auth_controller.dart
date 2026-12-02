import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../views/login_page.dart';
import '../views/user_shell.dart';
import '../views/admin_shell.dart';
import 'cart_controller.dart';
import 'order_controller.dart';
import 'admin_controller.dart';

class AuthController extends GetxController {
  final Rxn<AppUser> user = Rxn<AppUser>();
  final RxBool loading = false.obs;

  Future<void> loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('user');
    if (saved != null) {
      user.value = AppUser.fromJson(jsonDecode(saved));
    }
  }

  Future<void> _save(AppUser u) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(u.toJson()));
  }

  void _goHome() {
    if (user.value!.isAdmin) {
      Get.offAll(() => const AdminShell());
    } else {
      Get.offAll(() => const UserShell());
    }
  }

  Future<void> login(String username, String password) async {
    if (username.trim().isEmpty || password.isEmpty) {
      Get.snackbar('Oops', 'Enter your username and password');
      return;
    }
    loading.value = true;
    final res = await ApiService.login(username.trim(), password);
    loading.value = false;
    if (res['success'] == true) {
      user.value = AppUser.fromJson(res['user']);
      await _save(user.value!);
      _goHome();
    } else {
      Get.snackbar('Login failed', res['message'] ?? 'Try again');
    }
  }

  Future<void> signup(String username, String email, String password, String role) async {
    if (username.trim().isEmpty || email.trim().isEmpty || password.isEmpty) {
      Get.snackbar('Oops', 'Please fill in all the fields');
      return;
    }
    loading.value = true;
    final res = await ApiService.signup(username.trim(), email.trim(), password, role);
    loading.value = false;
    if (res['success'] == true) {
      user.value = AppUser.fromJson(res['user']);
      await _save(user.value!);
      _goHome();
    } else {
      Get.snackbar('Sign up failed', res['message'] ?? 'Try again');
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user');
    user.value = null;
    Get.find<CartController>().items.clear();
    Get.find<OrderController>().orders.clear();
    Get.find<AdminController>().clear();
    Get.offAll(() => const LoginPage());
  }
}
