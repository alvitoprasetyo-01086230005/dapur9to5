import 'package:flutter/material.dart';
import '../../models/menu_item.dart';
import '../../services/api_service.dart';  // Ganti Firestore ke API
import '../../widgets/menu_card.dart';
import 'order_confirm_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key});

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  late Future<List<MenuItem>> _menuFuture;

  @override
  void initState() {
    super.initState();
    _menuFuture = ApiService().getTodayMenu();
  }

  void _refresh() {
    setState(() {
      _menuFuture = ApiService().getTodayMenu();
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async => _refresh(),
      child: FutureBuilder<List<MenuItem>>(
        future: _menuFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final menu = snapshot.data ?? [];
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: menu.length,
            itemBuilder: (ctx, i) => MenuCard(
              item: menu[i],
              onOrder: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => OrderConfirmScreen(item: menu[i]),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}