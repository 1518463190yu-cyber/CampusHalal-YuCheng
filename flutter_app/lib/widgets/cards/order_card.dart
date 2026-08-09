import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../models/order.dart';

class OrderCard extends StatelessWidget {
  final Order order;
  final bool isMerchant;
  final VoidCallback? onTap;

  const OrderCard({
    super.key,
    required this.order,
    this.isMerchant = false,
    this.onTap,
  });

  Color get _statusColor {
    switch (order.status) {
      case 0:
        return AppColors.warning;
      case 1:
        return AppColors.discountRed;
      case 2:
        return AppColors.warning;
      case 3:
        return AppColors.primaryGreen;
      case 4:
        return AppColors.textSecondary;
      case 5:
        return AppColors.textHint;
      default:
        return AppColors.textSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppConstants.spacingMD),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppConstants.radiusLG),
          border: Border.all(
            color: order.status == 1 && isMerchant
                ? AppColors.discountRed
                : AppColors.divider,
            width: order.status == 1 && isMerchant ? 1.5 : 1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.spacingMD),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Expanded(
                    child: Text(order.stallName, style: AppTextStyles.h3),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spacingSM, vertical: 4),
                    decoration: BoxDecoration(
                      color: _statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(AppConstants.radiusSM),
                    ),
                    child: Text(
                      order.statusText,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spacingSM),
              Text('订单号: ${order.orderNo}', style: AppTextStyles.caption),
              const SizedBox(height: AppConstants.spacingXS),
              Text(
                '下单时间: ${FormatUtils.formatDateTime(order.createdAt)}',
                style: AppTextStyles.small,
              ),
              const SizedBox(height: AppConstants.spacingMD),

              // Food items preview
              ...order.items.take(2).map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(AppConstants.radiusSM),
                          child: Image.network(item.foodImage,
                            width: 36, height: 36, fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                              Container(width: 36, height: 36,
                                color: AppColors.divider,
                                child: const Icon(Icons.fastfood, size: 18,
                                  color: AppColors.textHint)),
                          ),
                        ),
                        const SizedBox(width: AppConstants.spacingSM),
                        Expanded(child: Text(item.foodName,
                          style: AppTextStyles.body, maxLines: 1,
                          overflow: TextOverflow.ellipsis)),
                        Text('x${item.quantity}', style: AppTextStyles.caption),
                      ],
                    ),
                  )),
              if (order.items.length > 2)
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(
                    '+${order.items.length - 2} 件商品',
                    style: AppTextStyles.small,
                  ),
                ),

              const Divider(height: AppConstants.spacingLG),

              // Footer
              Row(
                children: [
                  Text('合计: ', style: AppTextStyles.caption),
                  Text(FormatUtils.formatCurrency(order.totalAmount),
                    style: AppTextStyles.price),
                  const Spacer(),
                  if (order.status == 3) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacingSM, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.primaryGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(AppConstants.radiusSM),
                      ),
                      child: Text(
                        '取餐码 ${order.pickupCode}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primaryGreenDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppConstants.spacingSM),
                  ],
                  Text('查看详情',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.primaryGreen)),
                  const SizedBox(width: 2),
                  const Icon(Icons.arrow_forward_ios,
                    size: 12, color: AppColors.primaryGreen),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
