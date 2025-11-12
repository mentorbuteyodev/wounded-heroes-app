// lib/src/features/bookings/domain/program_model.dart
import 'package:cloud_firestore/cloud_firestore.dart';

class Program {
  final String id;
  final String title;
  final String description;
  final String location;
  final DateTime programDate;
  final int capacity;
  final List<String> attendees;
  final String category;
  final int totalMilestones;
  final String targetAudience;

  Program({
    required this.id,
    required this.title,
    required this.description,
    required this.location,
    required this.programDate,
    required this.capacity,
    required this.attendees,
    required this.category,
    required this.totalMilestones,
    required this.targetAudience,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'location': location,
      'programDate': Timestamp.fromDate(programDate),
      'capacity': capacity,
      'attendees': attendees,
      'category': category,
      'totalMilestones': totalMilestones,
      'targetAudience': targetAudience,
    };
  }

  factory Program.fromMap(String id, Map<String, dynamic> map) {
    return Program(
      id: id,
      title: map['title'] ?? '',
      description: map['description'] ?? '',
      location: map['location'] ?? '',
      programDate: (map['programDate'] as Timestamp).toDate(),
      capacity: map['capacity'] ?? 0,
      attendees: List<String>.from(map['attendees'] ?? []),
      category: map['category'] ?? 'Wellness',
      totalMilestones: map['totalMilestones'] ?? 0,
      targetAudience: map['targetAudience'] ?? 'All Welcome',
    );
  }
}
