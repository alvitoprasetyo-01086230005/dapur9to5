// test/widget_test.dart
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dapur95/main.dart'; // PERBAIKI: nama folder 'dapur95'

void main() {
  testWidgets('Splash Screen Test - Logo & Text', (WidgetTester tester) async {
    // Build app dan trigger frame
    await tester.pumpWidget(const MyApp()); // GUNAKAN Dapur95App

    // Tunggu splash screen muncul
    await tester.pump();

    // Verifikasi logo muncul
    expect(find.byType(Image), findsOneWidget);

    // Verifikasi teks "Dapur 95" muncul
    expect(find.text('Dapur 95'), findsOneWidget);

    // Verifikasi teks "to" muncul
    expect(find.text('to'), findsOneWidget);

    // Verifikasi credit tim
    expect(find.textContaining('Adriel Maurrice'), findsOneWidget);
    expect(find.textContaining('Alvito'), findsOneWidget);
    expect(find.textContaining('Felicitta'), findsOneWidget);
    expect(find.textContaining('Novan'), findsOneWidget);

    // Tunggu 3 detik (simulasi splash)
    await tester.pump(const Duration(seconds: 3));

    // Pastikan navigasi ke LoginScreen (asumsi)
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('Counter Test - Ganti ke Test Nyata', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Contoh: Cek tombol pesan muncul setelah login
    // (Anda bisa tambahkan test login otomatis jika perlu)
  });
}