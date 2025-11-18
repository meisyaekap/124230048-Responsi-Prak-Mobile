import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import 'detail_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static const String _cartKey = 'cart_product_ids';
  List<Product> _products = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadCart();
  }

  Future<void> _loadCart() async {
    setState(() => _loading = true);
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_cartKey) ?? [];

    final productService = context.read<ProductService>();
    final List<Product> items = [];
    for (final idStr in ids) {
      final id = int.tryParse(idStr);
      if (id == null) continue;
      final p = await productService.fetchProduct(id);
      if (p != null) items.add(p);
    }

    setState(() {
      _products = items;
      _loading = false;
    });
  }

  Future<void> _removeFromCart(int id) async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_cartKey) ?? [];
    ids.remove(id.toString());
    await prefs.setStringList(_cartKey, ids);
    await _loadCart();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Cart'),
        automaticallyImplyLeading: false,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _products.isEmpty
              ? const Center(child: Text('Keranjang kosong'))
              : Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView.builder(
                          itemCount: _products.length,
                          itemBuilder: (context, index) {
                            final p = _products[index];
                            return Card(
                              child: ListTile(
                                  leading: Image.network(p.image, width: 56, height: 56, fit: BoxFit.contain),
                                  title: Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.black87)),
                                  subtitle: Text('\$${p.price.toStringAsFixed(2)}', style: const TextStyle(color: Colors.black54)),
                                onTap: () async {
                                  await Navigator.of(context).push(MaterialPageRoute(builder: (_) => ProductDetailScreen(product: p)));
                                  await _loadCart();
                                },
                                trailing: IconButton(
                                  icon: const Icon(Icons.delete_outline),
                                  onPressed: () => _removeFromCart(p.id),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}