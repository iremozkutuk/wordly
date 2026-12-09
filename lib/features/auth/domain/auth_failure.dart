class LoginFailure implements Exception {
  const LoginFailure(this.tr, this.en);
  final String tr, en;
}
