import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a child in the family with their point balance
class Child {
  final String id;
  final String name;
  final String userId; // Reference to the user document
  final int points;
  final String? avatarUrl;
  final DateTime createdAt;

  Child({
    required this.id,
    required this.name,
    required this.userId,
    required this.points,
    this.avatarUrl,
    required this.createdAt,
  });

  /// Create a Child from Firestore document
  factory Child.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Child(
      id: doc.id,
      name: data['name'] ?? '',
      userId: data['userId'] ?? '',
      points: data['points'] ?? 0,
      avatarUrl: data['avatarUrl'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  /// Convert Child to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'userId': userId,
      'points': points,
      'avatarUrl': avatarUrl,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Create a copy with updated fields
  Child copyWith({
    String? id,
    String? name,
    String? userId,
    int? points,
    String? avatarUrl,
    DateTime? createdAt,
  }) {
    return Child(
      id: id ?? this.id,
      name: name ?? this.name,
      userId: userId ?? this.userId,
      points: points ?? this.points,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
