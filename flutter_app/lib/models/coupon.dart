class Coupon {
  final String id;
  final String title;
  final double discountAmount; // RM discount
  final int discountPct; // % discount, 0 if fixed amount
  final double minPurchase;
  final String type; // location(定位券), newuser, points
  final String locationTag; // "XX大学限定"
  final String desc;
  final DateTime validFrom;
  final DateTime validTo;
  final bool isUsed;
  final bool isExpired;
  final int pointsRequired; // for points exchange, 0 if not

  const Coupon({
    required this.id,
    required this.title,
    required this.discountAmount,
    this.discountPct = 0,
    required this.minPurchase,
    required this.type,
    this.locationTag = '',
    required this.desc,
    required this.validFrom,
    required this.validTo,
    this.isUsed = false,
    this.isExpired = false,
    this.pointsRequired = 0,
  });

  bool get isPercentage => discountPct > 0;

  String get discountText {
    if (isPercentage) {
      return '$discountPct%';
    }
    return '-RM${discountAmount.toStringAsFixed(0)}';
  }

  String get conditionText =>
      minPurchase > 0 ? '满RM${minPurchase.toStringAsFixed(0)}可用' : '无门槛';

  // Mock data
  static List<Coupon> get mockCoupons => [
        Coupon(
          id: 'cp_loc1',
          title: '马来亚大学专属券',
          discountAmount: 5,
          minPurchase: 20,
          type: 'location',
          locationTag: '📍马来亚大学限定',
          desc: '本校学生专属优惠',
          validFrom: DateTime.now().subtract(const Duration(days: 30)),
          validTo: DateTime.now().add(const Duration(days: 30)),
        ),
        Coupon(
          id: 'cp_newuser',
          title: '新用户立减券',
          discountAmount: 3,
          minPurchase: 0,
          type: 'newuser',
          desc: '无门槛立减，首单立享',
          validFrom: DateTime.now().subtract(const Duration(days: 30)),
          validTo: DateTime.now().add(const Duration(days: 15)),
        ),
        Coupon(
          id: 'cp_points1',
          title: '满20减5',
          discountAmount: 5,
          minPurchase: 20,
          type: 'points',
          desc: '长期有效 · 积分商城可兑换',
          validFrom: DateTime.now().subtract(const Duration(days: 365)),
          validTo: DateTime.now().add(const Duration(days: 365)),
          pointsRequired: 500,
        ),
        Coupon(
          id: 'cp_points2',
          title: '满30享9折',
          discountPct: 10,
          minPurchase: 30,
          type: 'points',
          desc: '长期有效 · 积分商城可兑换',
          validFrom: DateTime.now().subtract(const Duration(days: 365)),
          validTo: DateTime.now().add(const Duration(days: 365)),
          pointsRequired: 800,
        ),
        Coupon(
          id: 'cp_points3',
          title: '满30减10',
          discountAmount: 10,
          minPurchase: 30,
          type: 'points',
          desc: '长期有效 · 积分商城可兑换',
          validFrom: DateTime.now().subtract(const Duration(days: 365)),
          validTo: DateTime.now().add(const Duration(days: 365)),
          pointsRequired: 1000,
        ),
      ];
}
