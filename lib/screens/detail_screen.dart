import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';
import '../services/cart_service.dart';
import 'package:provider/provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  static const String _cartKey = 'cart_product_ids';
  bool _inCart = false;

  @override
  void initState() {
    super.initState();
    _checkInCart();
  }

  Future<void> _checkInCart() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_cartKey) ?? [];
    setState(() {
      _inCart = ids.contains(widget.product.id.toString());
    });
  }

  Future<void> _toggleCart() async {
    final prefs = await SharedPreferences.getInstance();
    final ids = prefs.getStringList(_cartKey) ?? [];
    final idStr = widget.product.id.toString();
    final wasInCart = ids.contains(idStr);

    if (wasInCart) {
      ids.remove(idStr);
      await prefs.setStringList(_cartKey, ids);
      setState(() => _inCart = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Produk dihapus dari keranjang')));
    } else {
      ids.add(idStr);
      await prefs.setStringList(_cartKey, ids);
      setState(() => _inCart = true);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Produk ditambahkan ke keranjang')));
    }

    final cart = context.read<CartService>();
    if (_inCart) {
      cart.add(widget.product);
    } else {
      cart.remove(widget.product);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Produk'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Center(
              child: Image.network(
                widget.product.image,
                height: 300,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(Icons.broken_image, size: 200);
                },
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.product.title,
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color),
            ),
            const SizedBox(height: 8),
            Text(
              '\$${widget.product.price.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 18, color: Colors.black87),
            ),
            const SizedBox(height: 20),
            const Text(
              'Description',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            Text(
              widget.product.description,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: Icon(_inCart ? Icons.remove_shopping_cart : Icons.add_shopping_cart),
                label: Text(_inCart ? 'Remove from Cart' : 'Add to Cart'),
                onPressed: _toggleCart,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _inCart ? Colors.red : Colors.blue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}