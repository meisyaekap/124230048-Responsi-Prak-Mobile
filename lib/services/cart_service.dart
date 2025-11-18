import 'package:flutter/foundation.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});
}

class CartService extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  void add(Product product) {
    final existing = _items.where((i) => i.product.id == product.id).toList();
    if (existing.isNotEmpty) {
      existing.first.quantity++;
    } else {
      _items.add(CartItem(product: product));
    }
    notifyListeners();
  }

  void remove(Product product) {
    _items.removeWhere((i) => i.product.id == product.id);
    notifyListeners();
  }

  void changeQuantity(Product product, int quantity) {
    final item = _items.firstWhere((i) => i.product.id == product.id, orElse: () => CartItem(product: product, quantity: 0));
    if (quantity <= 0) {
      remove(product);
      return;
    }
    item.quantity = quantity;
    notifyListeners();
  }


  void clear() {
    _items.clear();
    notifyListeners();
  }
}
