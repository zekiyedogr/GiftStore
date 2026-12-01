import 'package:flutter/material.dart';
import '../models/product.dart';

class CartService extends ChangeNotifier {
  CartService._();

  static final CartService instance = CartService._();
  final List<Product> _items = [];

  List<Product> get items => List.unmodifiable(_items);

  int get itemCount => _items.length;

  double get totalPrice {
    return _items.fold(
      0,
      (total, product) => total + product.price,
    );
  }

  bool contains(Product product) {
    return _items.any((item) => item.id == product.id);
  }


  void addProduct(Product product) {
    if (contains(product)) return;
    _items.add(product);
    notifyListeners();
  }

  void removeProduct(Product product) {
    _items.removeWhere((item) => item.id == product.id);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    notifyListeners();
  }
}
