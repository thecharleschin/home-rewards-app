import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

/// Service for handling authentication
class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Get current user stream
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Get current user
  User? get currentUser => _auth.currentUser;

  /// Hash a PIN for secure storage
  String _hashPin(String pin) {
    final bytes = utf8.encode(pin);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  /// Sign in parent with email and password
  Future<AppUser?> signInParentWithEmail(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user == null) return null;

      // Get user document from Firestore
      final doc = await _firestore
          .collection('users')
          .doc(userCredential.user!.uid)
          .get();

      if (!doc.exists) return null;

      return AppUser.fromFirestore(doc);
    } catch (e) {
      rethrow;
    }
  }

  /// Sign in child with PIN
  Future<AppUser?> signInChildWithPin(String childUserId, String pin) async {
    try {
      // Get child user document
      final doc = await _firestore.collection('users').doc(childUserId).get();

      if (!doc.exists) {
        throw Exception('User not found');
      }

      final user = AppUser.fromFirestore(doc);

      // Verify PIN hash
      final hashedPin = _hashPin(pin);
      if (user.pinHash != hashedPin) {
        throw Exception('Incorrect PIN');
      }

      // For children, we don't use Firebase Auth
      // Just return the user object
      return user;
    } catch (e) {
      rethrow;
    }
  }

  /// Register a new parent with email and password
  Future<AppUser> registerParent({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (userCredential.user == null) {
        throw Exception('Failed to create user');
      }

      // Create user document in Firestore
      final appUser = AppUser(
        id: userCredential.user!.uid,
        name: name,
        role: UserRole.parent,
        email: email,
        createdAt: DateTime.now(),
      );

      await _firestore
          .collection('users')
          .doc(appUser.id)
          .set(appUser.toFirestore());

      return appUser;
    } catch (e) {
      rethrow;
    }
  }

  /// Register a new child with PIN
  Future<AppUser> registerChild({
    required String name,
    required String pin,
  }) async {
    try {
      // Generate a new document ID
      final docRef = _firestore.collection('users').doc();

      // Create user document in Firestore
      final appUser = AppUser(
        id: docRef.id,
        name: name,
        role: UserRole.child,
        pinHash: _hashPin(pin),
        createdAt: DateTime.now(),
      );

      await docRef.set(appUser.toFirestore());

      // Also create a child record
      final childDocRef = _firestore.collection('children').doc();
      await childDocRef.set({
        'name': name,
        'userId': appUser.id,
        'points': 0,
        'createdAt': Timestamp.now(),
      });

      return appUser;
    } catch (e) {
      rethrow;
    }
  }

  /// Get user by ID
  Future<AppUser?> getUserById(String userId) async {
    try {
      final doc = await _firestore.collection('users').doc(userId).get();
      if (!doc.exists) return null;
      return AppUser.fromFirestore(doc);
    } catch (e) {
      rethrow;
    }
  }

  /// Get all children (for login selection)
  Future<List<AppUser>> getAllChildren() async {
    try {
      final querySnapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'child')
          .get();

      return querySnapshot.docs.map((doc) => AppUser.fromFirestore(doc)).toList();
    } catch (e) {
      rethrow;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await _auth.signOut();
  }
}
