# campusFlow
A Flutter-based campus event and student community management application.

S1–S6 kod anlatımları ilgili aşamanın durumunu gösterir. Güncel davranış ve test sınırları için [proje planına](docs/CampusFlow_Proje_Plani.md) ve [teslim raporuna](docs/Teslim.md) bakın.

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

Uygulama `campusflow-71202` Firebase projesine bağlanır. Hesaplar Firebase
Authentication üzerinden çalışır. Profiller, topluluklar, üyelikler, etkinlikler
ve favoriler Firestore üzerinden okunur. Yerelde denemek için emülatöre topluluk
ve yönetici UID’leri ekle. Adımlar
[S2 kod anlatımında](docs/S2_Kod_Anlatimi.md) yer alır.

### Güvenlik kuralları

Canlı kurallar yalnız açık onayla yayımlanır. Önce [eski taslakların sayaçlarını doğrula](docs/Teslim.md#canlı-firebase). Eski istemciler yeni taslak yazma sözleşmesiyle uyumsuzdur.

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
Bağlantıyı bilgisayardaki tarayıcıda açıp uygulamaya dön ve **E-postamı doğruladım**
düğmesine bas.

### Fiziksel Android telefonda gerçek doğrulama e-postasını test etme

1. Telefonda USB hata ayıklamayı aç, cihazı bağla ve `flutter devices` ile
   cihaz kimliğini doğrula.
2. Android Studio’da Flutter çalıştırma yapılandırmasından
   `--dart-define=USE_FIREBASE_EMULATOR=true` parametresini kaldır. Uygulamayı
   durdurup yeniden başlat. Terminal alternatifi `flutter run -d <cihaz-kimliği>`.
3. Önceki yerel test oturumu açıksa çıkış yap. Erişebildiğin bir test adresiyle
   kayıt ol veya canlı projede hesabın zaten varsa giriş yapıp
   **Bağlantıyı tekrar gönder** seçeneğini kullan.
4. Gelen kutusunu ve istenmeyen klasörünü kontrol et. Mesajdaki bağlantıyı aç,
   ardından uygulamaya dönüp **E-postamı doğruladım** düğmesine bas. Profil
   formunun veya mevcut öğrenci ekranının açıldığını doğrula.
5. Posta ulaşmazsa ekrandaki mesajı kaydet. Yetkili bir ekip üyesi
   `campusflow-71202` projesinde **Authentication → Users** altında hesabı ve
   **Templates** altında e-posta doğrulama şablonunu kontrol edebilir.

### Fiziksel Android telefonu yerel emülatöre bağlama

Telefon USB ile bağlıyken bilgisayardaki emülatör portlarını telefona yönlendir:

```sh
adb reverse tcp:9099 tcp:9099
adb reverse tcp:8080 tcp:8080
flutter run -d <cihaz-kimliği> --dart-define=USE_FIREBASE_EMULATOR=true --dart-define=FIREBASE_EMULATOR_HOST=127.0.0.1
```

`adb`, Android SDK'nın `platform-tools` klasöründedir. Kablo çıkarılıp
takılınca `adb reverse` komutlarını yeniden çalıştır. Bu yol yalnız debug
derlemesinde çalışır. Android emülatöründe `FIREBASE_EMULATOR_HOST` gerekmez.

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

[Proje planı](docs/CampusFlow_Proje_Plani.md) · [S1](docs/S1_Kod_Anlatimi.md) · [S2](docs/S2_Kod_Anlatimi.md) · [S3](docs/S3_Kod_Anlatimi.md) · [S4](docs/S4_Kod_Anlatimi.md) · [S5](docs/S5_Kod_Anlatimi.md) · [S6](docs/S6_Kod_Anlatimi.md) · [Başvuru, takip, bildirim](docs/Basvuru_Takip_Bildirim_Anlatimi.md) · [Misafir gezinme](docs/Misafir_Gezinme_Anlatimi.md)
