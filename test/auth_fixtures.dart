import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wordly/features/auth/presentation/auth_controller.dart';

// Feature tests explicitly start signed in; auth gate tests use a real repository.
final signedInAuth = authControllerProvider.overrideWith(
  SignedInAuthController.new,
);

class SignedInAuthController extends AuthController {
  @override
  Future<void> signOut() async {
    state = const AsyncData(LocalAuthState(email: 'fixture@wordly.test'));
  }

  @override
  Future<LocalAuthState> build() async =>
      const LocalAuthState(email: 'fixture@wordly.test', authenticated: true);
}
