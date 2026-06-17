import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';
import '../widgets/bottom_nav_bar.dart';
import 'login_screen.dart';
import 'admin_products_screen.dart';
import 'orders_screen.dart';
import 'addresses_screen.dart';
import 'notifications_screen.dart';
import 'support_screen.dart';


class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _isEditing = false;
  bool _isLoading = false;
  String? _photoBase64;

  @override
void initState() {
  super.initState();
  _loadProfile();
}

Future<void> _loadProfile() async {
  await AuthService.fetchProfile();
  final user = AuthService.user;
  if (user != null) {
    setState(() {
      _nameController.text = user['name'] ?? '';
      _emailController.text = user['email'] ?? '';
      _phoneController.text = user['phone'] ?? '';
      _photoBase64 = user['photo'];
    });
  }
}

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
        source: ImageSource.gallery, imageQuality: 50);
    if (picked != null) {
      final bytes = await picked.readAsBytes();
      setState(() => _photoBase64 = base64Encode(bytes));
    }
  }

  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);
    final result = await AuthService.updateProfile(
      _nameController.text,
      _emailController.text,
      _phoneController.text,
      photo: _photoBase64,
    );
    setState(() {
      _isLoading = false;
      _isEditing = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(result['success']
          ? 'Profil mis à jour !'
          : 'Erreur de mise à jour'),
      backgroundColor: result['success'] ? Colors.green : Colors.red,
    ));
  }

  void _logout() {
    AuthService.logout();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService.user;
    final isAdmin = AuthService.isAdmin;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text('Mon Profil',
            style: TextStyle(
                color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () => setState(() => _isEditing = !_isEditing),
            child: Text(_isEditing ? 'Annuler' : 'Modifier',
                style: const TextStyle(color: Color(0xFFE86A10))),
          )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Avatar
            Container(
              color: Colors.white,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 30),
              child: Column(
                children: [
                  GestureDetector(
                    onTap: _pickImage,
                    child: Stack(
                      children: [
                        Container(
                          width: 90,
                          height: 90,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE86A10),
                            shape: BoxShape.circle,
                          ),
                          child: _photoBase64 != null
                              ? ClipOval(
                                  child: Image.memory(
                                    base64Decode(_photoBase64!),
                                    fit: BoxFit.cover,
                                    width: 90,
                                    height: 90,
                                  ),
                                )
                              : const Icon(Icons.person,
                                  size: 50, color: Colors.white),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: const Color(0xFFE86A10),
                              shape: BoxShape.circle,
                              border: Border.all(
                                  color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.camera_alt,
                                size: 14, color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(user?['name'] ?? 'Utilisateur',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(user?['email'] ?? '',
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 14)),
                  if (user?['phone'] != null &&
                      user!['phone'].toString().isNotEmpty)
                    Text(user['phone'],
                        style: const TextStyle(
                            color: Colors.grey, fontSize: 13)),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: isAdmin
                          ? const Color(0xFFE86A10)
                          : Colors.blue,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isAdmin ? 'ADMIN' : 'UTILISATEUR',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Formulaire modification
            if (_isEditing)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  children: [
                    _editField('Nom complet', _nameController,
                        Icons.person_outline),
                    const SizedBox(height: 12),
                    _editField(
                        'Email', _emailController, Icons.email_outlined),
                    const SizedBox(height: 12),
                    _editField('Téléphone', _phoneController,
                        Icons.phone_outlined),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _saveProfile,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE86A10),
                          foregroundColor: Colors.white,
                          padding:
                              const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        child: _isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : const Text('Enregistrer',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),

            const SizedBox(height: 16),

            // Section Admin
            if (isAdmin) ...[
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFF3E0),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE86A10)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(children: [
                      Icon(Icons.admin_panel_settings,
                          color: Color(0xFFE86A10)),
                      SizedBox(width: 8),
                      Text('Panneau Admin',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFE86A10),
                              fontSize: 15)),
                    ]),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) =>
                                  const AdminProductsScreen()),
                        ),
                        icon: const Icon(Icons.inventory_2_outlined),
                        label: const Text('Gérer les Produits'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE86A10),
                          foregroundColor: Colors.white,
                          padding:
                              const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                          elevation: 0,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Menu
            // Menu
            Container(
              color: Colors.white,
              child: Column(
                children: [
                  _menuItem(Icons.shopping_bag_outlined, 'Mes commandes',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const OrdersScreen()))),
                  _divider(),
                  _menuItem(Icons.location_on_outlined, 'Mes adresses',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const AddressesScreen()))),
                  _divider(),
                  _menuItem(Icons.notifications_outlined, 'Notifications',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const NotificationsScreen()))),
                  _divider(),
                  _menuItem(Icons.help_outline, 'Aide & Support',
                      onTap: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const SupportScreen()))),
                  _divider(),
                  _menuItem(Icons.logout, 'Déconnexion',
                      color: Colors.red, onTap: _logout),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 3,
        onTap: (index) {
          if (index != 3) Navigator.pop(context);
        },
      ),
    );
  }

  Widget _editField(String label, TextEditingController controller,
      IconData icon) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFFE86A10)),
        border:
            OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Color(0xFFE86A10)),
        ),
      ),
    );
  }

  Widget _menuItem(IconData icon, String label,
      {Color? color, VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: color ?? const Color(0xFFE86A10)),
      title: Text(label,
          style: TextStyle(
              color: color ?? Colors.black87,
              fontWeight: FontWeight.w500)),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap ?? () {},
    );
  }

  Widget _divider() => const Divider(height: 1, indent: 56);
}