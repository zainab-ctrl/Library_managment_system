import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class AuthService {
  AuthService._();

  static final AuthService instance = AuthService._();

  static const bool requireEmailVerification = false;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  String? pendingError;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<Map<String, dynamic>> signIn({
    required String email,
    required String password,
    required String expectedRole,
  }) async {
    pendingError = null;

    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    try {
      debugPrint('SIGNIN uid=${credential.user!.uid} verified=${credential.user!.emailVerified} expectedRole=$expectedRole');

      if (requireEmailVerification &&
          expectedRole == 'member' &&
          !credential.user!.emailVerified) {
        throw FirebaseAuthException(
          code: 'email-not-verified',
          message: 'Please verify your email before logging in.',
        );
      }

      final snapshot = await _db
          .collection('users')
          .doc(credential.user!.uid)
          .get();

      debugPrint('SIGNIN profileExists=${snapshot.exists} data=${snapshot.data()}');

      if (!snapshot.exists) {
        throw FirebaseAuthException(
          code: 'profile-not-found',
          message:
              'Your account profile is not registered. Contact the library administrator.',
        );
      }

      final data = snapshot.data()!;

      final role = (data['role'] ?? '').toString().toLowerCase().trim();
      final status =
          (data['status'] ?? 'active').toString().toLowerCase().trim();

      debugPrint('SIGNIN role=[$role] status=[$status]');

      if (role != expectedRole) {
        throw FirebaseAuthException(
          code: 'role-mismatch',
          message:
              'This account is not registered as a ${expectedRole == 'member' ? 'Member' : 'Librarian'}. Found role: "$role".',
        );
      }

      if (status != 'active') {
        throw FirebaseAuthException(
          code: 'account-disabled',
          message:
              'Your library account is not active. Please contact the librarian.',
        );
      }

      return data;
    } catch (e) {
      debugPrint('SIGNIN FAILED: $e');
      pendingError = friendlyError(e);
      await _auth.signOut();
      rethrow;
    }
  }

  Future<void> registerMember({
    required String fullName,
    required String email,
    required String password,
    required String memberId,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final uid = credential.user!.uid;

    try {
      await _db.collection('users').doc(uid).set({
        'uid': uid,
        'fullName': fullName.trim(),
        'email': email.trim(),
        'memberId': memberId.trim(),
        'role': 'member',
        'status': 'active',
        'createdAt': FieldValue.serverTimestamp(),
      });

      await credential.user!.sendEmailVerification();

      await _auth.signOut();
    } catch (e) {
      await _auth.signOut();
      rethrow;
    }
  }

  Future<void> resendVerificationEmail({
    required String email,
    required String password,
  }) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    try {
      if (!credential.user!.emailVerified) {
        await credential.user!.sendEmailVerification();
      }
    } finally {
      await _auth.signOut();
    }
  }

  Future<Map<String, dynamic>> loadProfile(String uid) async {
    final snapshot = await _db.collection('users').doc(uid).get();

    if (!snapshot.exists) {
      throw FirebaseAuthException(
        code: 'profile-not-found',
        message:
            'Your user profile could not be found. Contact the library administrator.',
      );
    }

    return snapshot.data()!;
  }

  Future<void> signOut() => _auth.signOut();

  String friendlyError(Object error) {
    if (error is FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Please enter a valid email address.';

        case 'user-not-found':
        case 'wrong-password':
        case 'invalid-credential':
          return 'The email or password is incorrect.';

        case 'email-already-in-use':
          return 'An account already exists with this email.';

        case 'weak-password':
          return 'Choose a password with at least 6 characters.';

        case 'network-request-failed':
          return 'Network error. Check your internet connection.';

        case 'email-not-verified':
          return 'Please verify your email first. Check your inbox.';

        case 'role-mismatch':
          return error.message ?? 'Incorrect account type.';

        case 'account-disabled':
          return error.message ?? 'This account is disabled.';

        case 'profile-not-found':
          return error.message ?? 'Account profile not found.';

        default:
          return error.message ?? 'Authentication failed. Please try again.';
      }
    }

    if (error is FirebaseException) {
      return error.message ?? 'A Firebase error occurred.';
    }

    return 'Something went wrong. Please try again.';
  }
}