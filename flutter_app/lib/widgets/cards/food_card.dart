import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/format_utils.dart';
import '../../core/constants/app_constants.dart';
import '../../models/food_item.dart';

class FoodCard extends StatelessWidget {
  final FoodItem food;
  final int quantity;
  final VoidCallback? onAdd;
  final VoidCallback? onIncrement;
  final VoidCallback? onDecrement;
  final VoidCallback? onTap;

  const FoodCard({
    super.key,
    required this.food,
    this.quantity = 0,
    this.onAdd,
    this.onIncrement,
    this.onDecrement,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spacingMD),
        decoration: BoxDecoration(
          color: AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppConstants.radiusLG),
        ),
        child: Row(
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(AppConstants.radiusMD),
              child: Image.network(
                food.imageUrl,
                width: AppConstants.foodCardImageSize,
                height: AppConstants.foodCardImageSize,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: AppConstants.foodCardImageSize,
                  height: AppConstants.foodCardImageSize,
                  color: AppColors.divider,
                  child: const Icon(Icons.fastfood, color: AppColors.textHint),
                ),
              ),
            ),
            const SizedBox(width: AppConstants.spacingMD),

            // Info
            Expanded(
              child: SizedBox(
                height: AppConstants.foodCardImageSize,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Name + badges
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            food.name,
                            style: AppTextStyles.h3,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (food.isBestSeller)
                          _badge('热销', AppColors.discountRed),
                        if (food.isNew)
                          _badge('新品', AppColors.primaryOrange),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spacingXS),

                    // Description
                    Expanded(
                      child: Text(
                        food.description,
                        style: AppTextStyles.caption,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),

                    // Price + add button
                    Row(
                      children: [
                        if (food.discountPct > 0) ...[
                          Text(
                            FormatUtils.formatPrice(food.price),
                            style: AppTextStyles.caption.copyWith(
                              decoration: TextDecoration.lineThrough,
                              color: AppColors.textHint,
                            ),
                          ),
                          const SizedBox(width: AppConstants.spacingXS),
                        ],
                        Text(
                          FormatUtils.formatPrice(food.finalPrice),
                          style: AppTextStyles.price,
                        ),
                        const Spacer(),
                        if (quantity == 0)
                          _addButton()
                        else
                          _quantityButtons(),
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

  Widget _badge(String text, Color color) {
    return Container(
      margin: const EdgeInsets.only(left: AppConstants.spacingXS),
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingSM,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.radiusSM),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  Widget _addButton() {
    return GestureDetector(
      onTap: onAdd,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: AppColors.primaryGreen,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(Icons.add, color: Colors.white, size: 18),
      ),
    );
  }

  Widget _quantityButtons() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.divider),
        borderRadius: BorderRadius.circular(AppConstants.radiusMD),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _iconBtn(Icons.remove, AppColors.textSecondary, onDecrement),
          Container(
            width: 32,
            alignment: Alignment.center,
            child: Text(
              '$quantity',
              style: AppTextStyles.bodyMedium,
            ),
          ),
          _iconBtn(Icons.add, AppColors.primaryGreen, onIncrement),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, Color color, VoidCallback? onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 32,
        height: 28,
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}
