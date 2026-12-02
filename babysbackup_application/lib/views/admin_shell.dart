import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/admin_controller.dart';
import '../controllers/product_controller.dart';
import '../utils/constants.dart';
import 'admin_dashboard_page.dart';
import 'admin_products_page.dart';
import 'admin_orders_page.dart';
import 'admin_users_page.dart';
import 'profile_page.dart';

/// Admin app shell: Dashboard, Products, Orders, Users, Profile (with logout).
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    Get.find<AdminController>().refreshAll();
  }

  @override
  Widget build(BuildContext context) {
    const pages = [
      AdminDashboardPage(),
      AdminProductsPage(),
      AdminOrdersPage(),
      AdminUsersPage(),
      ProfilePage(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) {
          setState(() => _index = i);
          if (i == 1) Get.find<ProductController>().fetch();
          if (i != 1 && i != 4) Get.find<AdminController>().refreshAll();
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard, color: AppColors.pink), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.inventory_2_outlined), selectedIcon: Icon(Icons.inventory_2, color: AppColors.pink), label: 'Products'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long, color: AppColors.pink), label: 'Orders'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people, color: AppColors.pink), label: 'Users'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: AppColors.pink), label: 'Profile'),
        ],
      ),
    );
  }
}
