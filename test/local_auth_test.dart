import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:wordly/features/auth/data/local_auth_repository.dart';
import 'package:wordly/features/auth/domain/auth_failure.dart';

class MemoryAuthStore implements AuthStore {
  String? value;
  bool rejectWrites = false;
  @override
  Future<String?> read() async => value;
  @override
  Future<void> write(String value) async {
    if (rejectWrites) throw StateError('storage unavailable');
    this.value = value;
  }
}

void main() {
  const email = 'learner@wordly.test', password = 'Moonlight42!';
  late MemoryAuthStore store;
  late LocalAuthRepository repo;
  setUp(() {
    store = MemoryAuthStore();
    repo = LocalAuthRepository(store, iterations: 1000);
  });

  test('Sessions survive repository restart and explicit sign-out', () async {
    await repo.createAccount(email, password);
    expect(await repo.hasActiveSession(), isFalse);
    await repo.signIn(email, password);
    repo = LocalAuthRepository(store, iterations: 1000);
    expect(await repo.hasActiveSession(), isTrue);
    await repo.signOut();
    repo = LocalAuthRepository(store, iterations: 1000);
    expect(await repo.hasActiveSession(), isFalse);
    expect(await repo.accountEmail(), email);
    await repo.signIn(email, password);
    expect(await repo.hasActiveSession(), isTrue);
  });

  test(
    'Registration persists a session only after recovery confirmation',
    () async {
      await repo.createAccount(email, password);
      expect(await LocalAuthRepository(store).hasActiveSession(), isFalse);
      await repo.confirmRegistration(email);
      expect(await LocalAuthRepository(store).hasActiveSession(), isTrue);
    },
  );

  test(
    'Legacy accounts require one login; reset clears the saved session',
    () async {
      final code = await repo.createAccount(email, password);
      final record = jsonDecode(store.value!) as Map<String, dynamic>;
      record.remove('signedIn');
      store.value = jsonEncode(record);
      expect(await repo.hasActiveSession(), isFalse);
      await repo.signIn(email, password);
      await repo.resetPassword(email, code, 'AnotherPassword!');
      expect(await LocalAuthRepository(store).hasActiveSession(), isFalse);
    },
  );

  test(
    'Failed session writes do not report a completed login or logout',
    () async {
      await repo.createAccount(email, password);
      store.rejectWrites = true;
      await expectLater(repo.signIn(email, password), throwsStateError);
      expect(await repo.hasActiveSession(), isFalse);
      store.rejectWrites = false;
      await repo.signIn(email, password);
      store.rejectWrites = true;
      await expectLater(repo.signOut(), throwsStateError);
      expect(await repo.hasActiveSession(), isTrue);
    },
  );

  test(
    'Account uses a salted verifier and recovery code, not plaintext credentials',
    () async {
      final code = await repo.createAccount('  LEARNER@wordly.test ', password);
      expect(await repo.accountEmail(), email);
      expect(store.value, isNot(contains(password)));
      expect(store.value, isNot(contains(code)));
      expect(code, matches(RegExp(r'^[A-F0-9]{4}(-[A-F0-9]{4}){7}$')));
      expect(await LocalAuthRepository(store).signIn(email, password), email);
      await expectLater(
        repo.signIn(email, 'wrong'),
        throwsA(isA<LoginFailure>()),
      );
      await expectLater(
        repo.signIn('other@wordly.test', password),
        throwsA(isA<LoginFailure>()),
      );
      await expectLater(
        repo.createAccount('other@wordly.test', password),
        throwsA(isA<LoginFailure>()),
      );
      expect(await repo.signIn(email.toUpperCase(), password), email);
    },
  );

  test(
    'Production verifier uses 600000 PBKDF2 rounds; identical passwords get distinct salts',
    () async {
      final production = LocalAuthRepository(store);
      await production.createAccount(email, password);
      final a = jsonDecode(store.value!) as Map;
      expect(a['iterations'], 600000);
      final secondStore = MemoryAuthStore();
      await LocalAuthRepository(
        secondStore,
        iterations: 1000,
      ).createAccount(email, password);
      final b = jsonDecode(secondStore.value!) as Map;
      expect(a['salt'], isNot(b['salt']));
      expect(a['hash'], isNot(b['hash']));
    },
  );

  test(
    'Rate limit survives a repository restart and expires predictably',
    () async {
      var now = DateTime(2026, 10, 16);
      repo = LocalAuthRepository(store, iterations: 1000, now: () => now);
      await repo.createAccount(email, password);
      for (var i = 0; i < 5; i++) {
        await expectLater(
          repo.signIn(email, 'wrong'),
          throwsA(isA<LoginFailure>()),
        );
      }
      repo = LocalAuthRepository(store, iterations: 1000, now: () => now);
      await expectLater(
        repo.signIn(email, password),
        throwsA(isA<LoginFailure>()),
      );
      now = now.add(const Duration(seconds: 31));
      expect(await repo.signIn(email, password), email);
      expect((jsonDecode(store.value!) as Map)['attempts'], 0);
    },
  );

  test(
    'Recovery requires the code, rotates it and invalidates the old password',
    () async {
      final code = await repo.createAccount(email, password);
      await expectLater(
        repo.resetPassword(email, 'incorrect-code', 'AnotherPassword!'),
        throwsA(isA<LoginFailure>()),
      );
      expect(await repo.signIn(email, password), email);
      final nextCode = await repo.resetPassword(
        email,
        code.toLowerCase(),
        'AnotherPassword!',
      );
      expect(nextCode, isNot(code));
      await expectLater(
        repo.signIn(email, password),
        throwsA(isA<LoginFailure>()),
      );
      expect(await repo.signIn(email, 'AnotherPassword!'), email);
      await expectLater(
        repo.resetPassword(email, code, 'ThirdPassword!'),
        throwsA(isA<LoginFailure>()),
      );
      await repo.resetPassword(email, nextCode, 'ThirdPassword!');
      expect(await repo.signIn(email, 'ThirdPassword!'), email);
    },
  );

  test(
    'Concurrent registration cannot overwrite the existing account',
    () async {
      final results = await Future.wait([
        repo
            .createAccount(email, password)
            .then<Object>((v) => v, onError: (Object e) => e),
        repo
            .createAccount('second@wordly.test', password)
            .then<Object>((v) => v, onError: (Object e) => e),
      ]);
      expect(results.whereType<String>(), hasLength(1));
      expect(results.whereType<LoginFailure>(), hasLength(1));
      expect(await repo.accountEmail(), email);
    },
  );

  test(
    'Corrupt storage and failed writes never create an authenticated fallback',
    () async {
      store.value = '{broken-json';
      await expectLater(repo.accountEmail(), throwsA(isA<FormatException>()));
      await expectLater(
        repo.signIn(email, password),
        throwsA(isA<FormatException>()),
      );
      store.value = null;
      store.rejectWrites = true;
      await expectLater(repo.createAccount(email, password), throwsStateError);
      store.rejectWrites = false;
      expect(await repo.accountEmail(), isNull);
    },
  );
}
