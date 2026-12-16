import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/config/firebase_config.dart';
import '../../core/preview_mode.dart';
import '../../data/local/feedback_dao.dart';
import '../../data/models/device_owner.dart';

/// Signed-in identity, reduced to what the UI needs.
class AuthUser {
  const AuthUser({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
  });

  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;

  String get firstName {
    final String? name = displayName;
    if (name == null || name.trim().isEmpty) {
      return email.split('@').first;
    }
    return name.trim().split(' ').first;
  }
}

class AuthUnavailable implements Exception {
  const AuthUnavailable();
}

class AuthFailure implements Exception {
  const AuthFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The device is already claimed by a different Google account.
class DeviceOwnerMismatch implements Exception {
  const DeviceOwnerMismatch(this.ownerEmail);

  final String ownerEmail;

  @override
  String toString() =>
      'This device is registered to $ownerEmail. Sign in with that account.';
}

/// Google Sign-In through Firebase Authentication, plus the device-owner rule.
class AuthRepository {
  AuthRepository({required bool firebaseReady, FeedbackDao? dao})
      : _firebaseReady = firebaseReady,
        _dao = dao;

  final bool _firebaseReady;
  final FeedbackDao? _dao;
  bool _googleReady = false;
  AuthUser? _previewUser;

  bool get isConfigured => _firebaseReady;

  FirebaseAuth get _auth => FirebaseAuth.instance;

  Future<void> _ensureGoogleReady() async {
    if (_googleReady) return;
    await GoogleSignIn.instance.initialize(
      serverClientId: FirebaseConfig.googleWebClientId,
    );
    _googleReady = true;
  }

  Future<AuthUser?> currentUser() async {
    if (!_firebaseReady) return _previewUser;
    final User? user = _auth.currentUser;
    if (user == null) return null;
    return AuthUser(
      uid: user.uid,
      email: user.email ?? '',
      displayName: user.displayName,
      photoUrl: user.photoURL,
    );
  }

  Future<AuthUser> signInWithGoogle() async {
    if (!_firebaseReady) {
      if (!kPreviewMode) throw const AuthUnavailable();
      const AuthUser preview = AuthUser(
        uid: 'preview-device-owner',
        email: 'device-owner@preview.local',
        displayName: 'Device Owner',
      );
      _previewUser = preview;
      return preview;
    }
    await _ensureGoogleReady();
    final GoogleSignInAccount account = await GoogleSignIn.instance.authenticate();
    final String? idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw const AuthFailure('Google did not return an ID token.');
    }
    final OAuthCredential credential =
        GoogleAuthProvider.credential(idToken: idToken);
    final UserCredential result = await _auth.signInWithCredential(credential);
    final User? user = result.user;
    if (user == null) {
      throw const AuthFailure('Firebase did not return a user.');
    }
    await _enforceDeviceOwner(user);
    return AuthUser(
      uid: user.uid,
      email: user.email ?? account.email,
      displayName: user.displayName ?? account.displayName,
      photoUrl: user.photoURL ?? account.photoUrl,
    );
  }

  /// The first account to sign in claims the device; any other account is
  /// signed straight back out.
  Future<void> _enforceDeviceOwner(User user) async {
    final FeedbackDao? dao = _dao;
    if (dao == null) return;
    final DeviceOwner? owner = await dao.readDeviceOwner();
    if (owner == null) {
      await dao.claimDeviceOwner(DeviceOwner(
        uid: user.uid,
        email: user.email ?? '',
        displayName: user.displayName,
        claimedAt: DateTime.now(),
      ));
      return;
    }
    if (owner.uid == user.uid) return;
    await signOut();
    throw DeviceOwnerMismatch(owner.email);
  }

  Future<void> signOut() async {
    _previewUser = null;
    if (!_firebaseReady) return;
    try {
      if (_googleReady) {
        await GoogleSignIn.instance.signOut();
      }
    } catch (_) {
      // Google may not hold a session; Firebase sign-out is what matters.
    }
    await _auth.signOut();
  }
}
