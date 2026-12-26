import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_card.dart';

// Oturum ekranlarının ortak yerleşimi. Kaydırılabildiği için klavye açılınca
// taşmaz; geniş ekranda form 460 pikselden fazla büyümez.
class AuthPage extends StatelessWidget {
  const AuthPage({
    required this.title,
    required this.children,
    this.description,
    super.key,
  });

  final String title;
  final String? description;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canGoBack = Navigator.of(context).canPop();
    return Scaffold(
      appBar: canGoBack ? AppBar() : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: AppCard(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'CampusFlow',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: AppTheme.red,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        title,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: AppTheme.navy,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (description != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          description!,
                          style: const TextStyle(color: AppTheme.muted),
                        ),
                      ],
                      const SizedBox(height: 24),
                      ...children,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Formların altında görünen bilgi veya hata mesajı.
class FormMessage extends StatelessWidget {
  const FormMessage(this.message, {this.isError = true, super.key});

  final String? message;
  final bool isError;

  @override
  Widget build(BuildContext context) {
    final text = message;
    if (text == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      // liveRegion: ekran okuyucu yeni mesajı kendiliğinden okur.
      child: Semantics(
        liveRegion: true,
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isError ? AppTheme.red : AppTheme.navy,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
