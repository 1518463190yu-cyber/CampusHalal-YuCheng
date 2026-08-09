import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_input.dart';
import '../../providers/cart_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/user_provider.dart';
import '../../models/coupon.dart';

class CheckoutPage extends StatefulWidget {
  final String stallId;

  const CheckoutPage({
    super.key,
    required this.stallId,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  String _pickupTime = AppConstants.pickupTimeSlots[5]; // 12:30 default
  final _remarkCtrl = TextEditingController();
  Coupon? _selectedCoupon;
  bool _submitting = false;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final coupons = context.watch<UserProvider>().myCoupons.where((c) {
      if (c.isUsed || c.isExpired) return false;
      return cart.subtotal >= c.minPurchase;
    }).toList();
    final discount = _selectedCoupon?.isPercentage ?? false
        ? cart.subtotal * ((_selectedCoupon!.discountPct) / 100)
        : (_selectedCoupon?.discountAmount ?? 0);
    final total = cart.subtotal - discount;

    return Scaffold(
      appBar: AppBar(title: const Text('确认订单')),
      body: cart.isEmpty
          ? const Center(child: Text('购物车是空的'))
          : Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppConstants.spacingLG),
                    children: [
                      // Pickup info
                      _infoCard(
                        icon: '📍',
                        title: '取餐信息',
                        children: [
                          _infoRow('摊位',
                            cart.currentStallName ?? '-'),
                          const SizedBox(height: AppConstants.spacingSM),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('取餐时间',
                                style: AppTextStyles.caption),
                              const SizedBox(height: AppConstants.spacingXS),
                              SizedBox(
                                height: 36,
                                child: ListView.separated(
                                  scrollDirection: Axis.horizontal,
                                  itemCount:
                                      AppConstants.pickupTimeSlots.length,
                                  separatorBuilder: (_, __) =>
                                    const SizedBox(width: 6),
                                  itemBuilder: (_, i) {
                                    final time =
                                        AppConstants.pickupTimeSlots[i];
                                    final selected = _pickupTime == time;
                                    return GestureDetector(
                                      onTap: () =>
                                        setState(() => _pickupTime = time),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? AppColors.primaryGreen
                                                  .withOpacity(0.1)
                                              : AppColors.bgPage,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          border: Border.all(
                                            color: selected
                                                ? AppColors.primaryGreen
                                                : AppColors.divider),
                                        ),
                                        child: Text(time,
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: selected
                                                ? FontWeight.w600
                                                : FontWeight.normal,
                                            color: selected
                                                ? AppColors.primaryGreenDark
                                                : AppColors.textSecondary)),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spacingSM),
                          AppInput(
                            label: '备注',
                            hint: '如有特殊要求请填写（少辣、不要葱等）',
                            controller: _remarkCtrl,
                            maxLines: 2,
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingMD),

                      // Coupon
                      _infoCard(
                        icon: '🎟️',
                        title: '优惠券',
                        children: [
                          GestureDetector(
                            onTap: () => _showCouponSheet(coupons),
                            behavior: HitTestBehavior.opaque,
                            child: Row(
                              children: [
                                if (_selectedCoupon == null)
                                  Text('${coupons.length}张可用',
                                    style: AppTextStyles.body)
                                else
                                  Expanded(
                                    child: Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: AppColors.discountRed
                                                .withOpacity(0.1),
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            _selectedCoupon!.discountText,
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.discountRed),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(child: Text(
                                          _selectedCoupon!.title,
                                          style: AppTextStyles.body,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis)),
                                      ],
                                    ),
                                  ),
                                const Spacer(),
                                if (discount > 0) ...[
                                  Text('-${FormatUtils.formatPrice(discount)}',
                                    style: AppTextStyles.bodyMedium.copyWith(
                                      color: AppColors.discountRed)),
                                  const SizedBox(width: AppConstants.spacingSM),
                                ],
                                if (_selectedCoupon != null)
                                  GestureDetector(
                                    onTap: () =>
                                      setState(() => _selectedCoupon = null),
                                    child: const Icon(Icons.close,
                                      size: 18, color: AppColors.textHint),
                                  )
                                else
                                  const Icon(Icons.arrow_forward_ios,
                                    size: 14, color: AppColors.textSecondary),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingMD),

                      // Items
                      _infoCard(
                        icon: '🛒',
                        title: '商品明细',
                        children: [
                          ...cart.items.map((item) => Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppConstants.spacingSM),
                            child: Row(
                              children: [
                                Expanded(child: Text(item.foodName,
                                  style: AppTextStyles.body)),
                                Text('x${item.quantity}',
                                  style: AppTextStyles.caption),
                                const SizedBox(width: AppConstants.spacingLG),
                                Text(FormatUtils.formatPrice(item.totalPrice),
                                  style: AppTextStyles.bodyMedium),
                              ],
                            ),
                          )),
                        ],
                      ),
                      const SizedBox(height: AppConstants.spacingMD),

                      // Fee breakdown
                      Container(
                        padding: const EdgeInsets.all(AppConstants.spacingMD),
                        decoration: BoxDecoration(
                          color: AppColors.bgCard,
                          borderRadius:
                              BorderRadius.circular(AppConstants.radiusLG),
                        ),
                        child: Column(
                          children: [
                            _feeRow('商品小计',
                              FormatUtils.formatCurrency(cart.subtotal)),
                            const SizedBox(height: AppConstants.spacingSM),
                            if (discount > 0) ...[
                              _feeRow(
                                '优惠券抵扣',
                                '-${FormatUtils.formatCurrency(discount)}',
                                isDiscount: true),
                              const SizedBox(height: AppConstants.spacingSM),
                            ],
                            const Divider(),
                            const SizedBox(height: AppConstants.spacingXS),
                            Row(
                              children: [
                                const Text('应付金额', style: AppTextStyles.h3),
                                const Spacer(),
                                Text(FormatUtils.formatCurrency(total),
                                  style: AppTextStyles.priceLarge),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Submit
                Container(
                  padding: EdgeInsets.fromLTRB(
                    AppConstants.spacingLG,
                    AppConstants.spacingMD,
                    AppConstants.spacingLG,
                    MediaQuery.of(context).padding.bottom +
                        AppConstants.spacingMD,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.bgCard,
                    boxShadow: [
                      BoxShadow(color: Color(0x10000000), blurRadius: 10),
                    ],
                  ),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('应付', style: AppTextStyles.caption),
                          Text(FormatUtils.formatCurrency(total),
                            style: AppTextStyles.priceLarge),
                        ],
                      ),
                      const SizedBox(width: AppConstants.spacingLG),
                      Expanded(
                        child: AppButton(
                          text: '提交订单',
                          isLoading: _submitting,
                          onPressed: () async =>
                            await _submitOrder(total, discount),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _infoCard({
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
              Text(icon, style: const TextStyle(fontSize: 18)),
              const SizedBox(width: AppConstants.spacingSM),
              Text(title, style: AppTextStyles.bodyMedium),
            ],
          ),
          const SizedBox(height: AppConstants.spacingMD),
          ...children,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      children: [
        Text(label, style: AppTextStyles.caption),
        const Spacer(),
        Text(value, style: AppTextStyles.bodyMedium),
      ],
    );
  }

  Widget _feeRow(String label, String value, {bool isDiscount = false}) {
    return Row(
      children: [
        Text(label, style: AppTextStyles.caption),
        const Spacer(),
        Text(value,
          style: AppTextStyles.body.copyWith(
            color: isDiscount ? AppColors.discountRed : null)),
      ],
    );
  }

  Future<void> _submitOrder(double total, double discount) async {
    final cart = context.read<CartProvider>();
    final user = context.read<UserProvider>().user;
    if (user == null) {
      context.go('/login');
      return;
    }
    setState(() => _submitting = true);
    final orderId = context.read<OrderProvider>().createOrder(
      userId: user.id,
      stallId: widget.stallId,
      stallName: cart.currentStallName!,
      items: cart.items,
      subtotal: cart.subtotal,
      couponDiscount: discount,
      couponId: _selectedCoupon?.id ?? '',
      pickupTime: _pickupTime,
      remark: _remarkCtrl.text,
    );
    if (_selectedCoupon != null) {
      context.read<UserProvider>().redeemCoupon(_selectedCoupon!.id);
    }
    setState(() => _submitting = false);
    if (mounted) {
      cart.clear();
      context.push('/payment?orderId=$orderId&amount=$total');
    }
  }

  void _showCouponSheet(List<Coupon> coupons) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => StatefulBuilder(
        builder: (_, setSheet) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.7,
            decoration: const BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppConstants.radiusXL)),
            ),
            padding: const EdgeInsets.all(AppConstants.spacingLG),
            child: Column(
              children: [
                Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(color: AppColors.divider,
                    borderRadius: BorderRadius.circular(2)),
                ),
                const SizedBox(height: AppConstants.spacingMD),
                Text('选择优惠券', style: AppTextStyles.h2),
                const SizedBox(height: AppConstants.spacingLG),
                Expanded(
                  child: coupons.isEmpty
                      ? const Center(child: Text('暂无可用优惠券'))
                      : ListView(
                          children: coupons.map((c) {
                            final selected = _selectedCoupon?.id == c.id;
                            return GestureDetector(
                              onTap: () {
                                setSheet(() => _selectedCoupon = c);
                                setState(() {});
                                Navigator.pop(context);
                              },
                              child: Container(
                                margin: const EdgeInsets.only(
                                  bottom: AppConstants.spacingSM),
                                padding:
                                    const EdgeInsets.all(AppConstants.spacingMD),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.primaryGreen.withOpacity(0.05)
                                      : AppColors.bgPage,
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusMD),
                                  border: Border.all(color: selected
                                      ? AppColors.primaryGreen
                                      : AppColors.divider),
                                ),
                                child: Row(
                                  children: [
                                    Text(c.discountText,
                                      style: TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.bold,
                                        color: c.type == 'location'
                                            ? AppColors.primaryGreen
                                            : AppColors.primaryOrange)),
                                    const SizedBox(width: AppConstants.spacingMD),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(c.title,
                                            style: AppTextStyles.bodyMedium),
                                          const SizedBox(height: 2),
                                          Text(c.conditionText,
                                            style: AppTextStyles.caption),
                                        ],
                                      ),
                                    ),
                                    if (selected)
                                      const Icon(Icons.check_circle,
                                        color: AppColors.primaryGreen),
                                  ],
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
