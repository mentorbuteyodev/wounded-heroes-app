// lib/src/features/authentication/domain/user_model.dart
class UserProfile {
  final String uid;
  final String email;
  final String name;
  final String serviceType;
  final String role;

  UserProfile({
    required this.uid,
    required this.email,
    required this.name,
    required this.serviceType,
    this.role = 'participant',
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'serviceType': serviceType,
      'role': role,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] ?? '',
      email: map['email'] ?? '',
      name: map['name'] ?? '',
      serviceType: map['serviceType'] ?? '',
      role: map['role'] ?? 'participant',
    );
  }
}
