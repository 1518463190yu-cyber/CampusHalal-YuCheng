import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../models/stall.dart';
import '../../models/food_item.dart';
import '../../widgets/cards/food_card.dart';
import '../../providers/cart_provider.dart';

class StallDetailPage extends StatefulWidget {
  final String stallId;

  const StallDetailPage({
    super.key,
    required this.stallId,
  });

  @override
  State<StallDetailPage> createState() => _StallDetailPageState();
}

class _StallDetailPageState extends State<StallDetailPage> {
  int _selectedCatIdx = 0;

  Stall? get _stall {
    try {
      return Stall.mockStalls.firstWhere((s) => s.id == widget.stallId);
    } catch (_) {
      return Stall.mockStalls.first;
    }
  }

  List<FoodItem> get _filteredFoods {
    if (_stall == null) return [];
    final foods = _stall!.foods;
    if (_selectedCatIdx == 0) return foods;
    final cat = AppConstants.foodCategories[_selectedCatIdx];
    return foods.where((f) => f.category == cat).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (_stall == null) {
      return const Scaffold(body: Center(child: Text('摊位不存在')));
    }
    final stall = _stall!;
    final cart = context.watch<CartProvider>();
    final sameStall = cart.currentStallId == null ||
        cart.currentStallId == stall.id;

    return Scaffold(
      backgroundColor: AppColors.bgPage,
      body: Stack(
        children: [
          CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 240,
                pinned: true,
                backgroundColor: AppColors.bgCard,
                leading: IconButton(
                  icon: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.arrow_back,
                      color: Colors.white, size: 18),
                  ),
                  onPressed: () => context.pop(),
                ),
                actions: [
                  IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.favorite_border,
                        color: Colors.white, size: 18),
                    ),
                    onPressed: () {},
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Image.network(
                    stall.imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppColors.divider,
                      alignment: Alignment.center,
                      child: Text(stall.categoryIcon,
                        style: const TextStyle(fontSize: 80)),
                    ),
                  ),
                ),
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(88),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(
                      AppConstants.spacingLG, AppConstants.spacingLG,
                      AppConstants.spacingLG, AppConstants.spacingLG,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.bgCard,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(AppConstants.radiusXL)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(stall.name, style: AppTextStyles.h1),
                        const SizedBox(height: AppConstants.spacingSM),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.primaryGreen.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text('清真认证',
                                style: TextStyle(fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primaryGreenDark)),
                            ),
                            const SizedBox(width: AppConstants.spacingSM),
                            const Icon(Icons.star, size: 14, color: Colors.amber),
                            const SizedBox(width: 2),
                            Text('${stall.rating}',
                              style: AppTextStyles.captionMedium),
                            const SizedBox(width: AppConstants.spacingMD),
                            Icon(Icons.location_on, size: 12,
                              color: AppColors.textSecondary),
                            Text('${stall.distanceKm}km',
                              style: AppTextStyles.caption),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spacingSM),
                        Row(
                          children: [
                            Icon(Icons.schedule, size: 14,
                              color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(stall.openHours,
                              style: AppTextStyles.caption),
                            const SizedBox(width: AppConstants.spacingMD),
                            Icon(Icons.timer_outlined, size: 14,
                              color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text('取餐约 ${stall.avgPickupTime}',
                              style: AppTextStyles.caption),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Food Category tabs (sliver persistent)
              SliverPersistentHeader(
                pinned: true,
                delegate: _SliverCategoryBar(
                  categories: AppConstants.foodCategories,
                  selectedIdx: _selectedCatIdx,
                  onSelect: (i) => setState(() => _selectedCatIdx = i),
                ),
              ),

              // Food list
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppConstants.spacingLG, AppConstants.spacingSM,
                  AppConstants.spacingLG, 120,
                ),
                sliver: _filteredFoods.isEmpty
                    ? const SliverFillRemaining(
                        child: Center(child: Text('该分类暂无菜品')))
                    : SliverList.separated(
                        itemCount: _filteredFoods.length,
                        separatorBuilder: (_, __) =>
                          const SizedBox(height: AppConstants.spacingSM),
                        itemBuilder: (_, i) {
                          final f = _filteredFoods[i];
                          final qty = cart.quantityOf(f.id);
                          return FoodCard(
                            food: f,
                            quantity: qty,
                            onAdd: () {
                              if (!sameStall && cart.isNotEmpty) {
                                _showClearCartConfirm(stall, f);
                              } else {
                                context.read<CartProvider>().addItem(
                                  stall: stall, food: f);
                              }
                            },
                            onIncrement: () =>
                              context.read<CartProvider>().increment(f.id),
                            onDecrement: () =>
                              context.read<CartProvider>().decrement(f.id),
                          );
                        },
                      ),
              ),
            ],
          ),

          // Cart Float
          if (cart.isNotEmpty && sameStall)
            Positioned(
              left: AppConstants.spacingLG,
              right: AppConstants.spacingLG,
              bottom: MediaQuery.of(context).padding.bottom +
                  AppConstants.spacingMD,
              child: _CartFloatBar(
                count: cart.itemCount,
                total: cart.subtotal,
                onCart: () => context.push('/cart'),
                onCheckout: () =>
                    context.push('/checkout?stallId=${stall.id}'),
              ),
            ),
        ],
      ),
    );
  }

  void _showClearCartConfirm(Stall stall, FoodItem food) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('更换摊位？'),
        content: Text(
          '购物车中已有其他摊位（${context.read<CartProvider>().currentStallName}）'
          '的商品，添加「${stall.name}」将清空购物车，是否继续？',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context),
            child: const Text('取消')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              final cart = context.read<CartProvider>();
              cart.clear();
              cart.addItem(stall: stall, food: food);
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
}

class _SliverCategoryBar extends SliverPersistentHeaderDelegate {
  final List<String> categories;
  final int selectedIdx;
  final ValueChanged<int> onSelect;

  _SliverCategoryBar({
    required this.categories,
    required this.selectedIdx,
    required this.onSelect,
  });

  @override
  double get minExtent => 52;
  @override
  double get maxExtent => 52;

  @override
  Widget build(_, double shrinkOffset, bool overlaps) {
    return Container(
      color: AppColors.bgCard,
      height: 52,
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingLG),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) =>
          const SizedBox(width: AppConstants.spacingSM),
        itemBuilder: (_, i) {
          final selected = i == selectedIdx;
          return GestureDetector(
            onTap: () => onSelect(i),
            behavior: HitTestBehavior.opaque,
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingMD),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.primaryGreen.withOpacity(0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(AppConstants.radiusFull),
              ),
              child: Text(
                categories[i],
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
                  color: selected
                      ? AppColors.primaryGreenDark
                      : AppColors.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  @override
  bool shouldRebuild(_SliverCategoryBar old) =>
      selectedIdx != old.selectedIdx;
}

class _CartFloatBar extends StatelessWidget {
  final int count;
  final double total;
  final VoidCallback onCart;
  final VoidCallback onCheckout;

  const _CartFloatBar({
    required this.count,
    required this.total,
    required this.onCart,
    required this.onCheckout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      padding: const EdgeInsets.only(left: AppConstants.spacingLG),
      decoration: BoxDecoration(
        color: AppColors.textPrimary,
        borderRadius: BorderRadius.circular(AppConstants.radiusFull),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withOpacity(0.3),
            blurRadius: 20, offset: const Offset(0, 8)),
        ],
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onCart,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.shopping_cart, color: Colors.white, size: 26),
                Positioned(
                  right: -8, top: -6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 1),
                    decoration: const BoxDecoration(
                      color: AppColors.discountRed, shape: BoxShape.circle),
                    child: Text('$count',
                      style: const TextStyle(color: Colors.white,
                        fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppConstants.spacingSM),
          const VerticalDivider(
            color: Colors.white24, width: 1,
            indent: 14, endIndent: 14),
          const SizedBox(width: AppConstants.spacingSM),
          Text(FormatUtils.formatCurrency(total),
            style: const TextStyle(color: Colors.white,
              fontSize: 18, fontWeight: FontWeight.bold)),
          const Spacer(),
          GestureDetector(
            onTap: onCheckout,
            child: Container(
              height: double.infinity,
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingLG),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen,
                borderRadius: BorderRadius.horizontal(
                  right: Radius.circular(AppConstants.radiusFull),
                ),
              ),
              alignment: Alignment.center,
              child: const Text('去结算',
                style: TextStyle(color: Colors.white,
                  fontSize: 15, fontWeight: FontWeight.w600)),
            ),
          ),
        ],
      ),
    );
  }
}
