// lib/src/features/progression_tracking/domain/progress_entry_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class ProgressEntry {
  final String? id;
  final String userId;
  final String programId;
  final DateTime entryDate;
  final String entryType;
  final Map<String, dynamic> entryData;

  ProgressEntry({
    this.id,
    required this.userId,
    required this.programId,
    required this.entryDate,
    required this.entryType,
    required this.entryData,
  });

  factory ProgressEntry.fromMap(String id, Map<String, dynamic> map) {
    return ProgressEntry(
      id: id,
      userId: map['userId'] ?? '',
      programId: map['programId'] ?? '',
      entryDate: (map['entryDate'] as Timestamp).toDate(),
      entryType: map['entryType'] ?? '',
      entryData: Map<String, dynamic>.from(map['entryData'] ?? {}),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'programId': programId,
      'entryDate': Timestamp.fromDate(entryDate),
      'entryType': entryType,
      'entryData': entryData,
    };
  }
}
