import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AuthPayload {
  const AuthPayload({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.avatar,
    required this.provider,
    required this.role,
    required this.accessToken,
    required this.refreshToken,
  });

  final String? id;
  final String? email;
  final String? firstName;
  final String? lastName;
  final String? avatar;
  final String? provider;
  final String? role;
  final String accessToken;
  final String refreshToken;
}

class AuthRepository {
  AuthRepository({required String apiBaseUrl, http.Client? client})
    : _apiBaseUrl = apiBaseUrl.endsWith('/')
          ? apiBaseUrl.substring(0, apiBaseUrl.length - 1)
          : apiBaseUrl,
      _client = client ?? http.Client();

  final String _apiBaseUrl;
  final http.Client _client;

  AuthPayload? _auth;

  AuthPayload? get auth => _auth;

  Future<AuthPayload> signInWithGoogle(String idToken) async {
    if (idToken.isEmpty) {
      throw const AuthException('Google did not return an ID token.');
    }

    http.Response response;
    try {
      response = await _client.post(
        Uri.parse('$_apiBaseUrl/auth/google'),
        headers: const {'Content-Type': 'application/json'},
        body: jsonEncode({'credential': idToken}),
      );
    } catch (_) {
      throw const AuthException(
        'Could not reach the sign-in server. Please try again.',
      );
    }

    Map<String, dynamic> body;
    try {
      body = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw const AuthException(
        'The sign-in server returned an invalid response.',
      );
    }

    if (response.statusCode == 429) {
      throw const AuthException(
        'Too many sign-in attempts. Please wait and try again.',
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AuthException(
        _safeMessage(body, 'Google sign-in failed. Please try again.'),
      );
    }
    if (body['success'] != true) {
      throw AuthException(
        _safeMessage(body, 'Google sign-in failed. Please try again.'),
      );
    }

    final data = body['data'];
    if (data is! Map<String, dynamic>) {
      throw const AuthException(
        'The sign-in server returned incomplete account information.',
      );
    }

    final accessToken = data['accessToken'];
    final refreshToken = data['refreshToken'];
    if (accessToken is! String ||
        accessToken.isEmpty ||
        refreshToken is! String ||
        refreshToken.isEmpty) {
      throw const AuthException(
        'The server did not complete the regular-user login.',
      );
    }

    final auth = AuthPayload(
      id: data['id'] as String? ?? data['userId'] as String?,
      email: data['email'] as String?,
      firstName: data['firstName'] as String?,
      lastName: data['lastName'] as String?,
      avatar: data['avatar'] as String?,
      provider: data['provider'] as String?,
      role: data['role'] as String?,
      accessToken: accessToken,
      refreshToken: refreshToken,
    );
    _auth = auth;
    return auth;
  }

  void clear() {
    _auth = null;
  }

  void close() {
    _client.close();
  }

  String _safeMessage(Map<String, dynamic> body, String fallback) {
    final message = body['message'];
    return message is String && message.trim().isNotEmpty ? message : fallback;
  }
}
