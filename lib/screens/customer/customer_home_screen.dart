import 'package:flutter/material.dart';
import 'catalog_screen.dart';
import 'cart_screen.dart';

class CustomerHomeScreen extends StatefulWidget {
  const CustomerHomeScreen({Key? key}) : super(key: key);

  @override
  State<CustomerHomeScreen> createState() => _CustomerHomeScreenState();
}

class _CustomerHomeScreenState extends State<CustomerHomeScreen> {
  int _selectedIndex = 0;
  final List<Map<String, dynamic>> _carrito = [];

  @override
  Widget build(BuildContext context) {
    final screens = [
      CatalogScreen(onAddToCart: _addToCart),
      CartScreen(
        carrito: _carrito,
        onUpdateCart: () => setState(() {}),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('KitsFiesta - Cliente'),
        backgroundColor: Colors.purple,
      ),
      body: screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Catálogo',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_cart),
            label: 'Carrito',
          ),
        ],
      ),
    );
  }

  void _addToCart(Map<String, dynamic> item) {
    setState(() {
      _carrito.add(item);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${item['nombre']} agregado al carrito')),
    );
  }
}