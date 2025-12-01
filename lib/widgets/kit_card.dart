import 'package:flutter/material.dart';

class KitCard extends StatefulWidget {
  final String kitId;
  final Map<String, dynamic> kitData;
  final Function(Map<String, dynamic>) onAddToCart;

  const KitCard({
    Key? key,
    required this.kitId,
    required this.kitData,
    required this.onAddToCart,
  }) : super(key: key);

  @override
  State<KitCard> createState() => _KitCardState();
}

class _KitCardState extends State<KitCard> {
  int _invitados = 10;
  final List<Map<String, dynamic>> _extrasSeleccionados = [];

  @override
  Widget build(BuildContext context) {
    final precioBase = (widget.kitData['precio'] ?? 0).toDouble();
    final precioPorInvitado = precioBase * (_invitados / 10);
    final precioExtras = _extrasSeleccionados.fold(
      0.0,
      (sum, extra) => sum + extra['precio'],
    );
    final total = precioPorInvitado + precioExtras;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: ExpansionTile(
        title: Text(
          widget.kitData['nombre'] ?? 'Kit',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(widget.kitData['descripcion'] ?? ''),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Ajustar por invitados (HU-C1)
                const Text(
                  'Número de invitados:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle),
                      onPressed: () {
                        if (_invitados > 5) {
                          setState(() => _invitados -= 5);
                        }
                      },
                    ),
                    Text(
                      '$_invitados',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add_circle),
                      onPressed: () => setState(() => _invitados += 5),
                    ),
                    const Spacer(),
                    Text(
                      'S/ ${precioPorInvitado.toStringAsFixed(2)}',
                      style: const TextStyle(fontSize: 16, color: Colors.grey),
                    ),
                  ],
                ),
                const Divider(),

                // Extras (HU-C2)
                const Text(
                  'Extras disponibles:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                _buildExtra('Decoración adicional', 25.0),
                _buildExtra('Velas personalizadas', 15.0),
                _buildExtra('Mantel temático', 20.0),
                _buildExtra('Vasos y platos extra', 18.0),
                const Divider(),

                // Total actualizado
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'S/ ${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Botón añadir al carrito
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onAddToCart({
                        'kitId': widget.kitId,
                        'nombre': widget.kitData['nombre'],
                        'invitados': _invitados,
                        'extras': List.from(_extrasSeleccionados),
                        'total': total,
                      });
                    },
                    child: const Text('Añadir al carrito'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExtra(String nombre, double precio) {
    final isSelected = _extrasSeleccionados.any((e) => e['nombre'] == nombre);
    return CheckboxListTile(
      title: Text(nombre),
      subtitle: Text('S/ ${precio.toStringAsFixed(2)}'),
      value: isSelected,
      dense: true,
      onChanged: (value) {
        setState(() {
          if (value!) {
            _extrasSeleccionados.add({'nombre': nombre, 'precio': precio});
          } else {
            _extrasSeleccionados.removeWhere((e) => e['nombre'] == nombre);
          }
        });
      },
    );
  }
}