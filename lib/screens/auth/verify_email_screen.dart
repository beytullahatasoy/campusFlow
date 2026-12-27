import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../utils/error_messages.dart';
import '../../widgets/app_button.dart';
import '../../widgets/auth_page.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({
    required this.authService,
    required this.uid,
    required this.email,
    required this.useAuthEmulator,
    required this.onVerified,
    required this.onSignOut,
    super.key,
  });

  final AuthService authService;
  final String uid;
  final String email;
  final bool useAuthEmulator;
  final VoidCallback onVerified;
  final VoidCallback onSignOut;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  static const _waitSeconds = 60;

  Timer? _timer;
  int _secondsLeft = 0;
  bool _sending = false;
  bool _checking = false;
  String? _message;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    // Yeni kayıtta ilk bağlantı burada gönderilir.
    if (widget.authService.sendVerificationOnNextScreen) {
      widget.authService.sendVerificationOnNextScreen = false;
      _send();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _send() async {
    if (_sending || _checking || _secondsLeft > 0) return;
    setState(() {
      _sending = true;
      _message = null;
    });
    try {
      await widget.authService.sendEmailVerification(widget.uid);
      if (!mounted) return;
      _startWaiting();
      _show(
        widget.useAuthEmulator
            ? 'Bağlantı hazır. Firebase emülatörü terminalini kontrol et.'
            : 'Doğrulama e-postası istendi. Gelen kutunu kontrol et.',
        failed: false,
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      if (error.code == 'too-many-requests') _startWaiting();
      _show(errorMessage(error));
    } catch (error) {
      if (mounted) _show(errorMessage(error));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  // Art arda e-posta gönderilmesini engelleyen geri sayım.
  void _startWaiting() {
    _timer?.cancel();
    setState(() => _secondsLeft = _waitSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _secondsLeft--);
      if (_secondsLeft == 0) timer.cancel();
    });
  }

  Future<void> _check() async {
    if (_checking || _sending) return;
    setState(() {
      _checking = true;
      _message = null;
    });
    try {
      final verified = await widget.authService.checkEmailVerified(widget.uid);
      if (!mounted) return;
      if (verified) {
        widget.onVerified();
        return;
      }
      _show('E-posta adresin henüz doğrulanmamış.');
    } catch (error) {
      if (mounted) _show(errorMessage(error));
    } finally {
      if (mounted) setState(() => _checking = false);
    }
  }

  void _show(String message, {bool failed = true}) {
    setState(() {
      _message = message;
      _failed = failed;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AuthPage(
      title: 'E-postanı doğrula',
      description: widget.useAuthEmulator
          ? 'Yerel Firebase emülatörü e-posta göndermez. ${widget.email} için '
                'emülatör terminalindeki doğrulama bağlantısını bilgisayarın '
                'tarayıcısında aç, sonra buraya dön.'
          : '${widget.email} adresine gelen doğrulama bağlantısına tıkla, sonra '
                'buraya dön. İstenmeyen klasörünü de kontrol et.',
      children: [
        AppButton(
          label: 'E-postamı doğruladım',
          loading: _checking,
          onPressed: _sending || _checking ? null : _check,
        ),
        const SizedBox(height: 8),
        AppButton(
          label: _secondsLeft > 0
              ? 'Tekrar gönder ($_secondsLeft sn)'
              : 'Bağlantıyı tekrar gönder',
          outlined: true,
          loading: _sending,
          onPressed: _sending || _checking || _secondsLeft > 0 ? null : _send,
        ),
        FormMessage(_message, isError: _failed),
        const SizedBox(height: 8),
        TextButton(onPressed: widget.onSignOut, child: const Text('Çıkış yap')),
      ],
    );
  }
}
