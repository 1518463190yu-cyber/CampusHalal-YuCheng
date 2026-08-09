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

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _phoneCtrl = TextEditingController(text: '0123456789');
  final _studentIdCtrl = TextEditingController(text: 'UM2023001234');
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;
  int _countdown = 60;
  bool _isLoading = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    _studentIdCtrl.dispose();
    _otpCtrl.dispose();
    super.dispose();
  }

  void _sendOtp() {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() {
        _otpSent = true;
        _countdown = 60;
      });
      _startCountdown();
    }
  }

  void _startCountdown() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _countdown > 0) {
        setState(() => _countdown--);
        _startCountdown();
      }
    });
  }

  Future<void> _verifyAndLogin() async {
    if (!_otpSent) {
      _sendOtp();
      return;
    }
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      await context.read<UserProvider>().login(
            phone: _phoneCtrl.text,
            studentId: _studentIdCtrl.text,
          );
      if (mounted) {
        setState(() => _isLoading = false);
        context.go('/home');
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
                const SizedBox(height: AppConstants.spacingXXL),

                // Logo
                Center(
                  child: Container(
                    width: 72, height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Center(
                      child: Text('🍽️', style: TextStyle(fontSize: 40)),
                    ),
                  ),
                ),
                const SizedBox(height: AppConstants.spacingLG),
                Center(
                  child: Text('欢迎回来 👋', style: AppTextStyles.h1),
                ),
                const SizedBox(height: AppConstants.spacingSM),
                Center(
                  child: Text('请验证学生身份后继续',
                    style: AppTextStyles.body.copyWith(
                      color: AppColors.textSecondary,
                    )),
                ),

                const SizedBox(height: AppConstants.spacingXXL),

                // Phone
                AppInput(
                  label: '手机号',
                  hint: '请输入马来西亚手机号',
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  prefixIcon: Icons.phone_android,
                  validator: Validators.validatePhone,
                ),
                const SizedBox(height: AppConstants.spacingLG),

                // Student ID
                AppInput(
                  label: '学号',
                  hint: '请输入您的学生证号',
                  controller: _studentIdCtrl,
                  prefixIcon: Icons.badge,
                  validator: Validators.validateStudentId,
                ),
                const SizedBox(height: AppConstants.spacingLG),

                // OTP
                if (_otpSent) ...[
                  AppInput(
                    label: '验证码',
                    hint: '请输入6位短信验证码',
                    controller: _otpCtrl,
                    keyboardType: TextInputType.number,
                    prefixIcon: Icons.lock,
                    maxLength: 6,
                    validator: Validators.validateOtp,
                    suffix: _countdown > 0
                        ? TextButton(
                            onPressed: null,
                            child: Text('$_countdown s',
                              style: const TextStyle(
                                color: AppColors.textHint, fontSize: 12)),
                          )
                        : TextButton(
                            onPressed: _sendOtp,
                            child: const Text('重新发送',
                              style: TextStyle(fontSize: 12)),
                          ),
                  ),
                  const SizedBox(height: AppConstants.spacingLG),
                ],

                // Submit button
                AppButton(
                  text: _otpSent ? '登录' : '发送验证码',
                  isLoading: _isLoading,
                  onPressed: _verifyAndLogin,
                ),

                const SizedBox(height: AppConstants.spacingXL),
                const Center(
                  child: Text('—— 其他登录方式 ——',
                    style: TextStyle(color: AppColors.textHint, fontSize: 12)),
                ),
                const SizedBox(height: AppConstants.spacingLG),
                Center(
                  child: GestureDetector(
                    onTap: () => context.go('/merchant/login'),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        vertical: AppConstants.spacingSM,
                        horizontal: AppConstants.spacingLG,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primaryOrangeLight,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusMD),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.store, size: 16,
                            color: AppColors.primaryOrange),
                          SizedBox(width: AppConstants.spacingSM),
                          Text('我是商家，登录后台',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.primaryOrange,
                              fontWeight: FontWeight.w500,
                            )),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
