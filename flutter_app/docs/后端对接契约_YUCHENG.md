# 后端对接契约 - CampusHalal Flutter 前端（YU CHENG 交付）

> 对接对象：组长 **LI RUIQIN**（负责 Firebase 后端）  
> 前端状态：**✅ 已完成（Mock 数据可演示）**  
> 对接目标：**后端上线 → 前端改 1 行开关 → UI 零改动**

---

## 🗂️ 目录

- [1. 对接一句话说明](#1-对接一句话说明)
- [2. 你要改的那「1 行代码」在哪](#2-你要改的那1-行代码在哪)
- [3. 前端三层架构 & 对接边界](#3-前端三层架构--对接边界)
- [4. Firebase RTDB 数据结构契约](#4-firebase-rtdb-数据结构契约)
  - [4.1 /stalls 摊位表](#41-stalls-摊位表)
  - [4.2 /stalls/{id}/foods 菜品表](#42-stallsidfoods-菜品表)
  - [4.3 /orders 订单表](#43-orders-订单表)
  - [4.4 /coupons 优惠券池](#44-coupons-优惠券池)
  - [4.5 /user_coupons/{userId} 用户券包](#45-user_couponsuserid-用户券包)
  - [4.6 /points/{userId} 积分](#46-pointsuserid-积分)
  - [4.7 /merchants/{merchantId}/stats 商家统计](#47-merchantsmerchantidstats-商家统计)
- [5. 后端字段名不一致怎么办？（**仍然不改 UI**）](#5-后端字段名不一致怎么办仍然不改-ui)
- [6. 联调 checklist](#6-联调-checklist)
- [7. 附录：接口返回类型签名（强制不变）](#7-附录接口返回类型签名强制不变)

---

## 1. 对接一句话说明

> **UI 层零改动原则**：所有 20 个页面（学生端 16 + 商家端 4）的 Widget 代码 **完全不动**。  
> 改动范围永远只在 2 个文件：
> 1. `lib/core/config/app_environment.dart` → 把 `useMock = true` 改成 `false`（1 行）
> 2. `lib/services/api_service.dart` → `_realXxx()` 方法里的字段映射（如果后端字段名不一样，只改这里）

---

## 2. 你要改的那「1 行代码」在哪

文件：[app_environment.dart](../lib/core/config/app_environment.dart)

```dart
class AppEnvironment {
  // ⬇️ 后端准备好联调时，改这一个布尔值即可
  static const bool useMock = true;   // 改 false → 走真实 Firebase HTTP
}
```

| `useMock` | 行为 | 用途 |
|-----------|------|------|
| `true` | 所有 API 返回 `models/*.dart` 里的静态 Mock 数据 | 演示、答辩、无网环境 |
| `false` | 所有 API 请求 `ApiConstants.baseUrl` 的真实 Firebase | 联调、生产 |

改完之后 `flutter run`，**所有页面立即开始请求真实数据，UI 完全不变。**

---

## 3. 前端三层架构 & 对接边界

```
┌────────────────────────────────────────────────────┐
│ UI 层（20 个页面 + 通用组件）                        │  ✅ 永不修改
│  features/* / widgets/*                            │
└──────────────────────┬─────────────────────────────┘
                       │ ↕  Dart Model（Stall/Order/Coupon…）
┌──────────────────────▼─────────────────────────────┐
│ Provider 层（状态管理）                              │  ⚠️ 非必要不改
│  cart_provider / order_provider / user_provider    │
└──────────────────────┬─────────────────────────────┘
                       │ ↕  方法签名 & 返回值 固定不变
┌──────────────────────▼─────────────────────────────┐
│ ApiService（本文件）                                 │  🎯 对接的唯一战场
│   useMock=true  → _mockXxx()  返回本地预置          │
│   useMock=false → _realXxx()  HTTP → Firebase       │
│   【字段不一致的修复只发生在 _realXxx 里】           │
└────────────────────────────────────────────────────┘
```

**对接时，只有 _realXxx 这 14 个函数体里的代码是你可以动的。** 每个函数负责：
1. 请求 Firebase URL（路径见 `ApiConstants`）
2. 把 Firebase 返回的字段**翻译成**前端 Models 认识的字段名（一对一映射）
3. 保持 **return 值结构** 和 Mock 分支完全一致

---

## 4. Firebase RTDB 数据结构契约

> Base URL 已在 `ApiConstants.baseUrl` 预设：  
> `https://campus-halal-default-rtdb.firebaseio.com`  
> 若后端用了新 Firebase 项目，只改 `ApiConstants.baseUrl` 这一行（仍然不改 UI）。

### 4.1 /stalls 摊位表

```jsonc
// GET /stalls.json → { "-Nxxx01": { 摊位字段 }, "-Nxxx02": {...} }
{
  "name": "阿嬷椰浆饭",
  "categoryId": "malay",        // stall.categoryId
  "tags": ["马来菜","早餐"],     // stall.tags
  "rating": 4.8,                 // stall.rating
  "distanceKm": 0.3,             // stall.distanceKm
  "coverUrl": "https://...",     // stall.coverUrl
  "logoEmoji": "🍛",              // stall.logoEmoji
  "address": "UM Arena, Level 2",// stall.address
  "openTime": "08:00",
  "closeTime": "20:00",
  "avgPickupMin": 15,            // stall.avgPickupMin
  "isHalal": true,               // stall.isHalal
  "merchantId": "m_001"          // 关联商家
}
```

👉 对应前端 Model：[models/stall.dart](../lib/models/stall.dart) 的 `Stall.fromJson()`。  
⚠️ 如果后端字段命名不一样（比如后端叫 `storeName`，模型字段是 `name`），**不要改 `Stall.fromJson`**，改 `_realFetchStalls` 里的映射：

```dart
// _realFetchStalls 里，创建 Stall 前把后端 key 转成模型 key
list.add(Stall.fromJson({
  'id': id,
  'name': rec['storeName'],      // 后端 storeName → 模型 name
  'categoryId': rec['catId'],    // 后端 catId → 模型 categoryId
  // ...
}));
```

### 4.2 /stalls/{id}/foods 菜品表

```jsonc
// GET /stalls/{stallId}/foods.json
{
  "name": "椰浆饭 Nasi Lemak",
  "desc": "经典马来风味配江鱼仔、叁巴酱",
  "price": 8.50,
  "imageUrl": "",
  "imageEmoji": "🍛",
  "category": "主食",
  "isAvailable": true,
  "isSpicy": false,
  "isVegetarian": false,
  "rating": 4.8,
  "soldCount": 512
}
```

👉 Model: [models/food_item.dart](../lib/models/food_item.dart)

### 4.3 /orders 订单表

```jsonc
// POST /orders.json（body 结构就是前端 _buildOrderBody 发出去的）
{
  "userId": "u_student_01",
  "stallId": "-Nxxx01",
  "stallName": "阿嬷椰浆饭",
  "items": [
    { "foodId": "...", "name": "椰浆饭", "price": 8.50, "qty": 1, "remark": "" }
  ],
  "subtotal": 16.50,
  "couponDiscount": 2.00,
  "couponId": "c_001",
  "totalAmount": 14.50,
  "pickupTime": "2026-08-12T12:30:00",
  "remark": "少辣",
  "status": 0,          // 0=待支付,1=待接单,2=准备中,3=待取餐,4=已完成,5=已取消
  "pickupCode": "A472",
  "orderNo": "CH20260812001",
  "createdAt": "2026-08-12T09:00:00Z",
  "pointsEarned": 14,
  "merchantId": "m_001",        // 方便商家侧查询
  "paymentMethod": "fpx",       // 支付后填写
  "paidAt": "2026-08-12T09:01:00Z"
}
```

👉 Model: [models/order.dart](../lib/models/order.dart)  
🚨 **重要**：订单状态码枚举**必须一致**：
| 状态值 | 含义 | 谁触发 |
|--------|------|--------|
| 0 | 待支付 | 前端提交订单 |
| 1 | 待接单 | 支付成功 → 后端/前端改 status |
| 2 | 准备中 | 商家后台点「接单」 |
| 3 | 待取餐 | 商家后台点「已出餐」 |
| 4 | 已完成 | 商家后台点「已完成」 |
| 5 | 已取消 | 任一方取消 |

### 4.4 /coupons 优惠券池

```jsonc
// GET /coupons.json
{
  "title": "满20减5 · 大学限定",
  "discountAmount": 5.00,   // 或用 discountPct: 10（表示9折）
  "discountPct": null,
  "minPurchase": 20.00,
  "type": "location",       // location / welcome / points
  "locationTag": "马来亚大学",
  "desc": "本校学生专属优惠",
  "validFrom": "2026-08-01",
  "validTo": "2026-08-31",
  "isUsed": false,
  "pointsRequired": 500     // 只有 type=points 时有值
}
```

👉 Model: [models/coupon.dart](../lib/models/coupon.dart)

### 4.5 /user_coupons/{userId} 用户券包

```jsonc
// GET /user_coupons/u_student_01.json
// PUT /user_coupons/u_student_01/c_001.json  { "claimedAt": "...", "source": "claim/points" }
```

✅ `exchangeCouponByPoints` 已经写好 `POST + PATCH` 双操作逻辑。

### 4.6 /points/{userId} 积分

```jsonc
// GET /points/u_student_01.json → { "balance": 1280 }
// PATCH /points/u_student_01.json → { "balance": {".sv":{"increment":-500}} }
```

✅ `ServerValue.subtract / add / timestamp` Helper 已写好。

### 4.7 /merchants/{merchantId}/stats 商家统计

```jsonc
// GET /merchants/m_001/stats.json
{
  "orderCount": 42,          // 今日订单数
  "revenue": 680.0,          // 今日营业额 RM
  "avgOrderValue": 16.19,    // 客单价
  "todayChart": [20,35,28,48,40,55,32] // 一 二 三 四 五 六 日 柱状图数据
}
```

👉 字段名不一致时，`_realFetchMerchantStats` 里已有 `??` 兜底（支持 `total_orders`、`total_revenue` 等）。

---

## 5. 后端字段名不一致怎么办？（**仍然不改 UI**）

### ✅ 推荐做法：适配层 → 只改 `_realXxx()`

**示例**：后端把摊位名写成了 `store_name`，但模型要的是 `name`：

```dart
Future<List<Stall>> _realFetchStalls({...}) async {
  final raw = await _httpGet(ApiConstants.stalls);
  final list = <Stall>[];
  if (raw['data'] is Map) {
    (raw['data'] as Map).forEach((id, rec) {
      // 🔧 这里就是适配层！后端字段名和模型对不上的，一行就修好了。
      list.add(Stall.fromJson({
        'id': id,
        'name': rec['store_name'] ?? rec['title'] ?? rec['name'], // 多字段兼容
        'categoryId': rec['cat_id'],
        'rating': (rec['star_rating'] ?? 0).toDouble(),           // star_rating → rating
        // ...
      }));
    });
  }
  return list; // 返回类型仍然是 List<Stall>，上游一无所知
}
```

### ❌ 绝对不要做的事

1. **不要改 `Stall.fromJson`** → 一改所有 Mock 也会崩
2. **不要改 `Provider`** → Provider 调 ApiService 的方式和期望的 return 类型就变了
3. **不要改 UI Widget** → 风险最高、完全没必要

---

## 6. 联调 checklist

交给后端 LI RUIQIN 一份，按顺序勾：

- [ ] 1. 确认 Firebase Realtime Database URL
  - 前端对照：`lib/core/constants/api_constants.dart` 里的 `baseUrl`
- [ ] 2. 写入 3+ 条 /stalls Mock 数据（字段按 §4.1）
  - 前端改 `useMock=false` → 首页「附近摊位」能显示 3 条 → ✅ Stall 链路通
- [ ] 3. 写入 stalls/{id}/foods 5+ 条（§4.2）
  - 首页 → 点击摊位 → 菜品列表显示 → ✅ StallDetail 链路通
- [ ] 4. 用 API 客户端 POST /orders 一个订单（§4.3 body）
  - Flutter 走一遍结算 → 拿到 pickupCode → ✅ 下单链路通
- [ ] 5. GET /orders.json?orderBy="userId"&equalTo="u_student_01" 能返回
  - Flutter 「我的订单」显示 → ✅ 查询链路通
- [ ] 6. PATCH /orders/{id}.json → 改 status=2/3/4
  - 商家后台 接单 → 出餐 → 完成 都能切换 → ✅ 状态流链路通
- [ ] 7. /coupons 和 /user_coupons 至少各 3 条
  - 优惠券中心能看到；积分兑换后余额-500，券包+1 → ✅ 优惠券链路通
- [ ] 8. /points/{id} balance 字段正确增减
  - 下单后自动+积分（由后端完成，或前端支付成功回调后调用）→ ✅ 积分链路通
- [ ] 9. /merchants/m_001/stats 有数据
  - 商家 Dashboard 三个数字 + 柱状图都出现 → ✅ 商家统计链路通

**全部打勾 = 联调完成。UI 页面全程没改过一行代码。**

---

## 7. 附录：接口返回类型签名（强制不变）

ApiService 对外暴露的 14 个公开方法签名。**这些签名永远保持不变**，确保 Provider/UI 无感：

```dart
// ---------- Stall ----------
Future<List<Stall>> fetchStalls({String? categoryId, String? keyword});
Future<StallDetailDto> fetchStallDetail(String stallId);
//   StallDetailDto = { Stall stall; List<FoodItem> foods; }

// ---------- Order ----------
Future<Map<String, dynamic>> createOrder({
  required String userId, required String stallId, required String stallName,
  required List<Map<String, dynamic>> items, required double subtotal,
  double couponDiscount = 0, String couponId = '',
  required String pickupTime, String remark = '',
});
//   returns: { 'orderId': String, 'orderNo': String,
//              'pickupCode': String, 'pointsEarned': int }

Future<List<Order>> fetchUserOrders(String userId);
Future<void> updateOrderStatus(String orderId, int status);

// ---------- Merchant ----------
Future<List<Order>> fetchMerchantOrders(String merchantId);
Future<Map<String, dynamic>> fetchMerchantStats(String merchantId, {DateTime? date});
//   returns: { 'orderCount': int, 'revenue': double,
//              'avgOrderValue': double, 'todayChart': List<int> }

// ---------- Coupon ----------
Future<List<Coupon>> fetchAvailableCoupons({double? lat, double? lng});
Future<List<Coupon>> fetchUserCoupons(String userId);
Future<bool> claimCoupon(String userId, String couponId);

// ---------- Points ----------
Future<int> fetchUserPoints(String userId);
Future<bool> exchangeCouponByPoints(String userId, String couponId, int pointsCost);
```

---

## ✅ 最终承诺

> 只要后端按 §4 提供 Firebase JSON 结构：  
> **前端仅需修改 app_environment.dart 里 `useMock = false` 这 1 行，即可完成全链路对接，20 个 UI 页面 0 改动。**  
> 如果后端字段名不一样，只在 `api_service.dart` 的 `_realXxx()` 方法里做一对一映射即可，仍然 0 UI 改动。

— YU CHENG · Week 9-12 前端交付
