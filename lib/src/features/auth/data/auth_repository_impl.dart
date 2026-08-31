import 'dart:convert';
import 'dart:math';

import 'package:hive/hive.dart';

import '../../../core/exceptions/api_exception.dart';
import '../../../core/local/token_storage.dart';
import '../../../core/services/otp_email_sender.dart';
import '../domain/auth_models.dart';
import '../domain/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl({required this.tokenStorage});

  final TokenStorage tokenStorage;

  Box get _accountsBox => Hive.box('auth_accounts');
  Box get _otpSessionsBox => Hive.box('auth_otp_sessions');

  @override
  Future<User?> loadCurrentUser() async {
    final userJson = await tokenStorage.userJson;
    if (userJson == null) return null;
    return User.fromJson(jsonDecode(userJson) as Map<String, dynamic>);
  }

  @override
  Future<User> login(String username, String password) async {
    final account = _findAccount(username);
    if (account == null) {
      throw ApiException(
          'No account found for $username. Please register first.');
    }
    if (account.password != password) {
      throw ApiException('Incorrect password. Please try again.');
    }
    final user = User(
      id: account.id,
      username: account.username,
      email: account.email,
      accessToken: 'local_token',
      refreshToken: 'local_refresh',
    );
    await tokenStorage.saveTokens(accessToken: 'local', refreshToken: 'local');
    await tokenStorage.saveUserJson(jsonEncode(user.toJson()));
    return user;
  }

  @override
  Future<User> register(String username, String email, String password) async {
    final normalizedUsername = username.trim().toLowerCase();
    final normalizedEmail = email.trim().toLowerCase();
    if (_accountsBox.containsKey(normalizedUsername)) {
      throw ApiException('Username already exists. Please sign in instead.');
    }
    if (_accountsBox.values
        .map(_LocalAccount.fromStored)
        .any((account) => account.email.toLowerCase() == normalizedEmail)) {
      throw ApiException(
          'Email is already registered. Please sign in instead.');
    }
    final account = _LocalAccount(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      username: username.trim(),
      email: email.trim(),
      password: password,
    );
    await _accountsBox.put(normalizedUsername, account.toStored());
    final user = User(
      id: account.id,
      username: account.username,
      email: account.email,
      accessToken: 'local_token',
      refreshToken: 'local_refresh',
    );
    await tokenStorage.saveTokens(accessToken: 'local', refreshToken: 'local');
    await tokenStorage.saveUserJson(jsonEncode(user.toJson()));
    return user;
  }

  @override
  Future<void> logout() async {
    await tokenStorage.clear();
  }

  @override
  Future<void> requestPasswordReset(String username) async {
    final account = _accountForKey(username.trim().toLowerCase());
    if (account == null) {
      throw ApiException('No registered account found for $username.');
    }
    await _createOtpSession(account);
  }

  @override
  Future<void> requestPasswordChangeOtp() async {
    final currentUser = await loadCurrentUser();
    if (currentUser == null) {
      throw ApiException('Please sign in before changing your password.');
    }
    final account = _findAccount(currentUser.username);
    if (account == null) {
      throw ApiException('Current account could not be found.');
    }
    await _createOtpSession(account);
  }

  @override
  Future<String> verifyOtp(String username, String code) async {
    final account = _findAccount(username);
    if (account == null) {
      throw ApiException('No registered account found for $username.');
    }
    final session = _otpSessionFor(account.username);
    if (session == null) {
      throw ApiException('Please request a new OTP first.');
    }
    if (DateTime.now().isAfter(session.expiresAt)) {
      await _otpSessionsBox.delete(account.username.toLowerCase());
      throw ApiException('OTP expired. Please request a new code.');
    }
    if (session.code != code.trim()) {
      throw ApiException('Invalid OTP code.');
    }
    return session.resetToken;
  }

  @override
  Future<void> confirmPasswordReset(
      String password, String confirmPassword, String resetToken) async {
    if (password != confirmPassword) {
      throw ApiException('Passwords do not match.');
    }
    if (password.length < 8) {
      throw ApiException('Password must be at least 8 characters.');
    }
    String? accountKey;
    _OtpSession? otpSession;
    for (final key in _otpSessionsBox.keys) {
      final session = _OtpSession.fromStored(_otpSessionsBox.get(key));
      if (session.resetToken == resetToken) {
        accountKey = key.toString();
        otpSession = session;
        break;
      }
    }
    if (accountKey == null || otpSession == null) {
      throw ApiException(
          'OTP verification is required before resetting password.');
    }
    if (DateTime.now().isAfter(otpSession.expiresAt)) {
      await _otpSessionsBox.delete(accountKey);
      throw ApiException('OTP expired. Please request a new code.');
    }
    final account = _accountForKey(accountKey);
    if (account == null) {
      throw ApiException('Account no longer exists.');
    }
    await _accountsBox.put(
      accountKey,
      account.copyWith(password: password).toStored(),
    );
    await _otpSessionsBox.delete(accountKey);

    final currentUser = await loadCurrentUser();
    if (currentUser?.username.toLowerCase() == accountKey) {
      await tokenStorage.saveUserJson(jsonEncode(currentUser!.toJson()));
    }
  }

  _LocalAccount? _findAccount(String usernameOrEmail) {
    final value = usernameOrEmail.trim().toLowerCase();
    final byUsername = _accountForKey(value);
    if (byUsername != null) return byUsername;
    for (final stored in _accountsBox.values) {
      final account = _LocalAccount.fromStored(stored);
      if (account.email.toLowerCase() == value) {
        return account;
      }
    }
    return null;
  }

  _LocalAccount? _accountForKey(String key) {
    final stored = _accountsBox.get(key);
    if (stored == null) return null;
    return _LocalAccount.fromStored(stored);
  }

  _OtpSession? _otpSessionFor(String username) {
    final stored = _otpSessionsBox.get(username.trim().toLowerCase());
    if (stored == null) return null;
    return _OtpSession.fromStored(stored);
  }

  Future<void> _createOtpSession(_LocalAccount account) async {
    final code = (Random.secure().nextInt(900000) + 100000).toString();
    final resetToken = '${account.id}_${DateTime.now().millisecondsSinceEpoch}';
    final session = _OtpSession(
      code: code,
      resetToken: resetToken,
      expiresAt: DateTime.now().add(const Duration(minutes: 10)),
    );
    await sendOtpEmail(account.email, code);
    await _otpSessionsBox.put(
      account.username.toLowerCase(),
      session.toStored(),
    );
  }
}

class _LocalAccount {
  const _LocalAccount({
    required this.id,
    required this.username,
    required this.email,
    required this.password,
  });

  final String id;
  final String username;
  final String email;
  final String password;

  factory _LocalAccount.fromStored(dynamic value) {
    final map = Map<String, dynamic>.from(value as Map);
    return _LocalAccount(
      id: map['id'].toString(),
      username: map['username'].toString(),
      email: map['email'].toString(),
      password: map['password'].toString(),
    );
  }

  Map<String, dynamic> toStored() {
    return {
      'id': id,
      'username': username,
      'email': email,
      'password': password,
    };
  }

  _LocalAccount copyWith({String? password}) {
    return _LocalAccount(
      id: id,
      username: username,
      email: email,
      password: password ?? this.password,
    );
  }
}

class _OtpSession {
  const _OtpSession({
    required this.code,
    required this.resetToken,
    required this.expiresAt,
  });

  final String code;
  final String resetToken;
  final DateTime expiresAt;

  factory _OtpSession.fromStored(dynamic value) {
    final map = Map<String, dynamic>.from(value as Map);
    return _OtpSession(
      code: map['code'].toString(),
      resetToken: map['resetToken'].toString(),
      expiresAt: DateTime.parse(map['expiresAt'].toString()),
    );
  }

  Map<String, dynamic> toStored() {
    return {
      'code': code,
      'resetToken': resetToken,
      'expiresAt': expiresAt.toIso8601String(),
    };
  }
}
