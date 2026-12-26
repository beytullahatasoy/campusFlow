import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../utils/error_messages.dart';
import '../../utils/validators.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/auth_page.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({
    required this.authService,
    this.initialEmail = '',
    super.key,
  });

  final AuthService authService;
  final String initialEmail;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.initialEmail);
  bool _busy = false;
  String? _message;
  bool _failed = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    var failed = false;
    // Mesaj, hesabın var olup olmadığını belli etmez.
    var message =
        'Bu adrese kayıtlı bir hesap varsa sıfırlama bağlantısı gönderildi. '
        'Gelen kutunu ve istenmeyen klasörünü kontrol et.';
    try {
      await widget.authService.sendPasswordReset(_email.text);
    } catch (error) {
      failed = true;
      message = errorMessage(error);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _failed = failed;
      _message = message;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      title: 'Şifreni sıfırla',
      description: 'E-posta adresine bir sıfırlama bağlantısı gönderelim.',
      children: [
        Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'E-posta',
                controller: _email,
                enabled: !_busy,
                keyboardType: TextInputType.emailAddress,
                textCapitalization: TextCapitalization.none,
                autofillHints: const [AutofillHints.email],
                validator: validateEmail,
                onSubmitted: (_) => _send(),
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Bağlantı gönder',
                loading: _busy,
                onPressed: _send,
              ),
              FormMessage(_message, isError: _failed),
            ],
          ),
        ),
      ],
    );
  }
}
