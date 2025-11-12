// lib/src/features/progression_tracking/data/progress_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wounded_heroes_app/src/features/progression_tracking/domain/progress_entry_model.dart';

class ProgressRepository {
  final FirebaseFirestore _firestore;

  ProgressRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _progressEntries =>
      _firestore.collection('progress_entries');

  Stream<List<ProgressEntry>> getAllProgressEntriesStream() {
    return _progressEntries
        .orderBy('entryDate', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return ProgressEntry.fromMap(
              doc.id,
              doc.data() as Map<String, dynamic>,
            );
          }).toList();
        });
  }

  Future<void> updateProgressEntry(ProgressEntry entry) async {
    try {
      if (entry.id == null || entry.id!.isEmpty) {
        throw Exception('Cannot update entry without an ID.');
      }
      await _progressEntries
          .doc(entry.id)
          .set(entry.toMap(), SetOptions(merge: true));
    } catch (e) {
      throw Exception('Error updating progress entry: $e');
    }
  }

  Future<void> deleteProgressEntry(String entryId) async {
    try {
      await _progressEntries.doc(entryId).delete();
    } catch (e) {
      throw Exception('Error deleting progress entry: $e');
    }
  }

  Stream<List<ProgressEntry>> getAllUserProgressStream(String userId) {
    return _progressEntries
        .where('userId', isEqualTo: userId)
        .orderBy('entryDate')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return ProgressEntry.fromMap(
              doc.id,
              doc.data() as Map<String, dynamic>,
            );
          }).toList();
        });
  }

  Stream<List<ProgressEntry>> getProgressStream({
    required String userId,
    required String programId,
  }) {
    return _progressEntries
        .where('userId', isEqualTo: userId)
        .where('programId', isEqualTo: programId)
        .orderBy('entryDate', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return ProgressEntry.fromMap(
              doc.id,
              doc.data() as Map<String, dynamic>,
            );
          }).toList();
        });
  }

  Future<void> addProgressEntry(ProgressEntry entry) async {
    try {
      await _progressEntries.add(entry.toMap());
    } catch (e) {
      throw Exception('Error adding progress entry: $e');
    }
  }
}
