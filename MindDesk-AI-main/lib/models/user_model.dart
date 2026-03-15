/// user_model.dart
/// Data model representing a MindDesk AI user stored in Firestore.
/// Maps to the 'users' collection: users/{userId}

class UserModel {
  final String uid;       // Firebase Auth UID
  final String name;      // Display name
  final String email;     // Email address
  final String? university; // University name
  final DateTime createdAt;

  const UserModel({
    required this.uid,
    required this.name,
    required this.email,
    this.university,
    required this.createdAt,
  });

  // ─── Factory: Build from Firestore document snapshot ──────────────────
  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      university: map['university'],
      createdAt: map['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['createdAt'])
          : DateTime.now(),
    );
  }

  // ─── Convert to Firestore map ─────────────────────────────────────────
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'university': university,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  // ─── CopyWith for immutable updates ──────────────────────────────────
  UserModel copyWith({
    String? uid,
    String? name,
    String? email,
    String? university,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      name: name ?? this.name,
      email: email ?? this.email,
      university: university ?? this.university,
      createdAt: createdAt,
    );
  }
}
