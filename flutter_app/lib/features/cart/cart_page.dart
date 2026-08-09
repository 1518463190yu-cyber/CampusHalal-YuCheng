import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/empty_state.dart';
import '../../providers/cart_provider.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  bool _isEditing = false;
  String? _pickupTime;

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    if (cart.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('购物车')),
        body: EmptyState.cart(
          onAction: () => context.go('/stalls'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text('购物车 (${cart.itemCount})'),
        actions: [
          TextButton(
            onPressed: () => setState(() => _isEditing = !_isEditing),
            child: Text(_isEditing ? '完成' : '编辑',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.primaryGreen)),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppConstants.spacingLG),
              children: [
                // Stall info
                Row(
                  children: [
                    const Icon(Icons.store,
                      color: AppColors.primaryGreen, size: 18),
                    const SizedBox(width: AppConstants.spacingSM),
                    Text(cart.currentStallName ?? '',
                      style: AppTextStyles.bodyMedium),
                    const Spacer(),
                    if (_isEditing)
                      TextButton.icon(
                        onPressed: () {
                          context.read<CartProvider>().clear();
                        },
                        icon: const Icon(Icons.delete_outline, size: 16),
                        label: const Text('清空', style: TextStyle(
                          color: AppColors.error, fontSize: 13)),
                      ),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingMD),

                // Items
                ...cart.items.map((item) => _itemCard(item)),
                const SizedBox(height: AppConstants.spacingLG),

                // Pickup time
                Container(
                  padding: const EdgeInsets.all(AppConstants.spacingMD),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(AppConstants.radiusLG),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('⏰ 建议取餐时间',
                        style: AppTextStyles.bodyMedium),
                      const SizedBox(height: AppConstants.spacingSM),
                      SizedBox(
                        height: 38,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: AppConstants.pickupTimeSlots.length,
                          separatorBuilder: (_, __) =>
                            const SizedBox(width: AppConstants.spacingSM),
                          itemBuilder: (_, i) {
                            final time = AppConstants.pickupTimeSlots[i];
                            final selected = _pickupTime == time;
                            if (_pickupTime == null && i == 5) {
                              _pickupTime = time;
                            }
                            return GestureDetector(
                              onTap: () => setState(() => _pickupTime = time),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppConstants.spacingMD),
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.primaryGreen.withOpacity(0.1)
                                      : AppColors.bgPage,
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusSM),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.primaryGreen
                                        : AppColors.divider),
                                ),
                                alignment: Alignment.center,
                                child: Text(time,
                                  style: AppTextStyles.captionMedium.copyWith(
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
                ),
              ],
            ),
          ),

          // Bottom bar: price + checkout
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
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Text('商品小计', style: AppTextStyles.body),
                    const Spacer(),
                    Text(FormatUtils.formatCurrency(cart.subtotal),
                      style: AppTextStyles.bodyMedium),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingXS),
                Row(
                  children: [
                    Text('优惠券',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textSecondary)),
                    const Spacer(),
                    Text('去选择 >',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primaryGreen)),
                  ],
                ),
                const Divider(height: 24),
                Row(
                  children: [
                    const Text('合计', style: AppTextStyles.h3),
                    const Spacer(),
                    Text(FormatUtils.formatCurrency(cart.subtotal),
                      style: AppTextStyles.priceLarge),
                  ],
                ),
                const SizedBox(height: AppConstants.spacingMD),
                AppButton(
                  text: '去结算 (${cart.itemCount}件)',
                  onPressed: () {
                    context.push('/checkout?stallId=${cart.currentStallId}');
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _itemCard(CartItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppConstants.spacingSM),
      padding: const EdgeInsets.all(AppConstants.spacingMD),
      decoration: BoxDecoration(
        color: AppColors.bgCard,
        borderRadius: BorderRadius.circular(AppConstants.radiusLG),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppConstants.radiusMD),
            child: Image.network(item.foodImage,
              width: 64, height: 64, fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                Container(width: 64, height: 64,
                  color: AppColors.divider,
                  child: const Icon(Icons.fastfood,
                    color: AppColors.textHint, size: 28)),
            ),
          ),
          const SizedBox(width: AppConstants.spacingMD),
          Expanded(
            child: SizedBox(
              height: 64,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(child: Text(item.foodName,
                        style: AppTextStyles.bodyMedium,
                        maxLines: 1, overflow: TextOverflow.ellipsis)),
                      if (_isEditing)
                        GestureDetector(
                          onTap: () => context.read<CartProvider>()
                            .removeItem(item.foodId),
                          child: const Icon(Icons.close, size: 18,
                            color: AppColors.textHint),
                        ),
                    ],
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Text(FormatUtils.formatPrice(item.unitPrice),
                        style: AppTextStyles.price),
                      const Spacer(),
                      Container(
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.divider),
                          borderRadius: BorderRadius.circular(
                            AppConstants.radiusMD),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            _qtyBtn(Icons.remove,
                              () => context.read<CartProvider>()
                                .decrement(item.foodId)),
                            SizedBox(
                              width: 32,
                              child: Text('${item.quantity}',
                                style: AppTextStyles.bodyMedium,
                                textAlign: TextAlign.center),
                            ),
                            _qtyBtn(Icons.add,
                              () => context.read<CartProvider>()
                                .increment(item.foodId)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _qtyBtn(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 32, height: 32,
        child: Icon(icon, size: 16, color: AppColors.textSecondary),
      ),
    );
  }
}
