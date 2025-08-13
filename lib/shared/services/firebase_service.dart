import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:scumpoke/shared/models/user.dart';
import 'package:scumpoke/shared/models/room.dart';
import 'package:scumpoke/shared/models/vote.dart';
import 'package:uuid/uuid.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final _uuid = const Uuid();

  // Authentication methods
  Future<firebase_auth.UserCredential?> signInAnonymously() async {
    try {
      return await _auth.signInAnonymously();
    } catch (e) {
      print('Error signing in anonymously: $e');
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print('Error signing out: $e');
    }
  }

  firebase_auth.User? get currentUser => _auth.currentUser;

  Stream<firebase_auth.User?> get authStateChanges => _auth.authStateChanges();

  // User management
  Future<void> createUser({
    required String name,
    required bool isPokeMaster,
    String? avatar,
  }) async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        final userData = User(
          id: user.uid,
          name: name,
          avatar: avatar,
          isPokeMaster: isPokeMaster,
          createdAt: DateTime.now(),
          lastSeen: DateTime.now(),
        );

        await _firestore
            .collection('users')
            .doc(user.uid)
            .set(userData.toFirestore());
      }
    } catch (e) {
      print('Error creating user: $e');
      rethrow;
    }
  }

  Future<User?> getUser(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (doc.exists) {
        return User.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting user: $e');
      return null;
    }
  }

  Future<void> updateUserLastSeen(String userId) async {
    try {
      await _firestore.collection('users').doc(userId).update({
        'lastSeen': Timestamp.fromDate(DateTime.now()),
      });
    } catch (e) {
      print('Error updating user last seen: $e');
    }
  }

  // Room management
  Future<String> createRoom({
    required String name,
    required String pokeMasterId,
    String? currentStory,
  }) async {
    try {
      final roomId = _uuid.v4();
      final room = Room(
        id: roomId,
        name: name,
        pokeMasterId: pokeMasterId,
        scumIds: [],
        isRevealed: false,
        createdAt: DateTime.now(),
        currentStory: currentStory,
      );

      await _firestore.collection('rooms').doc(roomId).set(room.toFirestore());

      return roomId;
    } catch (e) {
      print('Error creating room: $e');
      rethrow;
    }
  }

  Future<Room?> getRoom(String roomId) async {
    try {
      final doc = await _firestore.collection('rooms').doc(roomId).get();
      if (doc.exists) {
        return Room.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Error getting room: $e');
      return null;
    }
  }

  Stream<Room> getRoomStream(String roomId) {
    return _firestore
        .collection('rooms')
        .doc(roomId)
        .snapshots()
        .map((doc) => Room.fromFirestore(doc));
  }

  Future<void> joinRoom(String roomId, String userId) async {
    try {
      await _firestore.collection('rooms').doc(roomId).update({
        'scumIds': FieldValue.arrayUnion([userId]),
      });
    } catch (e) {
      print('Error joining room: $e');
      rethrow;
    }
  }

  Future<void> leaveRoom(String roomId, String userId) async {
    try {
      await _firestore.collection('rooms').doc(roomId).update({
        'scumIds': FieldValue.arrayRemove([userId]),
      });
    } catch (e) {
      print('Error leaving room: $e');
      rethrow;
    }
  }

  Future<void> resetRoom(String roomId) async {
    try {
      await _firestore.collection('rooms').doc(roomId).update({
        'isRevealed': false,
        'lastVoteTime': Timestamp.fromDate(DateTime.now()),
      });

      // Clear all votes for this room
      final votesQuery = await _firestore
          .collection('votes')
          .doc(roomId)
          .collection('userVotes')
          .get();

      final batch = _firestore.batch();
      for (final doc in votesQuery.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      print('Error resetting room: $e');
      rethrow;
    }
  }

  Future<void> revealRoom(String roomId) async {
    try {
      await _firestore.collection('rooms').doc(roomId).update({
        'isRevealed': true,
      });
    } catch (e) {
      print('Error revealing room: $e');
      rethrow;
    }
  }

  // Voting methods
  Future<void> submitVote({
    required String roomId,
    required String userId,
    required String cardValue,
    String? userName,
  }) async {
    try {
      final vote = Vote(
        id: _uuid.v4(),
        userId: userId,
        roomId: roomId,
        cardValue: cardValue,
        timestamp: DateTime.now(),
        userName: userName,
      );

      await _firestore
          .collection('votes')
          .doc(roomId)
          .collection('userVotes')
          .doc(userId)
          .set(vote.toFirestore());
    } catch (e) {
      print('Error submitting vote: $e');
      rethrow;
    }
  }

  Stream<List<Vote>> getVotesStream(String roomId) {
    return _firestore
        .collection('votes')
        .doc(roomId)
        .collection('userVotes')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs.map((doc) => Vote.fromFirestore(doc)).toList(),
        );
  }

  Future<List<Vote>> getVotes(String roomId) async {
    try {
      final querySnapshot = await _firestore
          .collection('votes')
          .doc(roomId)
          .collection('userVotes')
          .get();

      return querySnapshot.docs.map((doc) => Vote.fromFirestore(doc)).toList();
    } catch (e) {
      print('Error getting votes: $e');
      return [];
    }
  }

  Future<void> clearVote(String roomId, String userId) async {
    try {
      await _firestore
          .collection('votes')
          .doc(roomId)
          .collection('userVotes')
          .doc(userId)
          .delete();
    } catch (e) {
      print('Error clearing vote: $e');
      rethrow;
    }
  }
}
