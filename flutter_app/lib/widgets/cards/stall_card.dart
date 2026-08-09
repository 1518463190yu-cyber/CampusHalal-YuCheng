import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../models/stall.dart';

class StallCard extends StatelessWidget {
  final Stall stall;
  final bool isCompact;
  final VoidCallback? onTap;

  const StallCard({
    super.key,
    required this.stall,
    this.isCompact = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: isCompact ? _compact() : _full(),
    );
  }

  Widget _full() {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingMD),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppConstants.radiusLG),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingMD),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppConstants.radiusMD),
              child: Image.network(
                stall.imageUrl,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  width: 80, height: 80, color: AppColors.divider,
                  child: Text(stall.categoryIcon, style: const TextStyle(fontSize: 36),
                    textAlign: TextAlign.center),
                ),
              ),
            ),
            const SizedBox(width: AppConstants.spacingMD),
            Expanded(
              child: SizedBox(
                height: 80,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(stall.name, style: AppTextStyles.h3,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                        ),
                        Icon(Icons.star, size: 14, color: Colors.amber),
                        const SizedBox(width: 2),
                        Text('${stall.rating}', style: AppTextStyles.captionMedium),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spacingXS),
                    Row(
                      children: [
                        if (stall.isHalalCertified) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primaryGreen.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Text('清真', style: TextStyle(
                              fontSize: 10, fontWeight: FontWeight.w600,
                              color: AppColors.primaryGreenDark,
                            )),
                          ),
                          const SizedBox(width: AppConstants.spacingSM),
                        ],
                        Text('${stall.categoryIcon} ${stall.category}',
                          style: AppTextStyles.caption),
                      ],
                    ),
                    const Spacer(),
                    Text('📍 ${stall.locationTag.isNotEmpty ? stall.locationTag : '${stall.distanceKm}km'} · ${stall.avgPickupTime}',
                      style: AppTextStyles.caption),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _compact() {
    return Container(
      width: 140,
      margin: const EdgeInsets.only(right: AppConstants.spacingMD),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppConstants.radiusLG),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppConstants.radiusLG),
            ),
            child: Image.network(
              stall.imageUrl,
              width: 140, height: 100, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 140, height: 100, color: AppColors.divider,
                alignment: Alignment.center,
                child: Text(stall.categoryIcon, style: const TextStyle(fontSize: 44)),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppConstants.spacingSM),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(stall.name, style: AppTextStyles.bodyMedium,
                  maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Icon(Icons.star, size: 12, color: Colors.amber),
                    const SizedBox(width: 2),
                    Text('${stall.rating}', style: AppTextStyles.small),
                    const SizedBox(width: AppConstants.spacingSM),
                    Text('${stall.distanceKm}km', style: AppTextStyles.small),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
