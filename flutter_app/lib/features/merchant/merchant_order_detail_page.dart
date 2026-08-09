import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../providers/order_provider.dart';
import '../../models/order.dart';

class MerchantOrderDetailPage extends StatefulWidget {
  final String orderId;

  const MerchantOrderDetailPage({
    super.key,
    required this.orderId,
  });

  @override
  State<MerchantOrderDetailPage> createState() =>
    _MerchantOrderDetailPageState();
}

class _MerchantOrderDetailPageState extends State<MerchantOrderDetailPage> {
  @override
  Widget build(BuildContext context) {
    final order = Order.merchantMockOrders.firstWhere(
      (o) => o.id == widget.orderId,
      orElse: () => Order.merchantMockOrders.first,
    );
    final now = DateTime.now();
    final minsAgo = now.difference(order.createdAt).inMinutes;
    final prov = context.read<OrderProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('订单详情')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status banner
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingMD),
              decoration: BoxDecoration(
                color: _statusColor(order.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.radiusLG),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: _statusColor(order.status),
                      shape: BoxShape.circle),
                    child: Icon(_statusIcon(order.status),
                      color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: AppConstants.spacingMD),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(order.statusText,
                          style: TextStyle(fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: _statusColor(order.status))),
                        const SizedBox(height: 2),
                        Text('${minsAgo}分钟前下单',
                          style: AppTextStyles.caption),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spacingLG),

            // Pickup code big
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingLG),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusXL),
                border: Border.all(color: AppColors.divider),
              ),
              child: Column(
                children: [
                  const Text('取餐码', style: AppTextStyles.bodyMedium),
                  const SizedBox(height: AppConstants.spacingMD),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 24, horizontal: 32),
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(AppConstants.radiusLG),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(order.pickupCode,
                        style: AppTextStyles.pickupCode.copyWith(
                          letterSpacing: 12))),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingMD),
                  SizedBox(
                    width: 160, height: 160,
                    child: QrImageView(
                      data: 'CH-PICKUP-${order.id}-${order.pickupCode}',
                      version: QrVersions.auto,
                      eyeStyle: const QrEyeStyle(
                        eyeShape: QrEyeShape.square,
                        color: AppColors.primaryGreenDark),
                    ),
                  ),
                  const SizedBox(height: AppConstants.spacingSM),
                  Text('学生取餐时间：${order.pickupTime}',
                    style: AppTextStyles.caption),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spacingLG),

            // Customer / items
            _section('🍽️ 菜品明细',
              children: order.items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(item.foodImage,
                        width: 48, height: 48, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 48, height: 48,
                          color: AppColors.divider,
                          child: const Icon(Icons.restaurant,
                            size: 22, color: AppColors.textHint))),
                    ),
                    const SizedBox(width: AppConstants.spacingSM),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(item.foodName, style: AppTextStyles.bodyMedium),
                        const SizedBox(height: 2),
                        Text(FormatUtils.formatPrice(item.unitPrice),
                          style: AppTextStyles.caption),
                      ],
                    )),
                    Text('x${item.quantity}',
                      style: AppTextStyles.caption),
                    const SizedBox(width: AppConstants.spacingMD),
                    Text(FormatUtils.formatPrice(item.totalPrice),
                      style: AppTextStyles.bodyMedium),
                  ],
                ),
              )).toList(),
            ),
            if (order.remark.isNotEmpty) ...[
              const SizedBox(height: AppConstants.spacingSM),
              _section('📝 客户备注',
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppConstants.spacingMD),
                    decoration: BoxDecoration(
                      color: AppColors.primaryOrangeLight,
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusMD),
                    ),
                    child: Text(order.remark,
                      style: AppTextStyles.bodyMedium.copyWith(
                        color: AppColors.primaryOrange)),
                  ),
                ],
              ),
            ],
            const SizedBox(height: AppConstants.spacingLG),

            // Fee / info
            _section('💵 订单金额',
              children: [
                _row('商品小计', FormatUtils.formatCurrency(order.subtotal)),
                const SizedBox(height: 8),
                if (order.couponDiscount > 0) ...[
                  _row('优惠券',
                    '-${FormatUtils.formatCurrency(order.couponDiscount)}',
                    valueColor: AppColors.discountRed),
                  const SizedBox(height: 8),
                ],
                const Divider(height: 16),
                Row(
                  children: [
                    const Text('订单收入', style: AppTextStyles.h3),
                    const Spacer(),
                    Text(FormatUtils.formatCurrency(order.totalAmount),
                      style: AppTextStyles.priceLarge),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingLG),
            _section('📋 订单信息',
              children: [
                _row('订单号', order.orderNo),
                const SizedBox(height: 8),
                _row('下单时间', FormatUtils.formatDateTime(order.createdAt)),
                const SizedBox(height: 8),
                _row('取餐时间', order.pickupTime),
              ],
            ),

            const SizedBox(height: AppConstants.spacingXXL * 2),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppConstants.spacingLG, AppConstants.spacingSM,
            AppConstants.spacingLG, AppConstants.spacingMD),
          child: _buildActionButton(order.status, order.id, prov),
        ),
      ),
    );
  }

  Widget _section(String title, {required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMD),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusLG),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.bodyMedium),
          const SizedBox(height: AppConstants.spacingMD),
          ...children,
        ],
      ),
    );
  }

  Widget _row(String label, String value, {Color? valueColor}) {
    return Row(
      children: [
        SizedBox(width: 80, child: Text(label, style: AppTextStyles.caption)),
        Expanded(child: Text(value,
          style: AppTextStyles.bodyMedium.copyWith(color: valueColor))),
      ],
    );
  }

  Widget _buildActionButton(int status, String orderId, OrderProvider prov) {
    switch (status) {
      case 1:
        return ElevatedButton(
          onPressed: () {
            prov.merchantAccept(orderId);
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.discountRed,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusMD)),
          ),
          child: const Text('确认接单'),
        );
      case 2:
        return ElevatedButton(
          onPressed: () {
            prov.merchantMarkReady(orderId);
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.warning,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusMD)),
          ),
          child: const Text('已出餐，通知取餐'),
        );
      case 3:
        return ElevatedButton(
          onPressed: () {
            prov.merchantComplete(orderId);
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryGreen,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.radiusMD)),
          ),
          child: const Text('学生已取餐，完成订单'),
        );
      default:
        return const SizedBox.shrink();
    }
  }

  Color _statusColor(int status) {
    switch (status) {
      case 1: return AppColors.discountRed;
      case 2: return AppColors.warning;
      case 3: return AppColors.primaryGreen;
      default: return AppColors.textSecondary;
    }
  }

  IconData _statusIcon(int status) {
    switch (status) {
      case 1: return Icons.notifications_active;
      case 2: return Icons.timer;
      case 3: return Icons.confirmation_number;
      default: return Icons.check_circle;
    }
  }
}
