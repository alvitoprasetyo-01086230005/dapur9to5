// lib/models/order.dart
import 'menu_item.dart';

class Order {
  final String id;
  final String userId;
  final String userName;
  final List<MenuItem> items;
  final DateTime orderTime;
  final String status;

  Order({
    required this.id,
    required this.userId,
    required this.userName,
    required this.items,
    required this.orderTime,
    this.status = 'pending',
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'userName': userName,
      'items': items.map((i) => {
        'id': i.id,
        'name': i.name,
        'price': i.price,
      }).toList(),
      'orderTime': orderTime.toIso8601String(),
      'status': status,
    };
  }

  factory Order.fromMap(Map<String, dynamic> map, String id) {
    final itemsData = map['items'] as List<dynamic>? ?? [];
    final List<MenuItem> menuItems = itemsData.map((item) {
      return MenuItem(
        id: item['id'] ?? '',
        name: item['name'] ?? '',
        description: '',
        price: (item['price'] ?? 0).toDouble(),
        date: DateTime.now(),
      );
    }).toList();

    return Order(
      id: id,
      userId: map['userId'] ?? '',
      userName: map['userName'] ?? '',
      items: menuItems,
      orderTime: DateTime.parse(map['orderTime']),
      status: map['status'] ?? 'pending',
    );
  }
}