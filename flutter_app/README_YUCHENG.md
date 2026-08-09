# CampusHalal Flutter 前端项目 - 运行说明
> **负责人**: YU CHENG (UI/UX + Flutter 前端)
> **项目**: 马来西亚校园清真点餐 App
> **版本**: 1.0.0-beta

---

## 1. 环境准备

### 1.1 系统要求
- Flutter SDK: `>=3.10.0 <4.0.0` (推荐 3.16.x+)
- Dart SDK: `>=3.0.0`
- Android Studio / VS Code + Flutter 插件
- Android SDK (API 21+) 或 iOS Xcode 14+

### 1.2 检查环境
```bash
flutter doctor
flutter --version
```

### 1.3 安装依赖
```bash
cd flutter_app
flutter pub get
```

---

## 2. 项目结构

```
flutter_app/
├── pubspec.yaml                 # 依赖配置
└── lib/
    ├── main.dart                # 入口
    ├── core/                    # 核心基础
    │   ├── theme/               # 主题 (颜色/字体/全局ThemeData)
    │   ├── constants/           # 常量 (AppConstants, ApiConstants)
    │   ├── router/              # 路由 (go_router)
    │   └── utils/               # 工具 (格式化/校验)
    ├── models/                  # 数据模型 (Stall/Food/Order/Coupon/User)
    ├── providers/               # Provider 状态管理 (Cart/Order/User)
    ├── services/                # 服务 (API, 本地缓存)
    ├── widgets/                 # 公共组件库
    │   ├── common/              # 按钮、输入框、空状态
    │   ├── cards/               # 菜品卡、摊位卡、优惠券卡、订单卡
    │   └── sheets/              # 分享弹窗 BottomSheet
    └── features/                # 页面模块
        ├── auth/                # 启动页、引导页、学生登录
        ├── home/                # 首页 + 底部导航包装
        ├── stalls/              # 摊位列表、摊位详情 (加购)
        ├── cart/                # 购物车
        ├── checkout/            # 结算下单
        ├── payment/             # 支付方式、支付成功(取餐码+二维码+通知)
        ├── orders/              # 订单列表、订单详情(取餐码)
        ├── coupons/             # 优惠券中心(定位券/Tab/搜索)
        ├── points/              # 积分中心(兑换+记录)
        ├── profile/             # 个人中心
        └── merchant/            # 商家后台(登录/Dashboard/详情/统计)
```

---

## 3. 本地运行

### 3.1 启动模拟器 / 连接真机
```bash
# 查看可用设备
flutter devices

# 启动 iOS Simulator (macOS)
open -a Simulator

# 启动 Android Emulator
flutter emulators --launch <emulator_id>
```

### 3.2 运行 App
```bash
cd flutter_app

# Debug 模式 (热重载)
flutter run

# 指定设备
flutter run -d <device_id>

# Release 模式 (真机性能)
flutter run --release
```

### 3.3 构建 APK (Android)
```bash
cd flutter_app

# 构建 Debug APK
flutter build apk --debug

# 构建 Release APK
flutter build apk --release

# 构建 App Bundle (上传应用商店)
flutter build appbundle --release
```
输出目录: `build/app/outputs/flutter-apk/app-release.apk`

### 3.4 构建 IPA (iOS, 需要 macOS + Xcode)
```bash
cd flutter_app
flutter build ipa --release
```

---

## 4. 功能走通路径 (Demo)

### 4.1 学生端 - 完整点餐流程
```
1. 启动 App ->  Splash 页 (2s)
2. 引导页 Onboarding (3屏) -> 跳过
3. 登录页 Login (默认已填充测试账号) -> 发送验证码 -> 登录
4. 首页 Home
   - 定位优惠券Banner点击
   - 轮播Banner
   - 分类快捷入口
   - 热门摊位横向滑动
   - 附近摊位列表
5. 点击摊位 -> 摊位详情页
   - 分类 Tab 切换 (全部/主食/配菜/饮料)
   - 菜品卡 [+] 加购 (增减数量)
   - 底部购物车浮窗: 点击"去结算"
6. 购物车 Cart
   - 增减数量 / 删除商品 / 清空
   - 选择取餐时间
   - 底部价格合计 -> 去结算
7. 结算 Checkout
   - 取餐时间、备注
   - 选择优惠券 (点击打开 BottomSheet)
   - 商品明细 + 费用明细
   - 提交订单
8. 支付 Payment
   - 4种渠道: FPX / Touch n Go / GrabPay / DuitNow QR
     (DuitNow 会弹出二维码对话框)
   - 立即支付
9. 支付成功 PaymentResult
   - ✅ 大成功图标
   - 取餐码大字 A472 + 二维码
   - 顶部会出现「推送通知」弹窗模拟
   - 获积分提示
   - 返回首页 / 查看订单
10. 订单详情 OrderDetail
    - 取餐码 + 二维码
    - 费用明细 + 积分
    - 分享取餐码
11. 优惠券中心 Coupons (底部导航)
    - 附近定位券 / 全部 / 已使用 Tab
    - 搜索
12. 积分中心 Points (从「我的」进入)
    - 积分余额
    - 兑换优惠券 (3款)
    - 积分记录列表
13. 个人中心 Profile
    - 用户信息
    - 订单统计快捷入口
    - 设置菜单 (退出登录)
```

### 4.2 商家端流程
```
1. 登录页右上角「我是商家」-> 商家登录页
2. 默认账号: amma_nasi_lemak / 123456 -> 登录
3. Dashboard (订单管理)
   - 顶部: 今日订单 / 今日营收 / 待出餐 3卡片
   - 营业中开关 Toggle
   - 4 Tab: 新订单🔴 / 待出餐🟡 / 待取餐🟢 / 已完成
   - 新订单卡片有红色边框 + 倒计时标 + 接单按钮
4. 点击订单 -> 商家订单详情
   - 大取餐码 + 二维码
   - 菜品明细
   - 客户备注 (橙色强调框)
   - 底部操作按钮: 接单 / 出餐 / 完成
5. 右上角菜单 -> 销售统计 Stats
   - 今日营收大卡片
   - 时段营收柱状图 (纯代码绘制)
   - TOP 5 热销菜品排行 (进度条)
```

---

## 5. 对接组长 LI RUIQIN Firebase 接口说明

接口对接代码位置: `lib/services/api_service.dart`

### 5.1 当前实现状态
所有接口方法已按 Firebase REST 路径约定写好请求骨架，
**目前均以 Mock 模拟延迟返回，不发起真实网络请求**。

### 5.2 启用真实接口 (待接口就绪后)
编辑 `lib/services/api_service.dart`，将每个方法内
```dart
// await _get(ApiConstants.xxxx);
await Future.delayed(...);
return [];
```
的注释去掉，改为真实请求 + 解析返回值，并同步修改对应 Provider 中调用处。

### 5.3 API 路径列表
见 `lib/core/constants/api_constants.dart`
- 摊位: `/stalls.json`, `/stalls/{id}.json`
- 订单: `/orders.json`, `/orders/{id}.json`
- 用户订单: `orderBy=userId` 查询
- 商家订单: `orderBy=merchantId` 查询
- 优惠券: `/coupons.json`
- 积分: `/points/{userId}.json`

---

## 6. Demo 账号

| 角色 | 账号 | 密码/学号 |
|------|------|----------|
| 学生端 | 0123456789 (手机号) | UM2023001234 (学号) |
| 验证码 | 任意 6 位数字 | - |
| 商家端 | amma_nasi_lemak | 123456 |

---

## 7. 设计资源
- Figma 设计规范: `/workspace/design/week9_design_spec.md`
- 线框图说明: `/workspace/design/week9_wireframes.md`
- 测试清单: `/workspace/docs/week11_test_checklist.md`
- 终版交付清单: `/workspace/docs/week12_delivery.md`

---

## 8. 常见问题

### Q1: `flutter pub get` 失败
检查网络，或使用国内镜像:
```bash
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
```

### Q2: 图片加载显示错误图标
Demo 使用 picsum.photos / pravatar 占位图，需联网。
如需完全离线，可替换为本地 assets 图片 (已在 pubspec.yaml 声明 assets 目录)。

### Q3: QR 码不显示
确认已添加 `qr_flutter` 依赖 (已在 pubspec.yaml)，如仍有问题请执行:
```bash
flutter clean && flutter pub get
```
