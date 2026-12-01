import 'package:get/get.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import 'auth_controller.dart';
import 'order_controller.dart';

class CartController extends GetxController {
  final RxList<CartItem> items = <CartItem>[].obs;
  final RxBool placing = false.obs;

  double get total => items.fold(0, (sum, i) => sum + i.product.price * i.quantity);
  int get count => items.fold(0, (sum, i) => sum + i.quantity);

  void add(Product p) {
    final index = items.indexWhere((i) => i.product.id == p.id);
    if (index >= 0) {
      items[index].quantity++;
      items.refresh();
    } else {
      items.add(CartItem(p));
    }
    Get.snackbar('Added to cart', p.name, duration: const Duration(seconds: 1));
  }

  void increase(CartItem item) {
    item.quantity++;
    items.refresh();
  }

  void decrease(CartItem item) {
    if (item.quantity > 1) {
      item.quantity--;
      items.refresh();
    } else {
      items.remove(item);
    }
  }

  void remove(CartItem item) => items.remove(item);

  Future<bool> checkout() async {
    if (items.isEmpty) return false;
    placing.value = true;
    final userId = Get.find<AuthController>().user.value!.id;
    final res = await ApiService.placeOrder(
      userId,
      items.map((i) => {'product_id': i.product.id, 'quantity': i.quantity}).toList(),
    );
    placing.value = false;
    if (res['success'] == true) {
      items.clear();
      Get.find<OrderController>().fetch();
      Get.snackbar('Order placed', 'Thank you for shopping with us!');
      return true;
    }
    Get.snackbar('Error', res['message'] ?? 'Could not place order');
    return false;
  }
}
