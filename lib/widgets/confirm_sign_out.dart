import 'package:flutter/material.dart';

// Yanlışlıkla çıkışı önlemek için onay ister. true dönerse çıkış yapılır.
Future<bool> confirmSignOut(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Çıkış yapılsın mı?'),
      content: const Text(
        'Tekrar girmek için e-posta ve şifreni ya da Google hesabını '
        'kullanman gerekir.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Vazgeç'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Evet, çıkış yap'),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
