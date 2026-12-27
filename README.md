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

Android Studio'da Flutter proje kökünü aç. Device Manager'dan bir emülatör
başlat ve `lib/main.dart` dosyasını Flutter yapılandırmasıyla çalıştır. Terminalde
`flutter devices` ile cihaz kimliğini bulup `flutter run -d <cihaz-kimliği>`
komutunu da kullanabilirsin.

Uygulama `campusflow-71202` Firebase projesine bağlanır. Hesap ve profil gerçektir; etkinlik ve topluluklar henüz örnek veridir.

### Güvenlik kuralları

`firestore.rules` dosyası projeye yüklenmeden profil ekranı çalışmayabilir. Yetkili ekip üyesi bir kez şunu çalıştırır:

```sh
firebase deploy --only firestore:rules --project campusflow-71202
```

### Google ile giriş (Android)

Her geliştiricinin bilgisayarındaki debug anahtarının SHA-1 ve SHA-256 değeri Firebase Console'da Android uygulamasına eklenmelidir.

## Emülatör ile deneme

Yerel Auth ve Firestore emülatörleriyle denemek için Node.js ve Java 21 gerekir.
Windows PowerShell'de Java komutu bulunamazsa Android Studio'nun JDK'sını
kullanabilirsin. Gerekirse yolu kurulum dizinine göre değiştir.

```powershell
$env:JAVA_HOME = 'C:\Program Files\Android\Android Studio\jbr'
$env:Path = "$env:JAVA_HOME\bin;$env:Path"
```

```sh
cd firestore_tests
npm ci
```

```sh
npx firebase emulators:start --config ../firebase.json --project campusflow-71202 --only auth,firestore
```

Başka bir terminalde, proje kökünde:

```sh
flutter run -d chrome --dart-define=USE_FIREBASE_EMULATOR=true
```

Android Studio'da Device Manager'dan Android emülatörünü seç. Flutter
yapılandırmasının **Additional run args** alanına
`--dart-define=USE_FIREBASE_EMULATOR=true` ekleyip çalıştır. Android Studio
terminalinden çalıştırıyorsan aynı parametreyi `flutter run -d <cihaz-kimliği>`
komutunun sonuna ekle.

Yerel Firebase arayüzü [127.0.0.1:4000](http://127.0.0.1:4000/) adresindedir.
Emülatör doğrulama e-postası yerine bağlantıyı emülatör terminaline yazar.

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
