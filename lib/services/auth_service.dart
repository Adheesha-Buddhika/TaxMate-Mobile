import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user_model.dart';

class AuthException implements Exception {
  final String message;

  AuthException(this.message);

  @override
  String toString() => message;
}

class AuthService {
  static const String _baseUrl = 'http://localhost:5000';

  // Real backend authentication
  static const bool useMockWhileDbIsPending = false;

  // Store the access token for authenticated API requests.
  static String? accessToken;

  Future<UserModel> login({
    required String email,
    required String password,
  }) async {
    final trimmedEmail = email.trim();

    if (trimmedEmail.isEmpty || password.isEmpty) {
      throw AuthException(
        'Please enter both email and password.',
      );
    }

    // Temporary demo authentication
    if (useMockWhileDbIsPending) {
      await Future.delayed(
        const Duration(milliseconds: 600),
      );

      return UserModel(
        id: '1',
        email: trimmedEmail,
        name: 'Demo User',
      );
    }

    final uri = Uri.parse('$_baseUrl/api/auth/login');

    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'email': trimmedEmail,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 15));

      // Decode backend response
      final Map<String, dynamic> responseData = response.body.isNotEmpty
          ? jsonDecode(response.body) as Map<String, dynamic>
          : <String, dynamic>{};

      // Successful login
      if (response.statusCode == 200) {
        final data = responseData['data'];

        if (data is! Map<String, dynamic>) {
          throw AuthException(
            'Invalid response received from server.',
          );
        }

        // Extract user information
        final userJson = data['user'];

        if (userJson is! Map<String, dynamic>) {
          throw AuthException(
            'User information is missing from server response.',
          );
        }

        // Validate and store access token
        final receivedToken = data['access_token'];

        if (receivedToken == null || receivedToken.toString().isEmpty) {
          throw AuthException(
            'Authentication token was not received.',
          );
        }

        accessToken = receivedToken.toString();

        // Convert JSON into Flutter UserModel
        return UserModel.fromJson(userJson);
      }

      // Handle unsuccessful login
      throw AuthException(
        responseData['message']?.toString() ??
            'Login failed. Please try again.',
      );
    } on AuthException {
      rethrow;
    } on FormatException {
      throw AuthException(
        'Invalid response received from server.',
      );
    } on http.ClientException {
      throw AuthException(
        'Could not connect to the TaxMate server.',
      );
    } catch (error) {
      if (error.toString().contains('TimeoutException')) {
        throw AuthException(
          'Server connection timed out. Please try again.',
        );
      }

      throw AuthException(
        'Could not reach server. Check your connection.',
      );
    }
  }

  Future<void> forgotPassword({
    required String email,
  }) async {
    final trimmedEmail = email.trim();

    if (trimmedEmail.isEmpty ||
        trimmedEmail.length > 255 ||
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(trimmedEmail)) {
      throw AuthException('Please enter a valid email address.');
    }

    final uri = Uri.parse(
      '$_baseUrl/api/auth/forgot-password',
    );

    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'email': trimmedEmail,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> responseData = response.body.isNotEmpty
          ? jsonDecode(response.body) as Map<String, dynamic>
          : <String, dynamic>{};

      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      }

      throw AuthException(
        responseData['message']?.toString() ??
            'Unable to request password reset. Please try again.',
      );
    } on AuthException {
      rethrow;
    } on FormatException {
      throw AuthException('Invalid response received from server.');
    } on http.ClientException {
      throw AuthException('Could not connect to the TaxMate server.');
    } catch (error) {
      if (error.toString().contains('TimeoutException')) {
        throw AuthException(
          'Server connection timed out. Please try again.',
        );
      }

      throw AuthException(
        'Could not reach server. Check your connection.',
      );
    }
  }

  Future<void> resetPassword({
    required String token,
    required String password,
  }) async {
    if (token.trim().isEmpty) {
      throw AuthException('Invalid or expired reset link.');
    }

    if (password.length < 8) {
      throw AuthException(
        'Password must be at least 8 characters.',
      );
    }

    final uri = Uri.parse(
      '$_baseUrl/api/auth/reset-password',
    );

    try {
      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
            },
            body: jsonEncode({
              'token': token,
              'password': password,
            }),
          )
          .timeout(const Duration(seconds: 15));

      final Map<String, dynamic> responseData = response.body.isNotEmpty
          ? jsonDecode(response.body) as Map<String, dynamic>
          : <String, dynamic>{};

      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      }

      throw AuthException(
        responseData['message']?.toString() ??
            'Password reset failed. Please try again.',
      );
    } on AuthException {
      rethrow;
    } on FormatException {
      throw AuthException('Invalid response received from server.');
    } on http.ClientException {
      throw AuthException('Could not connect to the TaxMate server.');
    } catch (error) {
      if (error.toString().contains('TimeoutException')) {
        throw AuthException(
          'Server connection timed out. Please try again.',
        );
      }

      throw AuthException(
        'Could not reach server. Check your connection.',
      );
    }
  }

  // Clear the token when the user logs out.
  void logout() {
    accessToken = null;
  }
}
