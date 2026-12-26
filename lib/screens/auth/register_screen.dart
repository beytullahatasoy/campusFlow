import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../utils/error_messages.dart';
import '../../utils/validators.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_page.dart';
import '../../widgets/password_field.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({required this.authService, super.key});

  final AuthService authService;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _repeat = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // Başarılı olursa AuthGate bu ekranı kapatıp doğrulama ekranını açar.
      await widget.authService.register(
        name: _name.text,
        email: _email.text,
        password: _password.text,
      );
    } catch (error) {
      if (mounted) setState(() => _error = errorMessage(error));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      title: 'Kayıt ol',
      description: 'Hesabını oluştur, sonra e-posta adresini doğrula.',
      children: [
        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  label: 'Ad soyad',
                  icon: Icons.person_outline,
                  controller: _name,
                  enabled: !_busy,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.name],
                  validator: validateFullName,
                ),
                const SizedBox(height: 14),
                AppTextField(
                  label: 'E-posta',
                  icon: Icons.mail_outline,
                  controller: _email,
                  enabled: !_busy,
                  keyboardType: TextInputType.emailAddress,
                  textCapitalization: TextCapitalization.none,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  validator: validateEmail,
                ),
                const SizedBox(height: 14),
                PasswordField(
                  helperText: 'En az 8 karakter',
                  controller: _password,
                  enabled: !_busy,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: validateNewPassword,
                ),
                const SizedBox(height: 14),
                PasswordField(
                  label: 'Şifre tekrarı',
                  controller: _repeat,
                  enabled: !_busy,
                  autofillHints: const [AutofillHints.newPassword],
                  validator: (value) =>
                      validatePasswordRepeat(value, _password.text),
                  onSubmitted: (_) => _register(),
                ),
                const SizedBox(height: 20),
                AppButton(
                  label: 'Hesap oluştur',
                  loading: _busy,
                  onPressed: _register,
                ),
                FormMessage(_error),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _busy ? null : () => Navigator.of(context).pop(),
                  child: const Text('Zaten hesabın var mı? Giriş yap'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
