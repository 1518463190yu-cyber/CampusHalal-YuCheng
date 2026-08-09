import 'package:flutter/foundation.dart';
import '../models/user.dart';
import '../models/coupon.dart';

class UserProvider extends ChangeNotifier {
  User? _user;
  User? get user => _user;
  bool get isLoggedIn => _user != null;

  List<Coupon> _myCoupons = [];
  List<Coupon> get myCoupons {
    if (_myCoupons.isEmpty) {
      return Coupon.mockCoupons.take(3).toList();
    }
    return _myCoupons;
  }

  List<PointRecord> _pointRecords = [];
  List<PointRecord> get pointRecords {
    if (_pointRecords.isEmpty) return PointRecord.mockRecords;
    return _pointRecords;
  }

  Future<void> init() async {
    // Auto-login demo student
    _user = User.demoStudent;
    notifyListeners();
  }

  Future<void> login({required String phone, required String studentId}) async {
    await Future.delayed(const Duration(seconds: 1));
    _user = User.demoStudent.copyWith(
      phone: phone,
      studentId: studentId,
    );
    notifyListeners();
  }

  Future<void> merchantLogin({required String account, required String password}) async {
    await Future.delayed(const Duration(seconds: 1));
    _user = User.demoMerchant.copyWith(name: account);
    notifyListeners();
  }

  void logout() {
    _user = null;
    _myCoupons = [];
    _pointRecords = [];
    notifyListeners();
  }

  void addPoints(int points) {
    if (_user == null) return;
    _user = _user!.copyWith(points: _user!.points + points);
    notifyListeners();
  }

  /// Deduct points to exchange coupon
  bool exchangeCoupon(Coupon coupon) {
    if (_user == null) return false;
    if (_user!.points < coupon.pointsRequired) return false;
    _user = _user!.copyWith(points: _user!.points - coupon.pointsRequired);
    _myCoupons.add(coupon.copyWith(type: 'points'));
    _pointRecords.insert(0, PointRecord(
      date: DateTime.now(),
      description: '兑换${coupon.title}',
      points: -coupon.pointsRequired,
      type: 'exchange',
    ));
    notifyListeners();
    return true;
  }

  /// Redeem a coupon (move to used)
  void redeemCoupon(String couponId) {
    final idx = _myCoupons.indexWhere((c) => c.id == couponId);
    if (idx != -1) {
      _myCoupons[idx] = _myCoupons[idx].copyWith(isUsed: true);
      notifyListeners();
    }
  }
}

extension on User {
  User copyWith({
    String? id,
    String? name,
    String? phone,
    String? studentId,
    String? avatarUrl,
    int? points,
    String? university,
    bool? isMerchant,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      studentId: studentId ?? this.studentId,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      points: points ?? this.points,
      university: university ?? this.university,
      isMerchant: isMerchant ?? this.isMerchant,
    );
  }
}

extension on Coupon {
  Coupon copyWith({
    String? id,
    String? title,
    double? discountAmount,
    int? discountPct,
    double? minPurchase,
    String? type,
    String? locationTag,
    String? desc,
    DateTime? validFrom,
    DateTime? validTo,
    bool? isUsed,
    bool? isExpired,
    int? pointsRequired,
  }) {
    return Coupon(
      id: id ?? this.id,
      title: title ?? this.title,
      discountAmount: discountAmount ?? this.discountAmount,
      discountPct: discountPct ?? this.discountPct,
      minPurchase: minPurchase ?? this.minPurchase,
      type: type ?? this.type,
      locationTag: locationTag ?? this.locationTag,
      desc: desc ?? this.desc,
      validFrom: validFrom ?? this.validFrom,
      validTo: validTo ?? this.validTo,
      isUsed: isUsed ?? this.isUsed,
      isExpired: isExpired ?? this.isExpired,
      pointsRequired: pointsRequired ?? this.pointsRequired,
    );
  }
}
