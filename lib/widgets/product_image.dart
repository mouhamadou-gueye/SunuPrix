import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/product.dart';

class ProductImage extends StatelessWidget {
  final Product product;
  final BoxFit fit;

  const ProductImage({
    super.key,
    required this.product,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    if (product.isBase64Image) {
      try {
        return Image.memory(
          base64Decode(product.imagePath),
          fit: fit,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.image, color: Colors.grey),
        );
      } catch (_) {
        return const Icon(Icons.image, color: Colors.grey);
      }
    } else {
      return Image.asset(
        product.imagePath,
        fit: fit,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.image, color: Colors.grey),
      );
    }
  }
}