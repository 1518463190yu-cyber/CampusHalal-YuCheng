class Validators {
  Validators._();

  /// Phone validation (Malaysia: 01x-xxxxxxx or 011-xxxxxxxx)
  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入手机号';
    }
    final clean = value.replaceAll('-', '').replaceAll(' ', '');
    final regex = RegExp(r'^01[0-9]{8,9}$');
    if (!regex.hasMatch(clean)) {
      return '请输入有效的马来西亚手机号';
    }
    return null;
  }

  /// OTP validation (6 digits)
  static String? validateOtp(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入验证码';
    }
    if (!RegExp(r'^\d{6}$').hasMatch(value)) {
      return '验证码为6位数字';
    }
    return null;
  }

  /// Password validation (6-20 chars)
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入密码';
    }
    if (value.length < 6) {
      return '密码至少6位';
    }
    if (value.length > 20) {
      return '密码最多20位';
    }
    return null;
  }

  /// Student ID validation
  static String? validateStudentId(String? value) {
    if (value == null || value.isEmpty) {
      return '请输入学号';
    }
    if (value.length < 5) {
      return '学号格式不正确';
    }
    return null;
  }

  /// Required field
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '请输入$fieldName';
    }
    return null;
  }

  /// Email (optional)
  static String? validateEmailOptional(String? value) {
    if (value == null || value.isEmpty) return null;
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!regex.hasMatch(value)) {
      return '邮箱格式不正确';
    }
    return null;
  }
}
