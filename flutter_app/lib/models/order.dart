import 'cart_item.dart';

class Order {
  final String id;
  final String orderNo;
  final String userId;
  final String stallId;
  final String stallName;
  final List<CartItem> items;
  final double subtotal;
  final double couponDiscount;
  final double totalAmount;
  final String couponId;
  final int status; // 0待支付 1待接单 2待出餐 3待取餐 4已完成 5已取消
  final String pickupCode;
  final String pickupTime;
  final String remark;
  final String paymentMethod;
  final DateTime createdAt;
  final int pointsEarned;

  const Order({
    required this.id,
    required this.orderNo,
    required this.userId,
    required this.stallId,
    required this.stallName,
    required this.items,
    required this.subtotal,
    required this.couponDiscount,
    required this.totalAmount,
    this.couponId = '',
    required this.status,
    required this.pickupCode,
    required this.pickupTime,
    this.remark = '',
    this.paymentMethod = '',
    required this.createdAt,
    required this.pointsEarned,
  });

  String get statusText {
    const map = {
      0: '待支付',
      1: '待接单',
      2: '待出餐',
      3: '待取餐',
      4: '已完成',
      5: '已取消',
    };
    return map[status] ?? '未知';
  }

  // Mock orders
  static List<Order> get mockOrders => [
        Order(
          id: 'o001',
          orderNo: 'CH20240520001',
          userId: 'u001',
          stallId: 's001',
          stallName: '阿嬷椰浆饭',
          items: [
            CartItem(
              foodId: 'f001', stallId: 's001', stallName: '阿嬷椰浆饭',
              foodName: '经典椰浆饭', foodImage: 'https://picsum.photos/seed/f1/200',
              unitPrice: 8.50, quantity: 1,
            ),
            CartItem(
              foodId: 'd001', stallId: 's001', stallName: '阿嬷椰浆饭',
              foodName: '拉茶', foodImage: 'https://picsum.photos/seed/d1/200',
              unitPrice: 4.00, quantity: 2,
            ),
          ],
          subtotal: 16.50,
          couponDiscount: 2.00,
          totalAmount: 14.50,
          couponId: 'cp_newuser',
          status: 3,
          pickupCode: 'A472',
          pickupTime: '12:30',
          remark: '少辣',
          paymentMethod: 'GrabPay',
          createdAt: DateTime.now().subtract(const Duration(minutes: 15)),
          pointsEarned: 14,
        ),
        Order(
          id: 'o002',
          orderNo: 'CH20240519003',
          userId: 'u001',
          stallId: 's003',
          stallName: '中华面馆',
          items: [
            CartItem(
              foodId: 'c001', stallId: 's003', stallName: '中华面馆',
              foodName: '云吞面', foodImage: 'https://picsum.photos/seed/c1/200',
              unitPrice: 8.00, quantity: 2,
            ),
          ],
          subtotal: 16.00,
          couponDiscount: 0,
          totalAmount: 16.00,
          status: 4,
          pickupCode: 'B156',
          pickupTime: '13:00',
          paymentMethod: 'FPX',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
          pointsEarned: 16,
        ),
        Order(
          id: 'o003',
          orderNo: 'CH20240518007',
          userId: 'u001',
          stallId: 's005',
          stallName: 'Teh Tarik 小站',
          items: [
            CartItem(
              foodId: 'd001', stallId: 's005', stallName: 'Teh Tarik 小站',
              foodName: '拉茶', foodImage: 'https://picsum.photos/seed/d1/200',
              unitPrice: 4.00, quantity: 1,
            ),
          ],
          subtotal: 4.00,
          couponDiscount: 0,
          totalAmount: 4.00,
          status: 4,
          pickupCode: 'C891',
          pickupTime: '11:00',
          paymentMethod: 'Touch n Go',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
          pointsEarned: 4,
        ),
      ];

  // Merchant mock (view of orders received by stall s001)
  static List<Order> get merchantMockOrders => [
        Order(
          id: 'm001', orderNo: 'CH20240520010', userId: 'u_student_a',
          stallId: 's001', stallName: '阿嬷椰浆饭',
          items: [
            CartItem(foodId: 'f002', stallId: 's001', stallName: '阿嬷椰浆饭',
                foodName: '椰浆饭加炸鸡', foodImage: 'https://picsum.photos/seed/f2/200',
                unitPrice: 12.00, quantity: 1),
            CartItem(foodId: 'd002', stallId: 's001', stallName: '阿嬷椰浆饭',
                foodName: '奶茶冰', foodImage: 'https://picsum.photos/seed/d2/200',
                unitPrice: 5.50, quantity: 1),
          ],
          subtotal: 17.50, couponDiscount: 0, totalAmount: 17.50,
          status: 1, pickupCode: 'D305', pickupTime: '12:15',
          remark: '咖喱多一点',
          createdAt: DateTime.now().subtract(const Duration(minutes: 2)),
          pointsEarned: 17,
        ),
        Order(
          id: 'm002', orderNo: 'CH20240520009', userId: 'u_student_b',
          stallId: 's001', stallName: '阿嬷椰浆饭',
          items: [
            CartItem(foodId: 'f001', stallId: 's001', stallName: '阿嬷椰浆饭',
                foodName: '经典椰浆饭', foodImage: 'https://picsum.photos/seed/f1/200',
                unitPrice: 8.50, quantity: 2),
          ],
          subtotal: 17.00, couponDiscount: 5.00, totalAmount: 12.00,
          status: 2, pickupCode: 'E782', pickupTime: '12:20',
          createdAt: DateTime.now().subtract(const Duration(minutes: 8)),
          pointsEarned: 12,
        ),
        Order(
          id: 'm003', orderNo: 'CH20240520008', userId: 'u_student_c',
          stallId: 's001', stallName: '阿嬷椰浆饭',
          items: [
            CartItem(foodId: 'f003', stallId: 's001', stallName: '阿嬷椰浆饭',
                foodName: '咖喱鸡椰浆饭', foodImage: 'https://picsum.photos/seed/f3/200',
                unitPrice: 10.50, quantity: 1),
          ],
          subtotal: 10.50, couponDiscount: 0, totalAmount: 10.50,
          status: 3, pickupCode: 'F429', pickupTime: '12:10',
          createdAt: DateTime.now().subtract(const Duration(minutes: 18)),
          pointsEarned: 10,
        ),
      ];
}
