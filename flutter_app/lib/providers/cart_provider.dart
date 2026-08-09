import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/stall.dart';
import '../models/food_item.dart';

class CartProvider extends ChangeNotifier {
  final Map<String, CartItem> _items = {}; // key = foodId

  List<CartItem> get items => _items.values.toList();

  int get itemCount => _items.values.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _items.values.fold(0, (sum, item) => sum + item.totalPrice);

  bool get isEmpty => _items.isEmpty;

  /// Get stallId of current cart (cart only supports 1 stall at a time)
  String? get currentStallId {
    if (_items.isEmpty) return null;
    return _items.values.first.stallId;
  }

  String? get currentStallName {
    if (_items.isEmpty) return null;
    return _items.values.first.stallName;
  }

  int quantityOf(String foodId) => _items[foodId]?.quantity ?? 0;

  /// Add item to cart (handle same food increment)
  void addItem({
    required Stall stall,
    required FoodItem food,
    int quantity = 1,
  }) {
    final existing = _items[food.id];
    if (existing != null) {
      _items[food.id] = existing.copyWith(
        quantity: existing.quantity + quantity,
      );
    } else {
      _items[food.id] = CartItem(
        foodId: food.id,
        stallId: stall.id,
        stallName: stall.name,
        foodName: food.name,
        foodImage: food.imageUrl,
        unitPrice: food.finalPrice,
        quantity: quantity,
      );
    }
    notifyListeners();
  }

  /// Increase quantity by 1
  void increment(String foodId) {
    final item = _items[foodId];
    if (item != null) {
      _items[foodId] = item.copyWith(quantity: item.quantity + 1);
      notifyListeners();
    }
  }

  /// Decrease quantity by 1, remove if zero
  void decrement(String foodId) {
    final item = _items[foodId];
    if (item != null) {
      if (item.quantity > 1) {
        _items[foodId] = item.copyWith(quantity: item.quantity - 1);
      } else {
        _items.remove(foodId);
      }
      notifyListeners();
    }
  }

  /// Remove item entirely
  void removeItem(String foodId) {
    _items.remove(foodId);
    notifyListeners();
  }

  /// Clear entire cart
  void clear() {
    _items.clear();
    notifyListeners();
  }

  /// Check if cart items belong to a different stall
  bool isDifferentStall(String stallId) {
    if (currentStallId == null) return false;
    return currentStallId != stallId;
  }
}
