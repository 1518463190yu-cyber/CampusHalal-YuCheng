import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../providers/order_provider.dart';

class MerchantStatsPage extends StatelessWidget {
  const MerchantStatsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<OrderProvider>();
    final revenue = prov.todayRevenue;
    final orders = prov.todayOrderCount;
    final avgOrder = orders > 0 ? revenue / orders : 0.0;

    return Scaffold(
      appBar: AppBar(title: const Text('销售统计')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Today summary
            Container(
              width: double.infinity,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.calendar_today,
                        color: Colors.white70, size: 14),
                      const SizedBox(width: 6),
                      Text(FormatUtils.formatDate(DateTime.now()),
                        style: const TextStyle(color: Colors.white70,
                          fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: AppConstants.spacingSM),
                  const Text('今日营收',
                    style: TextStyle(color: Colors.white70, fontSize: 13)),
                  const SizedBox(height: 4),
                  Text(FormatUtils.formatCurrency(revenue),
                    style: const TextStyle(color: Colors.white,
                      fontSize: 36, fontWeight: FontWeight.bold)),
                  const SizedBox(height: AppConstants.spacingLG),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppConstants.spacingMD),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius:
                                BorderRadius.circular(AppConstants.radiusMD),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('$orders',
                                style: const TextStyle(color: Colors.white,
                                  fontSize: 22, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              const Text('订单数',
                                style: TextStyle(color: Colors.white70,
                                  fontSize: 11)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: AppConstants.spacingSM),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(AppConstants.spacingMD),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.12),
                            borderRadius:
                                BorderRadius.circular(AppConstants.radiusMD),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(FormatUtils.formatCurrency(avgOrder)
                                .replaceFirst('RM ', 'RM'),
                                style: const TextStyle(color: Colors.white,
                                  fontSize: 18, fontWeight: FontWeight.bold)),
                              const SizedBox(height: 2),
                              const Text('客单价',
                                style: TextStyle(color: Colors.white70,
                                  fontSize: 11)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacingLG),
            Text('📊 今日时段营收', style: AppTextStyles.h2),
            const SizedBox(height: AppConstants.spacingMD),

            // Bar chart
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingLG),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusLG),
              ),
              child: Column(
                children: [
                  const SizedBox(height: AppConstants.spacingLG),
                  SizedBox(
                    height: 180,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: _hourlyData.asMap().entries.map((e) {
                        final i = e.key;
                        final d = e.value;
                        final maxValue = 180.0;
                        final height = (d.revenue / 200) * maxValue;
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (i % 2 == 0)
                              Text('RM${d.revenue.toStringAsFixed(0)}',
                                style: const TextStyle(fontSize: 9,
                                  color: AppColors.textSecondary)),
                            const SizedBox(height: 4),
                            Container(
                              width: 22,
                              height: height,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: AppColors.gradientGreen,
                                  begin: Alignment.bottomCenter,
                                  end: Alignment.topCenter,
                                ),
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(4)),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(d.hour,
                              style: const TextStyle(fontSize: 10,
                                color: AppColors.textSecondary)),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: AppConstants.spacingLG),
            Text('🥘 热销菜品 TOP 5', style: AppTextStyles.h2),
            const SizedBox(height: AppConstants.spacingMD),
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusLG),
              ),
              child: Column(
                children: List.generate(_topFoods.length, (i) {
                  final f = _topFoods[i];
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(AppConstants.spacingMD),
                        child: Row(
                          children: [
                            Container(
                              width: 24, height: 24,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: i < 3
                                    ? AppColors.primaryOrangeLight
                                    : AppColors.bgPage,
                                shape: BoxShape.circle),
                              child: Text('${i + 1}',
                                style: TextStyle(fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: i < 3
                                      ? AppColors.primaryOrange
                                      : AppColors.textSecondary)),
                            ),
                            const SizedBox(width: AppConstants.spacingSM),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(f.name, style: AppTextStyles.bodyMedium),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Text('${f.qty}份 · 占比${f.pct}%',
                                        style: AppTextStyles.small),
                                      const Spacer(),
                                      SizedBox(
                                        width: 100,
                                        child: ClipRRect(
                                          borderRadius:
                                            BorderRadius.circular(4),
                                          child: LinearProgressIndicator(
                                            value: f.pct / 100,
                                            minHeight: 6,
                                            backgroundColor: AppColors.bgPage,
                                            valueColor:
                                              AlwaysStoppedAnimation(
                                                i < 3
                                                  ? AppColors.primaryOrange
                                                  : AppColors.primaryGreen),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (i != _topFoods.length - 1)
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

            const SizedBox(height: AppConstants.spacingXL),
          ],
        ),
      ),
    );
  }

  static const List<_HourData> _hourlyData = [
    _HourData('8', 30),
    _HourData('9', 85),
    _HourData('10', 95),
    _HourData('11', 160),
    _HourData('12', 195),
    _HourData('13', 140),
    _HourData('14', 55),
    _HourData('17', 75),
    _HourData('18', 180),
    _HourData('19', 120),
  ];

  static const List<_TopFood> _topFoods = [
    _TopFood('经典椰浆饭', 87, 28),
    _TopFood('拉茶 Teh Tarik', 65, 21),
    _TopFood('椰浆饭加炸鸡', 48, 15),
    _TopFood('咖喱鸡椰浆饭', 38, 12),
    _TopFood('奶茶冰', 29, 9),
  ];
}

class _HourData {
  final String hour;
  final double revenue;
  const _HourData(this.hour, this.revenue);
}

class _TopFood {
  final String name;
  final int qty;
  final int pct;
  const _TopFood(this.name, this.qty, this.pct);
}
