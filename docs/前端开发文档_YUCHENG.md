# 前端开发文档 - YU CHENG 个人交付
> CampusHalal 校园清真点餐 App

---

## 1. 技术选型

| 技术 | 选型 | 说明 |
|------|------|------|
| 框架 | Flutter 3.x | 一套代码跨 Android / iOS |
| 语言 | Dart 3.x | null safety 强类型 |
| 状态管理 | Provider 6.x | 轻量、官方推荐、易上手 |
| 路由 | go_router 13.x | 声明式路由，支持路径参数、Shell 嵌套导航 |
| 网络请求 | http 1.x | 对接 Firebase REST API |
| 本地存储 | shared_preferences 2.x | 用户信息、购物车缓存 |
| 二维码 | qr_flutter 4.x | 取餐码二维码生成 |
| 分享 | share_plus 7.x | WhatsApp / IG / 复制 |
| Toast | fluttertoast 8.x | 短提示 |
| 图片加载 | cached_network_image 3.x | 网络图片缓存 |
| 日志 | logger 2.x | 调试日志 (API 请求打印) |

---

## 2. 架构分层 (MVVM-like)

```
┌────────────────  features (UI 层) ────────────────┐
│  页面 Widget  -> 调用 Provider / 调用 Service      │
├────────────────  providers (状态层) ───────────────┤
│  ChangeNotifier 管理状态 -> 调用 Service           │
├────────────────  services (服务层) ────────────────┤
│  ApiService + LocalStorageService                 │
├────────────────  core (基础层) ────────────────────┤
│  theme / constants / router / utils               │
├────────────────  models (数据模型) ─────────────────┤
│  Stall / FoodItem / Order / Coupon / User          │
└─────────────────────────────────────────────────────┘
```

### 2.1 状态管理原则
- **CartProvider**: 购物车状态 (单摊位购物车逻辑，跨摊确认清空)
- **OrderProvider**: 订单列表/状态流转、商家订单/统计
- **UserProvider**: 用户登录态/积分/优惠券 + 兑换/领取动作
- 所有状态 **不可直接修改**，必须通过 Provider 方法 + `notifyListeners()`

---

## 3. 核心模块实现要点

### 3.1 启动 & 登录
- `SplashPage` 2秒后跳转 Onboarding
- Onboarding 3 屏渐变背景 + PageView + 指示器
- 登录走 手机号 + 学号 + OTP (Demo 模拟发送)
- 学生端/商家端 **两套独立登录页**，互有入口跳转

### 3.2 底部导航 Shell
- `HomeWrapper` + `StatefulShellRoute.indexedStack` 保持页面状态
- 5 Tab: 首页/摊位/订单/优惠券/我的
- 每个 Tab 可独立 push 子路由 (不破坏导航栈)

### 3.3 首页 Home
- SliverAppBar (定位标签 + 问候语 + 搜索/通知)
- 定位优惠券 Banner (绿色渐变)
- 3 Banner 轮播 (PageView + 指示器)
- 6 分类快捷入口 (圆形图标按钮)
- 热门摊位横向卡片 (isCompact 模式)
- 附近摊位全宽列表

### 3.4 摊位详情 (核心加购页)
- 折叠式 AppBar + 摊位封面大图
- 摊位信息栏评分/清真/距离/营业时间
- **SliverPersistentHeader 分类吸顶 Tab**
- 菜品卡: 名称/热销新品标签/价格(划线折扣)/加购或增减按钮
- **底部购物车浮窗** (数量红点 + 金额 + 去结算)
- 跨摊位加购会弹确认对话框清空旧购物车

### 3.5 购物车
- 编辑模式: 单删 + 清空
- 取餐时间片 (药丸式横滑选择器)
- 底部价格条: 小计/优惠券/合计 + 去结算按钮

### 3.6 结算
- 取餐信息 + 备注输入
- 优惠券选择 BottomSheet (半屏，可用券按金额排序)
- 商品明细 + 费用明细 (优惠券抵扣红色负号)
- 提交订单后调 OrderProvider.createOrder 生成订单号/取餐码
- 自动清空购物车，跳转支付页

### 3.7 支付模块
- 4 种渠道卡片: FPX / TnG / GrabPay / DuitNow QR
- DuitNow: 弹出二维码对话框 + "等待支付中"加载动画
- 其他渠道: 模拟 2秒延迟
- 成功后跳转 `PaymentResult` 页面
  - 大成功图标 ✅ + 金额
  - **取餐码大字 + QR 二维码**
  - 1.2 秒后 **滑入推送通知** (Dismissible 可上滑关闭)
  - 积分获取提示

### 3.8 取餐码 (订单详情页)
- 超大字号取餐码 (FittedBox 自适应)
- QR 码: 绿色边角眼样式 + 黑色数据块
- 分享取餐码给同学 (ShareSheet 底部弹窗)
- WhatsApp / IG / WeChat / 复制 4 渠道

### 3.9 优惠券中心
- 3 Tab: 附近定位券 / 全部券 / 已使用
- 搜索框
- 锯齿优惠券卡片: 左侧金额/折扣(百分比或固定)/使用条件 + 右侧详情/有效期/使用按钮
- 定位券类型有绿色渐变 + 📍本校限定标

### 3.10 积分中心
- 橙色渐变大卡片: 积分余额 + 累计规则
- 3款兑换券 (积分门槛 500/800/1000)
- 积分记录 (+/- 颜色区分)

### 3.11 商家 Dashboard
- 顶部 3 统计卡 (今日订单/营收/待出餐)
- 营业/打烊开关
- 4 Tab + 角标 (新订单红色)
- 新订单: 红色边框阴影 + 倒计时徽标 + "接单"按钮
- 待出餐: "出餐完成" (触发学生推送)
- 待取餐: "确认已取餐"

### 3.12 商家订单详情
- 取餐码大号 + QR (商家也看得到方便核对)
- 客户备注橙色高亮
- 订单状态流转按钮 (状态机: 接单→出餐→完成)

### 3.13 销售统计
- 绿色渐变今日营收卡
- 时段营收柱状图 (纯代码绘制 LinearGradient)
- TOP5 热销菜品排行榜 (进度条)

---

## 4. 设计还原度实现

### 4.1 配色 1:1 还原设计规范
`lib/core/theme/app_colors.dart`
```
主绿 #2ECC71   深绿 #27AE60   橙 #FF9F43
成功 #2ED573   错误 #FF4757   优惠红 #EE5A5A
```
所有组件默认取色自 AppColors，避免硬编码色值。

### 4.2 字体层级
`AppTextStyles`: h1/h2/h3/body/bodyMedium/bodyBold/caption/captionMedium/small/price/priceLarge/pickupCode/button

### 4.3 圆角系统
- 按钮 12rpx / 卡片 16rpx / 弹窗 20rpx / 输入框 10rpx
- 优惠券卡片左侧锯齿 (通过 Container + 边距 + 圆形装饰模拟)

### 4.4 间距系统
xs=4 / sm=8 / md=12 / lg=16 / xl=24 / xxl=32
所有页面 padding/margin 均取自常量，禁止魔数。

---

## 5. 待对接 & 扩展点

| 模块 | 当前 | 待完成 | 对接方 |
|------|------|--------|--------|
| Firebase 实时数据库 | API 方法签名就绪，Mock 返回 | 真实请求 + 解析 | LI RUIQIN |
| FCM 推送 | 仅 UI 模拟通知弹窗 | 接入 firebase_messaging | LI RUIQIN 后端 |
| 真实支付 | FPX/TnG/GrabPay/DuitNow 仅 UI 展示 | 接入 PayNet / 各渠道 SDK | 支付组 |
| 定位 | 仅权限申请提示 | 接入 geolocator + 按范围查附近券 | LI RUIQIN |
| 社交分享 | share_plus 已接 | IG Stories 模板图合成 | 本组 |
| 国际化 | 已预留 l10n 目录 | MS/ZH/EN 3语言 | 本组 |

---

## 6. 代码质量约束

- 运行 `flutter analyze` 0 error 0 warning
- 命名: 类 `PascalCase` / 变量方法 `camelCase` / 文件 `snake_case`
- 所有颜色、字号、圆角、间距走常量，禁止魔法数
- UI 组件优先封装到 `lib/widgets/`，禁止页面拷贝粘贴
- List/Grid 渲染用 `ListView.separated / SliverList` 懒加载
- 长耗时操作 (IO/网络) 都有 loading 状态 (按钮 isLoading)

---

## 7. 个人交付范围确认 (YU CHENG)

✅ **我完成的部分**:
- 全部 UI/UX 设计文档 (Figma 规范 + 线框图 + 流程)
- Flutter 项目整体架构 & 所有页面 UI + 静态交互
- 学生端 + 商家端全部页面代码
- 购物车状态、优惠券选择、取餐码生成、积分兑换
- 支付沙箱 UI 展示 (4 渠道)
- 公共组件库封装 (按钮/输入/4类卡片/分享弹窗)
- 主题/常量/路由/模型/Provider/Service 分层
- 本文档 + README 运行说明
- Week 11-12 测试清单、终版交付清单、答辩素材清单

❌ **我不负责对接的部分 (按需求说明)**:
- Firebase 后端数据联调 (对接 LI RUIQIN)
- FCM 推送真实发送
- 真实支付渠道接入
- 最终 APP 安装包整合打包

> 文档版本: v1.0 | 日期: 2024-05 | 作者: YU CHENG
