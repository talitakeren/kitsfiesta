import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminStockScreen extends StatelessWidget {
  const AdminStockScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('kits').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final kits = snapshot.hasData ? snapshot.data!.docs : [];

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Control de Stock',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            if (kits.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'No hay kits para mostrar stock',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ),
              )
            else
              ...kits.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final stock = data['stock'] ?? 0;
                final stockPercentage = (stock / 100).clamp(0.0, 1.0);
                final isLowStock = stock < 20;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  color: isLowStock ? Colors.red.shade50 : null,
                  child: ListTile(
                    title: Text(data['nombre'] ?? 'Sin nombre'),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: stockPercentage,
                          backgroundColor: Colors.grey.shade300,
                          color: isLowStock ? Colors.red : Colors.green,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Stock disponible: $stock unidades',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          stock < 20 ? '⚠️ BAJO' : '✓ OK',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: isLowStock ? Colors.red : Colors.green,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.edit),
                          onPressed: () => _updateStock(context, doc.id, stock),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
          ],
        );
      },
    );
  }

  void _updateStock(BuildContext context, String docId, int currentStock) {
    final stockController = TextEditingController(text: currentStock.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Actualizar Stock'),
        content: TextField(
          controller: stockController,
          decoration: const InputDecoration(
            labelText: 'Nuevo stock',
            suffixText: 'unidades',
          ),
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final newStock = int.tryParse(stockController.text) ?? currentStock;
              FirebaseFirestore.instance
                  .collection('kits')
                  .doc(docId)
                  .update({'stock': newStock});
              Navigator.pop(context);
            },
            child: const Text('Actualizar'),
          ),
        ],
      ),
    );
  }
}