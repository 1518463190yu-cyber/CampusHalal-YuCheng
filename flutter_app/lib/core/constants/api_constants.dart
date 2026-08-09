class ApiConstants {
  ApiConstants._();

  // Base URL (对接组长 LI RUIQIN Firebase 接口)
  static const String baseUrl = 'https://campus-halal-default-rtdb.firebaseio.com';
  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 15);

  // Endpoints
  static const String stalls = '/stalls.json';
  static String stallDetail(String id) => '/stalls/$id.json';
  static String stallFoods(String stallId) => '/stalls/$stallId/foods.json';

  static const String orders = '/orders.json';
  static String orderDetail(String id) => '/orders/$id.json';
  static String userOrders(String userId) => '/orders.json?orderBy="userId"&equalTo="$userId"';

  static const String coupons = '/coupons.json';
  static String userCoupons(String userId) => '/user_coupons/$userId.json';

  static const String points = '/points.json';
  static String userPoints(String userId) => '/points/$userId.json';

  // Merchant Endpoints
  static String merchantOrders(String merchantId) => '/orders.json?orderBy="merchantId"&equalTo="$merchantId"';
  static String merchantStats(String merchantId) => '/merchants/$merchantId/stats.json';
}
