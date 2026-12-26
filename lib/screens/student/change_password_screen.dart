import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../utils/error_messages.dart';
import '../../utils/validators.dart';
import '../../widgets/app_button.dart';
import '../../widgets/auth_page.dart';
import '../../widgets/password_field.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({
    required this.authService,
    required this.email,
    super.key,
  });

  final AuthService authService;
  final String email;

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _new = TextEditingController();
  final _repeat = TextEditingController();
  bool _busy = false;
  String? _message;
  bool _failed = true;

  @override
  void dispose() {
    _current.dispose();
    _new.dispose();
    _repeat.dispose();
    super.dispose();
  }

  Future<void> _change() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    await _run(() async {
      await widget.authService.changePassword(
        currentPassword: _current.text,
        newPassword: _new.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Şifren güncellendi.')));
      Navigator.of(context).pop();
    });
  }

  // Mevcut şifresini hatırlamayanlar için e-posta ile sıfırlama.
  Future<void> _sendReset() async {
    if (_busy) return;
    await _run(() async {
      await widget.authService.sendPasswordReset(widget.email);
      if (!mounted) return;
      setState(() {
        _failed = false;
        _message = '${widget.email} adresine sıfırlama bağlantısı gönderildi.';
      });
    });
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      await action();
    } catch (error) {
      if (mounted) {
        setState(() {
          _failed = true;
          // Burada yanlış olabilecek tek bilgi mevcut şifredir.
          final message = errorMessage(error);
          _message = message == 'E-posta veya şifre hatalı.'
              ? 'Mevcut şifren hatalı.'
              : message;
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      title: 'Şifreyi değiştir',
      showBrand: false,
      children: [
        Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteractionIfError,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PasswordField(
                label: 'Mevcut şifre',
                controller: _current,
                enabled: !_busy,
                textInputAction: TextInputAction.next,
                validator: validatePassword,
              ),
              const SizedBox(height: 14),
              PasswordField(
                label: 'Yeni şifre',
                helperText: 'En az 8 karakter',
                controller: _new,
                enabled: !_busy,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                validator: validateNewPassword,
              ),
              const SizedBox(height: 14),
              PasswordField(
                label: 'Yeni şifre tekrarı',
                controller: _repeat,
                enabled: !_busy,
                autofillHints: const [AutofillHints.newPassword],
                validator: (value) => validatePasswordRepeat(value, _new.text),
                onSubmitted: (_) => _change(),
              ),
              const SizedBox(height: 18),
              AppButton(
                label: 'Şifreyi güncelle',
                loading: _busy,
                onPressed: _change,
              ),
              FormMessage(_message, isError: _failed),
              const SizedBox(height: 4),
              TextButton(
                onPressed: _busy ? null : _sendReset,
                child: const Text('Mevcut şifremi hatırlamıyorum'),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
