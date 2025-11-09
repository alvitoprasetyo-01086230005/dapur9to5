// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/menu_item.dart';
import '../models/order.dart';

class ApiService {
  // Singleton
  ApiService._();
  static final ApiService _instance = ApiService._();
  factory ApiService() => _instance;

  static const String baseUrl = 'https://api.dapur95.com';  // Ganti dengan URL backend kamu
  static Future<String?> get _token async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<Map<String, String>> _headers() async {
    final token = await _token;
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // === MENU ===
  Future<void> addMenu(MenuItem menu) async {
    final response = await http.post(
      Uri.parse('$baseUrl/menus'),
      headers: await _headers(),
      body: jsonEncode(menu.toMap()),
    );
    if (response.statusCode != 201) throw Exception('Gagal tambah menu');
  }

  Future<void> updateMenu(String id, MenuItem menu) async {
    final response = await http.put(
      Uri.parse('$baseUrl/menus/$id'),
      headers: await _headers(),
      body: jsonEncode(menu.toMap()),
    );
    if (response.statusCode != 200) throw Exception('Gagal update menu');
  }

  Future<void> deleteMenu(String id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/menus/$id'),
      headers: await _headers(),
    );
    if (response.statusCode != 200) throw Exception('Gagal hapus menu');
  }

  Future<List<MenuItem>> getTodayMenu() async {
    final response = await http.get(
      Uri.parse('$baseUrl/menus/today'),
      headers: await _headers(),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((map) => MenuItem.fromMap(map, map['id'])).toList();
    } else {
      throw Exception('Gagal ambil menu');
    }
  }

  // === ORDER ===
  Future<void> placeOrder(Order order) async {
    final response = await http.post(
      Uri.parse('$baseUrl/orders'),
      headers: await _headers(),
      body: jsonEncode(order.toMap()),
    );
    if (response.statusCode != 201) throw Exception('Gagal pesan');
  }

  Future<List<Order>> getUserOrders(String userId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/orders/user/$userId'),
      headers: await _headers(),
    );
    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((map) => Order.fromMap(map, map['id'])).toList();
    } else {
      throw Exception('Gagal ambil orders');
    }
  }

  // === REPORT ===
  Future<Map<String, int>> getReport(DateTime start, DateTime end) async {
    final response = await http.get(
      Uri.parse('$baseUrl/reports?start=${start.toIso8601String()}&end=${end.toIso8601String()}'),
      headers: await _headers(),
    );
    if (response.statusCode == 200) {
      return Map<String, int>.from(jsonDecode(response.body));
    } else {
      throw Exception('Gagal ambil report');
    }
  }
}