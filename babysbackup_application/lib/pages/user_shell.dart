import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/cart_controller.dart';
import '../controllers/order_controller.dart';
import '../controllers/product_controller.dart';
import '../utils/constants.dart';
import 'dashboard_page.dart';
import 'products_page.dart';
import 'cart_page.dart';
import 'orders_page.dart';
import 'profile_page.dart';

/// Customer app shell with the bottom icons:
/// Dashboard, Products, Cart, Orders, Profile.
class UserShell extends StatefulWidget {
  const UserShell({super.key});

  @override
  State<UserShell> createState() => _UserShellState();
}

class _UserShellState extends State<UserShell> {
  int _index = 0;
  final cart = Get.find<CartController>();

  @override
  void initState() {
    super.initState();
    Get.find<OrderController>().fetch();
  }

  @override
  Widget build(BuildContext context) {
    const pages = [
      DashboardPage(),
      ProductsPage(),
      CartPage(),
      OrdersPage(),
      ProfilePage(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: Obx(() => NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: (i) {
              setState(() => _index = i);
              if (i == 1) Get.find<ProductController>().fetch();
              if (i == 3) Get.find<OrderController>().fetch();
            },
            destinations: [
              const NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home, color: AppColors.pink), label: 'Home'),
              const NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront, color: AppColors.pink), label: 'Products'),
              NavigationDestination(
                icon: Badge(
                    isLabelVisible: cart.count > 0,
                    label: Text('${cart.count}'),
                    child: const Icon(Icons.shopping_cart_outlined)),
                selectedIcon: const Icon(Icons.shopping_cart, color: AppColors.pink),
                label: 'Cart',
              ),
              const NavigationDestination(icon: Icon(Icons.receipt_long_outlined), selectedIcon: Icon(Icons.receipt_long, color: AppColors.pink), label: 'Orders'),
              const NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person, color: AppColors.pink), label: 'Profile'),
            ],
          )),
    );
  }
}
