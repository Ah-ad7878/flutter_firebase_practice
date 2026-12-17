import 'package:material_ui/material_ui.dart';

class AuthenticationProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  String? _verificationId;

  String? _userName;
  String? _userEmail;
  String? _currentPhoneNumber;

  final Map<String, Map<String, String>> _registeredUsers = {};

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String? get userName => _userName;
  String? get userEmail => _userEmail;
  String? get currentPhoneNumber => _currentPhoneNumber;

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

  Future<bool> signUpWithEmail({
    required String name,
    required String email,
    required String password,
    String? phone,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      await Future.delayed(const Duration(seconds: 1));

      if (name.trim().isEmpty) {
        throw Exception('Please enter your name');
      }
      if (!email.contains('@')) {
        throw Exception('Please enter a valid email address');
      }
      if (password.length < 6) {
        throw Exception('Password must be at least 6 characters');
      }
      if (_registeredUsers.containsKey(email)) {
        throw Exception('Account already exists with this email');
      }

      // User ka saara data save ho gaya
      _registeredUsers[email] = {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
        'phone': phone?.trim() ?? '',
      };

      // Current logged-in user set karein
      _userName = name.trim();
      _userEmail = email.trim();
      _currentPhoneNumber = phone?.trim();

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  // LOGIN: Saved data ke saath check kar ke login karne ke liye
  Future<bool> loginWithEmail({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      await Future.delayed(const Duration(seconds: 1));

      if (!_registeredUsers.containsKey(email)) {
        throw Exception('No account found. Please Sign Up first.');
      }
      if (_registeredUsers[email]!['password'] != password) {
        throw Exception('Incorrect password');
      }

      // Saved user data load karein
      final user = _registeredUsers[email]!;
      _userName = user['name'];
      _userEmail = user['email'];
      _currentPhoneNumber = user['phone'];

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  Future<bool> loginWithGoogle() async {
    _setLoading(true);
    _setError(null);

    try {
      await Future.delayed(const Duration(seconds: 1));
      _userName = 'Google User';
      _userEmail = 'googleuser@gmail.com';
      _setLoading(false);
      return true;
    } catch (e) {
      _setError('Google login failed');
      _setLoading(false);
      return false;
    }
  }

  Future<bool> sendOtp({required String phoneNumber}) async {
    _setLoading(true);
    _setError(null);

    try {
      await Future.delayed(const Duration(seconds: 1));
      if (phoneNumber.length < 10) {
        throw Exception('Enter a valid phone number');
      }

      _currentPhoneNumber = phoneNumber;
      _verificationId = 'dummy_ver_id_123';
      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  Future<bool> verifyOtp({required String otpCode}) async {
    _setLoading(true);
    _setError(null);

    try {
      await Future.delayed(const Duration(seconds: 1));
      if (otpCode != '123456') {
        throw Exception('Invalid OTP. Use 123456 for testing.');
      }

      _setLoading(false);
      return true;
    } catch (e) {
      _setError(e.toString().replaceAll('Exception: ', ''));
      _setLoading(false);
      return false;
    }
  }

  Future<void> logout() async {
    _userName = null;
    _userEmail = null;
    _currentPhoneNumber = null;
    _verificationId = null;
    _errorMessage = null;
    notifyListeners();
  }
}
