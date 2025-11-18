import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/child.dart';
import '../models/reward.dart';
import '../models/transaction.dart';
import '../models/redemption_request.dart';

/// Service for Firestore database operations
class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============= CHILDREN =============

  /// Get all children
  Stream<List<Child>> getChildren() {
    return _firestore
        .collection('children')
        .orderBy('name')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Child.fromFirestore(doc)).toList());
  }

  /// Get child by ID
  Future<Child?> getChildById(String childId) async {
    final doc = await _firestore.collection('children').doc(childId).get();
    if (!doc.exists) return null;
    return Child.fromFirestore(doc);
  }

  /// Get child by user ID
  Stream<Child?> getChildByUserId(String userId) {
    return _firestore
        .collection('children')
        .where('userId', isEqualTo: userId)
        .limit(1)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.isNotEmpty ? Child.fromFirestore(snapshot.docs.first) : null);
  }

  /// Update child points
  Future<void> updateChildPoints(String childId, int newPoints) async {
    await _firestore.collection('children').doc(childId).update({
      'points': newPoints,
    });
  }

  // ============= REWARDS =============

  /// Get all active rewards
  Stream<List<Reward>> getActiveRewards() {
    return _firestore
        .collection('rewards')
        .where('isActive', isEqualTo: true)
        .orderBy('pointCost')
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Reward.fromFirestore(doc)).toList());
  }

  /// Get all rewards (including inactive, for parent management)
  Stream<List<Reward>> getAllRewards() {
    return _firestore
        .collection('rewards')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Reward.fromFirestore(doc)).toList());
  }

  /// Add a new reward
  Future<String> addReward(Reward reward) async {
    final docRef = await _firestore.collection('rewards').add(reward.toFirestore());
    return docRef.id;
  }

  /// Update a reward
  Future<void> updateReward(String rewardId, Reward reward) async {
    await _firestore.collection('rewards').doc(rewardId).update(reward.toFirestore());
  }

  /// Delete a reward (set inactive)
  Future<void> deleteReward(String rewardId) async {
    await _firestore.collection('rewards').doc(rewardId).update({
      'isActive': false,
    });
  }

  // ============= TRANSACTIONS =============

  /// Add points to a child
  Future<void> addPoints({
    required String childId,
    required int points,
    required String note,
    required String parentId,
  }) async {
    // Run in a transaction to ensure atomicity
    await _firestore.runTransaction((transaction) async {
      // Get current child points
      final childDoc = _firestore.collection('children').doc(childId);
      final childSnapshot = await transaction.get(childDoc);

      if (!childSnapshot.exists) {
        throw Exception('Child not found');
      }

      final currentPoints = childSnapshot.data()!['points'] as int;
      final newPoints = currentPoints + points;

      // Update child points
      transaction.update(childDoc, {'points': newPoints});

      // Create transaction record
      final transactionDoc = _firestore.collection('transactions').doc();
      transaction.set(transactionDoc, {
        'childId': childId,
        'type': TransactionType.earned.name,
        'points': points,
        'note': note,
        'parentId': parentId,
        'timestamp': Timestamp.now(),
      });
    });
  }

  /// Subtract points from a child
  Future<void> subtractPoints({
    required String childId,
    required int points,
    required String note,
    required String parentId,
  }) async {
    await _firestore.runTransaction((transaction) async {
      final childDoc = _firestore.collection('children').doc(childId);
      final childSnapshot = await transaction.get(childDoc);

      if (!childSnapshot.exists) {
        throw Exception('Child not found');
      }

      final currentPoints = childSnapshot.data()!['points'] as int;
      final newPoints = currentPoints - points;

      // Don't allow negative points
      if (newPoints < 0) {
        throw Exception('Insufficient points');
      }

      transaction.update(childDoc, {'points': newPoints});

      final transactionDoc = _firestore.collection('transactions').doc();
      transaction.set(transactionDoc, {
        'childId': childId,
        'type': TransactionType.adjusted.name,
        'points': -points,
        'note': note,
        'parentId': parentId,
        'timestamp': Timestamp.now(),
      });
    });
  }

  /// Get transactions for a child
  Stream<List<PointTransaction>> getChildTransactions(String childId) {
    return _firestore
        .collection('transactions')
        .where('childId', isEqualTo: childId)
        .orderBy('timestamp', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PointTransaction.fromFirestore(doc))
            .toList());
  }

  /// Get all transactions (for parents)
  Stream<List<PointTransaction>> getAllTransactions() {
    return _firestore
        .collection('transactions')
        .orderBy('timestamp', descending: true)
        .limit(100)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PointTransaction.fromFirestore(doc))
            .toList());
  }

  // ============= REDEMPTION REQUESTS =============

  /// Create a redemption request
  Future<String> createRedemptionRequest({
    required String childId,
    required String rewardId,
  }) async {
    final request = RedemptionRequest(
      id: '',
      childId: childId,
      rewardId: rewardId,
      status: RequestStatus.pending,
      requestedAt: DateTime.now(),
    );

    final docRef = await _firestore
        .collection('redemptionRequests')
        .add(request.toFirestore());

    return docRef.id;
  }

  /// Get pending redemption requests
  Stream<List<RedemptionRequest>> getPendingRedemptionRequests() {
    return _firestore
        .collection('redemptionRequests')
        .where('status', isEqualTo: RequestStatus.pending.name)
        .orderBy('requestedAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RedemptionRequest.fromFirestore(doc))
            .toList());
  }

  /// Get redemption requests for a child
  Stream<List<RedemptionRequest>> getChildRedemptionRequests(String childId) {
    return _firestore
        .collection('redemptionRequests')
        .where('childId', isEqualTo: childId)
        .orderBy('requestedAt', descending: true)
        .limit(20)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => RedemptionRequest.fromFirestore(doc))
            .toList());
  }

  /// Approve a redemption request
  Future<void> approveRedemptionRequest({
    required String requestId,
    required String childId,
    required int pointCost,
    required String parentId,
    required String rewardName,
  }) async {
    await _firestore.runTransaction((transaction) async {
      // Get current child points
      final childDoc = _firestore.collection('children').doc(childId);
      final childSnapshot = await transaction.get(childDoc);

      if (!childSnapshot.exists) {
        throw Exception('Child not found');
      }

      final currentPoints = childSnapshot.data()!['points'] as int;
      final newPoints = currentPoints - pointCost;

      if (newPoints < 0) {
        throw Exception('Insufficient points');
      }

      // Update child points
      transaction.update(childDoc, {'points': newPoints});

      // Update request status
      final requestDoc = _firestore.collection('redemptionRequests').doc(requestId);
      transaction.update(requestDoc, {
        'status': RequestStatus.approved.name,
        'resolvedAt': Timestamp.now(),
        'resolvedBy': parentId,
      });

      // Create transaction record
      final transactionDoc = _firestore.collection('transactions').doc();
      transaction.set(transactionDoc, {
        'childId': childId,
        'type': TransactionType.redeemed.name,
        'points': -pointCost,
        'note': 'Redeemed: $rewardName',
        'parentId': parentId,
        'timestamp': Timestamp.now(),
      });
    });
  }

  /// Deny a redemption request
  Future<void> denyRedemptionRequest({
    required String requestId,
    required String parentId,
  }) async {
    await _firestore.collection('redemptionRequests').doc(requestId).update({
      'status': RequestStatus.denied.name,
      'resolvedAt': Timestamp.now(),
      'resolvedBy': parentId,
    });
  }
}
