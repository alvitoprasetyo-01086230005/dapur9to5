import 'package:flutter/material.dart';
import '../../models/menu_item.dart';

class MenuCard extends StatelessWidget {
  final MenuItem item;
  final VoidCallback onOrder;

  const MenuCard({super.key, required this.item, required this.onOrder});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(backgroundColor: Colors.grey),
        title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.description),
            if (item.allergenInfo != null)
              Text("Alergen: ${item.allergenInfo!}", style: const TextStyle(color: Colors.red)),
            Text("Rp ${item.price.toStringAsFixed(0)}"),
          ],
        ),
        trailing: ElevatedButton(
          onPressed: onOrder,
          child: const Text("Pesan"),
        ),
      ),
    );
  }
}
