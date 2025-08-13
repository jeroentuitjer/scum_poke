import 'package:cloud_firestore/cloud_firestore.dart';

class Room {
  final String id;
  final String name;
  final String pokeMasterId;
  final List<String> scumIds;
  final bool isRevealed;
  final DateTime createdAt;
  final DateTime? lastVoteTime;
  final String? currentStory;

  const Room({
    required this.id,
    required this.name,
    required this.pokeMasterId,
    required this.scumIds,
    this.isRevealed = false,
    required this.createdAt,
    this.lastVoteTime,
    this.currentStory,
  });

  factory Room.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Room(
      id: doc.id,
      name: data['name'] ?? '',
      pokeMasterId: data['pokeMasterId'] ?? '',
      scumIds: List<String>.from(data['scumIds'] ?? []),
      isRevealed: data['isRevealed'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastVoteTime: data['lastVoteTime'] != null
          ? (data['lastVoteTime'] as Timestamp).toDate()
          : null,
      currentStory: data['currentStory'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'pokeMasterId': pokeMasterId,
      'scumIds': scumIds,
      'isRevealed': isRevealed,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastVoteTime': lastVoteTime != null
          ? Timestamp.fromDate(lastVoteTime!)
          : null,
      'currentStory': currentStory,
    };
  }

  Room copyWith({
    String? id,
    String? name,
    String? pokeMasterId,
    List<String>? scumIds,
    bool? isRevealed,
    DateTime? createdAt,
    DateTime? lastVoteTime,
    String? currentStory,
  }) {
    return Room(
      id: id ?? this.id,
      name: name ?? this.name,
      pokeMasterId: pokeMasterId ?? this.pokeMasterId,
      scumIds: scumIds ?? this.scumIds,
      isRevealed: isRevealed ?? this.isRevealed,
      createdAt: createdAt ?? this.createdAt,
      lastVoteTime: lastVoteTime ?? this.lastVoteTime,
      currentStory: currentStory ?? this.currentStory,
    );
  }

  bool get hasActiveVoting => !isRevealed && scumIds.isNotEmpty;
  int get participantCount => scumIds.length + 1; // +1 for poke master

  @override
  String toString() {
    return 'Room(id: $id, name: $name, pokeMasterId: $pokeMasterId, scumCount: ${scumIds.length})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Room && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
