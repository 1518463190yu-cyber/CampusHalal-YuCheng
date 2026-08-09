import 'food_item.dart';

class Stall {
  final String id;
  final String name;
  final String imageUrl;
  final String category;
  final String categoryIcon;
  final double rating;
  final double distanceKm;
  final String openHours;
  final String avgPickupTime;
  final bool isHalalCertified;
  final String locationTag; // e.g. "XX大学限定"
  final List<FoodItem> foods;

  const Stall({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.category,
    required this.categoryIcon,
    required this.rating,
    required this.distanceKm,
    required this.openHours,
    required this.avgPickupTime,
    this.isHalalCertified = true,
    this.locationTag = '',
    this.foods = const [],
  });

  // Demo mock data
  static List<Stall> get mockStalls => [
        Stall(
          id: 's001',
          name: '阿嬷椰浆饭',
          imageUrl: 'https://picsum.photos/seed/stall1/400/200',
          category: '马来菜',
          categoryIcon: '🍛',
          rating: 4.8,
          distanceKm: 0.3,
          openHours: '07:00 - 20:00',
          avgPickupTime: '15分钟',
          locationTag: '主校区食堂',
          foods: FoodItem.mockNasiLemak,
        ),
        Stall(
          id: 's002',
          name: 'Ali Mamak 档',
          imageUrl: 'https://picsum.photos/seed/stall2/400/200',
          category: '印度餐',
          categoryIcon: '🍲',
          rating: 4.6,
          distanceKm: 0.5,
          openHours: '24小时营业',
          avgPickupTime: '20分钟',
          locationTag: '工程学院',
          foods: FoodItem.mockMamak,
        ),
        Stall(
          id: 's003',
          name: '中华面馆',
          imageUrl: 'https://picsum.photos/seed/stall3/400/200',
          category: '中华餐',
          categoryIcon: '🥢',
          rating: 4.5,
          distanceKm: 0.2,
          openHours: '08:00 - 21:00',
          avgPickupTime: '12分钟',
          foods: FoodItem.mockChinese,
        ),
        Stall(
          id: 's004',
          name: 'Burger Lab',
          imageUrl: 'https://picsum.photos/seed/stall4/400/200',
          category: '西餐',
          categoryIcon: '🍔',
          rating: 4.7,
          distanceKm: 0.4,
          openHours: '10:00 - 22:00',
          avgPickupTime: '18分钟',
          foods: FoodItem.mockWestern,
        ),
        Stall(
          id: 's005',
          name: 'Teh Tarik 小站',
          imageUrl: 'https://picsum.photos/seed/stall5/400/200',
          category: '饮料',
          categoryIcon: '🧋',
          rating: 4.9,
          distanceKm: 0.1,
          openHours: '07:00 - 22:00',
          avgPickupTime: '5分钟',
          foods: FoodItem.mockDrinks,
        ),
        Stall(
          id: 's006',
          name: 'Kerepek 脆之家',
          imageUrl: 'https://picsum.photos/seed/stall6/400/200',
          category: '小吃',
          categoryIcon: '🍟',
          rating: 4.4,
          distanceKm: 0.3,
          openHours: '09:00 - 19:00',
          avgPickupTime: '10分钟',
          foods: FoodItem.mockSnacks,
        ),
      ];

  Stall copyWith({
    String? id,
    String? name,
    String? imageUrl,
    String? category,
    String? categoryIcon,
    double? rating,
    double? distanceKm,
    String? openHours,
    String? avgPickupTime,
    bool? isHalalCertified,
    String? locationTag,
    List<FoodItem>? foods,
  }) {
    return Stall(
      id: id ?? this.id,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      category: category ?? this.category,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      rating: rating ?? this.rating,
      distanceKm: distanceKm ?? this.distanceKm,
      openHours: openHours ?? this.openHours,
      avgPickupTime: avgPickupTime ?? this.avgPickupTime,
      isHalalCertified: isHalalCertified ?? this.isHalalCertified,
      locationTag: locationTag ?? this.locationTag,
      foods: foods ?? this.foods,
    );
  }
}
