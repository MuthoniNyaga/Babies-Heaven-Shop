import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import 'auth_controller.dart';

class ProductController extends GetxController {
  final RxList<Product> products = <Product>[].obs;
  final RxBool loading = false.obs;
  final RxString selectedCategory = 'All'.obs;

  @override
  void onInit() {
    super.onInit();
    fetch();
  }

  List<String> get categories => ['All', ...products.map((p) => p.category).toSet()];

  List<Product> get filtered => selectedCategory.value == 'All'
      ? products
      : products.where((p) => p.category == selectedCategory.value).toList();

  Future<void> fetch() async {
    loading.value = true;
    final res = await ApiService.getProducts();
    loading.value = false;
    if (res['success'] == true) {
      products.value = (res['products'] as List).map((e) => Product.fromJson(e)).toList();
    } else {
      Get.snackbar('Error', res['message'] ?? 'Could not load products');
    }
  }

  Future<bool> add({
    required String name,
    required String category,
    required String price,
    required String description,
    XFile? image,
  }) async {
    final adminId = Get.find<AuthController>().user.value!.id;
    final res = await ApiService.addProduct(
      adminId: adminId,
      name: name,
      category: category,
      price: price,
      description: description,
      image: image,
    );
    Get.snackbar(res['success'] == true ? 'Done' : 'Error', res['message'] ?? '');
    if (res['success'] == true) await fetch();
    return res['success'] == true;
  }

  Future<void> delete(int productId) async {
    final adminId = Get.find<AuthController>().user.value!.id;
    final res = await ApiService.deleteProduct(adminId, productId);
    Get.snackbar(res['success'] == true ? 'Deleted' : 'Error', res['message'] ?? '');
    if (res['success'] == true) await fetch();
  }
}
