# campusFlow
A Flutter-based campus event and student community management application.

## Kurulum

Flutter 3.47.5 (stable) ve Dart 3.13.4 ile kontrol edildi.

```sh
flutter pub get
```

```sh
flutter run -d chrome
```

Android için bir emülatör başlat veya cihaz bağla, kimliğini `flutter devices` ile bulup `flutter run -d <cihaz-kimliği>` komutunu kullan.

Uygulama `campusflow-71202` Firebase projesine bağlanır. Hesap ve profil gerçektir; etkinlik ve topluluklar henüz örnek veridir.

### Güvenlik kuralları

`firestore.rules` dosyası projeye yüklenmeden profil ekranı çalışmayabilir. Yetkili ekip üyesi bir kez şunu çalıştırır:

```sh
firebase deploy --only firestore:rules
```

### Google ile giriş (Android)

Her geliştiricinin bilgisayarındaki debug anahtarının SHA-1 ve SHA-256 değeri Firebase Console'da Android uygulamasına eklenmelidir.

## Emülatör ile deneme

Gerçek projeye dokunmadan denemek için (Java 21 ve Node.js gerekir):

```sh
cd firestore_tests && npm install
```

```sh
npx firebase emulators:start --config ../firebase.json --project campusflow-71202
```

Başka bir terminalde, proje kökünde:

```sh
flutter run -d chrome --dart-define=USE_FIREBASE_EMULATOR=true
```

Emülatör e-posta göndermez; doğrulama bağlantısı emülatör terminalinde yazar.

## Testler

```sh
flutter analyze
```

```sh
flutter test
```

Güvenlik kuralı testleri:

```sh
cd firestore_tests && npm test
```

[Proje planı](docs/CampusFlow_Proje_Plani.md) · [S1 kod anlatımı](docs/S1_Kod_Anlatimi.md)
