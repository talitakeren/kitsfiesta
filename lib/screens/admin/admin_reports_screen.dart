import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('pedidos')
          .orderBy('fecha', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final pedidos = snapshot.hasData ? snapshot.data!.docs : [];
        final totalVentas = pedidos.fold(
          0.0,
          (sum, doc) => sum + ((doc.data() as Map)['total'] ?? 0),
        );

        // Calcular ventas por kit
        final Map<String, Map<String, dynamic>> ventasPorKit = {};
        for (var pedido in pedidos) {
          final items = (pedido.data() as Map)['items'] as List;
          for (var item in items) {
            final kitNombre = item['nombre'];
            if (!ventasPorKit.containsKey(kitNombre)) {
              ventasPorKit[kitNombre] = {'cantidad': 0, 'total': 0.0};
            }
            ventasPorKit[kitNombre]!['cantidad'] += 1;
            ventasPorKit[kitNombre]!['total'] += item['total'];
          }
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Reportes de Ventas',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // Resumen general
            Card(
              color: Colors.blue.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text(
                      'Total de ventas',
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'S/ ${totalVentas.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${pedidos.length} pedidos totales',
                      style: const TextStyle(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Ventas por kit
            if (ventasPorKit.isNotEmpty) ...[
              const Text(
                'Ventas por Kit:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              ...ventasPorKit.entries.map((entry) {
                return Card(
                  child: ListTile(
                    title: Text(entry.key),
                    subtitle: Text('${entry.value['cantidad']} vendidos'),
                    trailing: Text(
                      'S/ ${entry.value['total'].toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                );
              }).toList(),
              const SizedBox(height: 16),
            ],

            // Últimos pedidos
            const Text(
              'Últimos pedidos:',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (pedidos.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'No hay pedidos registrados',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ),
              )
            else
              ...pedidos.take(15).map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final items = data['items'] as List;
                final fecha = data['fecha'] as Timestamp?;

                return Card(
                  child: ExpansionTile(
                    title: Text('Pedido ${doc.id.substring(0, 8)}...'),
                    subtitle: Text(
                      '${items.length} items - ${data['metodoEntrega']}\n'
                      '${fecha != null ? _formatDate(fecha.toDate()) : 'Sin fecha'}',
                    ),
                    trailing: Text(
                      'S/ ${data['total'].toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Detalles:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            ...items.map((item) => Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                '• ${item['nombre']} - ${item['invitados']} invitados',
                              ),
                            )).toList(),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
          ],
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}