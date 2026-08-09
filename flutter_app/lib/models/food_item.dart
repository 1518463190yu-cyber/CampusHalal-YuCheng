class FoodItem {
  final String id;
  final String name;
  final String description;
  final String imageUrl;
  final double price;
  final String category;
  final bool isAvailable;
  final bool isBestSeller;
  final bool isNew;
  final int discountPct; // 0 = no discount

  const FoodItem({
    required this.id,
    required this.name,
    required this.description,
    required this.imageUrl,
    required this.price,
    required this.category,
    this.isAvailable = true,
    this.isBestSeller = false,
    this.isNew = false,
    this.discountPct = 0,
  });

  double get finalPrice {
    if (discountPct > 0) {
      return price * (1 - discountPct / 100);
    }
    return price;
  }

  // ===== Mock Data =====
  static List<FoodItem> get mockNasiLemak => [
        FoodItem(
          id: 'f001', name: '经典椰浆饭 Nasi Lemak',
          description: '香浓椰浆饭配江鱼仔、花生、鸡蛋、叁巴酱，马来风味必吃',
          imageUrl: 'https://picsum.photos/seed/f1/200',
          price: 8.50, category: '主食', isBestSeller: true,
        ),
        FoodItem(
          id: 'f002', name: '椰浆饭加炸鸡',
          description: '椰浆饭配酥脆炸鸡，大份满足',
          imageUrl: 'https://picsum.photos/seed/f2/200',
          price: 12.00, category: '主食', isBestSeller: true,
        ),
        FoodItem(
          id: 'f003', name: '咖喱鸡椰浆饭',
          description: '香浓咖喱鸡腿 + 椰浆饭',
          imageUrl: 'https://picsum.photos/seed/f3/200',
          price: 10.50, category: '主食',
        ),
        FoodItem(
          id: 'f004', name: '叁巴虾',
          description: '辣味叁巴炒虾，单点菜',
          imageUrl: 'https://picsum.photos/seed/f4/200',
          price: 6.00, category: '配菜', isNew: true,
        ),
      ];

  static List<FoodItem> get mockMamak => [
        FoodItem(
          id: 'm001', name: '印度煎饼 Roti Canai',
          description: '酥脆煎饼配咖喱酱',
          imageUrl: 'https://picsum.photos/seed/m1/200',
          price: 3.50, category: '主食', isBestSeller: true,
        ),
        FoodItem(
          id: 'm002', name: '羊肉咖喱',
          description: '慢炖羊肉咖喱',
          imageUrl: 'https://picsum.photos/seed/m2/200',
          price: 9.00, category: '主食',
        ),
      ];

  static List<FoodItem> get mockChinese => [
        FoodItem(
          id: 'c001', name: '云吞面',
          description: '港式云吞面，Q弹面条',
          imageUrl: 'https://picsum.photos/seed/c1/200',
          price: 8.00, category: '主食', isBestSeller: true,
        ),
      ];

  static List<FoodItem> get mockWestern => [
        FoodItem(
          id: 'w001', name: '双层芝士汉堡',
          description: '双牛肉饼 + 双层芝士',
          imageUrl: 'https://picsum.photos/seed/w1/200',
          price: 15.90, category: '主食', isBestSeller: true, discountPct: 10,
        ),
      ];

  static List<FoodItem> get mockDrinks => [
        FoodItem(
          id: 'd001', name: '拉茶 Teh Tarik',
          description: '香浓南洋拉茶',
          imageUrl: 'https://picsum.photos/seed/d1/200',
          price: 4.00, category: '饮料', isBestSeller: true,
        ),
        FoodItem(
          id: 'd002', name: '奶茶冰',
          description: '丝滑奶茶',
          imageUrl: 'https://picsum.photos/seed/d2/200',
          price: 5.50, category: '饮料', isNew: true,
        ),
      ];

  static List<FoodItem> get mockSnacks => [
        FoodItem(
          id: 'sn001', name: '炸香蕉',
          description: '金黄酥脆炸香蕉',
          imageUrl: 'https://picsum.photos/seed/sn1/200',
          price: 3.00, category: '小吃',
        ),
      ];
}
