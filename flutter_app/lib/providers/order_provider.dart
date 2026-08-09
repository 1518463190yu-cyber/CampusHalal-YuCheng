import 'package:flutter/foundation.dart';
import '../models/order.dart';
import '../core/utils/format_utils.dart';
import '../models/cart_item.dart';
import '../models/coupon.dart';

class OrderProvider extends ChangeNotifier {
  final List<Order> _orders = [];

  List<Order> get orders => _orders.isEmpty ? Order.mockOrders : _orders;

  /// Pending pickup = status 3
  List<Order> get pendingPickup =>
      orders.where((o) => o.status == 3).toList();

  /// Completed = status 4
  List<Order> get completed =>
      orders.where((o) => o.status == 4).toList();

  /// Cancelled = status 5
  List<Order> get cancelled =>
      orders.where((o) => o.status == 5).toList();

  Order? getById(String id) {
    try {
      return orders.firstWhere((o) => o.id == id);
    } catch (_) {
      // Try mock
      try {
        return Order.mockOrders.firstWhere((o) => o.id == id);
      } catch (_) {
        return null;
      }
    }
  }

  /// Create order from cart, return orderId
  String createOrder({
    required String userId,
    required String stallId,
    required String stallName,
    required List<CartItem> items,
    required double subtotal,
    double couponDiscount = 0,
    String couponId = '',
    required String pickupTime,
    String remark = '',
  }) {
    final total = subtotal - couponDiscount;
    final pointsEarned = (total * 1).floor(); // 1RM = 1 point

    final order = Order(
      id: 'o_${DateTime.now().millisecondsSinceEpoch}',
      orderNo: FormatUtils.generateOrderNo(),
      userId: userId,
      stallId: stallId,
      stallName: stallName,
      items: items,
      subtotal: subtotal,
      couponDiscount: couponDiscount,
      totalAmount: total,
      couponId: couponId,
      status: 0, // 待支付
      pickupCode: FormatUtils.generatePickupCode(),
      pickupTime: pickupTime,
      remark: remark,
      createdAt: DateTime.now(),
      pointsEarned: pointsEarned,
    );

    _orders.insert(0, order);
    notifyListeners();
    return order.id;
  }

  /// Mark paid (after payment)
  void markAsPaid(String orderId, String paymentMethod) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) {
      // Try to update mock order
      return;
    }
    final old = _orders[idx];
    _orders[idx] = Order(
      id: old.id,
      orderNo: old.orderNo,
      userId: old.userId,
      stallId: old.stallId,
      stallName: old.stallName,
      items: old.items,
      subtotal: old.subtotal,
      couponDiscount: old.couponDiscount,
      totalAmount: old.totalAmount,
      couponId: old.couponId,
      status: 1, // 待接单
      pickupCode: old.pickupCode,
      pickupTime: old.pickupTime,
      remark: old.remark,
      paymentMethod: paymentMethod,
      createdAt: old.createdAt,
      pointsEarned: old.pointsEarned,
    );
    notifyListeners();
  }

  // ============ Merchant Methods ============
  List<Order> get merchantNewOrders =>
      Order.merchantMockOrders.where((o) => o.status == 1).toList();

  List<Order> get merchantPreparingOrders =>
      Order.merchantMockOrders.where((o) => o.status == 2).toList();

  List<Order> get merchantReadyOrders =>
      Order.merchantMockOrders.where((o) => o.status == 3).toList();

  List<Order> get merchantCompletedOrders =>
      Order.merchantMockOrders.where((o) => o.status == 4).toList();

  /// For today revenue calc (mock)
  int get todayOrderCount => Order.merchantMockOrders.length + 37;

  double get todayRevenue {
    double sum = 0;
    for (final o in Order.merchantMockOrders) {
      sum += o.totalAmount;
    }
    return sum + 650.0; // mock base revenue
  }

  /// Accept order: status 1 -> 2 (preparing)
  void merchantAccept(String orderId) {
    // In real app update on Firebase, here just notify
    notifyListeners();
  }

  /// Mark ready for pickup: status 2 -> 3
  void merchantMarkReady(String orderId) {
    notifyListeners();
  }

  /// Complete order: status 3 -> 4
  void merchantComplete(String orderId) {
    notifyListeners();
  }
}
