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
const _authEmulatorPort = int.fromEnvironment(
  'FIREBASE_AUTH_EMULATOR_PORT',
  defaultValue: 9099,
);
// Gerçek telefonda USB ile (adb reverse) çalışırken 127.0.0.1 verilir. Boş
// bırakılırsa Android emülatörü bilgisayara kendiliğinden bağlanır.
const _emulatorHost = String.fromEnvironment('FIREBASE_EMULATOR_HOST');
const _firestoreEmulatorPort = int.fromEnvironment(
  'FIREBASE_FIRESTORE_EMULATOR_PORT',
  defaultValue: 8080,
);

Future<void> initializeFirebase() async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  if (_useEmulator) {
    const custom = _emulatorHost != '';
    const host = custom ? _emulatorHost : 'localhost';
    await FirebaseAuth.instance.useAuthEmulator(
      host,
      _authEmulatorPort,
      automaticHostMapping: !custom,
    );
    FirebaseFirestore.instance.useFirestoreEmulator(
      host,
      _firestoreEmulatorPort,
      automaticHostMapping: !custom,
    );
  }
}

void main() {
  // Firebase gibi eklentiler runApp'ten önce Flutter bağlantısını ister.
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const CampusFlowApp(
      home: StartupScreen(
        initialize: initializeFirebase,
        child: AuthGate(useAuthEmulator: _useEmulator),
      ),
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
