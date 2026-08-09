import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/format_utils.dart';
import '../../widgets/common/app_button.dart';
import '../../providers/order_provider.dart';
import 'payment_result_page.dart';

class PaymentPage extends StatefulWidget {
  final String orderId;
  final double amount;

  const PaymentPage({
    super.key,
    required this.orderId,
    required this.amount,
  });

  @override
  State<PaymentPage> createState() => _PaymentPageState();
}

class _PaymentPageState extends State<PaymentPage> {
  int _selectedIdx = 0;
  bool _processing = false;

  List<Map<String, String>> get _methods => AppConstants.paymentMethods;

  Future<void> _pay() async {
    setState(() => _processing = true);
    final method = _methods[_selectedIdx];
    // DuitNow: show QR page
    if (method['id'] == 'duitnow') {
      await _showDuitNowQR();
    } else {
      // Simulate FPX / e-wallet webview / payment gateway
      await Future.delayed(const Duration(seconds: 2));
    }
    // Mark order as paid
    if (mounted) {
      context.read<OrderProvider>().markAsPaid(widget.orderId, method['name']!);
    }
    setState(() => _processing = false);
    if (mounted) {
      context.pushReplacement('/payment/result?success=true&orderId=${widget.orderId}');
    }
  }

  Future<void> _showDuitNowQR() async {
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusXL)),
        contentPadding: const EdgeInsets.all(AppConstants.spacingLG),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('📱 DuitNow QR', style: AppTextStyles.h2),
            const SizedBox(height: AppConstants.spacingSM),
            const Text('请使用银行APP扫描二维码完成支付',
              style: AppTextStyles.caption),
            const SizedBox(height: AppConstants.spacingLG),
            Container(
              width: 220, height: 220,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppConstants.radiusLG),
                border: Border.all(color: AppColors.divider),
              ),
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Mock QR pattern
                    Wrap(
                      spacing: 2, runSpacing: 2,
                      children: List.generate(100, (i) =>
                        Container(
                          width: 16, height: 16,
                          color: ((i * 37) % 5 == 0 || (i * 7) % 11 == 0)
                              ? AppColors.textPrimary : Colors.transparent,
                        )),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppConstants.spacingMD),
            Text(FormatUtils.formatCurrency(widget.amount),
              style: AppTextStyles.priceLarge),
            const SizedBox(height: AppConstants.spacingLG),
            const SizedBox(
              width: 20, height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2, color: AppColors.primaryGreen),
            ),
            const SizedBox(height: AppConstants.spacingSM),
            const Text('等待支付确认中...', style: AppTextStyles.caption),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(_);
              // Force success
            },
            child: const Text('模拟支付成功'),
          ),
        ],
      ),
    );
    await Future.delayed(const Duration(seconds: 1));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('选择支付方式')),
      body: Column(
        children: [
          // Amount display
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              vertical: AppConstants.spacingXXL),
            color: AppColors.bgCard,
            child: Column(
              children: [
                const Text('订单金额',
                  style: AppTextStyles.body),
                const SizedBox(height: AppConstants.spacingSM),
                Text(FormatUtils.formatCurrency(widget.amount),
                  style: const TextStyle(
                    fontSize: 36, fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary)),
                const SizedBox(height: AppConstants.spacingSM),
                Text('订单号: ${widget.orderId}',
                  style: AppTextStyles.small),
              ],
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppConstants.spacingLG),
              children: [
                Text('选择支付渠道',
                  style: AppTextStyles.bodyMedium),
                const SizedBox(height: AppConstants.spacingMD),
                ..._methods.asMap().entries.map((e) {
                  final i = e.key;
                  final m = e.value;
                  final selected = i == _selectedIdx;
                  return GestureDetector(
                    onTap: () => setState(() => _selectedIdx = i),
                    child: Container(
                      margin: const EdgeInsets.only(
                        bottom: AppConstants.spacingSM),
                      padding: const EdgeInsets.all(AppConstants.spacingMD),
                      decoration: BoxDecoration(
                        color: AppColors.bgCard,
                        borderRadius:
                            BorderRadius.circular(AppConstants.radiusLG),
                        border: Border.all(
                          color: selected
                              ? AppColors.primaryGreen
                              : AppColors.divider,
                          width: selected ? 2 : 1),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44, height: 44,
                            decoration: BoxDecoration(
                              color: AppColors.bgPage,
                              borderRadius: BorderRadius.circular(
                                AppConstants.radiusMD),
                            ),
                            alignment: Alignment.center,
                            child: Text(m['logo']!,
                              style: const TextStyle(fontSize: 24)),
                          ),
                          const SizedBox(width: AppConstants.spacingMD),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(m['name']!,
                                  style: AppTextStyles.bodyMedium),
                                const SizedBox(height: 2),
                                Text(m['desc']!, style: AppTextStyles.caption),
                              ],
                            ),
                          ),
                          Container(
                            width: 22, height: 22,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected
                                  ? AppColors.primaryGreen : Colors.transparent,
                              border: Border.all(color: selected
                                  ? AppColors.primaryGreen
                                  : AppColors.divider),
                            ),
                            child: selected
                                ? const Icon(Icons.check,
                                    size: 14, color: Colors.white)
                                : null,
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),

          // Submit
          Container(
            padding: EdgeInsets.fromLTRB(
              AppConstants.spacingLG,
              AppConstants.spacingMD,
              AppConstants.spacingLG,
              MediaQuery.of(context).padding.bottom + AppConstants.spacingMD,
            ),
            decoration: const BoxDecoration(
              color: AppColors.bgCard,
              boxShadow: [
                BoxShadow(color: Color(0x10000000), blurRadius: 10),
              ],
            ),
            child: AppButton(
              text: '立即支付 ${FormatUtils.formatPrice(widget.amount)}',
              isLoading: _processing,
              onPressed: _pay,
            ),
          ),
        ],
      ),
    );
  }
}
