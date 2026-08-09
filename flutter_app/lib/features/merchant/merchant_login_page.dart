import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/validators.dart';
import '../../widgets/common/app_button.dart';
import '../../widgets/common/app_input.dart';
import '../../providers/user_provider.dart';

class MerchantLoginPage extends StatefulWidget {
  const MerchantLoginPage({super.key});

  @override
  State<MerchantLoginPage> createState() => _MerchantLoginPageState();
}

class _MerchantLoginPageState extends State<MerchantLoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _accountCtrl = TextEditingController(text: 'amma_nasi_lemak');
  final _pwdCtrl = TextEditingController(text: '123456');
  bool _isLoading = false;

  @override
  void dispose() {
    _accountCtrl.dispose();
    _pwdCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      await context.read<UserProvider>().merchantLogin(
        account: _accountCtrl.text,
        password: _pwdCtrl.text,
      );
      if (mounted) {
        setState(() => _isLoading = false);
        context.go('/merchant/dashboard');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppConstants.spacingLG),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppConstants.spacingXXL * 2),
                Align(
                  alignment: Alignment.topRight,
                  child: TextButton(
                    onPressed: () => context.go('/login'),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.switch_account, size: 16),
                        SizedBox(width: 6),
                        Text('学生端登录'),
                      ],
                    ),
                  ),
                ),
                Center(
                  child: Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.primaryOrangeLight,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Center(
                      child: Text('🏪', style: TextStyle(fontSize: 44)),
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLG),
                Center(
                  child: Text('商家后台登录',
                    style: AppTextStyles.h1, textAlign: TextAlign.center),
                ),
                const SizedBox(height: AppConstants.spacingXS),
                Center(
                  child: Text('CampusHalal 商家管理系统',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textSecondary),
                    textAlign: TextAlign.center),
                ),
                const SizedBox(height: AppConstants.spacingXXL * 2),

                AppInput(
                  label: '商家账号',
                  hint: '请输入商家账号',
                  controller: _accountCtrl,
                  prefixIcon: Icons.store,
                  validator: (v) =>
                    Validators.validateRequired(v, '商家账号'),
                ),
                const SizedBox(height: AppConstants.spacingLG),
                AppInput(
                  label: '登录密码',
                  hint: '请输入登录密码',
                  controller: _pwdCtrl,
                  prefixIcon: Icons.lock,
                  isPassword: true,
                  validator: Validators.validatePassword,
                ),
                const SizedBox(height: AppConstants.spacingSM),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {},
                    child: const Text('忘记密码？',
                      style: TextStyle(fontSize: 13)),
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLG),
                AppButton(
                  text: '登录后台',
                  isLoading: _isLoading,
                  onPressed: _login,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
