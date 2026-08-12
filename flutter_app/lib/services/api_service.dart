import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import '../constants/api_constants.dart';
import '../core/config/app_environment.dart';
import '../utils/format_utils.dart';
import '../models/stall.dart';
import '../models/food_item.dart';
import '../models/order.dart';
import '../models/coupon.dart';

/// ============================================================
/// API 服务层 - 对接组长 LI RUIQIN 的 Firebase 接口
/// ============================================================
/// 🎯 设计目标：无论后端是否就绪，UI / Provider 永远调用这里，
///    且方法签名、返回类型**保持绝对不变**。
///
/// 🔀 内部自动根据 AppEnvironment.useMock 走两条分支：
///    useMock = true  → _mockXxx()   返回本地预置数据
///    useMock = false → _realXxx()   请求 HTTP Firebase
///
/// 📋 后端契约文档见 docs/后端对接契约_YUCHENG.md
///    - 如果 Firebase 返回字段名不一致，只改 _realXxx 方法里的
///      JSON key 映射即可，方法 return 出来的结构不能变
///    - 这样 Provider/UI 完全无感，一行都不用改
/// ============================================================
class ApiService {
  ApiService._();

  static final ApiService instance = ApiService._();
  static final _logger = AppEnvironment.enableLogging ? Logger() : null;

  _log(void Function(Logger) fn) {
    if (_logger != null && AppEnvironment.enableLogging) fn(_logger!);
  }

  _delay() => Future.delayed(
        Duration(milliseconds: AppEnvironment.mockDelayMs),
      );

  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ======= Generic Request Helpers =======
  Future<Map<String, dynamic>> _httpGet(String path) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}$path');
      _log((l) => l.d('GET $url'));
      final resp = await http
          .get(url, headers: _headers)
          .timeout(ApiConstants.receiveTimeout);
      if (resp.statusCode == 200) {
        final decoded = resp.body.trim().isEmpty
            ? <String, dynamic>{}
            : jsonDecode(resp.body);
        return decoded is Map<String, dynamic>
            ? decoded
            : {'data': decoded};
      }
      throw 'HTTP ${resp.statusCode}: ${resp.body}';
    } catch (e) {
      _log((l) => l.e('GET $path failed: $e'));
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _httpPost(String path, Object? body) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}$path');
      _log((l) => l.d('POST $url body=$body'));
      final resp = await http
          .post(url, headers: _headers, body: jsonEncode(body))
          .timeout(ApiConstants.receiveTimeout);
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        return resp.body.isNotEmpty
            ? jsonDecode(resp.body) as Map<String, dynamic>
            : <String, dynamic>{};
      }
      throw 'HTTP ${resp.statusCode}: ${resp.body}';
    } catch (e) {
      _log((l) => l.e('POST $path failed: $e'));
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _httpPatch(String path, Object? body) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}$path');
      _log((l) => l.d('PATCH $url body=$body'));
      final resp = await http
          .patch(url, headers: _headers, body: jsonEncode(body))
          .timeout(ApiConstants.receiveTimeout);
      if (resp.statusCode >= 200 && resp.statusCode < 300) {
        return resp.body.isNotEmpty
            ? jsonDecode(resp.body) as Map<String, dynamic>
            : <String, dynamic>{};
      }
      throw 'HTTP ${resp.statusCode}: ${resp.body}';
    } catch (e) {
      _log((l) => l.e('PATCH $path failed: $e'));
      rethrow;
    }
  }

  // ====================================================================
  // Stall APIs
  // 🔁 return 结构：List<Map> 每项完全符合 Stall.fromJson 的字段
  // ====================================================================
  Future<List<Stall>> fetchStalls(
      {String? categoryId, String? keyword}) async {
    return AppEnvironment.useMock
        ? _mockFetchStalls(categoryId: categoryId, keyword: keyword)
        : _realFetchStalls(categoryId: categoryId, keyword: keyword);
  }

  Future<List<Stall>> _mockFetchStalls(
      {String? categoryId, String? keyword}) async {
    await _delay();
    _log((l) => l.i('[Mock] fetchStalls cat=$categoryId kw=$keyword'));
    return Stall.mockStalls; // 来自 models/stall.dart 的预置数据
  }

  Future<List<Stall>> _realFetchStalls(
      {String? categoryId, String? keyword}) async {
    final raw = await _httpGet(ApiConstants.stalls);
    // Firebase RTDB 返回的是 Map<id, record>，这里统一转成 List
    final list = <Stall>[];
    if (raw['data'] is Map) {
      (raw['data'] as Map).forEach((id, rec) {
        if (rec is Map<String, dynamic>) {
          list.add(Stall.fromJson({'id': id, ...rec}));
        }
      });
    }
    // TODO: 若后端提供 category/keyword 过滤参数，可在上层 query 完成
    if (categoryId != null) {
      list.retainWhere((s) => s.categoryId == categoryId);
    }
    if (keyword != null && keyword.isNotEmpty) {
      final k = keyword.toLowerCase();
      list.retainWhere(
          (s) => s.name.toLowerCase().contains(k) || s.tags.any((t) => t.toLowerCase().contains(k)));
    }
    _log((l) => l.i('[Real] fetchStalls => ${list.length} items'));
    return list;
  }

  // ---- stall detail ----
  Future<StallDetailDto> fetchStallDetail(String stallId) async {
    return AppEnvironment.useMock
        ? _mockFetchStallDetail(stallId)
        : _realFetchStallDetail(stallId);
  }

  Future<StallDetailDto> _mockFetchStallDetail(String stallId) async {
    await _delay();
    _log((l) => l.i('[Mock] fetchStallDetail id=$stallId'));
    final stall = Stall.mockStalls.isNotEmpty ? Stall.mockStalls.first : null;
    return StallDetailDto(
      stall: stall ?? Stall.demo(),
      foods: FoodItem.mockList,
    );
  }

  Future<StallDetailDto> _realFetchStallDetail(String stallId) async {
    final stallJson = await _httpGet(ApiConstants.stallDetail(stallId));
    final foodsJson = await _httpGet(ApiConstants.stallFoods(stallId));
    final stall = Stall.fromJson({'id': stallId, ...stallJson});
    final foods = <FoodItem>[];
    if (foodsJson['data'] is Map) {
      (foodsJson['data'] as Map).forEach((id, rec) {
        if (rec is Map<String, dynamic>) {
          foods.add(FoodItem.fromJson({'id': id, ...rec}));
        }
      });
    }
    return StallDetailDto(stall: stall, foods: foods);
  }

  // ====================================================================
  // Order APIs
  // ====================================================================
  /// 创建订单 - 永远返回 {orderId, orderNo, pickupCode, pointsEarned}
  Future<Map<String, dynamic>> createOrder({
    required String userId,
    required String stallId,
    required String stallName,
    required List<Map<String, dynamic>> items,
    required double subtotal,
    double couponDiscount = 0,
    String couponId = '',
    required String pickupTime,
    String remark = '',
  }) async {
    return AppEnvironment.useMock
        ? _mockCreateOrder(
            userId: userId,
            stallId: stallId,
            stallName: stallName,
            items: items,
            subtotal: subtotal,
            couponDiscount: couponDiscount,
            couponId: couponId,
            pickupTime: pickupTime,
            remark: remark,
          )
        : _realCreateOrder(
            userId: userId,
            stallId: stallId,
            stallName: stallName,
            items: items,
            subtotal: subtotal,
            couponDiscount: couponDiscount,
            couponId: couponId,
            pickupTime: pickupTime,
            remark: remark,
          );
  }

  Map<String, dynamic> _buildOrderBody({
    required String userId,
    required String stallId,
    required String stallName,
    required List<Map<String, dynamic>> items,
    required double subtotal,
    double couponDiscount = 0,
    String couponId = '',
    required String pickupTime,
    String remark = '',
  }) {
    final total = subtotal - couponDiscount;
    return {
      'userId': userId,
      'stallId': stallId,
      'stallName': stallName,
      'items': items,
      'subtotal': subtotal,
      'couponDiscount': couponDiscount,
      'couponId': couponId,
      'totalAmount': total,
      'pickupTime': pickupTime,
      'remark': remark,
      'status': 0,
      'pickupCode': FormatUtils.generatePickupCode(),
      'orderNo': FormatUtils.generateOrderNo(),
      'createdAt': DateTime.now().toIso8601String(),
      'pointsEarned': total.floor(),
    };
  }

  Future<Map<String, dynamic>> _mockCreateOrder({
    required String userId,
    required String stallId,
    required String stallName,
    required List<Map<String, dynamic>> items,
    required double subtotal,
    double couponDiscount = 0,
    String couponId = '',
    required String pickupTime,
    String remark = '',
  }) async {
    final body = _buildOrderBody(
      userId: userId, stallId: stallId, stallName: stallName,
      items: items, subtotal: subtotal, couponDiscount: couponDiscount,
      couponId: couponId, pickupTime: pickupTime, remark: remark,
    );
    await Future.delayed(const Duration(milliseconds: 600));
    _log((l) => l.i('[Mock] createOrder => orderNo=${body['orderNo']} pickup=${body['pickupCode']}'));
    return {
      'orderId': 'o_${DateTime.now().millisecondsSinceEpoch}',
      'orderNo': body['orderNo'],
      'pickupCode': body['pickupCode'],
      'pointsEarned': body['pointsEarned'],
    };
  }

  Future<Map<String, dynamic>> _realCreateOrder({
    required String userId,
    required String stallId,
    required String stallName,
    required List<Map<String, dynamic>> items,
    required double subtotal,
    double couponDiscount = 0,
    String couponId = '',
    required String pickupTime,
    String remark = '',
  }) async {
    final body = _buildOrderBody(
      userId: userId, stallId: stallId, stallName: stallName,
      items: items, subtotal: subtotal, couponDiscount: couponDiscount,
      couponId: couponId, pickupTime: pickupTime, remark: remark,
    );
    final resp = await _httpPost(ApiConstants.orders, body);
    // Firebase .push 返回 { "name": "-Nxxx..." }
    final orderId = resp['orderId'] ?? resp['name'] ?? body['orderNo'];
    return {
      'orderId': orderId,
      'orderNo': resp['orderNo'] ?? body['orderNo'],
      'pickupCode': resp['pickupCode'] ?? body['pickupCode'],
      'pointsEarned': resp['pointsEarned'] ?? body['pointsEarned'],
    };
  }

  // ---- user orders ----
  Future<List<Order>> fetchUserOrders(String userId) async {
    return AppEnvironment.useMock
        ? _mockFetchUserOrders(userId)
        : _realFetchUserOrders(userId);
  }

  Future<List<Order>> _mockFetchUserOrders(String userId) async {
    await _delay();
    _log((l) => l.i('[Mock] fetchUserOrders userId=$userId'));
    return Order.mockOrders;
  }

  Future<List<Order>> _realFetchUserOrders(String userId) async {
    final raw = await _httpGet(ApiConstants.userOrders(userId));
    final list = <Order>[];
    if (raw['data'] is Map) {
      (raw['data'] as Map).forEach((id, rec) {
        if (rec is Map<String, dynamic>) {
          list.add(Order.fromJson({'id': id, ...rec}));
        }
      });
    }
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  // ---- update order status ----
  Future<void> updateOrderStatus(String orderId, int status) async {
    if (AppEnvironment.useMock) {
      await _delay();
      _log((l) => l.i('[Mock] updateOrderStatus id=$orderId status=$status'));
      return;
    }
    await _httpPatch(ApiConstants.orderDetail(orderId), {'status': status});
    _log((l) => l.i('[Real] updateOrderStatus id=$orderId -> status=$status'));
  }

  // ====================================================================
  // Merchant APIs
  // ====================================================================
  Future<List<Order>> fetchMerchantOrders(String merchantId) async {
    return AppEnvironment.useMock
        ? _mockFetchMerchantOrders(merchantId)
        : _realFetchMerchantOrders(merchantId);
  }

  Future<List<Order>> _mockFetchMerchantOrders(String merchantId) async {
    await _delay();
    _log((l) => l.i('[Mock] fetchMerchantOrders id=$merchantId'));
    return Order.merchantMockOrders;
  }

  Future<List<Order>> _realFetchMerchantOrders(String merchantId) async {
    final raw = await _httpGet(ApiConstants.merchantOrders(merchantId));
    final list = <Order>[];
    if (raw['data'] is Map) {
      (raw['data'] as Map).forEach((id, rec) {
        if (rec is Map<String, dynamic>) {
          list.add(Order.fromJson({'id': id, ...rec}));
        }
      });
    }
    list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  Future<Map<String, dynamic>> fetchMerchantStats(String merchantId,
      {DateTime? date}) async {
    return AppEnvironment.useMock
        ? _mockFetchMerchantStats(merchantId, date: date)
        : _realFetchMerchantStats(merchantId, date: date);
  }

  Future<Map<String, dynamic>> _mockFetchMerchantStats(String merchantId,
      {DateTime? date}) async {
    await _delay();
    _log((l) => l.i('[Mock] fetchMerchantStats id=$merchantId date=$date'));
    return {
      'orderCount': 42,
      'revenue': 680.00,
      'avgOrderValue': 16.19,
      'todayChart': [20, 35, 28, 48, 40, 55, 32],
    };
  }

  Future<Map<String, dynamic>> _realFetchMerchantStats(String merchantId,
      {DateTime? date}) async {
    final raw = await _httpGet(ApiConstants.merchantStats(merchantId));
    // 字段映射（若后端字段名不同，在这里改即可，上层取 key 不变）
    return {
      'orderCount': raw['orderCount'] ?? raw['total_orders'] ?? 0,
      'revenue': (raw['revenue'] ?? raw['total_revenue'] ?? 0).toDouble(),
      'avgOrderValue':
          (raw['avgOrderValue'] ?? raw['avg_order_value'] ?? 0).toDouble(),
      'todayChart': raw['todayChart'] ?? raw['chart'] ?? const <int>[],
    };
  }

  // ====================================================================
  // Coupon APIs
  // ====================================================================
  Future<List<Coupon>> fetchAvailableCoupons(
      {double? lat, double? lng}) async {
    return AppEnvironment.useMock
        ? _mockFetchAvailableCoupons(lat: lat, lng: lng)
        : _realFetchAvailableCoupons(lat: lat, lng: lng);
  }

  Future<List<Coupon>> _mockFetchAvailableCoupons(
      {double? lat, double? lng}) async {
    await _delay();
    _log((l) => l.i('[Mock] fetchAvailableCoupons lat=$lat lng=$lng'));
    return Coupon.mockCoupons;
  }

  Future<List<Coupon>> _realFetchAvailableCoupons(
      {double? lat, double? lng}) async {
    final raw = await _httpGet(ApiConstants.coupons);
    final list = <Coupon>[];
    if (raw['data'] is Map) {
      (raw['data'] as Map).forEach((id, rec) {
        if (rec is Map<String, dynamic>) {
          list.add(Coupon.fromJson({'id': id, ...rec}));
        }
      });
    }
    return list;
  }

  Future<List<Coupon>> fetchUserCoupons(String userId) async {
    return AppEnvironment.useMock
        ? _mockFetchUserCoupons(userId)
        : _realFetchUserCoupons(userId);
  }

  Future<List<Coupon>> _mockFetchUserCoupons(String userId) async {
    await _delay();
    _log((l) => l.i('[Mock] fetchUserCoupons userId=$userId'));
    return Coupon.mockCoupons.take(3).toList();
  }

  Future<List<Coupon>> _realFetchUserCoupons(String userId) async {
    final raw = await _httpGet(ApiConstants.userCoupons(userId));
    final list = <Coupon>[];
    if (raw['data'] is Map) {
      (raw['data'] as Map).forEach((id, rec) {
        if (rec is Map<String, dynamic>) {
          list.add(Coupon.fromJson({'id': id, ...rec}));
        }
      });
    }
    return list;
  }

  Future<bool> claimCoupon(String userId, String couponId) async {
    if (AppEnvironment.useMock) {
      await _delay();
      _log((l) => l.i('[Mock] claimCoupon userId=$userId coupon=$couponId'));
      return true;
    }
    try {
      await _httpPost(
        '/user_coupons/$userId/$couponId.json',
        {'claimedAt': DateTime.now().toIso8601String()},
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  // ====================================================================
  // Points APIs
  // ====================================================================
  Future<int> fetchUserPoints(String userId) async {
    return AppEnvironment.useMock
        ? _mockFetchUserPoints(userId)
        : _realFetchUserPoints(userId);
  }

  Future<int> _mockFetchUserPoints(String userId) async {
    await _delay();
    _log((l) => l.i('[Mock] fetchUserPoints userId=$userId'));
    return 1280;
  }

  Future<int> _realFetchUserPoints(String userId) async {
    final raw = await _httpGet(ApiConstants.userPoints(userId));
    final v = raw['balance'] ?? raw['points'] ?? raw['value'] ?? 0;
    return (v is num) ? v.toInt() : int.tryParse(v.toString()) ?? 0;
  }

  Future<bool> exchangeCouponByPoints(
      String userId, String couponId, int pointsCost) async {
    if (AppEnvironment.useMock) {
      await Future.delayed(const Duration(milliseconds: 600));
      _log((l) => l.i('[Mock] exchange userId=$userId coupon=$couponId cost=$pointsCost'));
      return true;
    }
    try {
      // 原子：扣积分 + 加优惠券（后端可用 Transaction，此处分两次请求保底）
      await _httpPatch(ApiConstants.userPoints(userId), {
        'balance': ServerValue.subtract(pointsCost),
      });
      await _httpPost(
        '/user_coupons/$userId/$couponId.json',
        {'source': 'points', 'exchangedAt': DateTime.now().toIso8601String()},
      );
      return true;
    } catch (e) {
      _log((l) => l.e('exchange failed: $e'));
      return false;
    }
  }
}

// ====================================================================
// DTO: 摊位详情返回值（stall + foods 组合）
// ====================================================================
class StallDetailDto {
  final Stall stall;
  final List<FoodItem> foods;
  StallDetailDto({required this.stall, required this.foods});
}

// Firebase RTDB server value helpers
class ServerValue {
  static Map<String, dynamic> subtract(int amount) =>
      {'.sv': {'increment': -amount}};
  static Map<String, dynamic> add(int amount) =>
      {'.sv': {'increment': amount}};
  static Map<String, dynamic> get timestamp =>
      {'.sv': 'timestamp'};
}
