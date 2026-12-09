import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/local_auth_repository.dart';

final authRepositoryProvider = Provider(
  (ref) => LocalAuthRepository(SecureAuthStore()),
);
final authControllerProvider =
    AsyncNotifierProvider<AuthController, LocalAuthState>(
      AuthController.new,
      retry: (_, _) => null,
    );

class LocalAuthState {
  const LocalAuthState({
    this.email,
    this.authenticated = false,
    this.isGuest = false,
  });
  final String? email;
  final bool authenticated;
  final bool isGuest;
}

class AuthController extends AsyncNotifier<LocalAuthState> {
  String? _pendingEmail;
  void continueAsGuest() {
    _pendingEmail = null;
    state = const AsyncData(LocalAuthState(isGuest: true));
  }

  @override
  Future<LocalAuthState> build() async {
    final repo = ref.watch(authRepositoryProvider);
    return LocalAuthState(
      email: await repo.accountEmail(),
      authenticated: await repo.hasActiveSession(),
    );
  }

  Future<String?> submit(String email, String password, bool create) async {
    final repo = ref.read(authRepositoryProvider);
    if (create) {
      final code = await repo.createAccount(email, password);
      _pendingEmail = LocalAuthRepository.normalizeEmail(email);
      return code;
    }
    final verifiedEmail = await repo.signIn(email, password);
    if (ref.mounted) {
      state = AsyncData(
        LocalAuthState(email: verifiedEmail, authenticated: true),
      );
    }
    return null;
  }

  Future<void> confirmRecoverySaved() async {
    final email = _pendingEmail;
    if (email != null) {
      await ref.read(authRepositoryProvider).confirmRegistration(email);
      _pendingEmail = null;
      if (ref.mounted) {
        state = AsyncData(LocalAuthState(email: email, authenticated: true));
      }
    }
  }

  Future<String> resetPassword(String email, String code, String password) =>
      ref.read(authRepositoryProvider).resetPassword(email, code, password);

  Future<void> signOut() async {
    if (state.asData?.value.isGuest == true) {
      _pendingEmail = null;
      state = const AsyncData(LocalAuthState());
      return;
    }
    await ref.read(authRepositoryProvider).signOut();
    if (!ref.mounted) return;
    _pendingEmail = null;
    state = AsyncData(LocalAuthState(email: state.asData?.value.email));
  }
}
