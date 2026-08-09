class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'CampusHalal';
  static const String appVersion = '1.0.0';

  // Spacing
  static const double spacingXS = 4;
  static const double spacingSM = 8;
  static const double spacingMD = 12;
  static const double spacingLG = 16;
  static const double spacingXL = 24;
  static const double spacingXXL = 32;

  // Radius
  static const double radiusSM = 8;
  static const double radiusMD = 12;
  static const double radiusLG = 16;
  static const double radiusXL = 20;
  static const double radiusFull = 999;

  // Component Heights
  static const double buttonHeight = 48;
  static const double buttonHeightSM = 40;
  static const double inputHeight = 48;
  static const double appBarHeight = 56;
  static const double bottomNavHeight = 64;
  static const double cartFloatHeight = 72;

  // Sizes
  static const double foodCardImageSize = 80;
  static const double stallCardImageSize = 60;
  static const double qrCodeSize = 200;
  static const double avatarSizeMD = 48;
  static const double avatarSizeLG = 64;

  // Points Rules
  static const int pointsPerRM = 1; // 消费 RM1 = 1 积分

  // Payment Methods
  static const List<Map<String, String>> paymentMethods = [
    {'id': 'fpx', 'name': 'FPX', 'desc': '网上银行转账', 'logo': '🏦'},
    {'id': 'tng', 'name': 'Touch \'n Go', 'desc': '电子钱包', 'logo': '💳'},
    {'id': 'grabpay', 'name': 'GrabPay', 'desc': 'Grab电子钱包', 'logo': '🚗'},
    {'id': 'duitnow', 'name': 'DuitNow QR', 'desc': '扫描二维码付款', 'logo': '📱'},
  ];

  // Stall Categories
  static const List<Map<String, dynamic>> stallCategories = [
    {'id': 'all', 'name': '全部', 'icon': '🍽️'},
    {'id': 'malay', 'name': '马来菜', 'icon': '🍛'},
    {'id': 'chinese', 'name': '中华餐', 'icon': '🥢'},
    {'id': 'indian', 'name': '印度餐', 'icon': '🍲'},
    {'id': 'western', 'name': '西餐', 'icon': '🍔'},
    {'id': 'drinks', 'name': '饮料', 'icon': '🧋'},
    {'id': 'snacks', 'name': '小吃', 'icon': '🍟'},
    {'id': 'dessert', 'name': '甜点', 'icon': '🍰'},
  ];

  // Food Categories
  static const List<String> foodCategories = [
    '全部',
    '主食',
    '配菜',
    '饮料',
    '小吃',
    '甜点',
  ];

  // Order Status
  static const Map<int, String> orderStatus = {
    0: '待支付',
    1: '待接单',
    2: '待出餐',
    3: '待取餐',
    4: '已完成',
    5: '已取消',
  };

  // Pickup Time Slots (for demo)
  static const List<String> pickupTimeSlots = [
    '10:30', '10:45', '11:00', '11:15', '11:30', '11:45',
    '12:00', '12:15', '12:30', '12:45', '13:00', '13:15', '13:30',
    '17:00', '17:15', '17:30', '17:45',
    '18:00', '18:15', '18:30', '18:45', '19:00',
  ];
}
