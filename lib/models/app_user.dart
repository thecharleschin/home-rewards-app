import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a user in the system (either a parent or child)
class AppUser {
  final String id;
  final String name;
  final UserRole role;
  final String? email; // Only for parents
  final String? pinHash; // Only for children (hashed PIN)
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.name,
    required this.role,
    this.email,
    this.pinHash,
    required this.createdAt,
  });

  /// Create an AppUser from Firestore document
  factory AppUser.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AppUser(
      id: doc.id,
      name: data['name'] ?? '',
      role: UserRole.values.firstWhere(
        (e) => e.toString() == 'UserRole.${data['role']}',
        orElse: () => UserRole.child,
      ),
      email: data['email'],
      pinHash: data['pinHash'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  /// Convert AppUser to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'role': role.name,
      'email': email,
      'pinHash': pinHash,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Create a copy with updated fields
  AppUser copyWith({
    String? id,
    String? name,
    UserRole? role,
    String? email,
    String? pinHash,
    DateTime? createdAt,
  }) {
    return AppUser(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      pinHash: pinHash ?? this.pinHash,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  bool get isParent => role == UserRole.parent;
  bool get isChild => role == UserRole.child;
}

/// User roles in the system
enum UserRole {
  parent,
  child,
}
