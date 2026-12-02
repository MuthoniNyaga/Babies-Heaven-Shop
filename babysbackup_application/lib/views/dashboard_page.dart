import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../utils/constants.dart';
import '../widgets/widgets.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Get.find<AuthController>().user.value;
    return GradientBg(
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Center(child: LogoHeader(size: 150)),
              const SizedBox(height: 16),
              Text('Hello, ${user?.username ?? ''}! 👋',
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.text)),
              const SizedBox(height: 16),
              _card(
                title: 'About $shopName',
                color: AppColors.pink,
                child: const Text(
                  'Babies Heaven Shop is your one-stop baby store. We sell quality baby strollers, '
                  'bathing stations, receiving sets, car seats, feeding chairs and electric cars. '
                  'Browse the Products tab, add what you love to your cart, check out and track '
                  'your orders right from the app.',
                  style: TextStyle(height: 1.5, color: AppColors.text),
                ),
              ),
              const SizedBox(height: 16),
              _card(
                title: 'Contact us',
                color: AppColors.blue,
                child: const Column(
                  children: [
                    _ContactRow(Icons.phone, 'Phone', shopPhone),
                    _ContactRow(Icons.email, 'Email', shopEmail),
                    _ContactRow(Icons.location_on, 'Location', shopLocation),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card({required String title, required Color color, required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _ContactRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.blue, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: AppColors.lavender)),
                Text(value, style: const TextStyle(color: AppColors.text, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
