import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:vasool_pro/core/constants/app_constants.dart';

/// Centralizes Firebase initialization, auth sync, Firestore placeholders, and analytics.
class FirebaseService {
  FirebaseService();

  bool _initialized = false;
  FirebaseAuth? _auth;
  FirebaseFirestore? _firestore;
  FirebaseAnalytics? _analytics;

  bool get isConfigured => _initialized;
  FirebaseAuth? get auth => _auth;
  FirebaseFirestore? get firestore => _firestore;
  FirebaseAnalytics? get analytics => _analytics;

  /// Initializes Firebase. Returns `false` when Firebase is not configured.
  Future<bool> initialize() async {
    if (_initialized) return true;

    try {
      await Firebase.initializeApp();
      _auth = FirebaseAuth.instance;
      _firestore = FirebaseFirestore.instance;
      _analytics = FirebaseAnalytics.instance;
      _initialized = true;

      if (kDebugMode) {
        debugPrint('[FirebaseService] Firebase initialized successfully.');
      }
      return true;
    } catch (e, stack) {
      if (kDebugMode) {
        debugPrint('[FirebaseService] Firebase not configured: $e');
        debugPrint('$stack');
      }
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Auth sync helpers
  // ---------------------------------------------------------------------------

  User? get currentUser => _auth?.currentUser;

  Stream<User?> authStateChanges() {
    if (_auth == null) return const Stream.empty();
    return _auth!.authStateChanges();
  }

  /// Signs in with email/password when Firebase Auth is available.
  Future<UserCredential?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    if (_auth == null) return null;
    return _auth!.signInWithEmailAndPassword(email: email, password: password);
  }

  Future<void> signOut() async {
    await _auth?.signOut();
  }

  /// Maps local user id to Firebase UID after successful sign-in.
  Future<void> linkLocalUser({
    required String localUserId,
    required String firebaseUid,
  }) async {
    if (_firestore == null) return;

    await _firestore!.collection('user_links').doc(localUserId).set(
      {
        'firebase_uid': firebaseUid,
        'linked_at': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  /// Placeholder: push local auth session metadata for multi-device sync.
  Future<void> syncAuthSession({
    required String userId,
    required Map<String, dynamic> sessionData,
  }) async {
    if (_firestore == null) return;

    await _firestore!.collection('sessions').doc(userId).set(
      {
        ...sessionData,
        'updated_at': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  // ---------------------------------------------------------------------------
  // Firestore sync placeholders
  // ---------------------------------------------------------------------------

  Future<void> pushRecord({
    required String collection,
    required String documentId,
    required Map<String, dynamic> data,
  }) async {
    if (_firestore == null) return;

    await _firestore!.collection(collection).doc(documentId).set(
      {
        ...data,
        'synced_at': FieldValue.serverTimestamp(),
        'app': AppConstants.appName,
      },
      SetOptions(merge: true),
    );
  }

  Future<void> deleteRecord({
    required String collection,
    required String documentId,
  }) async {
    if (_firestore == null) return;
    await _firestore!.collection(collection).doc(documentId).delete();
  }

  Future<Map<String, dynamic>?> pullRecord({
    required String collection,
    required String documentId,
  }) async {
    if (_firestore == null) return null;

    final snapshot =
        await _firestore!.collection(collection).doc(documentId).get();
    return snapshot.data();
  }

  Future<void> syncTableBatch({
    required String collection,
    required List<Map<String, dynamic>> records,
  }) async {
    if (_firestore == null || records.isEmpty) return;

    final batch = _firestore!.batch();
    for (final record in records) {
      final id = record['id'] as String?;
      if (id == null) continue;
      final ref = _firestore!.collection(collection).doc(id);
      batch.set(ref, {
        ...record,
        'synced_at': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    await batch.commit();
  }

  // ---------------------------------------------------------------------------
  // Analytics
  // ---------------------------------------------------------------------------

  Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    if (_analytics == null) return;

    try {
      await _analytics!.logEvent(name: name, parameters: parameters);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[FirebaseService] Analytics logEvent failed: $e');
      }
    }
  }

  Future<void> logScreenView(String screenName) async {
    await logEvent(
      name: 'screen_view',
      parameters: {'screen_name': screenName},
    );
  }

  Future<void> logCollectionRecorded({
    required double amount,
    required String paymentType,
  }) async {
    await logEvent(
      name: 'collection_recorded',
      parameters: {
        'amount': amount,
        'payment_type': paymentType,
      },
    );
  }
}

final firebaseServiceProvider = Provider<FirebaseService>((ref) {
  return FirebaseService();
});
