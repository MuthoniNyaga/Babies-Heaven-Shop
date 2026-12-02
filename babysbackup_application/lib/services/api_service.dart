import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../utils/constants.dart';

/// All calls to the PHP backend live here.
class ApiService {
  static Future<Map<String, dynamic>> _post(String file, Map<String, dynamic> body) async {
    try {
      final res = await http
          .post(Uri.parse('$baseUrl/$file'),
              headers: {'Content-Type': 'application/json'}, body: jsonEncode(body))
          .timeout(const Duration(seconds: 15));
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (e) {
      return {'success': false, 'message': 'Cannot reach the server. Check baseUrl and XAMPP.'};
    }
  }

  static Future<Map<String, dynamic>> _get(String file, [Map<String, String>? query]) async {
    try {
      final uri = Uri.parse('$baseUrl/$file').replace(queryParameters: query);
      final res = await http.get(uri).timeout(const Duration(seconds: 15));
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (e) {
      return {'success': false, 'message': 'Cannot reach the server. Check baseUrl and XAMPP.'};
    }
  }

  static Future<Map<String, dynamic>> login(String username, String password) =>
      _post('login.php', {'username': username, 'password': password});

  static Future<Map<String, dynamic>> signup(
          String username, String email, String password, String role) =>
      _post('signup.php',
          {'username': username, 'email': email, 'password': password, 'role': role});

  static Future<Map<String, dynamic>> requestPasswordReset(String email) =>
      _post('request_password_reset.php', {'email': email});

  static Future<Map<String, dynamic>> getProducts() => _get('products.php');

  static Future<Map<String, dynamic>> addProduct({
    required int adminId,
    required String name,
    required String category,
    required String price,
    required String description,
    XFile? image,
  }) async {
    try {
      final req = http.MultipartRequest('POST', Uri.parse('$baseUrl/add_product.php'));
      req.fields['admin_id'] = adminId.toString();
      req.fields['name'] = name;
      req.fields['category'] = category;
      req.fields['price'] = price;
      req.fields['description'] = description;
      if (image != null) {
        final bytes = await image.readAsBytes();
        req.files.add(http.MultipartFile.fromBytes('image', bytes, filename: image.name));
      }
      final streamed = await req.send().timeout(const Duration(seconds: 30));
      final res = await http.Response.fromStream(streamed);
      return jsonDecode(res.body) as Map<String, dynamic>;
    } catch (e) {
      return {'success': false, 'message': 'Cannot reach the server.'};
    }
  }

  static Future<Map<String, dynamic>> deleteProduct(int adminId, int productId) =>
      _post('delete_product.php', {'admin_id': adminId, 'product_id': productId});

  static Future<Map<String, dynamic>> placeOrder(int userId, List<Map<String, int>> items) =>
      _post('place_order.php', {'user_id': userId, 'items': items});

  static Future<Map<String, dynamic>> getOrders(int userId, {bool admin = false}) =>
      _get('orders.php', {'user_id': userId.toString(), if (admin) 'admin': '1'});

  static Future<Map<String, dynamic>> updateOrder(int userId, int orderId, String status) =>
      _post('update_order.php', {'user_id': userId, 'order_id': orderId, 'status': status});

  static Future<Map<String, dynamic>> getStats(int adminId) =>
      _get('stats.php', {'admin_id': adminId.toString()});

  static Future<Map<String, dynamic>> getUsers(int adminId) =>
      _get('users.php', {'admin_id': adminId.toString()});
}
