/// ============================================================
/// 环境配置开关 - 前后端对接时只改这里！
/// ============================================================
///
/// ✅ UI 开发者（YU CHENG）：始终保持 useMock = true
///    所有页面用本地 Mock 数据正常演示，不受后端影响。
///
/// 🚀 后端就绪后（LI RUIQIN 给你接口地址 & Firebase JSON 结构）：
///    1. 把下面 useMock 改成 false
///    2. 检查 api_constants.dart 的 baseUrl 是否正确
///    3. 重新 run app，页面自动请求真实接口
///    4. UI 页面不需要改任何代码
///
/// 🔧 如果后端接口字段和当前 Model 不一致：
///    只需要在 api_service.dart 的各方法内做一次 JSON 转译，
///    保持 return 值的结构不变即可，Provider/UI 仍然零改动。
/// ============================================================

class AppEnvironment {
  AppEnvironment._();

  // ===== 核心开关：后端上线时，改成 false =====
  static const bool useMock = true;

  // ===== 打印日志：生产版可改成 false =====
  static const bool enableLogging = true;

  // ===== 模拟请求延迟（毫秒）：制造真实感 =====
  static const int mockDelayMs = 400;

  // ===== 当前版本标识 =====
  static const String appVersion = '1.0.0-weeks9-12-yucheng';
}
