import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../providers/user_provider.dart';
import '../../models/coupon.dart';
import '../../models/user.dart';

class PointsPage extends StatefulWidget {
  const PointsPage({super.key});

  @override
  State<PointsPage> createState() => _PointsPageState();
}

class _PointsPageState extends State<PointsPage> {
  @override
  Widget build(BuildContext context) {
    final userProv = context.watch<UserProvider>();
    final user = userProv.user;
    final records = userProv.pointRecords;
    final exchangeCoupons = Coupon.mockCoupons
        .where((c) => c.pointsRequired > 0).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('积分中心')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppConstants.spacingLG),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryOrange,
                    const Color(0xFFFF6B35),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(AppConstants.radiusXL),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.card_membership,
                        color: Colors.white, size: 18),
                      SizedBox(width: 6),
                      Text('我的积分',
                        style: TextStyle(color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacingSM),
                  Text('${user?.points ?? 0}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 42, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  const Text('当前可用积分',
                    style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: AppConstants.spacingMD),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spacingMD, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.info_outline,
                          size: 14, color: Colors.white),
                        SizedBox(width: 6),
                        Text('累计规则：消费 RM1 = 1积分',
                          style: TextStyle(color: Colors.white, fontSize: 11)),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacingXL),
            Text('🎁 兑换优惠券', style: AppTextStyles.h2),
            const SizedBox(height: AppConstants.spacingMD),

            // Exchange coupons
            ...exchangeCoupons.map((c) => _exchangeCard(c, user?.points ?? 0)),

            const SizedBox(height: AppConstants.spacingXL),
            Row(
              children: [
                Text('📊 积分记录', style: AppTextStyles.h2),
                const Spacer(),
                Text('共 ${records.length} 条',
                  style: AppTextStyles.caption),
              ],
            ),
            const SizedBox(height: AppConstants.spacingMD),

            Container(
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(AppConstants.radiusLG),
              ),
              child: Column(
                children: List.generate(records.length, (i) {
                  final r = records[i];
                  final isPlus = r.points > 0;
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(AppConstants.spacingMD),
                        child: Row(
                          children: [
                            Container(
                              width: 36, height: 36,
                              decoration: BoxDecoration(
                                color: isPlus
                                    ? AppColors.primaryGreen.withOpacity(0.1)
                                    : AppColors.primaryOrange.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                isPlus ? Icons.add : Icons.remove,
                                color: isPlus
                                    ? AppColors.primaryGreen
                                    : AppColors.primaryOrange,
                                size: 18),
                            ),
                            const SizedBox(width: AppConstants.spacingMD),
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                children: [
                                  Text(r.description,
                                    style: AppTextStyles.bodyMedium,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 2),
                                  Text(FormatUtils.formatDateTime(r.date),
                                    style: AppTextStyles.small),
                                ],
                              ),
                            ),
                            Text(
                              isPlus ? '+${r.points}' : '${r.points}',
                              style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.bold,
                                color: isPlus
                                    ? AppColors.primaryGreen
                                    : AppColors.primaryOrange,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (i != records.length - 1)
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: AppConstants.spacingLG),
                          child: Divider(height: 1),
                        ),
                    ],
                  );
                }),
              ),
            ),
            const SizedBox(height: AppConstants.spacingXXL),
          ],
        ),
      ),
    );
  }

  Widget _exchangeCard(Coupon c, int userPoints) {
    final canAfford = userPoints >= c.pointsRequired;
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingSM),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppConstants.radiusLG),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Container(
            width: 96,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.primaryOrangeLight,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(AppConstants.radiusLG)),
            ),
            child: Column(
              children: [
                Text(c.discountText,
                  style: const TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold,
                    color: AppColors.primaryOrange)),
                const SizedBox(height: 4),
                Text(c.conditionText,
                  style: const TextStyle(
                    fontSize: 10, color: AppColors.primaryOrange)),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(AppConstants.spacingMD),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.title, style: AppTextStyles.bodyMedium),
                  const SizedBox(height: 4),
                  Text(c.desc, style: AppTextStyles.caption, maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(Icons.stars,
                        size: 14, color: AppColors.primaryOrange),
                      const SizedBox(width: 4),
                      Text('${c.pointsRequired} 积分',
                        style: AppTextStyles.captionMedium),
                      const Spacer(),
                      SizedBox(
                        height: 32,
                        child: OutlinedButton(
                          onPressed: canAfford
                              ? () {
                                  final ok = context
                                      .read<UserProvider>()
                                      .exchangeCoupon(c);
                                  Fluttertoast.showToast(
                                    msg: ok ? '兑换成功！' : '积分不足',
                                    backgroundColor: ok
                                        ? AppColors.success
                                        : AppColors.error,
                                    textColor: Colors.white,
                                  );
                                }
                              : null,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppConstants.spacingMD),
                            side: BorderSide(color: canAfford
                                ? AppColors.primaryOrange
                                : AppColors.disabled),
                            foregroundColor: canAfford
                                ? AppColors.primaryOrange
                                : AppColors.disabled,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusSM)),
                            textStyle: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          child: Text(canAfford ? '立即兑换' : '积分不足'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
