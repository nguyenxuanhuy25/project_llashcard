import 'package:get/get.dart';

/// Token storage service for managing authentication tokens
class TokenStorage extends GetxService {
  // Using simple in-memory storage for now
  // TODO: Replace with get_storage or shared_preferences
  String? _token;
  String? _refreshToken;
  DateTime? _expiresAt;

  /// Save authentication token
  Future<void> saveToken({
    required String token,
    String? refreshToken,
    DateTime? expiresAt,
  }) async {
    _token = token;
    _refreshToken = refreshToken;
    _expiresAt = expiresAt;
  }

  /// Get current token
  String? getToken() {
    return _token;
  }

  /// Get refresh token
  String? getRefreshToken() {
    return _refreshToken;
  }

  /// Check if token exists and is valid
  bool hasValidToken() {
    if (_token == null) return false;

    if (_expiresAt == null) return true; // No expiry set

    return DateTime.now().isBefore(_expiresAt!);
  }

  /// Clear all tokens
  Future<void> clearToken() async {
    _token = null;
    _refreshToken = null;
    _expiresAt = null;
  }

  /// Clear all storage
  Future<void> clearAll() async {
    await clearToken();
  }
}
