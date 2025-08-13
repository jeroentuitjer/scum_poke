import 'package:cloud_firestore/cloud_firestore.dart';

class User {
  final String id;
  final String name;
  final String? avatar;
  final bool isPokeMaster;
  final DateTime createdAt;
  final DateTime lastSeen;

  const User({
    required this.id,
    required this.name,
    this.avatar,
    this.isPokeMaster = false,
    required this.createdAt,
    required this.lastSeen,
  });

  factory User.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return User(
      id: doc.id,
      name: data['name'] ?? '',
      avatar: data['avatar'],
      isPokeMaster: data['isPokeMaster'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastSeen: (data['lastSeen'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'avatar': avatar,
      'isPokeMaster': isPokeMaster,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastSeen': Timestamp.fromDate(lastSeen),
    };
  }

  User copyWith({
    String? id,
    String? name,
    String? avatar,
    bool? isPokeMaster,
    DateTime? createdAt,
    DateTime? lastSeen,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      avatar: avatar ?? this.avatar,
      isPokeMaster: isPokeMaster ?? this.isPokeMaster,
      createdAt: createdAt ?? this.createdAt,
      lastSeen: lastSeen ?? this.lastSeen,
    );
  }

  @override
  String toString() {
    return 'User(id: $id, name: $name, isPokeMaster: $isPokeMaster)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is User && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
