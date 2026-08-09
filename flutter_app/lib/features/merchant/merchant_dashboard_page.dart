import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../providers/order_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/order.dart';

class MerchantDashboardPage extends StatefulWidget {
  const MerchantDashboardPage({super.key});

  @override
  State<MerchantDashboardPage> createState() => _MerchantDashboardPageState();
}

class _MerchantDashboardPageState extends State<MerchantDashboardPage>
  with SingleTickerProviderStateMixin {

  late final TabController _tabCtrl;
  bool _isOpen = true;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 4, vsync: this, initialIndex: 0);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderProv = context.watch<OrderProvider>();
    final user = context.watch<UserProvider>().user;

    final tabsData = [
      {
        'label': '新订单',
        'list': orderProv.merchantNewOrders,
        'badge': orderProv.merchantNewOrders.length,
        'badgeColor': AppColors.discountRed,
      },
      {
        'label': '待出餐',
        'list': orderProv.merchantPreparingOrders,
        'badge': orderProv.merchantPreparingOrders.length,
        'badgeColor': AppColors.warning,
      },
      {
        'label': '待取餐',
        'list': orderProv.merchantReadyOrders,
        'badge': orderProv.merchantReadyOrders.length,
        'badgeColor': AppColors.primaryGreen,
      },
      {
        'label': '已完成',
        'list': orderProv.merchantCompletedOrders,
        'badge': null,
        'badgeColor': AppColors.textSecondary,
      },
    ];

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user?.name ?? '商家', style: AppTextStyles.h3),
            Row(
              children: [
                Container(
                  width: 8, height: 8,
                  decoration: BoxDecoration(
                    color: _isOpen ? AppColors.success : AppColors.error,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(_isOpen ? '营业中' : '已打烊',
                  style: AppTextStyles.caption.copyWith(
                    color: _isOpen ? AppColors.success : AppColors.error)),
              ],
            ),
          ],
        ),
        actions: [
          Switch(
            value: _isOpen,
            activeColor: AppColors.success,
            onChanged: (v) => setState(() => _isOpen = v),
          ),
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications_outlined),
                if (orderProv.merchantNewOrders.isNotEmpty)
                  Positioned(
                    right: 0, top: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: AppColors.discountRed,
                        shape: BoxShape.circle),
                      child: Text('${orderProv.merchantNewOrders.length}',
                        style: const TextStyle(color: Colors.white,
                          fontSize: 8, fontWeight: FontWeight.bold)),
                    ),
                  ),
              ],
            ),
            onPressed: () {},
          ),
          PopupMenuButton<String>(
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'stats',
                child: Row(children: const [
                  Icon(Icons.bar_chart, size: 18),
                  SizedBox(width: 8),
                  Text('销售统计'),
                ]),
              ),
              PopupMenuItem(
                value: 'logout',
                child: Row(children: const [
                  Icon(Icons.logout, size: 18),
                  SizedBox(width: 8),
                  Text('退出登录'),
                ]),
              ),
            ],
            onSelected: (v) {
              if (v == 'stats') {
                context.push('/merchant/dashboard/stats');
              } else if (v == 'logout') {
                context.read<UserProvider>().logout();
                context.go('/merchant/login');
              }
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Stats cards
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.spacingLG, AppConstants.spacingMD,
              AppConstants.spacingLG, 0,
            ),
            child: Row(
              children: [
                _statCard(
                  label: '今日订单',
                  value: '${orderProv.todayOrderCount}',
                  icon: Icons.receipt_long,
                  color: AppColors.primaryGreen,
                ),
                const SizedBox(width: AppConstants.spacingSM),
                _statCard(
                  label: '今日营收',
                  value: FormatUtils.formatCurrency(orderProv.todayRevenue)
                      .replaceFirst('RM ', 'RM'),
                  icon: Icons.attach_money,
                  color: AppColors.primaryOrange,
                ),
                const SizedBox(width: AppConstants.spacingSM),
                _statCard(
                  label: '待出餐',
                  value: '${orderProv.merchantPreparingOrders.length +
                      orderProv.merchantNewOrders.length}',
                  icon: Icons.timer_outlined,
                  color: AppColors.warning,
                  onTap: () => context.push('/merchant/dashboard/stats'),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppConstants.spacingMD),

          // Tabs
          TabBar(
            controller: _tabCtrl,
            isScrollable: true,
            tabs: tabsData.map((t) {
              final badge = t['badge'] as int?;
              return Tab(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(t['label'] as String),
                    if (badge != null && badge > 0) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: t['badgeColor'] as Color,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text('$badge',
                          style: const TextStyle(color: Colors.white,
                            fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ],
                ),
              );
            }).toList(),
            labelStyle: AppTextStyles.bodyMedium,
            unselectedLabelStyle: AppTextStyles.body,
            labelColor: AppColors.textPrimary,
            unselectedLabelColor: AppColors.textSecondary,
            indicatorColor: AppColors.primaryGreen,
            indicatorSize: TabBarIndicatorSize.label,
            dividerHeight: 1,
          ),

          Expanded(
            child: TabBarView(
              controller: _tabCtrl,
              children: tabsData.map((t) {
                final list = t['list'] as List<Order>;
                if (list.isEmpty) {
                  return const Center(child:
                    Text('暂无订单', style: AppTextStyles.body));
                }
                return ListView(
                  padding: const EdgeInsets.all(AppConstants.spacingLG),
                  children: list.map((o) =>
                    _orderCard(o,
                      onTap: () =>
                        context.push('/merchant/dashboard/order/${o.id}'))
                  ).toList(),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _statCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(AppConstants.spacingMD),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppConstants.radiusLG),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8, offset: const Offset(0, 2)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(height: AppConstants.spacingSM),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(value,
                  style: AppTextStyles.h3.copyWith(height: 1.2))),
              const SizedBox(height: 2),
              Text(label, style: AppTextStyles.small.copyWith(
                color: AppColors.textSecondary)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _orderCard(Order order, {required VoidCallback onTap}) {
    final isNew = order.status == 1;
    final now = DateTime.now();
    final minsAgo = now.difference(order.createdAt).inMinutes;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppConstants.spacingSM),
        padding: const EdgeInsets.all(AppConstants.spacingMD),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppConstants.radiusLG),
          border: Border.all(
            color: isNew ? AppColors.discountRed : AppColors.divider,
            width: isNew ? 1.5 : 1),
          boxShadow: isNew
              ? [BoxShadow(
                  color: AppColors.discountRed.withOpacity(0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4))]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (isNew)
                  Container(
                    margin: const EdgeInsets.only(right: AppConstants.spacingSM),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.discountRed,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text('${minsAgo}分钟前',
                      style: const TextStyle(color: Colors.white,
                        fontSize: 10, fontWeight: FontWeight.w600)),
                  ),
                const Spacer(),
                Text('#${order.orderNo.substring(order.orderNo.length - 6)}',
                  style: AppTextStyles.caption),
              ],
            ),
            const SizedBox(height: AppConstants.spacingSM),
            Text('${order.items.first.foodName}'
              '${order.items.length > 1 ? ' 等${order.items.length}件' : ''}',
              style: AppTextStyles.bodyMedium),
            const SizedBox(height: 4),
            Text('取餐码: ${order.pickupCode} · ${order.pickupTime}',
              style: AppTextStyles.caption),
            if (order.remark.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('📝 ${order.remark}',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.warning)),
            ],
            const SizedBox(height: AppConstants.spacingSM),
            Row(
              children: [
                Text(FormatUtils.formatCurrency(order.totalAmount),
                  style: AppTextStyles.price),
                const Spacer(),
                if (order.status == 1) ...[
                  SizedBox(
                    height: 36,
                    child: OutlinedButton(
                      onPressed: () {},
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.spacingMD),
                        side: const BorderSide(
                          color: AppColors.textHint),
                        foregroundColor: AppColors.textSecondary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSM)),
                      ),
                      child: const Text('详情'),
                    ),
                  ),
                  const SizedBox(width: AppConstants.spacingSM),
                  SizedBox(
                    height: 36,
                    child: ElevatedButton(
                      onPressed: () {
                        context.read<OrderProvider>().merchantAccept(order.id);
                        FluttertoastShow.show('已确认接单');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.discountRed,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.spacingLG),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSM)),
                        elevation: 0,
                      ),
                      child: const Text('接单'),
                    ),
                  ),
                ] else if (order.status == 2)
                  SizedBox(
                    height: 36,
                    child: ElevatedButton(
                      onPressed: () {
                        context.read<OrderProvider>().merchantMarkReady(order.id);
                        FluttertoastShow.show('已通知学生可取餐');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.warning,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.spacingLG),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSM)),
                        elevation: 0,
                      ),
                      child: const Text('出餐完成'),
                    ),
                  )
                else if (order.status == 3)
                  SizedBox(
                    height: 36,
                    child: ElevatedButton(
                      onPressed: () {
                        context.read<OrderProvider>().merchantComplete(order.id);
                        FluttertoastShow.show('订单已完成');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppConstants.spacingLG),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusSM)),
                        elevation: 0,
                      ),
                      child: const Text('确认已取餐'),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// Helper toast util inline for merchant pages
class FluttertoastShow {
  static void show(String msg) {
    // Using debug print as fallback; in real app would use fluttertoast
    debugPrint('[TOAST] $msg');
  }
}
