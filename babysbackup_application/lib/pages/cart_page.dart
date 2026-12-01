import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/cart_controller.dart';
import '../utils/constants.dart';
import '../widgets/widgets.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = Get.find<CartController>();
    return Scaffold(
      appBar: AppBar(title: const Text('My Cart', style: TextStyle(fontWeight: FontWeight.bold))),
      body: GradientBg(
        child: Obx(() {
          if (cart.items.isEmpty) {
            return const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.shopping_cart_outlined, size: 70, color: AppColors.softPink),
                  SizedBox(height: 12),
                  Text('Your cart is empty', style: TextStyle(color: AppColors.text, fontSize: 16)),
                ],
              ),
            );
          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.items.length,
                  itemBuilder: (_, i) {
                    final item = cart.items[i];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: SizedBox(
                                width: 80, height: 80, child: ProductImage(path: item.product.image, height: 80)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.product.name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.text)),
                                const SizedBox(height: 4),
                                Text(money(item.product.price),
                                    style: const TextStyle(color: AppColors.pink, fontWeight: FontWeight.bold)),
                                Row(
                                  children: [
                                    IconButton(
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => cart.decrease(item),
                                        icon: const Icon(Icons.remove_circle_outline, color: AppColors.blue)),
                                    Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                    IconButton(
                                        visualDensity: VisualDensity.compact,
                                        onPressed: () => cart.increase(item),
                                        icon: const Icon(Icons.add_circle_outline, color: AppColors.blue)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => cart.remove(item),
                            icon: const Icon(Icons.delete_outline, color: AppColors.pink),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Total', style: TextStyle(fontSize: 18, color: AppColors.text)),
                        Text(money(cart.total),
                            style: const TextStyle(
                                fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.pink)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    PrimaryButton(
                      text: 'Check out',
                      loading: cart.placing.value,
                      onPressed: () => cart.checkout(),
                    ),
                  ],
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
