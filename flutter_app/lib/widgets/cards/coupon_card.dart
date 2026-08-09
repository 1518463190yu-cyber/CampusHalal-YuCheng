import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../models/coupon.dart';

class CouponCard extends StatelessWidget {
  final Coupon coupon;
  final String? actionText;
  final bool showPoints; // Show as exchange
  final VoidCallback? onAction;
  final bool disabled;

  const CouponCard({
    super.key,
    required this.coupon,
    this.actionText = '立即使用',
    this.showPoints = false,
    this.onAction,
    this.disabled = false,
  });

  @override
  Widget build(BuildContext context) {
    final used = coupon.isUsed || coupon.isExpired;
    final bgColor = coupon.type == 'location'
        ? AppColors.primaryGreen.withOpacity(0.08)
        : coupon.type == 'newuser'
            ? AppColors.primaryOrangeLight
            : Colors.orange.withOpacity(0.05);
    final accent = coupon.type == 'location'
        ? AppColors.primaryGreen
        : AppColors.primaryOrange;

    return Opacity(
      opacity: used && !showPoints ? 0.5 : 1.0,
      child: Container(
        height: 104,
        margin: const EdgeInsets.only(bottom: AppConstants.spacingMD),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppConstants.radiusMD),
          border: Border.all(color: AppColors.divider),
        ),
        child: Row(
          children: [
            // Left discount area (sawtooth style)
            Container(
              width: 100,
              decoration: BoxDecoration(
                color: bgColor,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(AppConstants.radiusMD),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    coupon.discountText,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: accent,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingXS),
                  Text(coupon.conditionText,
                    style: TextStyle(fontSize: 11, color: accent),
                  ),
                ],
              ),
            ),

            // Vertical divider with dots (sawtooth effect)
            Container(
              width: 1,
              color: AppColors.divider,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: List.generate(9, (_) => Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(
                    color: AppColors.bgPage,
                    shape: BoxShape.circle,
                  ),
                )),
              ),
            ),

            // Right content
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(AppConstants.spacingMD),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(coupon.title,
                                style: AppTextStyles.bodyMedium,
                                maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                            if (coupon.locationTag.isNotEmpty)
                              Text(coupon.locationTag,
                                style: const TextStyle(
                                  fontSize: 10, color: AppColors.primaryGreen,
                                  fontWeight: FontWeight.w500,
                                )),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(coupon.desc,
                          style: AppTextStyles.caption,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      ],
                    ),
                    Row(
                      children: [
                        Text(
                          showPoints
                              ? '需 ${FormatUtils.currency.simpleCurrencyFormat()} 置换'.replaceFirst(
                                  FormatUtils.currency.simpleCurrencyFormat(),
                                  '${coupon.pointsRequired} 积分')
                              : '有效期至 ${FormatUtils.formatDate(coupon.validTo)}',
                          style: AppTextStyles.small,
                        ),
                        const Spacer(),
                        if (!used || showPoints)
                          SizedBox(
                            height: 32,
                            child: OutlinedButton(
                              onPressed: disabled ? null : onAction,
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppConstants.spacingMD),
                                side: BorderSide(color: accent),
                                foregroundColor: accent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusSM),
                                ),
                                textStyle: const TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.w600),
                              ),
                              child: Text(used ? '已使用' : actionText!),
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
      ),
    );
  }
}
