import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  final List<Map<String, dynamic>> _notifications = const [
    {
      'title': 'Commande validée !',
      'message': 'Votre commande #KT12345 a été validée.',
      'time': 'Il y a 2h',
      'icon': Icons.check_circle,
      'color': Colors.green,
      'read': false,
    },
    {
      'title': 'Promotion !',
      'message': 'Nouveau : -10% sur le riz Royal Umbrella cette semaine.',
      'time': 'Il y a 1 jour',
      'icon': Icons.local_offer,
      'color': Color(0xFFE86A10),
      'read': false,
    },
    {
      'title': 'Livraison en cours',
      'message': 'Votre commande est en cours de livraison.',
      'time': 'Il y a 2 jours',
      'icon': Icons.local_shipping,
      'color': Colors.blue,
      'read': true,
    },
    {
      'title': 'Bienvenue sur SunuPrix !',
      'message': 'Découvrez nos produits de qualité au meilleur prix.',
      'time': 'Il y a 3 jours',
      'icon': Icons.shopping_basket,
      'color': Color(0xFFE86A10),
      'read': true,
    },
  ];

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
        title: const Text('Notifications',
            style: TextStyle(
                color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _notifications.length,
        itemBuilder: (context, index) {
          final notif = _notifications[index];
          final isRead = notif['read'] as bool;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: isRead ? Colors.white : const Color(0xFFFFF8F3),
              borderRadius: BorderRadius.circular(12),
              border: isRead
                  ? null
                  : Border.all(
                      color: const Color(0xFFE86A10).withOpacity(0.3)),
              boxShadow: [
                BoxShadow(
                    color: Colors.black.withOpacity(0.05), blurRadius: 6)
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: (notif['color'] as Color).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(notif['icon'] as IconData,
                      color: notif['color'] as Color, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(notif['title'] as String,
                              style: TextStyle(
                                  fontWeight: isRead
                                      ? FontWeight.normal
                                      : FontWeight.bold,
                                  fontSize: 14)),
                          Text(notif['time'] as String,
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 11)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(notif['message'] as String,
                          style: const TextStyle(
                              color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                ),
                if (!isRead)
                  Container(
                    width: 8,
                    height: 8,
                    margin: const EdgeInsets.only(left: 8, top: 4),
                    decoration: const BoxDecoration(
                      color: Color(0xFFE86A10),
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}