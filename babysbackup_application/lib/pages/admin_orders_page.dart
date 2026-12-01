import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/admin_controller.dart';
import '../utils/constants.dart';
import '../widgets/widgets.dart';

class AdminOrdersPage extends StatelessWidget {
  const AdminOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ac = Get.find<AdminController>();
    return Scaffold(
      appBar: AppBar(title: const Text('All Orders', style: TextStyle(fontWeight: FontWeight.bold))),
      body: GradientBg(
        child: Obx(() => RefreshIndicator(
              onRefresh: ac.refreshAll,
              child: ac.orders.isEmpty
                  ? ListView(children: const [
                      SizedBox(height: 140),
                      Center(child: Text('No orders yet')),
                    ])
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: ac.orders.length,
                      itemBuilder: (_, i) {
                        final o = ac.orders[i];
                        return Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(16),
                          decoration:
                              BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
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
                              Text('By ${o.username}  •  ${o.createdAt}',
                                  style: const TextStyle(fontSize: 12, color: AppColors.lavender)),
                              const Divider(height: 20),
                              ...o.items.map((it) => Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 2),
                                    child: Text('${it.quantity} x ${it.name}',
                                        style: const TextStyle(color: AppColors.text)),
                                  )),
                              const SizedBox(height: 8),
                              Text('Total: ${money(o.total)}',
                                  style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.pink)),
                              if (o.status == 'pending') ...[
                                const SizedBox(height: 10),
                                PrimaryButton(
                                  text: 'Mark as shipped',
                                  color: AppColors.blue,
                                  onPressed: () => ac.markShipped(o.id),
                                ),
                              ],
                              if (o.status == 'return_requested') ...[
                                const SizedBox(height: 10),
                                PrimaryButton(
                                  text: 'Approve return',
                                  color: AppColors.lavender,
                                  onPressed: () => ac.approveReturn(o.id),
                                ),
                              ],
                            ],
                          ),
                        );
                      },
                    ),
            )),
      ),
    );
  }
}
