import 'package:erp_flutter/data/models/auth_response.dart';
import 'package:erp_flutter/data/repositories/auth_repository.dart';
import 'package:flutter/foundation.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._repository);

  final AuthRepository _repository;

  bool isInitializing = true;
  bool isLoading = false;
  bool isLoginMode = true;
  bool isFirebaseReady = false;
  bool isAuthenticated = false;
  String? message;
  String? error;
  AuthResponse? currentSession;
  String? pendingPhoneVerificationId;

  void setFirebaseReady(bool value) {
    isFirebaseReady = value;
    notifyListeners();
  }

  /// Dipanggil saat startup — cek apakah ada token tersimpan.
  Future<void> tryRestoreSession() async {
    try {
      final token = await _repository.readToken();
      if (token != null && token.isNotEmpty) {
        isAuthenticated = true;
      }
    } catch (_) {
      // abaikan error restore
    } finally {
      isInitializing = false;
      notifyListeners();
    }
  }

  /// Reset paksa isLoading dan error — gunakan jika tombol tiba-tiba tidak bisa diklik
  /// akibat request sebelumnya yang hang sebelum timeout.
  void resetState() {
    isLoading = false;
    error = null;
    message = null;
    notifyListeners();
  }

  void toggleMode(bool loginMode) {
    isLoginMode = loginMode;
    message = null;
    error = null;
    notifyListeners();
  }

  Future<void> login({required String email, required String password}) async {
    await _run(() async {
      currentSession = await _repository.login(
        email: email,
        password: password,
      );
      isAuthenticated = true;
      message = 'Login berhasil.';
    });
  }

  Future<void> register({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    await _run(() async {
      currentSession = await _repository.register(
        email: email,
        password: password,
        name: name,
        phone: phone,
      );
      isAuthenticated = true;
      message = 'Register berhasil.';
    });
  }

  Future<void> loginWithGoogle() async {
    await _run(() async {
      currentSession = await _repository.loginWithGoogle();
      isAuthenticated = true;
      message = 'Login Google berhasil.';
    });
  }

  Future<void> requestPhoneOtp(String phoneNumber) async {
    await _run(() async {
      await _repository.sendPhoneOtp(
        phoneNumber: phoneNumber,
        codeSent: (verificationId) {
          pendingPhoneVerificationId = verificationId;
        },
      );
      message = 'Kode OTP dikirim.';
    });
  }

  Future<void> verifyPhoneOtp(String smsCode) async {
    if (pendingPhoneVerificationId == null) {
      error = 'Minta OTP terlebih dahulu.';
      notifyListeners();
      return;
    }
    await _run(() async {
      final idToken = await _repository.verifyPhoneOtpAndGetFirebaseToken(
        verificationId: pendingPhoneVerificationId!,
        smsCode: smsCode,
      );
      message =
          'Login telepon berhasil. Firebase token: ${idToken.substring(0, 16)}...';
    });
  }

  Future<void> logout() async {
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      await _repository.logout();
    } catch (_) {
      // abaikan error Firebase/Google — token lokal tetap dihapus oleh repository
    } finally {
      currentSession = null;
      isAuthenticated = false;
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _run(Future<void> Function() action) async {
    isLoading = true;
    error = null;
    message = null;
    notifyListeners();
    try {
      await action();
    } catch (e) {
      error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
