import 'package:get/get.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import 'auth_controller.dart';

class AdminController extends GetxController {
  final Rx<AdminStats> stats = AdminStats().obs;
  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxList<AppUser> users = <AppUser>[].obs;
  final RxBool loading = false.obs;

  int get _adminId => Get.find<AuthController>().user.value!.id;

  void clear() {
    stats.value = AdminStats();
    orders.clear();
    users.clear();
  }

  Future<void> fetchStats() async {
    loading.value = true;
    final res = await ApiService.getStats(_adminId);
    loading.value = false;
    if (res['success'] == true) stats.value = AdminStats.fromJson(res['stats']);
  }

  Future<void> fetchOrders() async {
    final res = await ApiService.getOrders(_adminId, admin: true);
    if (res['success'] == true) {
      orders.value = (res['orders'] as List).map((e) => OrderModel.fromJson(e)).toList();
    }
  }

  Future<void> fetchUsers() async {
    final res = await ApiService.getUsers(_adminId);
    if (res['success'] == true) {
      users.value = (res['users'] as List).map((e) => AppUser.fromJson(e)).toList();
    }
  }

  Future<void> refreshAll() async {
    await Future.wait([fetchStats(), fetchOrders(), fetchUsers()]);
  }

  Future<void> markShipped(int orderId) async {
    final res = await ApiService.updateOrder(_adminId, orderId, 'shipped');
    Get.snackbar(res['success'] == true ? 'Shipped' : 'Error', res['message'] ?? '');
    await refreshAll();
  }

  Future<void> approveReturn(int orderId) async {
    final res = await ApiService.updateOrder(_adminId, orderId, 'returned');
    Get.snackbar(res['success'] == true ? 'Return approved' : 'Error', res['message'] ?? '');
    await refreshAll();
  }
}
