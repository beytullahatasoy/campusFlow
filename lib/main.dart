import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'firebase_options.dart';
import 'screens/auth/auth_gate.dart';
import 'screens/auth/startup_screen.dart';
import 'theme/app_theme.dart';

// --dart-define=USE_FIREBASE_EMULATOR=true verilirse gerçek proje yerine
// bilgisayarda çalışan Firebase Emulator kullanılır.
const _useEmulator = bool.fromEnvironment('USE_FIREBASE_EMULATOR');

Future<void> initializeFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (_useEmulator) {
    await FirebaseAuth.instance.useAuthEmulator('localhost', 9099);
    FirebaseFirestore.instance.useFirestoreEmulator('localhost', 8080);
  }
}

void main() {
  // Firebase gibi eklentiler runApp'ten önce Flutter bağlantısını ister.
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const CampusFlowApp(
      home: StartupScreen(initialize: initializeFirebase, child: AuthGate()),
    ),
  );
}

class CampusFlowApp extends StatelessWidget {
  const CampusFlowApp({required this.home, super.key});

  final Widget home;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CampusFlow',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: home,
    );
  }
}
