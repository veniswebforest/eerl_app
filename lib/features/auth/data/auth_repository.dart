import 'package:eerl_app/features/auth/data/auth_remote_service.dart';
import 'package:eerl_app/features/auth/data/auth_session_storage.dart';
import 'package:eerl_app/features/auth/model/send_otp_request.dart';
import 'package:eerl_app/features/auth/model/send_otp_response.dart';
import 'package:eerl_app/features/auth/model/verify_otp_request.dart';
import 'package:eerl_app/features/auth/model/verify_otp_response.dart';

class AuthRepository {
  AuthRepository({
    AuthRemoteService? remoteService,
    AuthSessionStorage? sessionStorage,
  }) : _remoteService = remoteService ?? AuthRemoteService(),
       _sessionStorage = sessionStorage ?? AuthSessionStorage(),
       _ownsRemoteService = remoteService == null;

  final AuthRemoteService _remoteService;
  final AuthSessionStorage _sessionStorage;
  final bool _ownsRemoteService;

  Future<SendOtpResponse> sendOtp(String phone) {
    return _remoteService.sendOtp(SendOtpRequest(phone: phone));
  }

  Future<VerifyOtpResponse> verifyOtp({
    required String phone,
    required String otp,
  }) async {
    final response = await _remoteService.verifyOtp(
      VerifyOtpRequest(phone: phone, otp: otp),
    );
    await _sessionStorage.saveSession(response);
    return response;
  }

  Future<SendOtpResponse> sendEmailCode(String email) =>
      _remoteService.sendEmailCode(email);

  Future<VerifyOtpResponse> verifyEmailCode({
    required String email,
    required String code,
  }) async {
    final response = await _remoteService.verifyEmailCode(
      email: email,
      code: code,
    );
    await _sessionStorage.saveSession(response);
    return response;
  }

  Future<bool> isSessionValid() {
    return _sessionStorage.isSessionValid();
  }

  Future<String?> getAccessToken() {
    return _sessionStorage.getAccessToken();
  }

  Future<DateTime?> getSessionExpiresAt() {
    return _sessionStorage.getSessionExpiresAt();
  }

  Future<void> clearSession() {
    return _sessionStorage.clearSession();
  }

  /// Tells the server (online; best effort), then forgets the session.
  Future<void> clearAllOnLogout() async {
    final token = await _sessionStorage.getAccessToken();
    if (token != null && token.isNotEmpty) {
      await _remoteService.logout(token);
    }
    await _sessionStorage.clearAllOnLogout();
  }

  void close() {
    if (_ownsRemoteService) _remoteService.close();
  }
}
