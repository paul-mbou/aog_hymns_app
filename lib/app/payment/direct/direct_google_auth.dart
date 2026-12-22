import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// Web OAuth client from Firebase (`client_type` 3 in `google-services.json`).
///
/// Required so [GoogleSignIn] returns an ID token for [FirebaseAuth].
const kFirebaseWebClientId =
    '1080412997001-obtkltt61tmnj43jjc0diqv58159s2pf.apps.googleusercontent.com';

/// Thrown when the user dismisses the Google account picker.
class DirectGoogleAuthCanceled implements Exception {
  const DirectGoogleAuthCanceled();
}

/// Google Sign-In for the direct (MoMo) flavor only.
class DirectGoogleAuth {
  DirectGoogleAuth({FirebaseAuth? firebaseAuth, GoogleSignIn? googleSignIn})
    : _firebaseAuth = firebaseAuth ?? FirebaseAuth.instance,
      _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  bool _initialized = false;

  User? get currentUser => _firebaseAuth.currentUser;

  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  Future<void> _ensureInitialized() async {
    if (_initialized) return;
    await _googleSignIn.initialize(serverClientId: kFirebaseWebClientId);
    _initialized = true;
  }

  Future<UserCredential> signInWithGoogle() async {
    await _ensureInitialized();
    try {
      final account = await _googleSignIn.authenticate();
      final idToken = account.authentication.idToken;
      final credential = GoogleAuthProvider.credential(idToken: idToken);
      return await _firebaseAuth.signInWithCredential(credential);
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const DirectGoogleAuthCanceled();
      }
      rethrow;
    }
  }

  Future<void> signOut() async {
    await _ensureInitialized();
    await Future.wait([_firebaseAuth.signOut(), _googleSignIn.signOut()]);
  }
}
