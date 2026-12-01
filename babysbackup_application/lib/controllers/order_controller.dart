import 'package:get/get.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import 'auth_controller.dart';

class OrderController extends GetxController {
  final RxList<OrderModel> orders = <OrderModel>[].obs;
  final RxBool loading = false.obs;

  Future<void> fetch() async {
    final user = Get.find<AuthController>().user.value;
    if (user == null) return;
    loading.value = true;
    final res = await ApiService.getOrders(user.id);
    loading.value = false;
    if (res['success'] == true) {
      orders.value = (res['orders'] as List).map((e) => OrderModel.fromJson(e)).toList();
    }
  }

  Future<void> requestReturn(int orderId) async {
    final user = Get.find<AuthController>().user.value!;
    final res = await ApiService.updateOrder(user.id, orderId, 'return_requested');
    Get.snackbar(res['success'] == true ? 'Return requested' : 'Error', res['message'] ?? '');
    if (res['success'] == true) await fetch();
  }
}
