import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../widgets/kit_card.dart';

class CatalogScreen extends StatelessWidget {
  final Function(Map<String, dynamic>) onAddToCart;

  const CatalogScreen({Key? key, required this.onAddToCart}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('kits').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return const Center(
            child: Text(
              'No hay kits disponibles.\nContacta al administrador.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        final kits = snapshot.data!.docs;

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Kits Disponibles',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            ...kits.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return KitCard(
                kitId: doc.id,
                kitData: data,
                onAddToCart: onAddToCart,
              );
            }).toList(),
          ],
        );
      },
    );
  }
}