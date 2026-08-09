import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../widgets/sheets/share_sheet.dart';
import '../../providers/order_provider.dart';
import '../../models/order.dart';

class OrderDetailPage extends StatefulWidget {
  final String orderId;

  const OrderDetailPage({
    super.key,
    required this.orderId,
  });

  @override
  State<OrderDetailPage> createState() => _OrderDetailPageState();
}

class _OrderDetailPageState extends State<OrderDetailPage> {
  @override
  Widget build(BuildContext context) {
    final order = context.watch<OrderProvider>().getById(widget.orderId) ??
        Order.mockOrders.first;
    final isPending = order.status == 3;
    final statusColor = _statusColor(order.status);

    return Scaffold(
      appBar: AppBar(
        title: const Text('订单详情'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => ShareSheet.show(context,
              stallName: order.stallName,
              savedAmount: order.couponDiscount > 0 ? order.couponDiscount : null),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppConstants.spacingLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status header
            Container(
              padding: const EdgeInsets.all(AppConstants.spacingMD),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.08),
                borderRadius: BorderRadius.circular(AppConstants.radiusLG),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: statusColor, shape: BoxShape.circle),
                    child: Icon(_statusIcon(order.status),
                      color: Colors.white, size: 20),
                  ),
                  const SizedBox(width: AppConstants.spacingMD),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(order.statusText, style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold,
                        color: statusColor)),
                      const SizedBox(height: 2),
                      if (isPending)
                        Text('预计取餐时间 ${order.pickupTime}',
                          style: AppTextStyles.caption)
                      else
                        Text('下单时间 ${FormatUtils.formatDateTime(order.createdAt)}',
                          style: AppTextStyles.caption),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spacingLG),

            // Pickup Code (if pending)
            if (isPending)
              _buildPickupCode(order),
            if (isPending)
              const SizedBox(height: AppConstants.spacingLG),

            // Pickup info
            _sectionCard(
              icon: '📍',
              title: '取餐信息',
              children: [
                _row('摊位', order.stallName),
                const SizedBox(height: 10),
                _row('取餐时间', order.pickupTime),
                if (order.remark.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  _row('备注', order.remark),
                ],
              ],
            ),
            const SizedBox(height: AppConstants.spacingMD),

            // Items
            _sectionCard(
              icon: '🛒',
              title: '商品明细',
              children: order.items.map((item) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(item.foodImage,
                        width: 40, height: 40, fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 40, height: 40, color: AppColors.divider,
                          child: const Icon(Icons.fastfood, size: 18,
                            color: AppColors.textHint)),
                        ),
                    ),
                    const SizedBox(width: AppConstants.spacingSM),
                    Expanded(child: Text(item.foodName,
                      style: AppTextStyles.body,
                      maxLines: 1, overflow: TextOverflow.ellipsis)),
                    Text('x${item.quantity}',
                      style: AppTextStyles.caption),
                    const SizedBox(width: AppConstants.spacingLG),
                    Text(FormatUtils.formatPrice(item.totalPrice),
                      style: AppTextStyles.bodyMedium),
                  ],
                ),
              )).toList(),
            ),
            const SizedBox(height: AppConstants.spacingMD),

            // Fee breakdown
            _sectionCard(
              icon: '💰',
              title: '费用明细',
              children: [
                _row('商品小计', FormatUtils.formatCurrency(order.subtotal)),
                const SizedBox(height: 10),
                if (order.couponDiscount > 0) ...[
                  _row('优惠券',
                    '-${FormatUtils.formatCurrency(order.couponDiscount)}',
                    valueColor: AppColors.discountRed),
                  const SizedBox(height: 10),
                ],
                if (order.paymentMethod.isNotEmpty) ...[
                  _row('支付方式', order.paymentMethod),
                  const SizedBox(height: 10),
                ],
                const Divider(height: 20),
                Row(
                  children: [
                    const Text('实付金额', style: AppTextStyles.bodyBold),
                    const Spacer(),
                    Text(FormatUtils.formatCurrency(order.totalAmount),
                      style: AppTextStyles.price),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    const Text('获得积分', style: AppTextStyles.caption),
                    const Spacer(),
                    Text('+${order.pointsEarned}',
                      style: AppTextStyles.captionMedium.copyWith(
                        color: AppColors.primaryOrange)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spacingMD),

            // Order info
            _sectionCard(
              icon: '📋',
              title: '订单信息',
              children: [
                _row('订单号', order.orderNo),
                const SizedBox(height: 10),
                _row('创建时间', FormatUtils.formatDateTime(order.createdAt)),
                const SizedBox(height: 10),
                _row('取餐码', order.pickupCode,
                  valueColor: AppColors.primaryGreen),
              ],
            ),

            const SizedBox(height: AppConstants.spacingXXL),
          ],
        ),
      ),
      bottomNavigationBar: isPending
          ? SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spacingLG, 0,
                  AppConstants.spacingLG, AppConstants.spacingMD),
                child: OutlinedButton.icon(
                  onPressed: () => ShareSheet.show(context,
                    stallName: order.stallName,
                    savedAmount: order.couponDiscount > 0
                        ? order.couponDiscount : null),
                  icon: const Icon(Icons.share, size: 18),
                  label: const Text('分享取餐码给同学帮取'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryGreen,
                    side: const BorderSide(color: AppColors.primaryGreen),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusMD),
                    ),
                  ),
                ),
              ),
            )
          : null,
    );
  }

  Widget _buildPickupCode(Order order) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.spacingLG),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.radiusXL),
        border: Border.all(color: AppColors.primaryGreen.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          const Text('取餐码', style: AppTextStyles.bodyMedium),
          const SizedBox(height: AppConstants.spacingMD),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.primaryGreen.withOpacity(0.08),
              borderRadius: BorderRadius.circular(AppConstants.radiusLG),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(order.pickupCode,
                style: AppTextStyles.pickupCode.copyWith(letterSpacing: 12),
                textAlign: TextAlign.center),
            ),
          ),
          const SizedBox(height: AppConstants.spacingLG),
          Container(
            width: AppConstants.qrCodeSize,
            height: AppConstants.qrCodeSize,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppConstants.radiusMD),
              border: Border.all(color: AppColors.divider),
            ),
            child: QrImageView(
              data: 'CH-PICKUP-${order.id}-${order.pickupCode}',
              version: QrVersions.auto,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: AppColors.primaryGreenDark),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: AppColors.textPrimary),
            ),
          ),
          const SizedBox(height: AppConstants.spacingSM),
          const Text('📸 截图保存，取餐时出示',
            style: AppTextStyles.caption),
        ],
      ),
    );
  }

  Widget _sectionCard({
    required String icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingMD),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppConstants.radiusLG),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(icon, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Text(title, style: AppTextStyles.bodyMedium),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMD),
          ...children,
        ],
      ),
    );
  }

  Widget _row(String label, String value, {Color? valueColor}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 72, child: Text(label,
          style: AppTextStyles.caption)),
        Expanded(child: Text(value,
          style: AppTextStyles.bodyMedium.copyWith(
            color: valueColor))),
      ],
    );
  }

  Color _statusColor(int status) {
    switch (status) {
      case 1: return AppColors.warning;
      case 2: return AppColors.warning;
      case 3: return AppColors.primaryGreen;
      case 4: return AppColors.textSecondary;
      case 5: return AppColors.textHint;
      default: return AppColors.warning;
    }
  }

  IconData _statusIcon(int status) {
    switch (status) {
      case 1: return Icons.timer_outlined;
      case 2: return Icons.restaurant;
      case 3: return Icons.confirmation_number;
      case 4: return Icons.check_circle;
      case 5: return Icons.cancel;
      default: return Icons.payment;
    }
  }
}
