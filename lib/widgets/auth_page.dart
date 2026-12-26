import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'app_card.dart';
import 'brand_mark.dart';

// Oturum ve form ekranlarının ortak yerleşimi. Kaydırılabildiği için klavye
// açılınca taşmaz; geniş ekranda form 440 pikselden fazla büyümez.
class AuthPage extends StatelessWidget {
  const AuthPage({
    required this.title,
    required this.children,
    this.description,
    this.showBrand = true,
    super.key,
  });

  final String title;
  final String? description;
  final List<Widget> children;

  // Uygulama içinden açılan formlarda (profil, şifre) logo gösterilmez.
  final bool showBrand;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canGoBack = Navigator.of(context).canPop();
    return Scaffold(
      appBar: canGoBack ? AppBar() : null,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showBrand) ...[
                    const _Brand(),
                    const SizedBox(height: 20),
                  ],
                  AppCard(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: AppTheme.navy,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          if (description != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              description!,
                              style: const TextStyle(color: AppTheme.muted),
                            ),
                          ],
                          const SizedBox(height: 20),
                          ...children,
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const BrandMark(size: 60),
        const SizedBox(height: 10),
        Text(
          'CampusFlow',
          style: Theme.of(context).textTheme.headlineSmall
              ?.copyWith(color: AppTheme.navy, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 2),
        const Text(
          'Kampüs etkinlikleri ve toplulukları tek yerde.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.muted),
        ),
      ],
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
    final color = isError ? AppTheme.red : AppTheme.green;
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      // liveRegion: ekran okuyucu yeni mesajı kendiliğinden okur.
      child: Semantics(
        liveRegion: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isError ? AppTheme.redTint : AppTheme.greenTint,
            borderRadius: BorderRadius.circular(AppTheme.controlRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  isError ? Icons.error_outline : Icons.check_circle_outline,
                  size: 20,
                  color: color,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(color: color, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
