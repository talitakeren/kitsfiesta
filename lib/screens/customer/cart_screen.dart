import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CartScreen extends StatefulWidget {
  final List<Map<String, dynamic>> carrito;
  final VoidCallback onUpdateCart;

  const CartScreen({
    Key? key,
    required this.carrito,
    required this.onUpdateCart,
  }) : super(key: key);

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  String _metodoEntrega = 'envio';
  DateTime? _fechaEntrega;

  @override
  Widget build(BuildContext context) {
    final total = widget.carrito.fold(0.0, (sum, item) => sum + item['total']);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Mi Carrito',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // Items del carrito
        if (widget.carrito.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'Carrito vacío',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            ),
          )
        else
          ...widget.carrito.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                title: Text(item['nombre']),
                subtitle: Text(
                  '${item['invitados']} invitados\nExtras: ${item['extras'].length}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'S/ ${item['total'].toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () {
                        setState(() {
                          widget.carrito.removeAt(index);
                        });
                        widget.onUpdateCart();
                      },
                    ),
                  ],
                ),
              ),
            );
          }).toList(),

        if (widget.carrito.isNotEmpty) ...[
          const SizedBox(height: 16),

          // Método de entrega
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Método de entrega:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  RadioListTile(
                    title: const Text('Envío a domicilio'),
                    value: 'envio',
                    groupValue: _metodoEntrega,
                    onChanged: (value) => setState(() => _metodoEntrega = value!),
                  ),
                  RadioListTile(
                    title: const Text('Recojo en tienda'),
                    value: 'recojo',
                    groupValue: _metodoEntrega,
                    onChanged: (value) => setState(() => _metodoEntrega = value!),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () async {
                      final fecha = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().add(const Duration(days: 1)),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 30)),
                      );
                      if (fecha != null) {
                        setState(() => _fechaEntrega = fecha);
                      }
                    },
                    child: Text(
                      _fechaEntrega == null
                          ? 'Programar fecha de entrega'
                          : 'Fecha: ${_fechaEntrega!.day}/${_fechaEntrega!.month}/${_fechaEntrega!.year}',
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Total
          Card(
            color: Colors.green.shade50,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total:',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'S/ ${total.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Botón finalizar compra
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.all(16),
            ),
            onPressed: () async {
              try {
                await FirebaseFirestore.instance.collection('pedidos').add({
                  'items': widget.carrito,
                  'total': total,
                  'metodoEntrega': _metodoEntrega,
                  'fechaEntrega': _fechaEntrega,
                  'fecha': FieldValue.serverTimestamp(),
                });

                widget.carrito.clear();
                widget.onUpdateCart();

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('¡Pedido realizado con éxito!'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              }
            },
            child: const Text(
              'Finalizar compra',
              style: TextStyle(fontSize: 18),
            ),
          ),
        ],
      ],
    );
  }
}