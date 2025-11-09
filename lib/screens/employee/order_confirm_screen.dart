// lib/screens/employee/order_confirm_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/menu_item.dart';
import '../../models/order.dart';
import '../../services/auth_service.dart';
import '../../services/api_service.dart';
import '../../services/notification_service.dart';
import '../../utils/constants.dart';

class OrderConfirmScreen extends StatelessWidget {
  final MenuItem item;

  const OrderConfirmScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Konfirmasi Pesanan",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // === DETAIL MENU ===
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.description,
                      style: GoogleFonts.poppins(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Rp ${formatRupiah(item.price)}",
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                    if (item.allergenInfo != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        "Alergen: ${item.allergenInfo}",
                        style: GoogleFonts.poppins(
                          color: Colors.red[700],
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // === TOMBOL KONFIRMASI ===
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 3,
                ),
                onPressed: () => _placeOrder(context),
                child: Text(
                  "Konfirmasi & Pesan",
                  style: GoogleFonts.poppins(fontSize: 16, color: Colors.white, fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Format Rupiah (Rp 15.000)
  String formatRupiah(double value) {
    final formatted = value.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return formatted;
  }

  // === PROSES PESAN ===
  Future<void> _placeOrder(BuildContext context) async {
    // Cek login dari AuthService (SharedPreferences)
    final userId = await AuthService.currentUserId;
    final userName = await AuthService.currentUserName;

    if (userId == null) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Silakan login terlebih dahulu"),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Tampilkan loading
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(width: 16),
            Text("Mengirim pesanan..."),
          ],
        ),
        duration: Duration(seconds: 10),
      ),
    );

    try {
      // Buat objek Order
      final order = Order(
        id: '',
        userId: userId,
        userName: userName ?? 'User',
        items: [item],
        orderTime: DateTime.now(),
      );

      // Kirim ke REST API
      await ApiService().placeOrder(order);

      // Notifikasi lokal
      await NotificationService.showOrderReadyNotification();

      if (!context.mounted) return;

      // Tutup snackbar loading
      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      // Kembali ke halaman utama
      Navigator.popUntil(context, (route) => route.isFirst);

      // Tampilkan sukses
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Pesanan berhasil! Siap diambil dalam 15 menit."),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      // Tutup loading
      ScaffoldMessenger.of(context).hideCurrentSnackBar();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Gagal: $e"),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    }
  }
}