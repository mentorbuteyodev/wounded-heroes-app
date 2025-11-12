// lib/src/features/bookings/data/program_repository.dart
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:wounded_heroes_app/src/features/bookings/domain/program_model.dart';

class ProgramRepository {
  final FirebaseFirestore _firestore;

  ProgramRepository({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _programs => _firestore.collection('programs');

  Future<void> addProgramFromAdmin({
    required String title,
    required String description,
    required String location,
    required int capacity,
    required int totalMilestones,
    required DateTime programDate,
    required String category,
    required String targetAudience,
  }) async {
    try {
      await _programs.add({
        'title': title,
        'description': description,
        'location': location,
        'programDate': Timestamp.fromDate(programDate),
        'capacity': capacity,
        'totalMilestones': totalMilestones,
        'category': category,
        'targetAudience': targetAudience,
        'attendees': [],
      });
    } catch (e) {
      throw Exception('Error creating program: $e');
    }
  }

  Future<void> updateProgram(Program program) async {
    try {
      await _programs
          .doc(program.id)
          .set(program.toMap(), SetOptions(merge: true));
    } catch (e) {
      throw Exception('Error updating program: $e');
    }
  }

  Future<void> deleteProgram(String programId) async {
    try {
      await _programs.doc(programId).delete();
    } catch (e) {
      throw Exception('Error deleting program: $e');
    }
  }

  Stream<List<Program>> getAvailableProgramsStream(String userServiceType) {
    return _programs
        .where('targetAudience', whereIn: ['All Welcome', userServiceType])
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) {
            return Program.fromMap(doc.id, doc.data() as Map<String, dynamic>);
          }).toList();
        });
  }

  Stream<List<Program>> getProgramsStream() {
    return _programs.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Program.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  Stream<List<Program>> getMyBookingsStream(String userId) {
    return _programs.where('attendees', arrayContains: userId).snapshots().map((
      snapshot,
    ) {
      return snapshot.docs.map((doc) {
        return Program.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }).toList();
    });
  }

  Future<Program> getProgramById(String programId) async {
    try {
      final doc = await _programs.doc(programId).get();
      if (doc.exists) {
        return Program.fromMap(doc.id, doc.data() as Map<String, dynamic>);
      }
      throw Exception('Program not found.');
    } catch (e) {
      throw Exception('Error fetching program: $e');
    }
  }

  Stream<int> getTotalBookingCountStream() {
    return _programs.snapshots().map((snapshot) {
      return snapshot.docs.where((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return (data['attendees'] as List).isNotEmpty;
      }).length;
    });
  }

  Future<void> bookProgram({
    required String programId,
    required String userId,
  }) async {
    try {
      await _programs.doc(programId).update({
        'attendees': FieldValue.arrayUnion([userId]),
      });
    } catch (e) {
      throw Exception('Error booking program: $e');
    }
  }

  Future<void> cancelBooking({
    required String programId,
    required String userId,
  }) async {
    try {
      await _programs.doc(programId).update({
        'attendees': FieldValue.arrayRemove([userId]),
      });
    } catch (e) {
      throw Exception('Error canceling booking: $e');
    }
  }
}
