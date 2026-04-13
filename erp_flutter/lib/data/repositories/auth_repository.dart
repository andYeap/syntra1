import 'package:erp_flutter/core/config/app_config.dart';
import 'package:erp_flutter/data/models/auth_response.dart';
import 'package:erp_flutter/data/services/api_client.dart';
import 'package:erp_flutter/data/services/google_desktop_oauth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthRepository {
  AuthRepository({
    required ApiClient apiClient,
    required FlutterSecureStorage secureStorage,
    GoogleDesktopOAuthService? googleDesktopOAuthService,
  }) : _apiClient = apiClient,
       _secureStorage = secureStorage,
       _googleDesktopOAuthService =
           googleDesktopOAuthService ?? GoogleDesktopOAuthService();

  static const _tokenKey = 'jwt_token';

  final ApiClient _apiClient;
  final FlutterSecureStorage _secureStorage;
  final GoogleDesktopOAuthService _googleDesktopOAuthService;

  Future<AuthResponse> register({
    required String email,
    required String password,
    required String name,
    required String phone,
  }) async {
    final data =
        await _apiClient.post(
              '/auth/register',
              body: {
                'email': email,
                'password': password,
                'name': name,
                'phone': phone,
              },
              withAuth: false,
            )
            as Map<String, dynamic>;

    final response = AuthResponse.fromJson(data);
    await saveToken(response.token);
    return response;
  }

  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final data =
        await _apiClient.post(
              '/auth/login',
              body: {'email': email, 'password': password},
              withAuth: false,
            )
            as Map<String, dynamic>;

    final response = AuthResponse.fromJson(data);
    await saveToken(response.token);
    return response;
  }

  Future<void> saveToken(String token) {
    return _secureStorage.write(key: _tokenKey, value: token);
  }

  Future<String?> readToken() {
    return _secureStorage.read(key: _tokenKey);
  }

  Future<void> logout() async {
    // Firebase & Google signout bersifat opsional — user mungkin tidak pakai
    // metode tersebut, sehingga dibungkus try-catch agar tidak memblokir logout.
    try {
      await FirebaseAuth.instance.signOut();
    } catch (_) {}

    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}

    // Hapus token JWT lokal — ini yang paling penting, selalu dijalankan.
    await _secureStorage.delete(key: _tokenKey);
  }

  Future<AuthResponse> loginWithGoogle() async {
    if (!kIsWeb &&
        defaultTargetPlatform != TargetPlatform.android &&
        defaultTargetPlatform != TargetPlatform.iOS &&
        defaultTargetPlatform != TargetPlatform.windows) {
      throw Exception('Google login belum didukung untuk platform ini.');
    }

    String idToken;
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
      idToken = await _googleDesktopOAuthService.getGoogleIdToken(
        clientId: AppConfig.googleDesktopClientId,
        clientSecret: AppConfig.googleDesktopClientSecret,
      );
    } else {
      await GoogleSignIn.instance.initialize();
      final googleUser = await GoogleSignIn.instance.authenticate();
      final googleAuth = googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );
      final userCredential = await FirebaseAuth.instance.signInWithCredential(
        credential,
      );

      final firebaseIdToken = await userCredential.user?.getIdToken();
      if (firebaseIdToken == null || firebaseIdToken.isEmpty) {
        throw Exception('Gagal mengambil Firebase ID token dari login Google.');
      }
      idToken = firebaseIdToken;
    }

    final data =
        await _apiClient.post(
              '/auth/google',
              body: {'id_token': idToken},
              withAuth: false,
            )
            as Map<String, dynamic>;
    final response = AuthResponse.fromJson(data);
    await saveToken(response.token);
    return response;
  }

  Future<void> sendPhoneOtp({
    required String phoneNumber,
    required void Function(String verificationId) codeSent,
  }) {
    return FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      verificationCompleted: (_) {},
      verificationFailed: (error) => throw error,
      codeSent: (verificationId, _) => codeSent(verificationId),
      codeAutoRetrievalTimeout: (_) {},
    );
  }

  Future<String> verifyPhoneOtpAndGetFirebaseToken({
    required String verificationId,
    required String smsCode,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode,
    );

    final userCredential = await FirebaseAuth.instance.signInWithCredential(
      credential,
    );
    final idToken = await userCredential.user?.getIdToken();
    if (idToken == null || idToken.isEmpty) {
      throw Exception('Gagal mengambil Firebase ID token dari login telepon.');
    }

    return idToken;
  }
}
