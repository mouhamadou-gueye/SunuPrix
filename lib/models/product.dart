class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final String imagePath;
  final String unit;
  final bool inStock;
  int quantity;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.imagePath,
    required this.unit,
    this.inStock = true,
    this.quantity = 1,
  });
}

// Données fictives des produits
final List<Product> sampleProducts = [
  Product(
    id: '1',
    name: 'Royal Umbrella Riz Parfumé - Sac 50kg',
    description:
        'Riz de qualité supérieure, récolté et transformé en Sénégal, grain long.',
    price: 24000,
    imagePath: 'images/riz.png',
    unit: '50kg',
  ),
  Product(
    id: '2',
    name: 'Jaara Huile Végétale Raffinée 5L',
    description: 'Huile végétale raffinée de qualité supérieure, produit du Sénégal.',
    price: 7750,
    imagePath: 'images/huile.png',
    unit: '5L',
  ),
  Product(
    id: '3',
    name: 'CSS Souki Sucre Blanc 1kg',
    description: 'Sucre blanc de qualité, produit par la Compagnie Sucrière Sénégalaise.',
    price: 12000,
    imagePath: 'images/sucre.png',
    unit: '1kg',
  ),
];

// Panier global simple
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