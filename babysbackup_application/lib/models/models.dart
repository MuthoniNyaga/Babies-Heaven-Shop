class AppUser {
  final int id;
  final String username;
  final String email;
  final String role;
  AppUser({required this.id, required this.username, required this.email, required this.role});

  bool get isAdmin => role == 'admin';

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: int.parse(j['id'].toString()),
        username: j['username'] ?? '',
        email: j['email'] ?? '',
        role: j['role'] ?? 'user',
      );

  Map<String, dynamic> toJson() => {'id': id, 'username': username, 'email': email, 'role': role};
}

class Product {
  final int id;
  final String name;
  final String category;
  final double price;
  final String description;
  final String image;
  Product({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    required this.description,
    required this.image,
  });

  factory Product.fromJson(Map<String, dynamic> j) => Product(
        id: int.parse(j['id'].toString()),
        name: j['name'] ?? '',
        category: j['category'] ?? '',
        price: double.parse(j['price'].toString()),
        description: j['description'] ?? '',
        image: j['image'] ?? '',
      );
}

class CartItem {
  final Product product;
  int quantity;
  CartItem(this.product, {this.quantity = 1});
}

class OrderItem {
  final String name;
  final double price;
  final int quantity;
  OrderItem({required this.name, required this.price, required this.quantity});

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
        name: j['product_name'] ?? '',
        price: double.parse(j['price'].toString()),
        quantity: int.parse(j['quantity'].toString()),
      );
}

class OrderModel {
  final int id;
  final String username;
  final double total;
  final String status; // pending, shipped, return_requested, returned
  final String createdAt;
  final List<OrderItem> items;
  OrderModel({
    required this.id,
    required this.username,
    required this.total,
    required this.status,
    required this.createdAt,
    required this.items,
  });

  factory OrderModel.fromJson(Map<String, dynamic> j) => OrderModel(
        id: int.parse(j['id'].toString()),
        username: j['username'] ?? '',
        total: double.parse(j['total'].toString()),
        status: j['status'] ?? 'pending',
        createdAt: j['created_at'] ?? '',
        items: (j['items'] as List? ?? []).map((e) => OrderItem.fromJson(e)).toList(),
      );
}

class AdminStats {
  final double revenue;
  final int products;
  final int pendingOrders;
  final int totalOrders;
  final int users;
  AdminStats({
    this.revenue = 0,
    this.products = 0,
    this.pendingOrders = 0,
    this.totalOrders = 0,
    this.users = 0,
  });

  factory AdminStats.fromJson(Map<String, dynamic> j) => AdminStats(
        revenue: double.parse(j['revenue'].toString()),
        products: int.parse(j['products'].toString()),
        pendingOrders: int.parse(j['pending_orders'].toString()),
        totalOrders: int.parse(j['total_orders'].toString()),
        users: int.parse(j['users'].toString()),
      );
}
