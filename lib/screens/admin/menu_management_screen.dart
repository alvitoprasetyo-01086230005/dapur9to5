// lib/screens/admin/menu_management_screen.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../models/menu_item.dart';
import '../../services/api_service.dart';
import '../../utils/constants.dart';

class MenuManagementScreen extends StatefulWidget {
  const MenuManagementScreen({super.key});

  @override
  State<MenuManagementScreen> createState() => _MenuManagementScreenState();
}

class _MenuManagementScreenState extends State<MenuManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _allergenCtrl = TextEditingController();
  bool _isLoading = false;
  bool _isEditMode = false;
  String _editId = '';

  late Future<List<MenuItem>> _menuFuture;

  @override
  void initState() {
    super.initState();
    _refreshMenu();
  }

  void _refreshMenu() {
    setState(() {
      _menuFuture = ApiService().getTodayMenu();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Kelola Menu",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refreshMenu,
          ),
        ],
      ),
      body: Column(
        children: [
          // === FORM TAMBAH/EDIT ===
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Text(
                        _isEditMode ? "Edit Menu" : "Tambah Menu Baru",
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildTextField(_nameCtrl, "Nama Menu", validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
                      _buildTextField(_descCtrl, "Deskripsi", validator: (v) => v!.isEmpty ? "Wajib diisi" : null),
                      _buildTextField(
                        _priceCtrl,
                        "Harga (Rp)",
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.isEmpty) return "Wajib diisi";
                          if (double.tryParse(v) == null) return "Harga harus angka";
                          return null;
                        },
                      ),
                      _buildTextField(_allergenCtrl, "Alergen (opsional)"),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _isLoading ? null : _saveMenu,
                          child: _isLoading
                              ? const CircularProgressIndicator(color: Colors.white)
                              : Text(
                                  _isEditMode ? "Update Menu" : "Tambah Menu",
                                  style: GoogleFonts.poppins(fontSize: 16, color: Colors.white),
                                ),
                        ),
                      ),
                      if (_isEditMode)
                        TextButton(
                          onPressed: () {
                            setState(() {
                              _isEditMode = false;
                              _editId = '';
                              _formKey.currentState!.reset();
                              _nameCtrl.clear();
                              _descCtrl.clear();
                              _priceCtrl.clear();
                              _allergenCtrl.clear();
                            });
                          },
                          child: const Text("Batal Edit"),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // === DAFTAR MENU HARI INI ===
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "Menu Hari Ini",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async => _refreshMenu(),
              child: FutureBuilder<List<MenuItem>>(
                future: _menuFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }
                  final menus = snapshot.data ?? [];
                  if (menus.isEmpty) {
                    return const Center(child: Text("Belum ada menu hari ini"));
                  }
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: menus.length,
                    itemBuilder: (ctx, i) {
                      final menu = menus[i];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(12),
                          title: Text(
                            menu.name,
                            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(menu.description),
                              if (menu.allergenInfo != null)
                                Text("Alergen: ${menu.allergenInfo!}", style: const TextStyle(color: Colors.red)),
                              Text("Rp ${menu.price.toStringAsFixed(0)}"),
                            ],
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _editMenu(menu),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteMenu(menu.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {TextInputType? keyboardType, String? Function(String?)? validator}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.grey[50],
        ),
        validator: validator,
      ),
    );
  }

  Future<void> _saveMenu() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final menu = MenuItem(
      id: _isEditMode ? _editId : '',
      name: _nameCtrl.text,
      description: _descCtrl.text,
      price: double.parse(_priceCtrl.text),
      allergenInfo: _allergenCtrl.text.isEmpty ? null : _allergenCtrl.text,
      date: DateTime.now(),
    );

    try {
      if (_isEditMode) {
        await ApiService().updateMenu(_editId, menu);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Menu berhasil diupdate!")),
        );
      } else {
        await ApiService().addMenu(menu);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Menu berhasil ditambahkan!")),
        );
      }

      if (!mounted) return;
      _formKey.currentState!.reset();
      _nameCtrl.clear();
      _descCtrl.clear();
      _priceCtrl.clear();
      _allergenCtrl.clear();
      setState(() {
        _isEditMode = false;
        _editId = '';
      });
      _refreshMenu();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal: $e")),
      );
    }

    setState(() => _isLoading = false);
  }

  void _editMenu(MenuItem menu) {
    setState(() {
      _isEditMode = true;
      _editId = menu.id;
      _nameCtrl.text = menu.name;
      _descCtrl.text = menu.description;
      _priceCtrl.text = menu.price.toStringAsFixed(0);
      _allergenCtrl.text = menu.allergenInfo ?? '';
    });
  }

  Future<void> _deleteMenu(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Hapus Menu"),
        content: const Text("Yakin ingin menghapus menu ini?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("Batal")),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await ApiService().deleteMenu(id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Menu dihapus!")),
      );
      _refreshMenu();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal hapus: $e")),
      );
    }
  }
}