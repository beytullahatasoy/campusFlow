import 'package:flutter/material.dart';

import 'app_button.dart';

// Misafir, hesap isteyen bir işleme dokununca açılan alt pencere.
// Dönüş: true → kayıt ol, false → giriş yap, null → vazgeçti.
Future<bool?> showSignInPrompt(BuildContext context) =>
    showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Bunun için giriş yapmalısın',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              const Text(
                'Etkinliklere kayıt olmak, favorilere eklemek ve toplulukları '
                'takip etmek için hesabını kullan.',
              ),
              const SizedBox(height: 20),
              AppButton(
                label: 'Giriş yap',
                onPressed: () => Navigator.of(context).pop(false),
              ),
              const SizedBox(height: 8),
              AppButton(
                label: 'Kayıt ol',
                outlined: true,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
