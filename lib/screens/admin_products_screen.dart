import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';
import '../widgets/product_image.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  List<Product> _products = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      final products = await ApiService.getProducts();
      setState(() {
        _products = products;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteProduct(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer'),
        content: const Text('Voulez-vous vraiment supprimer ce produit ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Supprimer',
                  style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      await ApiService.deleteProduct(id, AuthService.token!);
      _loadProducts();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Produit supprimé !'),
        backgroundColor: Colors.red,
      ));
    }
  }

  void _showProductForm({Product? product}) {
    final nameController = TextEditingController(text: product?.name ?? '');
    final priceController =
        TextEditingController(text: product?.price.toString() ?? '');
    final descController =
        TextEditingController(text: product?.description ?? '');
    final specController =
        TextEditingController(text: product?.specifications ?? '');
    final origineController =
        TextEditingController(text: product?.origine ?? '');
    final unitController = TextEditingController(text: product?.unit ?? '');
    String? imageBase64;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product == null
                      ? 'Ajouter un produit'
                      : 'Modifier le produit',
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),

                // Photo
                GestureDetector(
                  onTap: () async {
                    final picker = ImagePicker();
                    final picked = await picker.pickImage(
                        source: ImageSource.gallery, imageQuality: 60);
                    if (picked != null) {
                      final bytes = await picked.readAsBytes();
                      setModalState(() {
                        imageBase64 = base64Encode(bytes);
                      });
                    }
                  },
                  child: Container(
                    width: double.infinity,
                    height: 150,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F5F5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                          color: const Color(0xFFE86A10), width: 1.5),
                    ),
                    child: imageBase64 != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.memory(
                              base64Decode(imageBase64!),
                              fit: BoxFit.cover,
                            ),
                          )
                        : product != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: ProductImage(
                                    product: product, fit: BoxFit.contain),
                              )
                            : const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add_photo_alternate_outlined,
                                      size: 40, color: Color(0xFFE86A10)),
                                  SizedBox(height: 8),
                                  Text('Appuyer pour ajouter une photo',
                                      style: TextStyle(
                                          color: Colors.grey, fontSize: 13)),
                                ],
                              ),
                  ),
                ),

                const SizedBox(height: 12),
                TextField(
                  controller: nameController,
                  decoration: _inputDecoration('Nom du produit'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceController,
                  decoration: _inputDecoration('Prix (FCFA)'),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: unitController,
                  decoration: _inputDecoration('Unité (ex: 50kg, 5L)'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  decoration: _inputDecoration('Description'),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: specController,
                  decoration:
                      _inputDecoration('Spécifications (poids, conservation...)'),
                  maxLines: 2,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: origineController,
                  decoration:
                      _inputDecoration('Origine (pays, fabricant...)'),
                ),
                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      if (nameController.text.isEmpty ||
                          priceController.text.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content:
                                  Text('Veuillez remplir nom et prix')),
                        );
                        return;
                      }
                      Navigator.pop(context);
                      setState(() => _isLoading = true);
                      if (product == null) {
                        await ApiService.addProduct(
                          name: nameController.text,
                          price:
                              double.tryParse(priceController.text) ?? 0,
                          description: descController.text,
                          specifications: specController.text,
                          origine: origineController.text,
                          unit: unitController.text,
                          categoryId: 1,
                          token: AuthService.token!,
                          imageBase64: imageBase64,
                        );
                      } else {
                        await ApiService.updateProduct(
                          id: product.id,
                          name: nameController.text,
                          price:
                              double.tryParse(priceController.text) ?? 0,
                          description: descController.text,
                          specifications: specController.text,
                          origine: origineController.text,
                          unit: unitController.text,
                          token: AuthService.token!,
                          imageBase64: imageBase64,
                        );
                      }
                      await _loadProducts();
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                        content: Text(product == null
                            ? 'Produit ajouté !'
                            : 'Produit modifié !'),
                        backgroundColor: const Color(0xFFE86A10),
                      ));
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFE86A10),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Text(
                        product == null ? 'Ajouter' : 'Enregistrer',
                        style:
                            const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    return InputDecoration(
      labelText: label,
      border:
          OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE86A10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('Gérer les Produits',
            style: TextStyle(
                color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProductForm(),
        backgroundColor: const Color(0xFFE86A10),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _isLoading
          ? const Center(
              child:
                  CircularProgressIndicator(color: Color(0xFFE86A10)))
          : _products.isEmpty
              ? const Center(
                  child: Text('Aucun produit',
                      style: TextStyle(color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _products.length,
                  itemBuilder: (context, index) {
                    final product = _products[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 6)
                        ],
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F5F5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ProductImage(product: product),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(product.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis),
                                Text('${product.price.toInt()} FCFA',
                                    style: const TextStyle(
                                        color: Color(0xFFE86A10),
                                        fontWeight: FontWeight.bold)),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit,
                                color: Colors.blue, size: 20),
                            onPressed: () =>
                                _showProductForm(product: product),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete,
                                color: Colors.red, size: 20),
                            onPressed: () => _deleteProduct(product.id),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}