import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminKitsScreen extends StatelessWidget {
  const AdminKitsScreen({Key? key}) : super(key: key);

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
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Gestión de Kits',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Nuevo Kit'),
                  onPressed: () => _showKitDialog(context),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (kits.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'No hay kits creados.\nCrea el primero.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ),
              )
            else
              ...kits.map((doc) {
                final data = doc.data() as Map<String, dynamic>;
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: ListTile(
                    title: Text(data['nombre'] ?? 'Sin nombre'),
                    subtitle: Text(
                      'S/ ${data['precio']}\n${data['descripcion'] ?? ''}',
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _showKitDialog(
                            context,
                            docId: doc.id,
                            data: data,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteKit(context, doc.id),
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

  void _showKitDialog(BuildContext context, {String? docId, Map<String, dynamic>? data}) {
    final nombreController = TextEditingController(text: data?['nombre']);
    final precioController = TextEditingController(
      text: data?['precio']?.toString(),
    );
    final descController = TextEditingController(text: data?['descripcion']);
    final stockController = TextEditingController(
      text: data?['stock']?.toString() ?? '50',
    );

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(docId == null ? 'Crear Kit' : 'Editar Kit'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nombreController,
                decoration: const InputDecoration(labelText: 'Nombre del kit'),
              ),
              TextField(
                controller: precioController,
                decoration: const InputDecoration(labelText: 'Precio (S/)'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: descController,
                decoration: const InputDecoration(labelText: 'Descripción'),
                maxLines: 2,
              ),
              TextField(
                controller: stockController,
                decoration: const InputDecoration(labelText: 'Stock inicial'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              final kitData = {
                'nombre': nombreController.text,
                'precio': double.tryParse(precioController.text) ?? 0,
                'descripcion': descController.text,
                'stock': int.tryParse(stockController.text) ?? 50,
              };

              if (docId == null) {
                FirebaseFirestore.instance.collection('kits').add(kitData);
              } else {
                FirebaseFirestore.instance
                    .collection('kits')
                    .doc(docId)
                    .update(kitData);
              }
              Navigator.pop(context);
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  void _deleteKit(BuildContext context, String docId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar Kit'),
        content: const Text('¿Estás seguro de eliminar este kit?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              FirebaseFirestore.instance.collection('kits').doc(docId).delete();
              Navigator.pop(context);
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}