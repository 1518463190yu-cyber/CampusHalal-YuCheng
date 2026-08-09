export 'home_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../models/stall.dart';
import '../../models/coupon.dart';
import '../../widgets/cards/stall_card.dart';

class HomeTabPage extends StatefulWidget {
  const HomeTabPage({super.key});

  @override
  State<HomeTabPage> createState() => _HomeTabPageState();
}

class _HomeTabPageState extends State<HomeTabPage> {
  final _banners = const [
    _BannerData('🎉 新用户立减RM3', '首单无门槛立减', Color(0xFF6366F1)),
    _BannerData('🌙 斋月特别套餐', '多款套餐优惠15%', AppColors.primaryGreen),
    _BannerData('☀️ 午餐时段', '11-13点下单 积分双倍', AppColors.primaryOrange),
  ];

  final _stalls = Stall.mockStalls;
  final _hotStalls = Stall.mockStalls.take(4).toList();
  final _nearbyCoupons = Coupon.mockCoupons.where((c) => c.type == 'location').toList();

  int _currentBanner = 0;
  final _pageCtrl = PageController(viewportFraction: 0.9);

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: const [
                Icon(Icons.location_on, size: 16, color: AppColors.primaryGreen),
                SizedBox(width: 4),
                Text('马来亚大学 UM',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                SizedBox(width: 4),
                Icon(Icons.keyboard_arrow_down, size: 16,
                  color: AppColors.textSecondary),
              ],
            ),
            Text('你好，余同学 👋',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold,
                color: AppColors.textPrimary)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: AppColors.textPrimary),
            onPressed: () => context.go('/stalls'),
          ),
          IconButton(
            icon: Stack(
              children: [
                const Icon(Icons.notifications_outlined,
                  color: AppColors.textPrimary),
                Positioned(
                  right: 0, top: 0,
                  child: Container(
                    width: 8, height: 8,
                    decoration: const BoxDecoration(
                      color: AppColors.error, shape: BoxShape.circle),
                  ),
                ),
              ],
            ),
            onPressed: () {},
          ),
        ],
        toolbarHeight: 72,
      ),
      body: RefreshIndicator(
        color: AppColors.primaryGreen,
        onRefresh: () async =>
            await Future.delayed(const Duration(milliseconds: 800)),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(0, AppConstants.spacingMD, 0, 80),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 定位优惠券入口
              if (_nearbyCoupons.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingLG),
                  child: _locationCouponBanner(_nearbyCoupons.first),
                ),
              const SizedBox(height: AppConstants.spacingLG),

              // Banner Carousel
              _buildBannerCarousel(),
              const SizedBox(height: AppConstants.spacingLG),

              // Categories quick select
              _buildCategoryQuickSelect(),
              const SizedBox(height: AppConstants.spacingLG),

              // Hot stalls (horizontal scroll)
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingLG),
                child: _sectionHeader('🔥 热门推荐', onMore: () =>
                  context.go('/stalls')),
              ),
              const SizedBox(height: AppConstants.spacingMD),
              SizedBox(
                height: 180,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spacingLG),
                  children: _hotStalls.map((s) =>
                    StallCard(stall: s, isCompact: true,
                      onTap: () => context.push('/home/stall-detail/${s.id}'))
                  ).toList(),
                ),
              ),
              const SizedBox(height: AppConstants.spacingLG),

              // Nearby stalls list
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingLG),
                child: _sectionHeader('🍽️ 附近摊位', onMore: () =>
                  context.go('/stalls')),
              ),
              const SizedBox(height: AppConstants.spacingMD),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingLG),
                child: Column(
                  children: _stalls.map((s) =>
                    StallCard(stall: s,
                      onTap: () => context.push('/home/stall-detail/${s.id}'))
                  ).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _locationCouponBanner(Coupon coupon) {
    return GestureDetector(
      onTap: () => context.go('/coupons'),
      child: Container(
        padding: const EdgeInsets.all(AppConstants.spacingMD),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.primaryGreen, AppColors.primaryGreenDark],
          ),
          borderRadius: BorderRadius.circular(AppConstants.radiusLG),
        ),
        child: Row(
          children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.location_on,
                color: Colors.white, size: 24),
            ),
            const SizedBox(width: AppConstants.spacingMD),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('📍 本校专属优惠券',
                    style: TextStyle(color: Colors.white,
                      fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 2),
                  Text('${coupon.title} · ${coupon.discountText}',
                    style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text('立即领取',
                style: TextStyle(color: AppColors.primaryGreenDark,
                  fontWeight: FontWeight.w600, fontSize: 12)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBannerCarousel() {
    return Column(
      children: [
        SizedBox(
          height: 120,
          child: PageView.builder(
            controller: _pageCtrl,
            onPageChanged: (i) => setState(() => _currentBanner = i),
            itemCount: _banners.length,
            itemBuilder: (_, i) {
              final b = _banners[i];
              return Container(
                margin: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spacingSM),
                decoration: BoxDecoration(
                  color: b.color,
                  borderRadius: BorderRadius.circular(AppConstants.radiusLG),
                ),
                padding: const EdgeInsets.all(AppConstants.spacingLG),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b.title,
                      style: AppTextStyles.h3.copyWith(color: Colors.white)),
                    const SizedBox(height: AppConstants.spacingXS),
                    Text(b.subtitle,
                      style: AppTextStyles.caption.copyWith(
                        color: Colors.white.withOpacity(0.85))),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spacingMD, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text('去看看 →',
                        style: TextStyle(color: Colors.white, fontSize: 11,
                          fontWeight: FontWeight.w500)),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppConstants.spacingSM),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(_banners.length, (i) =>
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: _currentBanner == i ? 20 : 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 2),
              decoration: BoxDecoration(
                color: _currentBanner == i
                    ? AppColors.primaryGreen : AppColors.divider,
                borderRadius: BorderRadius.circular(3),
              ),
            )).toList(),
        ),
      ],
    );
  }

  Widget _buildCategoryQuickSelect() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.spacingLG),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: AppConstants.stallCategories.skip(1).take(6).map((c) {
          return GestureDetector(
            onTap: () => context.go('/stalls'),
            child: Column(
              children: [
                Container(
                  width: 52, height: 52,
                  decoration: BoxDecoration(
                    color: AppColors.primaryOrangeLight.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  alignment: Alignment.center,
                  child: Text(c['icon'], style: const TextStyle(fontSize: 24)),
                ),
                const SizedBox(height: AppConstants.spacingXS),
                Text(c['name'], style: AppTextStyles.small),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _sectionHeader(String title, {VoidCallback? onMore}) {
    return Row(
      children: [
        Text(title, style: AppTextStyles.h2),
        const Spacer(),
        if (onMore != null)
          GestureDetector(
            onTap: onMore,
            child: Row(
              children: [
                Text('更多', style: AppTextStyles.caption.copyWith(
                  color: AppColors.textSecondary)),
                const SizedBox(width: 2),
                const Icon(Icons.arrow_forward_ios, size: 12,
                  color: AppColors.textSecondary),
              ],
            ),
          ),
      ],
    );
  }
}

class _BannerData {
  final String title;
  final String subtitle;
  final Color color;
  const _BannerData(this.title, this.subtitle, this.color);
}
