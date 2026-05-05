import 'package:flutter/material.dart';
import '../widgets/bottom_nav_bar.dart';

class TrackingScreen extends StatelessWidget {
  const TrackingScreen({super.key});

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
        title: const Text(
          'Suivi et Livraison',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Order reference
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8)
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Suivi de Commande',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const Text(
                    'Commande #KT12345',
                    style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                        color: Colors.black87),
                  ),
                  const SizedBox(height: 24),

                  // Steps
                  _step(
                    icon: Icons.check_circle,
                    color: Colors.green,
                    title: 'Commande Validée',
                    subtitle: 'Commande Validée',
                    isDone: true,
                    showLine: true,
                  ),
                  _step(
                    icon: Icons.local_shipping,
                    color: const Color(0xFFE86A10),
                    title: 'En cours de préparation',
                    subtitle: 'En course touts de préparation',
                    isDone: false,
                    showLine: true,
                    isActive: true,
                  ),
                  _step(
                    icon: Icons.directions_bike,
                    color: const Color(0xFF2196F3),
                    title: 'En livraison',
                    subtitle: '(Livraison estimée : 16h30)',
                    isDone: false,
                    showLine: true,
                  ),
                  _step(
                    icon: Icons.check_circle_outline,
                    color: Colors.grey,
                    title: 'Livrée',
                    subtitle: '',
                    isDone: false,
                    showLine: false,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Delivery info
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 8)
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Adresse de livraison:',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'SICAP Liberté 6, Villa 12, Dakar',
                    style: TextStyle(color: Colors.black87),
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('Articles:',
                          style: TextStyle(color: Colors.grey)),
                      Text('3',
                          style:
                              TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: const [
                      Text('Total:',
                          style: TextStyle(color: Colors.grey)),
                      Text('78 500 FCFA',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Contact button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  elevation: 0,
                ),
                child: const Text(
                  'Contacter le Livreur',
                  style: TextStyle(
                      fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: 3,
        onTap: (_) {},
      ),
    );
  }

  Widget _step({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    required bool isDone,
    required bool showLine,
    bool isActive = false,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Icon + line
          Column(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              if (showLine)
                Container(
                  width: 2,
                  height: 36,
                  color: Colors.grey.shade200,
                ),
            ],
          ),
          const SizedBox(width: 12),
          // Text
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isActive ? color : Colors.black87,
                    ),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 12),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}