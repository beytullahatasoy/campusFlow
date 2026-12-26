import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../utils/error_messages.dart';
import '../../utils/validators.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_page.dart';
import '../../widgets/password_field.dart';
import 'forgot_password_screen.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({required this.authService, super.key});

  final AuthService authService;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    await _run(() => widget.authService.signIn(_email.text, _password.text));
  }

  Future<void> _signInWithGoogle() async {
    if (_busy) return;
    await _run(() async {
      final signedIn = await widget.authService.signInWithGoogle();
      if (!signedIn && mounted) {
        setState(() => _error = 'Google ile giriş iptal edildi.');
      }
    });
  }

  // İki giriş yolunun ortak yükleme ve hata yönetimi. Giriş başarılı olunca
  // ekranı AuthGate değiştirir.
  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _open(Widget screen) {
    Navigator.of(context).push<void>(MaterialPageRoute(builder: (_) => screen));
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      title: 'Giriş yap',
      description: 'Kampüs etkinliklerini ve toplulukları keşfet.',
      children: [
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: 'E-posta',
                  controller: _email,
                  enabled: !_busy,
                  keyboardType: TextInputType.emailAddress,
                  textCapitalization: TextCapitalization.none,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  validator: validateEmail,
                ),
                const SizedBox(height: 16),
                PasswordField(
                  controller: _password,
                  enabled: !_busy,
                  validator: validatePassword,
                  onSubmitted: (_) => _signIn(),
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: _busy
                        ? null
                        : () => _open(
                            ForgotPasswordScreen(
                              authService: widget.authService,
                              initialEmail: _email.text,
                            ),
                          ),
                    child: const Text('Şifremi unuttum'),
                  ),
                ),
                AppButton(
                  label: 'Giriş yap',
                  loading: _busy,
                  onPressed: _signIn,
                ),
                const SizedBox(height: 8),
                AppButton(
                  label: 'Google ile giriş yap',
                  outlined: true,
                  onPressed: _busy ? null : _signInWithGoogle,
                ),
                FormMessage(_error),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => _open(
                          RegisterScreen(authService: widget.authService),
                        ),
                  child: const Text('Hesabın yok mu? Kayıt ol'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
