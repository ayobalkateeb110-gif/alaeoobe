import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  int get totalCount => _items.fold(0, (sum, item) => sum + item.quantity);
  double get totalUsd => _items.fold(0.0, (sum, item) => sum + item.subtotalUsd);
  bool get isEmpty => _items.isEmpty;

  void addItem(Product product, {int quantity = 1, String note = ''}) {
    final idx = _items.indexWhere(
      (i) => i.product.id == product.id && i.note.trim() == note.trim(),
    );
    if (idx >= 0) {
      _items[idx] = _items[idx].copyWith(quantity: _items[idx].quantity + quantity);
    } else {
      _items.add(CartItem(product: product, quantity: quantity, note: note.trim()));
    }
    notifyListeners();
  }

  void updateQuantity(int index, int delta) {
    if (index < 0 || index >= _items.length) return;
    final nextQty = _items[index].quantity + delta;
    if (nextQty <= 0) {
      _items.removeAt(index);
    } else {
      _items[index] = _items[index].copyWith(quantity: nextQty);
    }
    notifyListeners();
  }

  void updateNote(int index, String note) {
    if (index < 0 || index >= _items.length) return;
    _items[index] = _items[index].copyWith(note: note);
    notifyListeners();
  }

  void removeAt(int index) {
    if (index < 0 || index >= _items.length) return;
    _items.removeAt(index);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
