import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:unirate/core/constants/api_constants.dart';
import 'package:unirate/core/error/exceptions.dart';
import 'package:unirate/features/auth/data/models/user_model.dart';

abstract interface class AuthRemoteDataSource {
  Stream<User?> get authStateChanges;
  Future<UserModel> signInWithEmail({required String email, required String password});
  Future<UserModel> signUpWithEmail({required String email, required String password, required String displayName});
  Future<UserModel> signInWithGoogle();
  Future<void> signOut();
  Future<void> resetPassword(String email);
  Future<void> deleteAccount();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  AuthRemoteDataSourceImpl(this._auth, this._firestore, this._googleSignIn);

  final FirebaseAuth _auth;
  final FirebaseFirestore _firestore;
  final GoogleSignIn _googleSignIn;

  @override
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  @override
  Future<UserModel> signInWithEmail({required String email, required String password}) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(email: email, password: password);
      return UserModel.fromFirebaseUser(cred.user!);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseCode(e.code));
    }
  }

  @override
  Future<UserModel> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
      await cred.user!.updateDisplayName(displayName);
      await cred.user!.reload();

      final model = UserModel.fromFirebaseUser(_auth.currentUser!);

      // Firestore write can throw FirebaseException (not FirebaseAuthException)
      try {
        await _firestore.collection(FirestoreCollections.users).doc(model.uid).set(model.toMap());
      } on FirebaseException {
        // Profile document creation failed but auth succeeded — not fatal.
        // The document will be created on next sign-in.
      }
      return model;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseCode(e.code));
    } catch (e) {
      throw AuthException('Registration failed: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) throw const AuthException('Google sign-in was cancelled.');

      final googleAuth = await googleUser.authentication;
      final cred = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCred = await _auth.signInWithCredential(cred);
      final model = UserModel.fromFirebaseUser(userCred.user!);

      // Upsert Firestore document (first sign-in creates it)
      try {
        await _firestore
            .collection(FirestoreCollections.users)
            .doc(model.uid)
            .set(model.toMap(), SetOptions(merge: true));
      } on FirebaseException {
        // Non-fatal — user is authenticated even if Firestore write fails
      }
      return model;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseCode(e.code));
    } on PlatformException catch (e) {
      // google_sign_in throws PlatformException before Firebase is involved.
      // Code 10 (DEVELOPER_ERROR) = SHA-1 fingerprint not registered in Firebase.
      final code = e.code;
      if (code == 'sign_in_failed' && e.message?.contains('ApiException: 10') == true) {
        throw const AuthException(
          'Google Sign-In setup incomplete.\n'
          'Add your debug SHA-1 fingerprint to Firebase Console:\n'
          'Run: cd android && ./gradlew signingReport\n'
          'Then paste the SHA-1 under Project Settings → Your Android app.',
        );
      }
      throw AuthException('Google sign-in failed: ${e.message}');
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Google sign-in failed: ${e.toString()}');
    }
  }

  @override
  Future<void> signOut() async {
    await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
  }

  @override
  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseCode(e.code));
    }
  }

  @override
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException('No user signed in.');
    try {
      // Delete Firestore user document first, then remove auth record
      await _firestore.collection(FirestoreCollections.users).doc(user.uid).delete();
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapFirebaseCode(e.code));
    }
  }

  String _mapFirebaseCode(String code) => switch (code) {
        // Sign-in errors
        'user-not-found' => 'No account found for this email.',
        'wrong-password' => 'Incorrect password.',
        'invalid-credential' => 'Incorrect email or password.',  // Firebase SDK v10+
        'invalid-email' => 'Invalid email address.',
        'user-disabled' => 'This account has been disabled.',
        'too-many-requests' => 'Too many failed attempts. Try again later.',
        // Registration errors
        'email-already-in-use' => 'This email is already registered.',
        'weak-password' => 'Password must be at least 6 characters.',
        'operation-not-allowed' =>
          'Email/Password sign-in is not enabled.\n'
          'Go to Firebase Console → Authentication → Sign-in method and enable it.',
        // General
        'requires-recent-login' => 'Please sign in again before performing this action.',
        'network-request-failed' => 'Network error. Check your connection and try again.',
        'unknown' =>
          'Authentication failed. Make sure Email/Password sign-in is enabled in '
          'Firebase Console → Authentication → Sign-in method.',
        _ => 'Authentication error ($code). Please try again.',
      };
}

final authRemoteDataSourceProvider = Provider<AuthRemoteDataSource>((ref) {
  return AuthRemoteDataSourceImpl(
    FirebaseAuth.instance,
    FirebaseFirestore.instance,
    GoogleSignIn(),
  );
});
