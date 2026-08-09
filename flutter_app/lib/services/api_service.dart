import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import '../constants/api_constants.dart';
import '../utils/format_utils.dart';

/// API 服务层 - 对接组长 LI RUIQIN 的 Firebase 接口
/// 待后端接口就绪后，替换各方法中 Mock 数据为真实请求即可。
class ApiService {
  ApiService._();

  static final ApiService instance = ApiService._();
  static final _logger = Logger();

  final Map<String, String> _headers = {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // ======= Generic Request Helpers =======
  Future<Map<String, dynamic>> _get(String path) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}$path');
      _logger.d('GET $url');
      final resp = await http
          .get(url, headers: _headers)
          .timeout(ApiConstants.receiveTimeout);
      if (resp.statusCode == 200) {
        return jsonDecode(resp.body) as Map<String, dynamic>;
      }
      throw 'HTTP ${resp.statusCode}: ${resp.body}';
    } catch (e) {
      _logger.e('GET $path failed: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _post(String path, Object? body) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}$path');
      _logger.d('POST $url body=$body');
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
      _logger.e('POST $path failed: $e');
      rethrow;
    }
  }

  Future<Map<String, dynamic>> _patch(String path, Object? body) async {
    try {
      final url = Uri.parse('${ApiConstants.baseUrl}$path');
      _logger.d('PATCH $url body=$body');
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
      _logger.e('PATCH $path failed: $e');
      rethrow;
    }
  }

  // ======= Stall APIs =======
  Future<List<Map<String, dynamic>>> fetchStalls(
      {String? categoryId, String? keyword}) async {
    // TODO: 替换为真实 Firebase 查询
    // final data = await _get(ApiConstants.stalls);
    await Future.delayed(const Duration(milliseconds: 400));
    _logger.i(
      '[Mock] fetchStalls category=$categoryId keyword=$keyword');
    return []; // Mock data handled in UI models
  }

  Future<Map<String, dynamic>> fetchStallDetail(String stallId) async {
    // await _get(ApiConstants.stallDetail(stallId));
    await Future.delayed(const Duration(milliseconds: 300));
    _logger.i('[Mock] fetchStallDetail id=$stallId');
    return {};
  }

  // ======= Order APIs =======
  /// 创建订单 - 返回 orderId, orderNo, pickupCode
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
    final total = subtotal - couponDiscount;
    final body = {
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
    // final resp = await _post(ApiConstants.orders, body);
    await Future.delayed(const Duration(milliseconds: 600));
    _logger.i('[Mock] createOrder => $body');
    return {
      'orderId': 'o_${DateTime.now().millisecondsSinceEpoch}',
      'orderNo': body['orderNo'],
      'pickupCode': body['pickupCode'],
    };
  }

  Future<List<Map<String, dynamic>>> fetchUserOrders(String userId) async {
    // await _get(ApiConstants.userOrders(userId));
    await Future.delayed(const Duration(milliseconds: 400));
    _logger.i('[Mock] fetchUserOrders userId=$userId');
    return [];
  }

  Future<void> updateOrderStatus(String orderId, int status) async {
    // await _patch(ApiConstants.orderDetail(orderId), {'status': status});
    await Future.delayed(const Duration(milliseconds: 200));
    _logger.i('[Mock] updateOrderStatus id=$orderId status=$status');
  }

  // ======= Merchant APIs =======
  Future<List<Map<String, dynamic>>> fetchMerchantOrders(
      String merchantId) async {
    // await _get(ApiConstants.merchantOrders(merchantId));
    await Future.delayed(const Duration(milliseconds: 300));
    _logger.i('[Mock] fetchMerchantOrders merchantId=$merchantId');
    return [];
  }

  Future<Map<String, dynamic>> fetchMerchantStats(String merchantId,
      {DateTime? date}) async {
    // await _get(ApiConstants.merchantStats(merchantId));
    await Future.delayed(const Duration(milliseconds: 400));
    _logger.i('[Mock] fetchMerchantStats merchantId=$merchantId date=$date');
    return {
      'orderCount': 42,
      'revenue': 680.00,
      'avgOrderValue': 16.19,
    };
  }

  // ======= Coupon APIs =======
  Future<List<Map<String, dynamic>>> fetchAvailableCoupons(
      {double? lat, double? lng}) async {
    // await _get(ApiConstants.coupons);
    await Future.delayed(const Duration(milliseconds: 300));
    _logger.i('[Mock] fetchAvailableCoupons location=($lat,$lng)');
    return [];
  }

  Future<List<Map<String, dynamic>>> fetchUserCoupons(String userId) async {
    // await _get(ApiConstants.userCoupons(userId));
    await Future.delayed(const Duration(milliseconds: 200));
    _logger.i('[Mock] fetchUserCoupons userId=$userId');
    return [];
  }

  Future<bool> claimCoupon(String userId, String couponId) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _logger.i('[Mock] claimCoupon userId=$userId couponId=$couponId');
    return true;
  }

  // ======= Points APIs =======
  Future<int> fetchUserPoints(String userId) async {
    // await _get(ApiConstants.userPoints(userId));
    await Future.delayed(const Duration(milliseconds: 200));
    _logger.i('[Mock] fetchUserPoints userId=$userId');
    return 1280;
  }

  Future<bool> exchangeCouponByPoints(
      String userId, String couponId, int pointsCost) async {
    await Future.delayed(const Duration(milliseconds: 600));
    _logger.i(
      '[Mock] exchangeCoupon userId=$userId coupon=$couponId cost=$pointsCost');
    return true;
  }
}
