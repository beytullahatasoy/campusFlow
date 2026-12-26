import 'package:flutter/material.dart';

import '../../services/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_card.dart';
import '../../widgets/student_page.dart';
import 'change_password_screen.dart';

// Hesap bilgileri ve giriş yöntemine göre değişen güvenlik seçenekleri.
class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({
    required this.authService,
    required this.user,
    required this.onSignOut,
    super.key,
  });

  final AuthService authService;
  final AuthUser user;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final methods = [
      if (user.hasPassword) 'E-posta ve şifre',
      if (user.usesGoogle) 'Google',
    ].join(' · ');

    return Scaffold(
      appBar: AppBar(title: const Text('Hesap ayarları')),
      body: StudentPage(
        maxWidth: 640,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.mail_outline),
                    title: const Text('E-posta'),
                    subtitle: Text(user.email),
                  ),
                  const Divider(height: 1, color: AppTheme.border),
                  ListTile(
                    leading: const Icon(Icons.login),
                    title: const Text('Giriş yöntemi'),
                    subtitle: Text(methods),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              child: user.hasPassword
                  ? ListTile(
                      leading: const Icon(Icons.lock_outline),
                      title: const Text('Şifreyi değiştir'),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push<void>(
                        MaterialPageRoute(
                          builder: (_) => ChangePasswordScreen(
                            authService: authService,
                            email: user.email,
                          ),
                        ),
                      ),
                    )
                  : const ListTile(
                      leading: Icon(Icons.lock_outline),
                      title: Text('Şifre'),
                      subtitle: Text(
                        'Google ile giriş yapıyorsun. Şifreni Google hesabından '
                        'yönetebilirsin.',
                      ),
                    ),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: onSignOut,
              style: OutlinedButton.styleFrom(foregroundColor: AppTheme.red),
              icon: const Icon(Icons.logout),
              label: const Text('Çıkış yap'),
            ),
          ],
        ),
      ),
    );
  }
}
