import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../widgets/common/app_button.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final _controller = PageController();
  int _currentPage = 0;

  final List<_PageData> _pages = const [
    _PageData(
      icon: '🍛',
      title: '精选校园清真美食',
      desc: '严格筛选，保证清真\n让你吃得放心，吃得开心',
      gradient: AppColors.gradientGreen,
    ),
    _PageData(
      icon: '⏱️',
      title: '提前点餐不排队',
      desc: '手机下单，到点取餐\n省下更多时间去学习',
      gradient: AppColors.gradientOrange,
    ),
    _PageData(
      icon: '🎟️',
      title: '专属学生优惠',
      desc: '定位校园专属优惠券\n积分当钱花，越吃越省',
      gradient: [Color(0xFFA855F7), Color(0xFF7C3AED)],
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _controller,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _pages.length,
                itemBuilder: (_, i) => _buildPage(_pages[i]),
              ),
            ),

            // Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == i ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: _currentPage == i
                        ? AppColors.primaryGreen
                        : AppColors.divider,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spacingXL),

            // Buttons
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spacingLG,
              ),
              child: Column(
                children: [
                  AppButton(
                    text: _currentPage == _pages.length - 1 ? '开始使用' : '下一步',
                    onPressed: () {
                      if (_currentPage == _pages.length - 1) {
                        context.go('/login');
                      } else {
                        _controller.nextPage(
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOut,
                        );
                      }
                    },
                  ),
                  const SizedBox(height: AppConstants.spacingMD),
                  SizedBox(
                    height: AppConstants.buttonHeightSM,
                    child: TextButton(
                      onPressed: () => context.go('/login'),
                      child: const Text('跳过'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppConstants.spacingLG),
          ],
        ),
      ),
    );
  }

  Widget _buildPage(_PageData data) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppConstants.spacingXL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 180, height: 180,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: data.gradient,
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: data.gradient.first.withOpacity(0.3),
                  blurRadius: 50,
                  offset: const Offset(0, 20),
                ),
              ],
            ),
            child: Center(
              child: Text(data.icon, style: const TextStyle(fontSize: 88)),
            ),
          ),
          const SizedBox(height: 48),
          Text(data.title, style: AppTextStyles.h1, textAlign: TextAlign.center),
          const SizedBox(height: AppConstants.spacingLG),
          Text(data.desc, style: AppTextStyles.body.copyWith(
            color: AppColors.textSecondary, height: 1.7,
          ), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _PageData {
  final String icon;
  final String title;
  final String desc;
  final List<Color> gradient;
  const _PageData({
    required this.icon,
    required this.title,
    required this.desc,
    required this.gradient,
  });
}
