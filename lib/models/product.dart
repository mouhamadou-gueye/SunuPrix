class Product {
  final String id;
  final String name;
  final String description;
  final String specifications;
  final String origine;
  final double price;
  final String imagePath;
  final String unit;
  final bool inStock;
  int quantity;
  final bool isBase64Image;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.specifications,
    required this.origine,
    required this.price,
    required this.imagePath,
    required this.unit,
    this.inStock = true,
    this.quantity = 1,
    this.isBase64Image = false,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final image = json['image'] ?? 'riz.png';
    final isBase64 = image.length > 100;
    return Product(
      id: json['id'].toString(),
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      specifications: json['specifications'] ?? '',
      origine: json['origine'] ?? '',
      price: double.parse(json['price'].toString()),
      imagePath: isBase64 ? image : 'images/$image',
      unit: json['unit'] ?? '1kg',
      inStock: json['in_stock'] == 1 || json['in_stock'] == true,
      isBase64Image: isBase64,
    );
  }
}

class CartItem {
  final Product product;
  int qty;
  CartItem({required this.product, this.qty = 1});
}

List<CartItem> cart = [];

void addToCart(Product product) {
  final existing = cart.where((c) => c.product.id == product.id);
  if (existing.isNotEmpty) {
    existing.first.qty++;
  } else {
    cart.add(CartItem(product: product));
  }
}

double get cartTotal =>
    cart.fold(0, (sum, item) => sum + item.product.price * item.qty);