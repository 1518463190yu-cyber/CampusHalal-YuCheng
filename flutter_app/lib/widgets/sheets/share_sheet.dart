import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';

class ShareSheet extends StatelessWidget {
  final String stallName;
  final String? couponCode;
  final double? savedAmount;

  const ShareSheet({
    super.key,
    required this.stallName,
    this.couponCode,
    this.savedAmount,
  });

  static Future<void> show(
    BuildContext context, {
    required String stallName,
    String? couponCode,
    double? savedAmount,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => ShareSheet(
        stallName: stallName,
        couponCode: couponCode,
        savedAmount: savedAmount,
      ),
    );
  }

  String get shareText {
    final base = '🎓 CampusHalal 校园点餐推荐\n'
        '🍽️ 【$stallName】味道超赞，价格实惠！\n'
        '⏰ 提前下单免排队，15分钟取餐！\n'
        '${couponCode != null ? '\n🎟️ 专属优惠码 $couponCode，下单立减RM3' : ''}'
        '${savedAmount != null ? '\n💰 我已省 RM${savedAmount!.toStringAsFixed(2)}，你也快来吧！' : ''}';
    return base;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppConstants.radiusXL),
        ),
      ),
      padding: EdgeInsets.only(
        left: AppConstants.spacingLG,
        right: AppConstants.spacingLG,
        top: AppConstants.spacingLG,
        bottom: MediaQuery.of(context).padding.bottom + AppConstants.spacingLG,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40, height: 4,
            decoration: BoxDecoration(
              color: AppColors.divider,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: AppConstants.spacingLG),
          Text('分享给同学', style: AppTextStyles.h2),
          const SizedBox(height: AppConstants.spacingSM),
          Text('邀请好友一起享受校园美食优惠',
            style: AppTextStyles.caption),
          const SizedBox(height: AppConstants.spacingXL),

          // Share buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _shareItem(
                icon: '💬', name: 'WhatsApp',
                color: const Color(0xFF25D366),
                onTap: () {
                  Navigator.pop(context);
                  Share.share(shareText);
                },
              ),
              _shareItem(
                icon: '📸', name: 'Instagram',
                color: const Color(0xFFE1306C),
                onTap: () {
                  Navigator.pop(context);
                  Share.share(shareText);
                },
              ),
              _shareItem(
                icon: '💬', name: 'WeChat',
                color: const Color(0xFF07C160),
                onTap: () {
                  Navigator.pop(context);
                  Share.share(shareText);
                },
              ),
              _shareItem(
                icon: '🔗', name: '复制链接',
                color: AppColors.primaryGreen,
                onTap: () {
                  Navigator.pop(context);
                  // Clipboard.setData(ClipboardData(text: shareText));
                  Share.share(shareText);
                },
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingXL),

          // Preview card
          Container(
            padding: const EdgeInsets.all(AppConstants.spacingMD),
            decoration: BoxDecoration(
              color: AppColors.bgPage,
              borderRadius: BorderRadius.circular(AppConstants.radiusLG),
            ),
            child: Row(
              children: [
                Container(
                  width: 56, height: 56,
                  decoration: BoxDecoration(
                    color: AppColors.primaryOrangeLight,
                    borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                  ),
                  alignment: Alignment.center,
                  child: const Text('🍛', style: TextStyle(fontSize: 28)),
                ),
                const SizedBox(width: AppConstants.spacingMD),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(stallName, style: AppTextStyles.bodyMedium),
                      const SizedBox(height: 2),
                      Text('清真认证 · 15分钟取餐',
                        style: AppTextStyles.caption),
                      if (couponCode != null) ...[
                        const SizedBox(height: 4),
                        Text('🎟️ 专属优惠码 $couponCode',
                          style: AppTextStyles.captionMedium.copyWith(
                            color: AppColors.discountRed)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: AppConstants.spacingXL),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.divider),
                foregroundColor: AppColors.textSecondary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusMD),
                ),
              ),
              child: const Text('取消'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shareItem({
    required String icon,
    required String name,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56, height: 56,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppConstants.radiusLG),
            ),
            alignment: Alignment.center,
            child: Text(icon, style: const TextStyle(fontSize: 28)),
          ),
          const SizedBox(height: AppConstants.spacingSM),
          Text(name, style: AppTextStyles.caption),
        ],
      ),
    );
  }
}
