import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../widgets/cards/order_card.dart';
import '../../widgets/common/empty_state.dart';
import '../../providers/order_provider.dart';

class OrdersPage extends StatefulWidget {
  const OrdersPage({super.key});

  @override
  State<OrdersPage> createState() => _OrdersPageState();
}

class _OrdersPageState extends State<OrdersPage>
  with SingleTickerProviderStateMixin {

  late final TabController _tabCtrl;
  final _tabs = const ['待取餐', '已完成', '已取消'];

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orderProv = context.watch<OrderProvider>();
    final lists = [
      orderProv.pendingPickup,
      orderProv.completed,
      orderProv.cancelled,
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('我的订单'),
        bottom: TabBar(
          controller: _tabCtrl,
          tabs: _tabs.map((t) => Tab(text: t)).toList(),
          labelStyle: AppTextStyles.bodyMedium,
          unselectedLabelStyle: AppTextStyles.body,
          labelColor: AppColors.primaryGreen,
          unselectedLabelColor: AppColors.textSecondary,
          indicatorColor: AppColors.primaryGreen,
          indicatorSize: TabBarIndicatorSize.label,
          dividerHeight: 1,
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: List.generate(_tabs.length, (i) {
          final list = lists[i];
          if (list.isEmpty) {
            return EmptyState.orders(
              onAction: () => context.go('/stalls'),
            );
          }
          return RefreshIndicator(
            onRefresh: () async =>
              await Future.delayed(const Duration(milliseconds: 600)),
            child: ListView(
              padding: const EdgeInsets.all(AppConstants.spacingLG),
              children: list.map((o) => OrderCard(
                order: o,
                onTap: () => context.push('/orders/detail/${o.id}'),
              )).toList(),
            ),
          );
        }),
      ),
    );
  }
}
