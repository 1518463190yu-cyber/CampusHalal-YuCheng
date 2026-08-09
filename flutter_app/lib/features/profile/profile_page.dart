import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../providers/user_provider.dart';
import '../../providers/order_provider.dart';
import '../../widgets/sheets/share_sheet.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<UserProvider>().user;
    final orderProv = context.watch<OrderProvider>();
    final pendingCount = orderProv.pendingPickup.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('个人中心'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingLG),
        child: Column(
          children: [
            // User info card
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingLG),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.primaryGreen,
                    AppColors.primaryGreenDark,
                  ],
                ),
                borderRadius: BorderRadius.circular(AppConstants.radiusXL),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundImage: NetworkImage(user?.avatarUrl ?? ''),
                    backgroundColor: Colors.white,
                    child: user?.avatarUrl == null
                        ? const Icon(Icons.person, size: 32)
                        : null,
                  ),
                  const SizedBox(width: AppConstants.spacingMD),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(user?.name ?? '同学',
                          style: const TextStyle(color: Colors.white,
                            fontSize: 18, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('学号: ${user?.studentId ?? '-'}',
                          style: const TextStyle(color: Colors.white70,
                            fontSize: 12)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text('🏫 ${user?.university ?? ''}',
                            style: const TextStyle(color: Colors.white,
                              fontSize: 11)),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => ShareSheet.show(
                      context, stallName: 'CampusHalal 校园点餐',
                      couponCode: 'STUDENT3'),
                    icon: const Icon(Icons.share, color: Colors.white),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacingLG),

            // Stats
            Container(
              padding: const EdgeInsets.symmetric(
                vertical: AppConstants.spacingLG),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(AppConstants.radiusLG),
              ),
              child: Row(
                children: [
                  _statItem(
                    value: '${orderProv.orders.length}',
                    label: '全部订单',
                    onTap: () => context.go('/orders'),
                  ),
                  _statItem(
                    value: '$pendingCount',
                    label: '待取餐',
                    badge: pendingCount > 0 ? '$pendingCount' : null,
                    onTap: () => context.go('/orders'),
                  ),
                  GestureDetector(
                    onTap: () => context.push('/profile/points'),
                    behavior: HitTestBehavior.opaque,
                    child: _statItem(
                      value: '${user?.points ?? 0}',
                      label: '积分',
                      color: AppColors.primaryOrange,
                      onTap: () => context.push('/profile/points'),
                    ),
                  ),
                  _statItem(
                    value: '${context.watch<UserProvider>().myCoupons.length}',
                    label: '优惠券',
                    onTap: () => context.go('/coupons'),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacingLG),

            // Order quick actions
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingLG),
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(AppConstants.radiusLG),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('我的订单', style: AppTextStyles.bodyMedium),
                  const SizedBox(height: AppConstants.spacingLG),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _quickAction(Icons.payment_outlined, '待支付', () {
                        context.go('/orders');
                      }),
                      _quickAction(Icons.timer_outlined, '待出餐', () {
                        context.go('/orders');
                      }),
                      _quickAction(Icons.confirmation_number_outlined,
                        '待取餐', () {
                        context.go('/orders');
                      }, badge: pendingCount > 0 ? pendingCount : null),
                      _quickAction(Icons.star_border, '已评价', () {
                        context.go('/orders');
                      }),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacingLG),

            // Menu list
            Container(
              decoration: BoxDecoration(
                color: AppColors.bgCard,
                borderRadius: BorderRadius.circular(AppConstants.radiusLG),
              ),
              child: Column(
                children: [
                  _menuItem(Icons.card_membership_outlined,
                    '积分中心', onTap: () =>
                      context.push('/profile/points'),
                    trailing: Text('${user?.points ?? 0} 积分',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primaryOrange))),
                  _menuItem(Icons.confirmation_number_outlined,
                    '优惠券', onTap: () => context.go('/coupons'),
                    trailing: Text(
                      '${context.watch<UserProvider>().myCoupons.length}张可用',
                      style: AppTextStyles.caption)),
                  _menuItem(Icons.location_on_outlined,
                    '收货地址/学校设置',
                    trailing: Text(user?.university ?? '',
                      style: AppTextStyles.caption)),
                  _menuItem(Icons.notifications_outlined,
                    '消息通知设置'),
                  _menuItem(Icons.privacy_tip_outlined,
                    '清真认证说明'),
                  _menuItem(Icons.help_outline,
                    '帮助与反馈'),
                  _menuItem(Icons.info_outline,
                    '关于 CampusHalal',
                    trailing: const Text('v1.0.0',
                      style: AppTextStyles.caption)),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacingLG),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  showDialog(context: context, builder: (_) => AlertDialog(
                    title: const Text('确定退出登录？'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context),
                        child: const Text('取消')),
                      ElevatedButton(
                        onPressed: () {
                          context.read<UserProvider>().logout();
                          Navigator.pop(context);
                          context.go('/login');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.error),
                        child: const Text('退出'),
                      ),
                    ],
                  ));
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppConstants.radiusMD)),
                ),
                child: const Text('退出登录'),
              ),
            ),
            const SizedBox(height: AppConstants.spacingXXL),
          ],
        ),
      ),
    );
  }

  Widget _statItem({
    required String value,
    required String label,
    String? badge,
    Color? color,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Text(value, style: TextStyle(
                  fontSize: 22, fontWeight: FontWeight.bold,
                  color: color ?? AppColors.textPrimary)),
                if (badge != null)
                  Positioned(
                    right: -14, top: -4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: AppColors.discountRed,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(badge,
                        style: const TextStyle(color: Colors.white,
                          fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(label, style: AppTextStyles.caption),
          ],
        ),
      ),
    );
  }

  Widget _quickAction(
    IconData icon, String label, VoidCallback onTap, {int? badge}) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: AppColors.bgPage,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.textSecondary),
              ),
              if (badge != null && badge > 0)
                Positioned(
                  right: -4, top: -4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: AppColors.discountRed,
                      shape: BoxShape.circle),
                    child: Text('$badge',
                      style: const TextStyle(color: Colors.white,
                        fontSize: 9, fontWeight: FontWeight.bold)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(label, style: AppTextStyles.small),
        ],
      ),
    );
  }

  Widget _menuItem(
    IconData icon, String title, {
    Widget? trailing, VoidCallback? onTap}) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: AppColors.primaryGreen.withOpacity(0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: AppColors.primaryGreenDark),
      ),
      title: Text(title, style: AppTextStyles.body),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailing != null) ...[
            trailing,
            const SizedBox(width: AppConstants.spacingSM),
          ],
          const Icon(Icons.arrow_forward_ios, size: 14,
            color: AppColors.textHint),
        ],
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingMD, vertical: 2),
    );
  }
}
