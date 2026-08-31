import 'auth_models.dart';

abstract class AuthRepository {
  Future<User?> loadCurrentUser();
  Future<User> login(String username, String password);
  Future<User> register(String username, String email, String password);
  Future<void> logout();
  Future<void> requestPasswordReset(String username);
  Future<void> requestPasswordChangeOtp();
  Future<String> verifyOtp(String username, String code);
  Future<void> confirmPasswordReset(
      String password, String confirmPassword, String resetToken);
}
