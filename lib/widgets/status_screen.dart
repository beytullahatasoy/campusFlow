import 'dart:async';

import 'package:flutter/material.dart';

import 'app_button.dart';

// Yükleme ve hata durumları için tam ekran görünüm.
class StatusScreen extends StatelessWidget {
  const StatusScreen({
    this.message,
    this.loading = false,
    this.onRetry,
    this.onSignOut,
    super.key,
  });

  final String? message;
  final bool loading;
  final VoidCallback? onRetry;
  final VoidCallback? onSignOut;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (loading)
                    const Center(
                      child: CircularProgressIndicator(
                        semanticsLabel: 'Yükleniyor',
                      ),
                    ),
                  if (message != null) ...[
                    const SizedBox(height: 16),
                    Text(message!, textAlign: TextAlign.center),
                  ],
                  if (onRetry != null) ...[
                    const SizedBox(height: 20),
                    AppButton(label: 'Tekrar dene', onPressed: onRetry),
                  ],
                  if (onSignOut != null) ...[
                    const SizedBox(height: 8),
                    AppButton(
                      label: 'Çıkış yap',
                      onPressed: onSignOut,
                      outlined: true,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Yükleme uzarsa kullanıcıyı çıkışsız bırakmamak için seçenek gösterir.
class SlowLoadingScreen extends StatefulWidget {
  const SlowLoadingScreen({
    required this.onRetry,
    required this.onSignOut,
    super.key,
  });

  final VoidCallback onRetry;
  final VoidCallback onSignOut;

  @override
  State<SlowLoadingScreen> createState() => _SlowLoadingScreenState();
}

class _SlowLoadingScreenState extends State<SlowLoadingScreen> {
  late final Timer _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(
      const Duration(seconds: 10),
      () => setState(() => _slow = true),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StatusScreen(
      loading: true,
      message: _slow
          ? 'Profil bekleniyor. İnternet bağlantını kontrol et.'
          : null,
      onRetry: _slow ? widget.onRetry : null,
      onSignOut: _slow ? widget.onSignOut : null,
    );
  }
}
