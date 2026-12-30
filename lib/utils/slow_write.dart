import 'dart:async';

import 'package:flutter/material.dart';

const slowWriteNotice = Duration(seconds: 10);
const slowWriteMessage =
    'Bağlantı yavaş. İşlem hâlâ bekliyor; tekrar gönderme. Bağlantı gelince '
    'sonucu kontrol et.';

// Firestore internet yokken hata vermez: yazmayı sıraya alır ve bağlantı
// gelince gönderir. timeout() yazmayı iptal etmediği için burada kullanılmaz;
// yoksa düğme açılır ve aynı işlem ikinci kez gönderilebilir. Bunun yerine
// süre dolunca kullanıcı bilgilendirilir ve gerçek sonuç beklenir.
Future<void> waitForWrite(BuildContext context, Future<void> write) async {
  final messenger = ScaffoldMessenger.of(context);
  final timer = Timer(slowWriteNotice, () {
    if (!messenger.mounted) return;
    messenger.showSnackBar(
      const SnackBar(
        content: Text(slowWriteMessage),
        duration: Duration(seconds: 8),
      ),
    );
  });
  try {
    await write;
  } finally {
    timer.cancel();
  }
}
