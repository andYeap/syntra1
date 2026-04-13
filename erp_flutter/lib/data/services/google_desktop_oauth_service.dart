import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class GoogleDesktopOAuthService {
  Future<String> getGoogleIdToken({
    required String clientId,
    required String clientSecret,
    Duration timeout = const Duration(minutes: 2),
  }) async {
    if (clientId.trim().isEmpty) {
      throw Exception(
        'GOOGLE_OAUTH_DESKTOP_CLIENT_ID belum diisi. Jalankan app dengan --dart-define.',
      );
    }
    if (clientSecret.trim().isEmpty) {
      throw Exception(
        'GOOGLE_OAUTH_DESKTOP_CLIENT_SECRET belum diisi. Jalankan app dengan --dart-define.',
      );
    }

    final callbackServer = await HttpServer.bind(
      InternetAddress.loopbackIPv4,
      0,
    );
    final redirectUri = 'http://127.0.0.1:${callbackServer.port}';
    final state = _randomUrlSafe(32);
    final codeVerifier = _randomUrlSafe(64);
    final codeChallenge = _codeChallengeS256(codeVerifier);

    final authUri = Uri.https('accounts.google.com', '/o/oauth2/v2/auth', {
      'client_id': clientId,
      'redirect_uri': redirectUri,
      'response_type': 'code',
      'scope': 'openid email profile',
      'state': state,
      'code_challenge': codeChallenge,
      'code_challenge_method': 'S256',
      'access_type': 'offline',
      'prompt': 'consent',
    });

    final launched = await launchUrl(
      authUri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched) {
      await callbackServer.close(force: true);
      throw Exception('Gagal membuka browser untuk login Google.');
    }

    try {
      final req = await callbackServer.first.timeout(timeout);
      final uri = req.uri;
      _writeHtmlResponse(req.response);
      await req.response.close();
      await callbackServer.close(force: true);

      final error = uri.queryParameters['error'];
      if (error != null && error.isNotEmpty) {
        throw Exception('Google OAuth error: $error');
      }

      if (uri.queryParameters['state'] != state) {
        throw Exception('State OAuth tidak valid.');
      }

      final code = uri.queryParameters['code'];
      if (code == null || code.isEmpty) {
        throw Exception('Authorization code tidak ditemukan.');
      }

      final tokenResponse = await http.post(
        Uri.https('oauth2.googleapis.com', '/token'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'code': code,
          'client_id': clientId,
          'client_secret': clientSecret,
          'redirect_uri': redirectUri,
          'grant_type': 'authorization_code',
          'code_verifier': codeVerifier,
        },
      );

      final payload = tokenResponse.body.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(tokenResponse.body) as Map<String, dynamic>;

      if (tokenResponse.statusCode < 200 || tokenResponse.statusCode >= 300) {
        final err =
            payload['error_description'] ??
            payload['error'] ??
            'token exchange gagal';
        throw Exception('Gagal exchange token Google: $err');
      }

      final idToken = payload['id_token'] as String?;
      if (idToken == null || idToken.isEmpty) {
        throw Exception('Google tidak mengembalikan id_token.');
      }
      return idToken;
    } on TimeoutException {
      await callbackServer.close(force: true);
      throw Exception('Waktu login Google habis. Coba lagi.');
    }
  }

  void _writeHtmlResponse(HttpResponse response) {
    response.statusCode = 200;
    response.headers.contentType = ContentType.html;
    response.write('''
<html>
  <head><title>Login berhasil</title></head>
  <body style="font-family: Arial; padding: 24px;">
    <h2>Login Google berhasil</h2>
    <p>Silakan kembali ke aplikasi ERP Toko.</p>
  </body>
</html>
''');
  }

  String _codeChallengeS256(String verifier) {
    final digest = sha256.convert(ascii.encode(verifier)).bytes;
    return base64UrlEncode(digest).replaceAll('=', '');
  }

  String _randomUrlSafe(int length) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789-._~';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => chars[random.nextInt(chars.length)],
    ).join();
  }
}
