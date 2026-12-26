import 'package:flutter/material.dart';

import '../../widgets/status_screen.dart';

// Firebase hazır olana kadar bekler. Başlatma başarısız olursa uygulamanın
// içine girilmez; hata ve tekrar deneme düğmesi gösterilir.
class StartupScreen extends StatefulWidget {
  const StartupScreen({
    required this.initialize,
    required this.child,
    super.key,
  });

  final Future<void> Function() initialize;
  final Widget child;

  @override
  State<StartupScreen> createState() => _StartupScreenState();
}

class _StartupScreenState extends State<StartupScreen> {
  // Future build() içinde değil burada tutulur; yoksa her çizimde baştan
  // başlardı.
  late Future<void> _ready = _start();

  Future<void> _start() =>
      widget.initialize().timeout(const Duration(seconds: 20));

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _ready,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const StatusScreen(loading: true);
        }
        if (snapshot.hasError) {
          debugPrint('Firebase başlatılamadı: ${snapshot.error}');
          return StatusScreen(
            message:
                'Uygulama başlatılamadı. İnternet bağlantını kontrol edip '
                'tekrar dene.',
            onRetry: () => setState(() {
              _ready = _start();
            }),
          );
        }
        return widget.child;
      },
    );
  }
}
