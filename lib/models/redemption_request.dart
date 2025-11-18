import 'package:cloud_firestore/cloud_firestore.dart';

/// Represents a request to redeem points for a reward
class RedemptionRequest {
  final String id;
  final String childId;
  final String rewardId;
  final RequestStatus status;
  final DateTime requestedAt;
  final DateTime? resolvedAt;
  final String? resolvedBy; // Parent ID who approved/denied

  RedemptionRequest({
    required this.id,
    required this.childId,
    required this.rewardId,
    required this.status,
    required this.requestedAt,
    this.resolvedAt,
    this.resolvedBy,
  });

  /// Create a RedemptionRequest from Firestore document
  factory RedemptionRequest.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RedemptionRequest(
      id: doc.id,
      childId: data['childId'] ?? '',
      rewardId: data['rewardId'] ?? '',
      status: RequestStatus.values.firstWhere(
        (e) => e.toString() == 'RequestStatus.${data['status']}',
        orElse: () => RequestStatus.pending,
      ),
      requestedAt: (data['requestedAt'] as Timestamp).toDate(),
      resolvedAt: data['resolvedAt'] != null
          ? (data['resolvedAt'] as Timestamp).toDate()
          : null,
      resolvedBy: data['resolvedBy'],
    );
  }

  /// Convert RedemptionRequest to Firestore document
  Map<String, dynamic> toFirestore() {
    return {
      'childId': childId,
      'rewardId': rewardId,
      'status': status.name,
      'requestedAt': Timestamp.fromDate(requestedAt),
      'resolvedAt': resolvedAt != null ? Timestamp.fromDate(resolvedAt!) : null,
      'resolvedBy': resolvedBy,
    };
  }

  /// Create a copy with updated fields
  RedemptionRequest copyWith({
    String? id,
    String? childId,
    String? rewardId,
    RequestStatus? status,
    DateTime? requestedAt,
    DateTime? resolvedAt,
    String? resolvedBy,
  }) {
    return RedemptionRequest(
      id: id ?? this.id,
      childId: childId ?? this.childId,
      rewardId: rewardId ?? this.rewardId,
      status: status ?? this.status,
      requestedAt: requestedAt ?? this.requestedAt,
      resolvedAt: resolvedAt ?? this.resolvedAt,
      resolvedBy: resolvedBy ?? this.resolvedBy,
    );
  }

  bool get isPending => status == RequestStatus.pending;
  bool get isApproved => status == RequestStatus.approved;
  bool get isDenied => status == RequestStatus.denied;
}

/// Status of a redemption request
enum RequestStatus {
  pending,
  approved,
  denied,
}
