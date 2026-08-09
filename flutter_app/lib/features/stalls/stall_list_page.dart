import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../models/stall.dart';
import '../../widgets/common/app_input.dart';
import '../../widgets/cards/stall_card.dart';
import '../../providers/cart_provider.dart';

class StallListPage extends StatefulWidget {
  const StallListPage({super.key});

  @override
  State<StallListPage> createState() => _StallListPageState();
}

class _StallListPageState extends State<StallListPage> {
  String _selectedCategory = 'all';
  String _keyword = '';
  final _searchCtrl = TextEditingController();

  List<Stall> get _filtered {
    var list = Stall.mockStalls;
    if (_selectedCategory != 'all') {
      final cat = AppConstants.stallCategories.firstWhere(
        (c) => c['id'] == _selectedCategory)['name'];
      list = list.where((s) => s.category == cat).toList();
    }
    if (_keyword.isNotEmpty) {
      list = list.where((s) =>
        s.name.toLowerCase().contains(_keyword.toLowerCase()) ||
        s.category.toLowerCase().contains(_keyword.toLowerCase()),
      ).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('全部摊位'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppConstants.spacingLG, 0,
              AppConstants.spacingLG, AppConstants.spacingMD,
            ),
            child: AppInput(
              hint: '🔍 搜索摊位名称或菜品',
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _keyword = v),
              textInputAction: TextInputAction.search,
            ),
          ),

          // Category tabs
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingLG),
              children: AppConstants.stallCategories.map((c) =>
                Padding(
                  padding: const EdgeInsets.only(right: AppConstants.spacingSM),
                  child: _categoryChip(
                    label: c['name'],
                    icon: c['icon'],
                    selected: _selectedCategory == c['id'],
                    onTap: () => setState(() => _selectedCategory = c['id']),
                  ),
                )).toList(),
            ),
          ),
          const SizedBox(height: AppConstants.spacingMD),

          Expanded(
            child: _filtered.isEmpty
                ? const Center(child: Text('暂无匹配的摊位'))
                : ListView(
                    padding: const EdgeInsets.fromLTRB(
                      AppConstants.spacingLG, 0,
                      AppConstants.spacingLG, 100,
                    ),
                    children: _filtered.map((s) =>
                      StallCard(stall: s,
                        onTap: () => context.push('/stalls/detail/${s.id}'),
                      )).toList(),
                  ),
          ),
        ],
      ),

      // Cart floating
      floatingActionButton: cart.isEmpty
          ? null
          : _CartFloat(
              count: cart.itemCount,
              total: cart.subtotal,
              onTap: () => context.push('/cart'),
            ),
    );
  }

  Widget _categoryChip({
    required String label,
    required String icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingMD, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primaryGreen : AppColors.bgCard,
          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
          border: Border.all(
            color: selected ? AppColors.primaryGreen : AppColors.divider),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            Text(label,
              style: AppTextStyles.bodyMedium.copyWith(
                color: selected ? Colors.white : AppColors.textPrimary,
                fontSize: 13,
              )),
          ],
        ),
      ),
    );
  }
}

class _CartFloat extends StatelessWidget {
  final int count;
  final double total;
  final VoidCallback onTap;

  const _CartFloat({
    required this.count,
    required this.total,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: MediaQuery.of(context).size.width - 32,
        height: 56,
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spacingLG),
        decoration: BoxDecoration(
          color: AppColors.textPrimary,
          borderRadius: BorderRadius.circular(AppConstants.radiusFull),
          boxShadow: [
            BoxShadow(
              color: AppColors.textPrimary.withOpacity(0.3),
              blurRadius: 20, offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            Stack(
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
            const SizedBox(width: AppConstants.spacingMD),
            const Text('购物车',
              style: TextStyle(color: Colors.white, fontSize: 14)),
            const Spacer(),
            Text('RM ${total.toStringAsFixed(2)}',
              style: const TextStyle(color: Colors.white,
                fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(width: AppConstants.spacingSM),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primaryGreen,
                borderRadius: BorderRadius.circular(AppConstants.radiusFull),
              ),
              child: const Text('去结算',
                style: TextStyle(color: Colors.white,
                  fontSize: 13, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}
