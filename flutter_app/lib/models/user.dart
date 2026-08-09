class User {
  final String id;
  final String name;
  final String phone;
  final String studentId;
  final String avatarUrl;
  final int points;
  final String university;
  final bool isMerchant;

  const User({
    required this.id,
    required this.name,
    required this.phone,
    required this.studentId,
    required this.avatarUrl,
    required this.points,
    this.university = '马来亚大学 UM',
    this.isMerchant = false,
  });

  static const demoStudent = User(
    id: 'u001',
    name: '余同学',
    phone: '0123456789',
    studentId: 'UM2023001234',
    avatarUrl: 'https://i.pravatar.cc/150?img=12',
    points: 1280,
  );

  static const demoMerchant = User(
    id: 'm001',
    name: '阿嬷椰浆饭',
    phone: '0129876543',
    studentId: '',
    avatarUrl: 'https://i.pravatar.cc/150?img=15',
    points: 0,
    isMerchant: true,
  );
}

class PointRecord {
  final DateTime date;
  final String description;
  final int points; // positive=earn, negative=spend
  final String type; // order, exchange, bonus

  const PointRecord({
    required this.date,
    required this.description,
    required this.points,
    required this.type,
  });

  static List<PointRecord> get mockRecords => [
        PointRecord(
          date: DateTime.now().subtract(const Duration(hours: 3)),
          description: '下单获得 #CH20240520001',
          points: 14,
          type: 'order',
        ),
        PointRecord(
          date: DateTime.now().subtract(const Duration(days: 1)),
          description: '下单获得 #CH20240519003',
          points: 16,
          type: 'order',
        ),
        PointRecord(
          date: DateTime.now().subtract(const Duration(days: 2)),
          description: '下单获得 #CH20240518007',
          points: 4,
          type: 'order',
        ),
        PointRecord(
          date: DateTime.now().subtract(const Duration(days: 5)),
          description: '兑换满20减5券',
          points: -500,
          type: 'exchange',
        ),
        PointRecord(
          date: DateTime.now().subtract(const Duration(days: 10)),
          description: '下单获得 #CH20240510002',
          points: 23,
          type: 'order',
        ),
      ];
}
