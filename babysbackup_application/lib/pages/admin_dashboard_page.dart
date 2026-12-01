import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/admin_controller.dart';
import '../utils/constants.dart';
import '../widgets/widgets.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ac = Get.find<AdminController>();
    return GradientBg(
      child: SafeArea(
        child: RefreshIndicator(
          onRefresh: ac.refreshAll,
          child: Obx(() {
            final s = ac.stats.value;
            return ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Center(child: LogoHeader(size: 120)),
                const SizedBox(height: 12),
                const Center(
                  child: Text('Admin Dashboard',
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.text)),
                ),
                const SizedBox(height: 18),
                _stat('Revenue', money(s.revenue), Icons.payments, AppColors.pink, wide: true),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _stat('Products available', '${s.products}', Icons.inventory_2, AppColors.blue)),
                    const SizedBox(width: 12),
                    Expanded(child: _stat('Pending orders', '${s.pendingOrders}', Icons.hourglass_bottom, AppColors.yellow)),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: _stat('Orders made', '${s.totalOrders}', Icons.receipt_long, AppColors.lavender)),
                    const SizedBox(width: 12),
                    Expanded(child: _stat('Customers', '${s.users}', Icons.people, AppColors.pink)),
                  ],
                ),
                const SizedBox(height: 8),
                const Center(
                  child: Text('Pull down to refresh',
                      style: TextStyle(fontSize: 12, color: AppColors.lavender)),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _stat(String label, String value, IconData icon, Color color, {bool wide = false}) {
    return Container(
      width: wide ? double.infinity : null,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 10),
          Text(value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.text)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: AppColors.lavender, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
