import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a point transaction (earned, redeemed, or adjusted)
class PointTransaction {
  final String id;
  final String childId;
  final TransactionType type;
  final int points; // Positive or negative
  final String note;
  final String parentId; // Who made the change
  final DateTime timestamp;

  PointTransaction({
    required this.id,
    required this.childId,
    required this.type,
    required this.points,
    required this.note,
    required this.parentId,
    required this.timestamp,
  });

  /// Create a PointTransaction from Firestore document
  factory PointTransaction.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PointTransaction(
      id: doc.id,
      childId: data['childId'] ?? '',
      type: TransactionType.values.firstWhere(
        (e) => e.toString() == 'TransactionType.${data['type']}',
        orElse: () => TransactionType.adjusted,
      ),
      points: data['points'] ?? 0,
      note: data['note'] ?? '',
      parentId: data['parentId'] ?? '',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
    );
  }

  /// Convert PointTransaction to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'childId': childId,
      'type': type.name,
      'points': points,
      'note': note,
      'parentId': parentId,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  /// Create a copy with updated fields
  PointTransaction copyWith({
    String? id,
    String? childId,
    TransactionType? type,
    int? points,
    String? note,
    String? parentId,
    DateTime? timestamp,
  }) {
    return PointTransaction(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      type: type ?? this.type,
      points: points ?? this.points,
      note: note ?? this.note,
      parentId: parentId ?? this.parentId,
      timestamp: timestamp ?? this.timestamp,
    );
  }
}

/// Types of point transactions
enum TransactionType {
  earned,
  redeemed,
  adjusted,
}
