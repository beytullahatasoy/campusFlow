# campusFlow
A Flutter-based campus event and student community management application.

## S0 kurulumu ve önizleme

Geliştirme ortamı Flutter 3.47.5 (stable) ve Dart 3.13.4 ile kontrol edildi.
Chrome ile çalıştırmak için:

```sh
flutter doctor
flutter pub get
flutter run -d chrome
```

Android için bir emülatör başlat veya bir cihaz bağla. Cihaz kimliğini
`flutter devices` ile bulup `flutter run -d <cihaz-kimliği>` komutunu kullan.

Önizlemede bir etkinlik kategorisi seç, etkinlik detayını aç ve örnek katılım
formunu dene. Etkinlikler örnek veridir, form yalnızca yerel doğrulama yapar.
Firebase entegrasyonu proje planındaki S1 aşamasında ele alınacaktır.

```sh
flutter analyze
flutter test
```

[Proje planı](docs/CampusFlow_Proje_Plani.md)
