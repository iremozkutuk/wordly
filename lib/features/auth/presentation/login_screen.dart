import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../app/splash/arrival_stage.dart';
import '../domain/auth_failure.dart';

typedef SubmitLogin =
    Future<String?> Function(String email, String password, bool create);

/// The gate owns authentication. This form can never grant access by itself.
class LoginScreen extends StatefulWidget {
  const LoginScreen({
    super.key,
    required this.onSubmit,
    required this.onReset,
    required this.onRecoverySaved,
    required this.onContinueAsGuest,
  });
  final SubmitLogin onSubmit;
  final Future<String> Function(String email, String code, String password)
  onReset;
  final Future<void> Function() onRecoverySaved;
  final VoidCallback onContinueAsGuest;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmation = TextEditingController();
  final _recovery = TextEditingController();
  bool _create = false, _reset = false, _busy = false, _obscure = true;
  String? _message;
  bool _success = false;
  bool get tr => Localizations.localeOf(context).languageCode == 'tr';
  String text(String a, String b) => tr ? a : b;
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _confirmation.dispose();
    _recovery.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _message = null;
      _success = false;
    });
    try {
      if (_reset) {
        final code = await widget.onReset(
          _email.text.trim(),
          _recovery.text.trim(),
          _password.text,
        );
        if (!mounted) return;
        await _showRecovery(code);
        if (mounted) {
          setState(() {
            _reset = false;
            _password.clear();
            _confirmation.clear();
            _recovery.clear();
            _message = text(
              'Şifren yenilendi. Yeni şifrenle giriş yapabilirsin.',
              'Password updated. Sign in with your new password.',
            );
            _success = true;
          });
        }
      } else {
        final code = await widget.onSubmit(
          _email.text.trim(),
          _password.text,
          _create,
        );
        if (mounted && _create && code != null) {
          await _showRecovery(code);
          if (mounted) {
            await widget.onRecoverySaved();
          }
        }
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _message = error is LoginFailure
              ? text(error.tr, error.en)
              : text(
                  'İşlem tamamlanamadı. Lütfen tekrar dene.',
                  'Could not complete the request. Please try again.',
                );
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showRecovery(String code) async {
    // The modal owns interaction while the user saves the code; don't keep a
    // loading ticker running behind it after secure storage has completed.
    setState(() => _busy = false);
    var saved = false;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: StatefulBuilder(
          builder: (context, update) => AlertDialog(
            backgroundColor: const Color(0xFF201638),
            title: Text(
              text('Kurtarma kodunu sakla', 'Save your recovery code'),
              style: const TextStyle(color: Colors.white),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    text(
                      'Şifreni unutursan bu kodla yenileyebilirsin. Hesabın yalnızca bu cihazda bulunur; e-posta gönderilmez.',
                      'Use this code if you forget your password. Your account stays on this device; no email is sent.',
                    ),
                    style: const TextStyle(
                      color: Color(0xFFD7C5F3),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SelectableText(
                    code,
                    key: const ValueKey('recovery-code'),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFFD3B0FF),
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () =>
                        Clipboard.setData(ClipboardData(text: code)),
                    icon: const Icon(Icons.copy_rounded),
                    label: Text(text('Kodu kopyala', 'Copy code')),
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: saved,
                    title: Text(
                      text(
                        'Kodu güvenli bir yere kaydettim',
                        'I saved my code somewhere safe',
                      ),
                      style: const TextStyle(color: Colors.white),
                    ),
                    onChanged: (value) => update(() => saved = value ?? false),
                  ),
                ],
              ),
            ),
            actions: [
              FilledButton(
                key: const ValueKey('recovery-continue'),
                onPressed: saved
                    ? () => Navigator.of(dialogContext).pop()
                    : null,
                child: Text(text('Devam et', 'Continue')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mode({bool create = false, bool reset = false}) {
    if (_busy) return;
    final email = _email.text;
    setState(() {
      _create = create;
      _reset = reset;
      _message = null;
      _success = false;
      _password.clear();
      _confirmation.clear();
      _recovery.clear();
      _form.currentState?.reset();
      _email.text = email;
    });
  }

  InputDecoration _decoration(String label, IconData icon, {Widget? suffix}) =>
      InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: Color(0xFFBAACD8)),
        prefixIcon: Icon(icon, size: 20, color: const Color(0xFFC3A4FF)),
        suffixIcon: suffix,
        filled: true,
        fillColor: const Color(0xFF23183F),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 18,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF51416E)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFF51416E)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: const BorderSide(color: Color(0xFFB98AFF), width: 1.5),
        ),
        errorStyle: const TextStyle(color: Color(0xFFFFB6CD)),
        errorMaxLines: 3,
      );

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light,
    child: Scaffold(
      key: const ValueKey('login-screen'),
      backgroundColor: const Color(0xFF0D082C),
      body: LoginBackdrop(
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: ListView(
                padding: EdgeInsets.only(
                  top: 8,
                  bottom: 24 + MediaQuery.paddingOf(context).bottom,
                ),
                children: [
                  const LoginBrand(),
                  const ArrivalStage(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                    child: AutofillGroup(
                      child: Form(
                        key: _form,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              _reset
                                  ? text(
                                      'Yeniden başlayalım.',
                                      'A fresh start.',
                                    )
                                  : _create
                                  ? text(
                                      'Yeni bir dünya açılıyor.',
                                      'A new world awaits.',
                                    )
                                  : text(
                                      'Kelimeler seni buldu.',
                                      'The words found you.',
                                    ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 29,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -.9,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              _reset
                                  ? text(
                                      'Kurtarma kodunla yeni bir şifre belirle.',
                                      'Set a new password with your recovery code.',
                                    )
                                  : _create
                                  ? text(
                                      'Bu cihaz için hesabını oluştur, ilk adımını at.',
                                      'Create your account. Take your first step.',
                                    )
                                  : text(
                                      'Şimdi sıra sende. Hesabınla devam et.',
                                      'Your turn. Sign in to keep going.',
                                    ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFBBAED5),
                                fontSize: 14,
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(height: 25),
                            TextFormField(
                              key: const ValueKey('login-email'),
                              controller: _email,
                              enabled: !_busy,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.email],
                              autocorrect: false,
                              textCapitalization: TextCapitalization.none,
                              style: const TextStyle(color: Colors.white),
                              decoration: _decoration(
                                text('E-posta adresin', 'Email address'),
                                Icons.alternate_email_rounded,
                              ),

                              validator: (value) {
                                final email = value?.trim() ?? '';
                                if (!RegExp(
                                  r'^[^\s@]+@[^\s@]+\.[^\s@]+$',
                                ).hasMatch(email)) {
                                  return text(
                                    'Geçerli bir e-posta adresi gir.',
                                    'Enter a valid email address.',
                                  );
                                }
                                return null;
                              },
                            ),
                            ...[
                              if (_reset) ...[
                                const SizedBox(height: 14),
                                TextFormField(
                                  key: const ValueKey('login-recovery'),
                                  controller: _recovery,
                                  enabled: !_busy,
                                  style: const TextStyle(color: Colors.white),
                                  autocorrect: false,
                                  textInputAction: TextInputAction.next,
                                  decoration: _decoration(
                                    text('Kurtarma kodun', 'Recovery code'),
                                    Icons.key_rounded,
                                  ),
                                  validator: (value) =>
                                      value == null || value.trim().isEmpty
                                      ? text(
                                          'Kurtarma kodunu gir.',
                                          'Enter your recovery code.',
                                        )
                                      : null,
                                ),
                              ],
                              const SizedBox(height: 14),
                              TextFormField(
                                key: const ValueKey('login-password'),
                                controller: _password,
                                enabled: !_busy,
                                obscureText: _obscure,
                                autocorrect: false,
                                enableSuggestions: false,
                                autofillHints: [
                                  (_create || _reset)
                                      ? AutofillHints.newPassword
                                      : AutofillHints.password,
                                ],
                                textInputAction: (_create || _reset)
                                    ? TextInputAction.next
                                    : TextInputAction.done,
                                style: const TextStyle(color: Colors.white),
                                decoration: _decoration(
                                  text(
                                    _reset ? 'Yeni şifren' : 'Şifren',
                                    _reset ? 'New password' : 'Password',
                                  ),
                                  Icons.lock_outline_rounded,
                                  suffix: IconButton(
                                    tooltip: text(
                                      _obscure
                                          ? 'Şifreyi göster'
                                          : 'Şifreyi gizle',
                                      _obscure
                                          ? 'Show password'
                                          : 'Hide password',
                                    ),
                                    onPressed: () =>
                                        setState(() => _obscure = !_obscure),
                                    icon: Icon(
                                      _obscure
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: const Color(0xFFBAACD8),
                                      size: 20,
                                    ),
                                  ),
                                ),
                                onFieldSubmitted: (_create || _reset)
                                    ? null
                                    : (_) => _submit(),
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return text(
                                      'Şifreni gir.',
                                      'Enter your password.',
                                    );
                                  }
                                  if ((_create || _reset) && value.length < 8) {
                                    return text(
                                      'En az 8 karakter kullan.',
                                      'Use at least 8 characters.',
                                    );
                                  }
                                  if (value.length > 256) {
                                    return text(
                                      'En fazla 256 karakter kullan.',
                                      'Use at most 256 characters.',
                                    );
                                  }
                                  return null;
                                },
                              ),
                              if (_create || _reset) ...[
                                const SizedBox(height: 14),
                                TextFormField(
                                  key: const ValueKey('login-confirmation'),
                                  controller: _confirmation,
                                  enabled: !_busy,
                                  obscureText: _obscure,
                                  autocorrect: false,
                                  enableSuggestions: false,
                                  style: const TextStyle(color: Colors.white),
                                  textInputAction: TextInputAction.done,
                                  decoration: _decoration(
                                    text(
                                      'Şifreni tekrar gir',
                                      'Confirm password',
                                    ),
                                    Icons.verified_user_outlined,
                                  ),
                                  onFieldSubmitted: (_) => _submit(),
                                  validator: (value) => value != _password.text
                                      ? text(
                                          'Şifreler eşleşmiyor.',
                                          'Passwords do not match.',
                                        )
                                      : null,
                                ),
                              ],
                              if (!_create && !_reset)
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: TextButton(
                                    onPressed: _busy
                                        ? null
                                        : () => _mode(reset: true),
                                    child: Text(
                                      text(
                                        'Şifremi unuttum',
                                        'Forgot password?',
                                      ),
                                      style: const TextStyle(
                                        color: Color(0xFFCEB1FF),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                            if (_message != null)
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                child: Semantics(
                                  liveRegion: true,
                                  child: Text(
                                    _message!,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: _success
                                          ? const Color(0xFF9BE5D2)
                                          : const Color(0xFFFFB6CD),
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                            const SizedBox(height: 8),
                            DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(18),
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF9963FF),
                                    Color(0xFF7650E8),
                                    Color(0xFF536BEE),
                                  ],
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(
                                      0xFF9963FF,
                                    ).withValues(alpha: .23),
                                    blurRadius: 24,
                                    offset: const Offset(0, 8),
                                  ),
                                ],
                              ),
                              child: FilledButton(
                                key: const ValueKey('login-submit'),
                                onPressed: _busy ? null : _submit,
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  disabledBackgroundColor: Colors.transparent,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 18,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(18),
                                  ),
                                ),
                                child: _busy
                                    ? const SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        _reset
                                            ? text(
                                                'Şifreyi yenile',
                                                'Reset password',
                                              )
                                            : _create
                                            ? text(
                                                'Hesap oluştur',
                                                'Create account',
                                              )
                                            : text('Giriş yap', 'Sign in'),
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            TextButton(
                              onPressed: _busy
                                  ? null
                                  : () => _mode(create: !_create && !_reset),
                              child: Text(
                                _reset
                                    ? text('Girişe dön', 'Back to sign in')
                                    : _create
                                    ? text(
                                        'Zaten hesabın var mı? Giriş yap',
                                        'Already have an account? Sign in',
                                      )
                                    : text(
                                        'Yeni misin? Hesap oluştur',
                                        'New here? Create an account',
                                      ),
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Color(0xFFD7C5F3),
                                  height: 1.5,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              key: const ValueKey('login-guest'),
                              onPressed: _busy
                                  ? null
                                  : () {
                                      FocusScope.of(context).unfocus();
                                      widget.onContinueAsGuest();
                                    },
                              icon: const Icon(
                                Icons.person_outline_rounded,
                                size: 20,
                              ),
                              label: Text(
                                text(
                                  'Misafir olarak devam et',
                                  'Continue as guest',
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFFD7C5F3),
                                backgroundColor: const Color(0xFF23183F),
                                side: const BorderSide(
                                  color: Color(0xFF51416E),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              text(
                                'Hesabın ve ilerlemen yalnızca bu cihazda saklanır.',
                                'Your account and progress stay on this device.',
                              ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFF89799F),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
