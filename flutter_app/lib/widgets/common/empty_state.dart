import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';

class EmptyState extends StatelessWidget {
  final String icon;
  final String title;
  final String? desc;
  final String? actionText;
  final VoidCallback? onAction;

  const EmptyState({
    super.key,
    this.icon = '📭',
    required this.title,
    this.desc,
    this.actionText,
    this.onAction,
  });

  factory EmptyState.cart({VoidCallback? onAction}) => EmptyState(
        icon: '🛒',
        title: '购物车空空如也',
        desc: '快去挑选喜欢的美食吧~',
        actionText: '去逛逛',
        onAction: onAction,
      );

  factory EmptyState.orders({VoidCallback? onAction}) => EmptyState(
        icon: '📋',
        title: '暂无订单',
        desc: '完成下第一笔订单吧',
        actionText: '去点餐',
        onAction: onAction,
      );

  factory EmptyState.coupons() => const EmptyState(
        icon: '🎟️',
        title: '暂无优惠券',
        desc: '下单积累积分可兑换更多优惠券',
      );

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingXL * 2,
          vertical: AppConstants.spacingXXL,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(icon, style: const TextStyle(fontSize: 72)),
            const SizedBox(height: AppConstants.spacingLG),
            Text(title, style: AppTextStyles.h3),
            if (desc != null) ...[
              const SizedBox(height: AppConstants.spacingSM),
              Text(desc!, style: AppTextStyles.caption, textAlign: TextAlign.center),
            ],
            if (actionText != null && onAction != null) ...[
              const SizedBox(height: AppConstants.spacingLG),
              SizedBox(
                width: 160,
                child: ElevatedButton(
                  onPressed: onAction,
                  child: Text(actionText!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
