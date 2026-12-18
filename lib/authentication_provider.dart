import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';

class AuthenticationProvider extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  bool _isLoading = false;
  String? _errorMessage;
  String? _verificationId;
  String? _userName;
  String? _currentPhoneNumber;
  bool _isGoogleInitialized = false;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get userName => _userName ?? _auth.currentUser?.displayName;
  String? get userEmail => _auth.currentUser?.email;
  String? get currentPhoneNumber =>
      _currentPhoneNumber ?? _auth.currentUser?.phoneNumber;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  //phali dafa signup ka lia
  Future<bool> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      if (name.trim().isNotEmpty) {
        await credential.user?.updateDisplayName(name.trim());
        _userName = name.trim();
      }
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(e.message ?? 'Signup failed');
      _setLoading(false);
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  //email aur pass ka sath login karna
  Future<bool> loginWithEmail({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(e.message ?? 'Login failed');
      _setLoading(false);
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  //google accout login
  Future<bool> loginWithGoogle() async {
    _setLoading(true);
    _setError(null);

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn.instance;
      if (!_isGoogleInitialized) {
        await googleSignIn.initialize();
        _isGoogleInitialized = true;
      }
      final GoogleSignInAccount googleUser = await googleSignIn.authenticate();
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      final AuthCredential credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      await _auth.signInWithCredential(credential);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(e.message ?? 'Google login failed');
      _setLoading(false);
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  //otp send karna ka function
  Future<bool> sendOtp({required String phoneNumber}) async {
    _setLoading(true);
    _setError(null);

    try {
      _currentPhoneNumber = phoneNumber.trim();
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber.trim(),
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException e) {
          _setError(e.message ?? 'Phone verification failed');
          _setLoading(false);
        },
        codeSent: (String verId, int? resendToken) {
          _verificationId = verId;
          _setLoading(false);
        },
        codeAutoRetrievalTimeout: (String verId) {
          _verificationId = verId;
        },
      );
      return true;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  //code verify code
  Future<bool> verifyOtp({required String otpCode}) async {
    _setLoading(true);
    _setError(null);

    try {
      if (_verificationId == null) {
        throw Exception('Verification ID missing. Resend OTP.');
      }

      final credential = PhoneAuthProvider.credential(
        verificationId: _verificationId!,
        smsCode: otpCode.trim(),
      );

      await _auth.signInWithCredential(credential);
      _setLoading(false);
      return true;
    } on FirebaseAuthException catch (e) {
      _setError(e.message ?? 'Invalid OTP');
      _setLoading(false);
      return false;
    } catch (e) {
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
      await GoogleSignIn.instance.signOut();
    } catch (e) {
      debugPrint('Logout error: $e');
    } finally {
      _verificationId = null;
      _userName = null;
      _currentPhoneNumber = null;
      _errorMessage = null;
      notifyListeners();
    }
  }
}
