import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/exceptions/api_exception.dart';
import '../../../core/providers/repository_providers.dart';
import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';

final authProvider = AsyncNotifierProvider<AuthNotifier, User?>(
  () => AuthNotifier(),
  name: 'AuthProvider',
);

class AuthNotifier extends AsyncNotifier<User?> {
  String? _passwordResetUsername;
  String? _passwordResetToken;
  AuthRepository get _repository => ref.read(authRepositoryProvider);

  @override
  Future<User?> build() async {
    try {
      return await _repository.loadCurrentUser();
    } catch (_) {
      return null;
    }
  }

  Future<void> login(String username, String password) async {
    state = const AsyncValue.loading();
    try {
      final user = await _repository.login(username, password);
      state = AsyncValue.data(user);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> register(String username, String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final user = await _repository.register(username, email, password);
      state = AsyncValue.data(user);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> logout() async {
    state = const AsyncValue.loading();
    try {
      await _repository.logout();
      state = const AsyncValue.data(null);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> requestPasswordReset(String username) async {
    state = const AsyncValue.loading();
    try {
      await _repository.requestPasswordReset(username);
      _passwordResetUsername = username;
      _passwordResetToken = null;
      state = AsyncValue.data(state.value);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> requestPasswordChangeOtp() async {
    try {
      final currentUser = await _repository.loadCurrentUser();
      if (currentUser == null) {
        throw ApiException('Please sign in before changing your password.');
      }
      await _repository.requestPasswordChangeOtp();
      _passwordResetUsername = currentUser.username;
      _passwordResetToken = null;
      state = AsyncValue.data(currentUser);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> verifyOtp(String code) async {
    final currentUser = state.valueOrNull;
    try {
      if (_passwordResetUsername == null) {
        throw ApiException(
            'Username must be provided before OTP verification.');
      }
      _passwordResetToken =
          await _repository.verifyOtp(_passwordResetUsername!, code);
      state = AsyncValue.data(currentUser);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }

  Future<void> confirmPasswordReset(
      String password, String confirmPassword) async {
    final currentUser = state.valueOrNull;
    try {
      if (_passwordResetToken == null) {
        throw ApiException(
            'OTP verification is required before resetting password.');
      }
      await _repository.confirmPasswordReset(
          password, confirmPassword, _passwordResetToken!);
      state = AsyncValue.data(currentUser);
    } catch (error, stackTrace) {
      state = AsyncValue.error(error, stackTrace);
      rethrow;
    }
  }
}
