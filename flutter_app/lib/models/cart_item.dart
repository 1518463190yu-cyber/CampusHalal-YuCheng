class CartItem {
  final String foodId;
  final String stallId;
  final String stallName;
  final String foodName;
  final String foodImage;
  final double unitPrice;
  int quantity;
  final String remark;

  CartItem({
    required this.foodId,
    required this.stallId,
    required this.stallName,
    required this.foodName,
    required this.foodImage,
    required this.unitPrice,
    this.quantity = 1,
    this.remark = '',
  });

  double get totalPrice => unitPrice * quantity;

  CartItem copyWith({
    String? foodId,
    String? stallId,
    String? stallName,
    String? foodName,
    String? foodImage,
    double? unitPrice,
    int? quantity,
    String? remark,
  }) {
    return CartItem(
      foodId: foodId ?? this.foodId,
      stallId: stallId ?? this.stallId,
      stallName: stallName ?? this.stallName,
      foodName: foodName ?? this.foodName,
      foodImage: foodImage ?? this.foodImage,
      unitPrice: unitPrice ?? this.unitPrice,
      quantity: quantity ?? this.quantity,
      remark: remark ?? this.remark,
    );
  }
}
