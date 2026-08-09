import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../widgets/common/empty_state.dart';
import '../../widgets/cards/coupon_card.dart';
import '../../providers/user_provider.dart';
import '../../models/coupon.dart';

class CouponsPage extends StatefulWidget {
  const CouponsPage({super.key});

  @override
  State<CouponsPage> createState() => _CouponsPageState();
}

class _CouponsPageState extends State<CouponsPage>
  with SingleTickerProviderStateMixin {

  late final TabController _tabCtrl;
  final _tabs = const ['📍 附近定位券', '🎫 全部券', '已使用'];
  String _keyword = '';
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final userProv = context.watch<UserProvider>();
    final myCoupons = userProv.myCoupons;
    final locCoupons = Coupon.mockCoupons
        .where((c) => c.type == 'location').toList();
    final used = myCoupons.where((c) => c.isUsed).toList();

    final lists = [
      _filter(_keyword.isEmpty ? locCoupons + myCoupons.where((c) =>
        c.type == 'location').toList() : locCoupons),
      _filter(myCoupons.where((c) => !c.isUsed && !c.isExpired).toList()),
      used,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('优惠券中心'),
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
          labelStyle: AppTextStyles.bodyMedium,
          unselectedLabelStyle: AppTextStyles.body,
          labelColor: AppColors.primaryGreen,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primaryGreen,
          indicatorSize: TabBarIndicatorSize.label,
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.spacingLG, AppConstants.spacingMD,
              AppConstants.spacingLG, AppConstants.spacingMD,
            ),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _keyword = v),
              decoration: InputDecoration(
                hintText: '🔍 搜索优惠券',
                filled: true,
                fillColor: AppColors.bgCard,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: const BorderSide(
                    color: AppColors.primaryGreen, width: 2),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 12),
                hintStyle: AppTextStyles.body.copyWith(
                  color: AppColors.textHint),
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: List.generate(_tabs.length, (i) {
                final list = lists[i];
                if (list.isEmpty) {
                  return EmptyState.coupons();
                }
                return RefreshIndicator(
                  color: AppColors.primaryGreen,
                  onRefresh: () async =>
                    await Future.delayed(const Duration(milliseconds: 600)),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppConstants.spacingLG, AppConstants.spacingSM,
                      AppConstants.spacingLG, 100,
                    ),
                    children: list.map((c) => CouponCard(
                      coupon: c,
                      actionText: i == 2 ? '已使用' :
                        c.type == 'location' ? '立即领取' : '立即使用',
                      onAction: () => i == 0 && c.type == 'location'
                          ? _claimLocationCoupon(c)
                          : _useCoupon(c),
                      disabled: i == 2,
                    )).toList(),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  List<Coupon> _filter(List<Coupon> list) {
    if (_keyword.isEmpty) return list;
    return list.where((c) =>
      c.title.toLowerCase().contains(_keyword.toLowerCase()) ||
      c.desc.toLowerCase().contains(_keyword.toLowerCase()),
    ).toList();
  }

  void _claimLocationCoupon(Coupon c) {
    Fluttertoast.showToast(
      msg: '🎟️ 领取成功：${c.title}',
      backgroundColor: AppColors.success,
      textColor: Colors.white,
    );
  }

  void _useCoupon(Coupon c) {
    Fluttertoast.showToast(
      msg: '已选择：${c.title}，点餐时自动抵扣',
      backgroundColor: AppColors.primaryGreen,
      textColor: Colors.white,
    );
  }
}
