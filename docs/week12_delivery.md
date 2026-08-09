# Week 12 终版打磨 & 答辩素材交付清单
## YU CHENG 个人交付物归档

---

## 1. 全页面细节打磨清单

### 1.1 视觉统一检查
| 检查项 | 标准 | 状态 |
|--------|------|------|
| 主色一致性 | 所有按钮使用 #2ECC71 | ⬜ |
| 圆角一致性 | 卡片16rpx / 按钮12rpx / 弹窗20rpx | ⬜ |
| 间距一致性 | 页面边距16dp / 卡片间距12dp | ⬜ |
| 字体层级 | H1/H2/H3/Body/Caption 统一 | ⬜ |
| 阴影统一 | 卡片 elevation: 1-2 / 弹窗 elevation: 8 | ⬜ |
| 按钮状态 | 默认/按下/禁用/加载 四种状态 | ⬜ |
| 空状态设计 | 无订单/无优惠券/无收藏 | ⬜ |
| 加载状态 | 骨架屏 Skeleton / Shimmer 动画 | ⬜ |
| 错误状态 | 网络错误 / 数据为空 友好提示 | ⬜ |

### 1.2 交互动效统一
| 动效 | 时长 | 曲线 | 状态 |
|------|------|------|------|
| 页面转场 | 300ms | easeInOut | ⬜ |
| 按钮按下 | 100ms | scale 0.98 | ⬜ |
| 加购飞入 | 500ms | bounce | ⬜ |
| 弹窗弹出 | 250ms | easeOutBack | ⬜ |
| 列表刷新 | 800ms | bounce | ⬜ |
| 支付成功 | 600ms | bounce + scale | ⬜ |

---

## 2. 前端代码归档
### 2.1 代码结构确认
```
lib/
├── main.dart                     # 入口
├── app.dart                      # MaterialApp 配置
├── core/                         # 核心
│   ├── theme/                    # 主题
│   │   ├── app_theme.dart
│   │   ├── app_colors.dart
│   │   └── app_text_styles.dart
│   ├── constants/                # 常量
│   │   ├── app_constants.dart
│   │   └── api_constants.dart
│   ├── router/                   # 路由
│   │   └── app_router.dart
│   └── utils/                    # 工具
│       ├── format_utils.dart
│       └── validators.dart
├── models/                       # 数据模型
│   ├── stall.dart
│   ├── food_item.dart
│   ├── order.dart
│   ├── coupon.dart
│   └── user.dart
├── providers/                    # 状态管理
│   ├── cart_provider.dart
│   ├── order_provider.dart
│   └── user_provider.dart
├── services/                     # 服务
│   ├── api_service.dart
│   └── local_storage_service.dart
├── widgets/                      # 公共组件
│   ├── common/
│   │   ├── app_button.dart
│   │   ├── app_input.dart
│   │   └── empty_state.dart
│   ├── cards/
│   │   ├── food_card.dart
│   │   ├── stall_card.dart
│   │   ├── coupon_card.dart
│   │   └── order_card.dart
│   └── sheets/
│       └── share_sheet.dart
├── features/                     # 页面模块
│   ├── auth/
│   ├── home/
│   ├── stalls/
│   ├── cart/
│   ├── checkout/
│   ├── payment/
│   ├── orders/
│   ├── coupons/
│   ├── points/
│   ├── profile/
│   └── merchant/
└── l10n/                         # 国际化
```

### 2.2 代码质量检查
- [ ] 命名规范: 类PascalCase, 变量camelCase, 文件snake_case
- [ ] 无魔法数字: 所有数值抽取为 constants
- [ ] 无重复代码: 抽取公共组件和方法
- [ ] 必要注释: 复杂逻辑添加注释
- [ ] 打印语句移除: 统一使用 logger
- [ ] 所有 import 排序
- [ ] 无未使用的变量和 import
- [ ] Flutter analyze 0 error 0 warning

---

## 3. 设计源文件归档
```
design/
├── week9_design_spec.md              # 设计规范文档
├── week9_wireframes.md               # 线框图说明
├── figma/
│   ├── CampusHalal_Figma_Link.txt    # Figma 文件链接
│   ├── Prototype_Link.txt            # 可演示原型链接
│   └── Design_Spec_Cover.png         # 设计系统预览图
├── assets/
│   ├── icons/                        # 图标 SVG/PNG
│   │   ├── icon_home.svg
│   │   ├── icon_cart.svg
│   │   └── ...
│   ├── illustrations/                # 插画
│   │   ├── img_empty_cart.svg
│   │   ├── img_payment_success.svg
│   │   └── ...
│   └── placeholders/                 # 占位图
│       ├── ph_stall_1.jpg
│       └── ph_food_1.jpg
└── exports/                          # 导出切图
    ├── 1x/
    ├── 2x/
    └── 3x/
```

---

## 4. 答辩素材准备

### 4.1 App 高清截图清单 (12张)
| 截图编号 | 页面名称 | 文件名 | 状态 |
|---------|---------|--------|------|
| S-01 | 首页 (带优惠券轮播) | 01_home.png | ⬜ |
| S-02 | 摊位列表页 | 02_stall_list.png | ⬜ |
| S-03 | 摊位详情页 (加购) | 03_stall_detail.png | ⬜ |
| S-04 | 购物车页面 | 04_cart.png | ⬜ |
| S-05 | 结算下单页 | 05_checkout.png | ⬜ |
| S-06 | 支付选择页 (4种渠道) | 06_payment.png | ⬜ |
| S-07 | 支付成功 + 取餐码 | 07_payment_success.png | ⬜ |
| S-08 | 订单详情页 (取餐码大图) | 08_order_detail.png | ⬜ |
| S-09 | 积分中心 (兑换券) | 09_points.png | ⬜ |
| S-10 | 优惠券中心 (定位券) | 10_coupons.png | ⬜ |
| S-11 | 个人中心 | 11_profile.png | ⬜ |
| S-12 | 商家后台 Dashboard | 12_merchant_dashboard.png | ⬜ |

截图规格:
- 尺寸: 1170 x 2532 px (iPhone 14 Pro @3x)
- 格式: PNG 透明/白底
- 状态栏统一: 9:41, 100%电量, 满信号
- 文件名按编号命名

### 4.2 演示视频配合要点
| 场景 | 时长 | 画面说明 | 配合动作 |
|------|------|---------|---------|
| 开场启动 | 0:00-0:05 | Splash → Onboarding → Home | 平滑过渡 |
| 点餐流程 | 0:05-0:25 | 选摊位→加购3个菜品→购物车→结算 | 流畅操作,停留菜品卡片2秒 |
| 支付流程 | 0:25-0:35 | 选择GrabPay→支付沙箱→成功页 | 展示支付成功动画 |
| 取餐码 | 0:35-0:42 | 订单详情→取餐码→推送通知 | 推送通知弹出展示 |
| 积分兑换 | 0:42-0:52 | 积分中心→兑换优惠券→优惠券中心 | 展示兑换成功反馈 |
| 定位优惠券 | 0:52-1:00 | 首页定位券→领取→优惠券列表 | 定位标记+领取动画 |
| 商家后台 | 1:00-1:12 | 登录→Dashboard→接单→完成 | 新订单红点提示 |
| 结尾 | 1:12-1:15 | 首页Logo渐出 | 优雅结束 |

---

## 5. 最终交付物打包清单
### 5.1 YU CHENG 个人交付文件夹
```
YUCHENG_CampusHalal_Delivery/
├── 01_Week9_UIUX_Design/              # Week9 交付
│   ├── 设计规范文档.pdf
│   ├── Figma链接说明.txt
│   ├── 线框图说明.pdf
│   └── 切图资源.zip
│
├── 02_Week10_Flutter_Source/          # Week10 交付
│   ├── lib/                           # Flutter 源码
│   ├── pubspec.yaml
│   ├── README_运行说明.md
│   └── APK_Beta_Demo.apk              # 可运行 Demo
│
├── 03_Week11_Test_Optimized/          # Week11 交付
│   ├── Bug修复记录.xlsx
│   ├── 适配测试报告.md
│   └── APK_Beta_v2.apk
│
├── 04_Week12_Final_Delivery/          # Week12 交付
│   ├── 前端源码_Final.zip
│   ├── 设计源文件_Final.fig.zip
│   ├── App截图(12张).zip
│   ├── 前端开发文档.md
│   └── APK_Release.apk                # 最终安装包(与团队整合版)
│
└── 个人开发说明_余诚.md                # 并入项目报告
```

### 5.2 个人开发说明大纲 (并入项目报告)
```
第X章 UI/UX 设计与前端实现 (YU CHENG)
X.1 设计理念与视觉规范
    X.1.1 清真校园App的设计风格选择
    X.1.2 配色系统与字体层级
    X.1.3 通用组件库建设
X.2 信息架构与用户流程
    X.2.1 学生端页面架构设计
    X.2.2 核心点餐流程UX优化
    X.2.3 商家后台操作流程
X.3 Flutter前端实现
    X.3.1 项目架构与状态管理方案
    X.3.2 核心模块开发实现(点餐/支付/取餐码)
    X.3.3 公共组件封装与复用
    X.3.4 多屏幕适配方案
X.4 测试与优化
    X.4.1 UI兼容性测试与修复
    X.4.2 交互流畅度优化
X.5 交付物说明
```
