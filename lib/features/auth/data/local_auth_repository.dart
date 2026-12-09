import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:math';
import 'package:cryptography/cryptography.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../domain/auth_failure.dart';

abstract interface class AuthStore {
  Future<String?> read();
  Future<void> write(String value);
}

class SecureAuthStore implements AuthStore {
  static const _key = 'wordly.local.account.v1';
  final FlutterSecureStorage storage = const FlutterSecureStorage(
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock_this_device,
    ),
  );
  @override
  Future<String?> read() => storage.read(key: _key);
  @override
  Future<void> write(String value) => storage.write(key: _key, value: value);
}

/// One offline account protects this device's existing vocabulary and progress.
/// The active session stays in secure storage until the user signs out.
class LocalAuthRepository {
  LocalAuthRepository(
    this.store, {
    this.iterations = 600000,
    DateTime Function()? now,
  }) : now = now ?? DateTime.now;
  final AuthStore store;
  final int iterations;
  final DateTime Function() now;
  Future<void> _pending = Future.value();

  Future<T> _serial<T>(Future<T> Function() action) {
    final op = _pending.then((_) => action());
    _pending = op.then<void>((_) {}, onError: (Object _) {});
    return op;
  }

  static String normalizeEmail(String email) => email.trim().toLowerCase();
  String _random(int bytes) {
    final rng = Random.secure();
    return List.generate(
      bytes,
      (_) => rng.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();
  }

  Future<Map<String, dynamic>?> _load() async {
    final raw = await store.read();
    if (raw == null) return null;
    final record = jsonDecode(raw) as Map<String, dynamic>;
    // Invalid/corrupted storage is an error, never an authenticated fallback.
    if (record['version'] != 1 ||
        record['email'] is! String ||
        record['hash'] is! String ||
        record['salt'] is! String ||
        record['recoveryHash'] is! String ||
        record['recoverySalt'] is! String ||
        (record.containsKey('signedIn') && record['signedIn'] is! bool) ||
        record['iterations'] is! int ||
        (record['iterations'] as int) < 1 ||
        (record['iterations'] as int) > 2000000) {
      throw const FormatException('Invalid local account record');
    }
    return record;
  }

  Future<String?> accountEmail() async => (await _load())?['email'] as String?;

  Future<bool> hasActiveSession() async => (await _load())?['signedIn'] == true;

  Future<void> confirmRegistration(String email) => _serial(() async {
    final record = await _load();
    if (record == null || record['email'] != email) {
      throw StateError('No matching account');
    }
    record['signedIn'] = true;
    await store.write(jsonEncode(record));
  });

  Future<void> signOut() => _serial(() async {
    final record = await _load();
    if (record == null) return;
    record['signedIn'] = false;
    await store.write(jsonEncode(record));
  });

  static Future<String> _derive(
    String password,
    String salt,
    int rounds,
  ) async {
    // Password stretching runs away from Flutter's UI isolate.
    return Isolate.run(() async {
      final algorithm = Pbkdf2(
        macAlgorithm: Hmac.sha256(),
        iterations: rounds,
        bits: 256,
      );
      final key = await algorithm.deriveKeyFromPassword(
        password: password,
        nonce: utf8.encode(salt),
      );
      return base64Encode(await key.extractBytes());
    });
  }

  bool _equal(String a, String b) {
    var difference = a.length ^ b.length;
    final length = max(a.length, b.length);
    for (var i = 0; i < length; i++) {
      difference |=
          (i < a.length ? a.codeUnitAt(i) : 0) ^
          (i < b.length ? b.codeUnitAt(i) : 0);
    }
    return difference == 0;
  }

  Future<String> _recoveryHash(String code, String salt) async {
    final normalized = code.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();
    return base64Encode(
      (await Sha256().hash(utf8.encode('$salt:$normalized'))).bytes,
    );
  }

  void _validate(String email, String password) {
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      throw const LoginFailure(
        'Geçerli bir e-posta adresi gir.',
        'Enter a valid email address.',
      );
    }
    if (password.length < 8 || password.length > 256) {
      throw const LoginFailure(
        'Şifren 8–256 karakter olmalı.',
        'Use a password of 8–256 characters.',
      );
    }
  }

  String _recoveryCode() {
    final value = _random(16).toUpperCase();
    return [
      for (var i = 0; i < value.length; i += 4) value.substring(i, i + 4),
    ].join('-');
  }

  Future<String> createAccount(
    String email,
    String password,
  ) => _serial(() async {
    email = normalizeEmail(email);
    _validate(email, password);
    if (await _load() != null) {
      throw const LoginFailure(
        'Bu cihazda zaten bir hesap var. Mevcut hesabınla giriş yap.',
        'This device already has an account. Sign in with your existing account.',
      );
    }
    final salt = _random(24), recoverySalt = _random(24);
    final code = _recoveryCode();
    final record = <String, dynamic>{
      'version': 1,
      'email': email,
      'iterations': iterations,
      'salt': salt,
      'hash': await _derive(password, salt, iterations),
      'recoverySalt': recoverySalt,
      'recoveryHash': await _recoveryHash(code, recoverySalt),
      'attempts': 0,
      'lockedUntil': 0,
      'signedIn': false,
    };
    await store.write(jsonEncode(record));
    return code;
  });

  void _checkLock(Map<String, dynamic> record) {
    if ((record['lockedUntil'] as int? ?? 0) > now().millisecondsSinceEpoch) {
      throw const LoginFailure(
        'Çok fazla deneme yapıldı. Biraz bekleyip tekrar dene.',
        'Too many attempts. Wait a little and try again.',
      );
    }
  }

  Future<Never> _reject(Map<String, dynamic>? record) async {
    if (record != null) {
      final attempts = (record['attempts'] as int? ?? 0) + 1;
      record['attempts'] = attempts;
      if (attempts >= 5) {
        final seconds = min(900, 30 * pow(2, (attempts - 5) ~/ 5).toInt());
        record['lockedUntil'] = now()
            .add(Duration(seconds: seconds))
            .millisecondsSinceEpoch;
      }
      await store.write(jsonEncode(record));
    }
    throw const LoginFailure(
      'Bilgilerin eşleşmedi. Tekrar kontrol et.',
      'Your details do not match. Please try again.',
    );
  }

  Future<String> signIn(String email, String password) => _serial(() async {
    final record = await _load();
    if (record == null) return _reject(null);
    _checkLock(record);
    // Bound attacker-controlled input before allocating/stretching it.
    if (password.length > 256) return _reject(record);
    final hash = await _derive(
      password,
      record['salt'] as String,
      record['iterations'] as int,
    );
    if (!_equal(hash, record['hash'] as String) ||
        normalizeEmail(email) != record['email']) {
      return _reject(record);
    }
    record['attempts'] = 0;
    record['lockedUntil'] = 0;
    record['signedIn'] = true;
    await store.write(jsonEncode(record));
    return record['email'] as String;
  });

  Future<String> resetPassword(String email, String code, String newPassword) =>
      _serial(() async {
        _validate(normalizeEmail(email), newPassword);
        final record = await _load();
        if (record == null) return _reject(null);
        _checkLock(record);
        if (code.length > 128) return _reject(record);
        final hash = await _recoveryHash(
          code,
          record['recoverySalt'] as String,
        );
        if (!_equal(hash, record['recoveryHash'] as String) ||
            normalizeEmail(email) != record['email']) {
          return _reject(record);
        }
        final salt = _random(24),
            recoverySalt = _random(24),
            recovery = _recoveryCode();
        record.addAll({
          'salt': salt,
          'hash': await _derive(newPassword, salt, iterations),
          'iterations': iterations,
          'recoverySalt': recoverySalt,
          'recoveryHash': await _recoveryHash(recovery, recoverySalt),
          'attempts': 0,
          'lockedUntil': 0,
          'signedIn': false,
        });
        await store.write(jsonEncode(record));
        return recovery;
      });
}
