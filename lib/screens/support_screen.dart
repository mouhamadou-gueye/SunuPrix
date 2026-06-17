import 'package:flutter/material.dart';

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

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
        title: const Text('Aide & Support',
            style: TextStyle(
                color: Colors.black, fontWeight: FontWeight.bold)),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFE86A10),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Column(
                children: [
                  Icon(Icons.support_agent, size: 50, color: Colors.white),
                  SizedBox(height: 8),
                  Text('Comment pouvons-nous vous aider ?',
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // FAQ
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Questions fréquentes',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            const SizedBox(height: 12),
            _faqItem('Comment passer une commande ?',
                'Ajoutez des produits au panier puis cliquez sur "Procéder à la Livraison".'),
            _faqItem('Quels sont les délais de livraison ?',
                'Les livraisons sont effectuées sous 24h dans la zone Dakar.'),
            _faqItem('Comment modifier ma commande ?',
                'Vous pouvez modifier votre panier avant de valider la commande.'),
            _faqItem('Comment contacter le support ?',
                'Appelez-nous au +221 77 000 00 00 ou écrivez à support@sunuprix.com'),

            const SizedBox(height: 20),

            // Contact
            const Align(
              alignment: Alignment.centerLeft,
              child: Text('Contactez-nous',
                  style: TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
            ),
            const SizedBox(height: 12),
            _contactItem(Icons.phone, 'Téléphone', '+221 77 000 00 00'),
            _contactItem(Icons.email, 'Email', 'support@sunuprix.com'),
            _contactItem(
                Icons.location_on, 'Adresse', 'Dakar, Sénégal'),
          ],
        ),
      ),
    );
  }

  Widget _faqItem(String question, String answer) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: ExpansionTile(
        title: Text(question,
            style: const TextStyle(
                fontWeight: FontWeight.w500, fontSize: 14)),
        children: [
          Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(answer,
                style:
                    const TextStyle(color: Colors.grey, fontSize: 13)),
          ),
        ],
      ),
    );
  }

  Widget _contactItem(IconData icon, String label, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3E0),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: const Color(0xFFE86A10), size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: Colors.grey, fontSize: 12)),
              Text(value,
                  style: const TextStyle(
                      fontWeight: FontWeight.w500, fontSize: 14)),
            ],
          ),
        ],
      ),
    );
  }
}