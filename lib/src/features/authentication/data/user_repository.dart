// lib/src/features/authentication/data/user_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wounded_heroes_app/src/features/authentication/domain/user_model.dart';

class UserRepository {
  final FirebaseFirestore _firestore;

  UserRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _users => _firestore.collection('users');

  Future<void> createUserProfile(UserProfile user) async {
    try {
      await _users.doc(user.uid).set(user.toMap());
    } catch (e) {
      throw Exception('Error saving profile: $e');
    }
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    final doc = await _users.doc(uid).get();
    if (doc.exists) {
      return UserProfile.fromMap(doc.data() as Map<String, dynamic>);
    }
    return null;
  }

  Future<void> updateUserProfile(UserProfile user) async {
    try {
      await _users.doc(user.uid).update(user.toMap());
    } catch (e) {
      throw Exception('Error updating profile: $e');
    }
  }

  Stream<List<UserProfile>> getAllUsersStream() {
    return _users.orderBy('name').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => UserProfile.fromMap(doc.data() as Map<String, dynamic>))
          .toList();
    });
  }

  Stream<int> getTotalParticipantCountStream() {
    return _users.snapshots().map((snapshot) => snapshot.docs.length);
  }

  Future<void> updateUserRole(String uid, String newRole) async {
    try {
      await _users.doc(uid).update({'role': newRole});
    } catch (e) {
      throw Exception('Error updating user role: $e');
    }
  }

  Future<void> deleteUserProfile(String uid) async {
    try {
      await _users.doc(uid).delete();
    } catch (e) {
      throw Exception('Error deleting user profile: $e');
    }
  }
}
