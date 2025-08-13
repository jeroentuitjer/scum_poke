import 'package:cloud_firestore/cloud_firestore.dart';

class Vote {
  final String id;
  final String userId;
  final String roomId;
  final String cardValue;
  final DateTime timestamp;
  final String? userName; // For display purposes

  const Vote({
    required this.id,
    required this.userId,
    required this.roomId,
    required this.cardValue,
    required this.timestamp,
    this.userName,
  });

  factory Vote.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Vote(
      id: doc.id,
      userId: data['userId'] ?? '',
      roomId: data['roomId'] ?? '',
      cardValue: data['cardValue'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      userName: data['userName'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'roomId': roomId,
      'cardValue': cardValue,
      'timestamp': Timestamp.fromDate(timestamp),
      'userName': userName,
    };
  }

  Vote copyWith({
    String? id,
    String? userId,
    String? roomId,
    String? cardValue,
    DateTime? timestamp,
    String? userName,
  }) {
    return Vote(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      roomId: roomId ?? this.roomId,
      cardValue: cardValue ?? this.cardValue,
      timestamp: timestamp ?? this.timestamp,
      userName: userName ?? this.userName,
    );
  }

  @override
  String toString() {
    return 'Vote(userId: $userId, cardValue: $cardValue, timestamp: $timestamp)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Vote && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

// Planning poker card values
class PlanningPokerCards {
  static const List<String> values = [
    '0',
    '1',
    '2',
    '3',
    '5',
    '8',
    '13',
    '21',
    '?',
    '∞',
    '☕',
  ];

  static const Map<String, String> descriptions = {
    '0': 'No effort needed',
    '1': 'Very simple task',
    '2': 'Simple task',
    '3': 'Small task',
    '5': 'Medium task',
    '8': 'Large task',
    '13': 'Very large task',
    '21': 'Huge task',
    '?': 'Need more info',
    '∞': 'Too complex to estimate',
    '☕': 'Need a coffee break!',
  };

  static String getDescription(String value) {
    return descriptions[value] ?? 'Unknown value';
  }
}
