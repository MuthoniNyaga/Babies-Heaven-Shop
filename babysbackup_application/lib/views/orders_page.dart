import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/order_controller.dart';
import '../utils/constants.dart';
import '../widgets/widgets.dart';

class OrdersPage extends StatelessWidget {
  const OrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final oc = Get.find<OrderController>();
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders', style: TextStyle(fontWeight: FontWeight.bold))),
      body: GradientBg(
        child: Obx(() {
          if (oc.loading.value && oc.orders.isEmpty) {
            return const Center(child: CircularProgressIndicator(color: AppColors.pink));
          }
          return RefreshIndicator(
            onRefresh: oc.fetch,
            child: oc.orders.isEmpty
                ? ListView(children: const [
                    SizedBox(height: 140),
                    Center(child: Text('You have no orders yet', style: TextStyle(color: AppColors.text))),
                  ])
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: oc.orders.length,
                    itemBuilder: (_, i) {
                      final o = oc.orders[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 14),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Order #${o.id}',
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.text)),
                                StatusChip(o.status),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(o.createdAt, style: const TextStyle(fontSize: 12, color: AppColors.lavender)),
                            const Divider(height: 20),
                            ...o.items.map((it) => Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 2),
                                  child: Text('${it.quantity} x ${it.name}',
                                      style: const TextStyle(color: AppColors.text)),
                                )),
                            const SizedBox(height: 8),
                            Text('Total: ${money(o.total)}',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.pink)),
                            if (o.status == 'shipped') ...[
                              const SizedBox(height: 10),
                              OutlinedButton(
                                onPressed: () => oc.requestReturn(o.id),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.lavender,
                                  side: const BorderSide(color: AppColors.lavender),
                                ),
                                child: const Text('Request return'),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          );
        }),
      ),
    );
  }
}
