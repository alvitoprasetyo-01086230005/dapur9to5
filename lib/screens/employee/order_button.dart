// lib/screens/employee/order_button.dart
import 'package:flutter/material.dart';
import '../../models/menu_item.dart';
import '../../models/order.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../services/notification_service.dart';

class OrderButton extends StatelessWidget {
  final MenuItem item;

  const OrderButton({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 50,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2E7D32),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: () => _placeOrder(context),
        child: const Text(
          "Pesan Sekarang",
          style: TextStyle(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Future<void> _placeOrder(BuildContext context) async {
    // Ambil user ID dari AuthService (SharedPreferences)
    final userId = await AuthService.currentUserId;
    final userName = await AuthService.currentUserName;

    if (userId == null) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Login dulu!")),
      );
      return;
    }

    try {
      final order = Order(
        id: '',
        userId: userId,
        userName: userName ?? 'User',
        items: [item],
        orderTime: DateTime.now(),
      );

      // Gunakan ApiService (REST API) — bukan Firestore
      await ApiService().placeOrder(order);

      // Notifikasi lokal
      await NotificationService.showOrderReadyNotification();

      if (!context.mounted) return;

      // Kembali ke halaman utama
      Navigator.popUntil(context, (route) => route.isFirst);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Pesanan berhasil! Siap diambil dalam 15 menit."),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal: $e"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}