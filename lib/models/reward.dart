import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a reward that can be redeemed by children
class Reward {
  final String id;
  final String name;
  final String description;
  final int pointCost;
  final String? imageUrl;
  final bool isActive;
  final DateTime createdAt;

  Reward({
    required this.id,
    required this.name,
    required this.description,
    required this.pointCost,
    this.imageUrl,
    required this.isActive,
    required this.createdAt,
  });

  /// Create a Reward from Firestore document
  factory Reward.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Reward(
      id: doc.id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      pointCost: data['pointCost'] ?? 0,
      imageUrl: data['imageUrl'],
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  /// Convert Reward to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'description': description,
      'pointCost': pointCost,
      'imageUrl': imageUrl,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  /// Create a copy with updated fields
  Reward copyWith({
    String? id,
    String? name,
    String? description,
    int? pointCost,
    String? imageUrl,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return Reward(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      pointCost: pointCost ?? this.pointCost,
      imageUrl: imageUrl ?? this.imageUrl,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
