import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  static const String baseUrl = 'http://127.0.0.1:8000/api';

  static Future<List<Product>> getProducts() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/products'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      } else {
        throw Exception('Erreur chargement produits');
      }
    } catch (e) {
      throw Exception('Erreur connexion: $e');
    }
  }

  static Future<List<Map<String, dynamic>>> getCategories() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/categories'));
      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Erreur chargement catégories');
      }
    } catch (e) {
      throw Exception('Erreur connexion: $e');
    }
  }

  static Future<void> addProduct({
    required String name,
    required double price,
    required String description,
    required String specifications,
    required String origine,
    required String unit,
    required int categoryId,
    required String token,
    String? imageBase64,
  }) async {
    await http.post(
      Uri.parse('$baseUrl/products'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'name': name,
        'price': price,
        'description': description,
        'specifications': specifications,
        'origine': origine,
        'unit': unit,
        'category_id': categoryId,
        'image': imageBase64 ?? 'default.png',
        'in_stock': true,
      }),
    );
  }

  static Future<void> updateProduct({
    required String id,
    required String name,
    required double price,
    required String description,
    required String specifications,
    required String origine,
    required String unit,
    required String token,
    String? imageBase64,
  }) async {
    await http.put(
      Uri.parse('$baseUrl/products/$id'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: json.encode({
        'name': name,
        'price': price,
        'description': description,
        'specifications': specifications,
        'origine': origine,
        'unit': unit,
        if (imageBase64 != null) 'image': imageBase64,
      }),
    );
  }

  static Future<void> deleteProduct(String id, String token) async {
    await http.delete(
      Uri.parse('$baseUrl/products/$id'),
      headers: {'Authorization': 'Bearer $token'},
    );
  }
}