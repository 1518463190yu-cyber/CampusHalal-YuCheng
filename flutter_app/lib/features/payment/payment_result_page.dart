import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../widgets/common/app_button.dart';
import '../../providers/order_provider.dart';
import '../../models/order.dart';

class PaymentResultPage extends StatefulWidget {
  final bool success;
  final String orderId;

  const PaymentResultPage({
    super.key,
    required this.success,
    required this.orderId,
  });

  @override
  State<PaymentResultPage> createState() => _PaymentResultPageState();
}

class _PaymentResultPageState extends State<PaymentResultPage> {
  bool _showNotification = false;

  @override
  void initState() {
    super.initState();
    if (widget.success) {
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) setState(() => _showNotification = true);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = context.watch<OrderProvider>().getById(widget.orderId) ??
        Order.mockOrders.first;

    return WillPopScope(
      onWillPop: () async {
        context.go('/home');
        return false;
      },
      child: Scaffold(
        body: Stack(
          children: [
            SafeArea(
              child: widget.success
                  ? _successBody(order)
                  : _failBody(),
            ),

            // Push notification overlay mock
            if (_showNotification)
              Positioned(
                top: 16, left: 16, right: 16,
                child: Material(
                  color: Colors.transparent,
                  child: _PushNotification(order: order,
                    onClose: () => setState(() => _showNotification = false)),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _successBody(Order order) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppConstants.spacingLG),
      child: Column(
        children: [
          const SizedBox(height: AppConstants.spacingXXL),

          // Success icon
          Container(
            width: 88, height: 88,
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: Icon(Icons.check_circle,
                size: 64, color: AppColors.success),
            ),
          ),
          const SizedBox(height: AppConstants.spacingLG),
          Text('支付成功！', style: AppTextStyles.h1),
          const SizedBox(height: AppConstants.spacingSM),
          Text(FormatUtils.formatCurrency(order.totalAmount),
            style: AppTextStyles.priceLarge),
          const SizedBox(height: AppConstants.spacingXS),
          Text('订单号: ${order.orderNo}',
            style: AppTextStyles.caption),
          const SizedBox(height: AppConstants.spacingXL),

          // Pickup code
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppConstants.spacingLG),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppConstants.radiusXL),
              border: Border.all(
                color: AppColors.primaryGreen.withOpacity(0.3)),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryGreen.withOpacity(0.08),
                  blurRadius: 24, offset: const Offset(0, 8)),
              ],
            ),
            child: Column(
              children: [
                const Text('您的取餐码',
                  style: AppTextStyles.bodyMedium),
                const SizedBox(height: AppConstants.spacingLG),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  decoration: BoxDecoration(
                    color: AppColors.primaryGreen.withOpacity(0.08),
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusLG),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(order.pickupCode,
                      style: AppTextStyles.pickupCode.copyWith(
                        letterSpacing: 12),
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
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusMD),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: QrImageView(
                    data: 'CH-PICKUP-${order.id}-${order.pickupCode}',
                    version: QrVersions.auto,
                    eyeStyle: const QrEyeStyle(
                      eyeShape: QrEyeShape.square,
                      color: AppColors.primaryGreenDark,
                    ),
                    dataModuleStyle: const QrDataModuleStyle(
                      dataModuleShape: QrDataModuleShape.square,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spacingMD),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.timer_outlined, size: 16,
                      color: AppColors.textSecondary),
                    const SizedBox(width: 6),
                    Text('请于 ${order.pickupTime} 前到 ${order.stallName} 取餐',
                      style: AppTextStyles.caption),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingSM),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.copy, size: 16),
                      label: const Text('复制取餐码'),
                    ),
                    const SizedBox(width: AppConstants.spacingMD),
                    TextButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.save_alt, size: 16),
                      label: const Text('保存图片'),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: AppConstants.spacingXXL),
          Row(
            children: [
              Expanded(child: AppButton.secondary(
                text: '返回首页',
                onPressed: () => context.go('/home'),
              )),
              const SizedBox(width: AppConstants.spacingMD),
              Expanded(
                child: AppButton(
                  text: '查看订单',
                  onPressed: () {
                    context.go('/orders');
                    Future.microtask(() =>
                      context.push('/orders/detail/${order.id}'));
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spacingLG),
          Text('恭喜获得 ${order.pointsEarned} 积分 🎉',
            style: AppTextStyles.caption.copyWith(
              color: AppColors.primaryOrange)),
        ],
      ),
    );
  }

  Widget _failBody() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spacingLG),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 88, height: 88,
              decoration: BoxDecoration(
                color: AppColors.error.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Center(
                child: Icon(Icons.cancel, size: 64, color: AppColors.error),
              ),
            ),
            const SizedBox(height: AppConstants.spacingLG),
            Text('支付失败', style: AppTextStyles.h1),
            const SizedBox(height: AppConstants.spacingSM),
            const Text('请检查网络后重试，或更换支付方式',
              style: AppTextStyles.body,
              textAlign: TextAlign.center),
            const SizedBox(height: AppConstants.spacingXXL * 2),
            AppButton(text: '重新支付', onPressed: () => context.pop()),
            const SizedBox(height: AppConstants.spacingMD),
            AppButton.secondary(
              text: '返回首页',
              onPressed: () => context.go('/home'),
            ),
          ],
        ),
      ),
    );
  }
}

class _PushNotification extends StatelessWidget {
  final Order order;
  final VoidCallback onClose;

  const _PushNotification({required this.order, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: -1, end: 0),
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutBack,
      builder: (_, value, child) {
        return Transform.translate(
          offset: Offset(0, value * 200),
          child: child,
        );
      },
      child: Dismissible(
        key: Key('push-${order.id}'),
        direction: DismissDirection.up,
        onDismissed: (_) => onClose(),
        child: Container(
          padding: const EdgeInsets.all(AppConstants.spacingMD),
          decoration: BoxDecoration(
            color: AppColors.textPrimary,
            borderRadius: BorderRadius.circular(AppConstants.radiusLG),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20, offset: const Offset(0, 8)),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 44, height: 44,
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: const Icon(Icons.restaurant,
                  color: AppColors.primaryGreen),
              ),
              const SizedBox(width: AppConstants.spacingMD),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('CampusHalal',
                      style: TextStyle(color: Colors.white,
                        fontSize: 12, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 2),
                    Text('餐品准备中 · 取餐码 ${order.pickupCode}',
                      style: const TextStyle(color: Colors.white,
                        fontSize: 13)),
                    const SizedBox(height: 2),
                    Text('预计 ${order.pickupTime} 可取餐',
                      style: TextStyle(color: Colors.white.withOpacity(0.6),
                        fontSize: 11)),
                  ],
                ),
              ),
              GestureDetector(
                onTap: onClose,
                child: const Icon(Icons.close,
                  color: Colors.white70, size: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
