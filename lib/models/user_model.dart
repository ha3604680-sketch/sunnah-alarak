import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String uid;
  final String name;
  final String phone;
  final String email;
  final String role; // customer | admin
  final bool isGuest;
  final List<String> fcmTokens;
  final int orderCount;
  final double totalSpent;
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.email,
    this.role = 'customer',
    this.isGuest = false,
    this.fcmTokens = const [],
    this.orderCount = 0,
    this.totalSpent = 0.0,
    required this.createdAt,
  });

  bool get isAdmin => role == 'admin';

  UserModel copyWith({
    String? name,
    String? phone,
    String? email,
    String? role,
    bool? isGuest,
    List<String>? fcmTokens,
    int? orderCount,
    double? totalSpent,
  }) {
    return UserModel(
      uid: uid,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      role: role ?? this.role,
      isGuest: isGuest ?? this.isGuest,
      fcmTokens: fcmTokens ?? this.fcmTokens,
      orderCount: orderCount ?? this.orderCount,
      totalSpent: totalSpent ?? this.totalSpent,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toMap() => {
        'name': name,
        'phone': phone,
        'email': email,
        'role': role,
        'isGuest': isGuest,
        'fcmTokens': fcmTokens,
        'orderCount': orderCount,
        'totalSpent': double.parse(totalSpent.toStringAsFixed(2)),
        'createdAt': Timestamp.fromDate(createdAt),
      };

  factory UserModel.fromMap(String uid, Map<String, dynamic> map) {
    final rawCreated = map['createdAt'];
    final created = rawCreated is Timestamp
        ? rawCreated.toDate()
        : (rawCreated is String
            ? (DateTime.tryParse(rawCreated) ?? DateTime.now())
            : DateTime.now());
    return UserModel(
      uid: uid,
      name: (map['name'] ?? '').toString(),
      phone: (map['phone'] ?? '').toString(),
      email: (map['email'] ?? '').toString(),
      role: (map['role'] ?? 'customer').toString(),
      isGuest: map['isGuest'] == true,
      fcmTokens: (map['fcmTokens'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      orderCount: (map['orderCount'] as num?)?.toInt() ?? 0,
      totalSpent: (map['totalSpent'] as num?)?.toDouble() ?? 0.0,
      createdAt: created,
    );
  }
}
