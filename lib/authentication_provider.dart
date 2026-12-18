import 'dart:async';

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

  String _formatPkNumber(String input) {
    String p = input.replaceAll(RegExp(r'[\s\-\(\)]'), '');

    if (p.startsWith('+92')) return p;
    if (p.startsWith('0092')) return '+${p.substring(2)}';
    if (p.startsWith('92')) return '+$p';
    if (p.startsWith('0')) return '+92${p.substring(1)}';
    if (p.startsWith('3')) return '+92$p';
    return p;
  }

  // Pehli dafa signup ke liye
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

  // Email aur password ke sath login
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

  // Google account login (google-services.json se ID khud uthata hai)
  Future<bool> loginWithGoogle() async {
    _setLoading(true);
    _setError(null);

    try {
      final GoogleSignIn googleSignIn = GoogleSignIn.instance;
      if (!_isGoogleInitialized) {
        await googleSignIn.initialize(
          serverClientId: '881224215454-iqljfl58qpbgidfp4sa2bahmalosaev6.apps.googleusercontent.com',
        );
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
    } on GoogleSignInException catch (e) {
      debugPrint('GOOGLE ERROR: ${e.code} | ${e.description} | ${e.details}');
      if (e.code == GoogleSignInExceptionCode.canceled) {
        _setLoading(false);
        return false;
      }
      _setError(e.description ?? 'Google login failed');
      _setLoading(false);
      return false;
    } on FirebaseAuthException catch (e) {
      debugPrint('FIREBASE ERROR: ${e.code} | ${e.message}');
      _setError(e.message ?? 'Google login failed');
      _setLoading(false);
      return false;
    } catch (e) {
      debugPrint('GOOGLE UNKNOWN ERROR: $e');
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // OTP send karne ka function
  Future<bool> sendOtp({required String phoneNumber}) async {
    _setLoading(true);
    _setError(null);

    final completer = Completer<bool>();

    try {
      final formatted = _formatPkNumber(phoneNumber);
      debugPrint('SENDING TO: $formatted');

      _verificationId = null;
      _currentPhoneNumber = formatted;

      await _auth.verifyPhoneNumber(
        phoneNumber: formatted,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          try {
            await _auth.signInWithCredential(credential);
          } catch (e) {
            debugPrint('AUTO VERIFY ERROR: $e');
          }
          if (!completer.isCompleted) completer.complete(true);
        },
        verificationFailed: (FirebaseAuthException e) {
          debugPrint('PHONE ERROR: ${e.code} | ${e.message}');
          _setError(e.message ?? 'Phone verification failed');
          _setLoading(false);
          if (!completer.isCompleted) completer.complete(false);
        },
        codeSent: (String verId, int? resendToken) {
          _verificationId = verId;
          _setLoading(false);
          if (!completer.isCompleted) completer.complete(true);
        },
        codeAutoRetrievalTimeout: (String verId) {
          _verificationId = verId;
        },
      );

      return await completer.future;
    } catch (e) {
      debugPrint('PHONE UNKNOWN ERROR: $e');
      _setError(e.toString());
      _setLoading(false);
      return false;
    }
  }

  // OTP code verify karna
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
      debugPrint('OTP ERROR: ${e.code} | ${e.message}');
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
