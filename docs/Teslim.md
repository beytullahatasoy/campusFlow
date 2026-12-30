# CampusFlow teslim ve savunma notları

30 Aralık 2026 · temel sürüm `main 6a54d11` ve üzerindeki eksik giderme değişiklikleri

## Doğrulama

| Kontrol | Sonuç ve sınır |
|---|---|
| Flutter | `flutter analyze --no-pub` temiz. `flutter test --no-pub` 79/79. Widget testlerinde sahte servisler kullanılıyor. |
| Security Rules | Standart `npm test` ile 33/33. Atlanan test yok. 8080 üzerinde başka emülatör açıkken `npm test` başlamaz; o durumda aşağıdaki komut kullanılır. |
| Auth | Yerel REST üzerinden yeni test hesabı, doğrulama kodunun uygulanması, parola ile tekrar giriş ve doğrulanmış e-posta kontrolü geçti. Gerçek posta teslimi denenmedi. |
| Chrome | Debug uygulamasında [boş ana sayfa](chrome-misafir.jpg), [takvim](chrome-takvim.jpg), [hesap](chrome-hesap.jpg) ve kayıt formuna geçiş görüldü. Tüm rolleri kapsayan gerçek arayüz turu tamamlanmadı. `flutter test --platform chrome` ilk dosyada, ayrı guest_test.dart çalıştırması da test başlangıcında sonuç vermedi. İkisi de durduruldu. |
| Web derlemesi | `flutter build web` başarılı. |
| Android | `flutter build apk --debug` ve `--release` başarılı. Gerçek cihazda çalıştırma, geri tuşu ve Google hesap seçimi doğrulanmadı. |
| Google | auth_service.dart web'de popup, Android'de GoogleSignIn ve Firebase kimlik bilgisi kullanıyor. Android JSON dosyasında tip 1 ve 3 istemciler var. Sahte sağlayıcıyla başarı ve iptal test edildi. Gerçek OAuth oturumu açılmadı. |

Yalnız izole test verisiyle çalışın. Test paketi demo projesinin emülatör verisini temizler. Firestore emülatörü zaten 8080 üzerinde çalışıyorsa ikinci örnek açmadan PowerShell'de çalıştırın.

```powershell
Set-Location firestore_tests
$env:FIRESTORE_EMULATOR_HOST = '127.0.0.1:8080'
node --test rules.test.js
```

### Akışlar ve kanıtlar

- `test/auth_flow_test.dart` geçersiz giriş, yanlış parola, doğrulama bekleme, profil kaydı, düzenleme, yanıt gelmemesi ve tekrar denemeyi sınar. Fiziksel bağlantı kesilip yeniden açılmadı.
- `test/slow_connection_test.dart` geciken kaydın düğmeyi kilitli tuttuğunu ve tek kayıt oluşturduğunu, başarısız görev formunun aynı kimlikle yeniden denendiğini ve uzayan yüklemede tekrar deneme sunulduğunu sınar.
- `test/event_image_test.dart` etkinlik görselini, hata durumunda kategori fotoğrafını ve açık hava bilgisini sınar.
- `test/guest_test.dart` korumalı işlemde giriş istemini ve girişten sonra aynı etkinliğe dönüşü sınar. Misafire topluluklar ve taslak dışı etkinlikler açık. Profil, üyelik, görev ve yazma erişimi kapalı.
- `firestore_tests/rules.test.js` içinde öğrenci kendi profilini yönetir. Başkasının profilini okuyamaz, üyeliğini onaylayamaz, admins belgesi yazamaz. Başka topluluğun yöneticisi işlem yapamaz. Başkanlık kararları ve yetki kaldırma sistem yöneticisiyle sınanır.
- Birleşik test öğrenci başvurusu, yönetici onayı, taslak düzenleme, görev atama, inProgress ve done, yayım, favori, takip, kayıt, kayıt iptali, yeniden kayıt ve etkinlik iptalini aynı veri üzerinde yürütür. İptal edilen etkinliğin kaydı korunur.
- Ayrı kurallar testlerinde başlangıç öncesi yoklama reddedilir. Başlamış ve published etkinlikte yönetici present veya absent işaretler. Tamamlanan etkinliği yalnız ilgili yönetici raporlar. Tamamlanan veya iptal edilen etkinliğin görevlerini yönetici de atanan üye de değiştiremez veya silemez. `test/reports_test.dart`, `test/task_flow_test.dart` ve `test/admin_notifications_test.dart` hesaplama ve ekran davranışlarını tamamlar.
- Topluluk belgesinin tamamı herkese açık olduğundan adminUids de okunabilir. Bu listeye gizli bilgi eklemeyin. Listeyi görmek yetki kazandırmaz.

## Değişen dosyalar

Son eksik giderme turu:

- `lib/widgets/event_artwork.dart`, `event_card.dart` ve `event_detail_screen.dart` etkinlik görselini ve açık hava bilgisini gösterir. Web'de görselin yüklenebilmesi için görsel sunucusunun CORS izni vermesi gerekir; izin yoksa kategori fotoğrafı görünür.
- `lib/utils/slow_write.dart` geciken yazmayı kullanıcıya bildirir ve gerçek sonucu bekler. `lib/widgets/club_load_state.dart` uzayan yüklemede açıklama ve tekrar deneme sunar.
- `lib/models/club_stats.dart` katılım yüzdesini yalnız tamamlanan etkinliklerden hesaplar.
- `firestore.rules`, `event_tasks_screen.dart` ve `my_tasks_screen.dart` kapanan etkinliğin görevlerini kilitler. `task_service.dart` yeni görevi form açılırken belirlenen kimlikle yazar.

Önceki tur:

- `lib/services/event_service.dart` yeni taslağın sayacını başlatır. `lib/services/task_service.dart` görev ekleme ve silme işlemini transaction içinde yapar.
- `firestore.rules` sayaç ile görev ilişkisinin tutarlılığını denetler. `firestore_tests/rules.test.js` sahte sayaç, aynı pakette birden çok görev, taslakla görevin birlikte silinmesi, eski veri ve birleşik akış kontrollerini içerir.
- `README.md`, `docs/CampusFlow_Proje_Plani.md` ve `docs/S4_Kod_Anlatimi.md` güncellendi. Bu rapor ve yukarıdaki üç Chrome görüntüsü eklendi. Görüntüler son turdan öncesine aittir.

## Canlı Firebase

**30 Aralık 2026'da yalnız Firestore kuralları yayımlandı.** Yayından önce canlıda etkinlik ve taslak yoktu, sayaç uyumsuzluğu çıkmadı. Yayından sonra canlı kuralların depodakiyle aynı olduğu, misafirin toplulukları ve yayımlanan etkinlikleri okuyabildiği, taslağa ve özel koleksiyonlara erişemediği doğrulandı. Öğrenci ve yönetici erişimi canlıda henüz denenmedi.

- Demo verisi eklendi: 5 topluluk, 16 etkinlik, 2 görev, 2 örnek üyelik ve 5 örnek katılım. Ayrıntı ve sunum saatleri [Demo_Veri_Plani.md](Demo_Veri_Plani.md) içindedir.
- HSD DPÜ topluluğuna bir yönetici atandı. Release APK'yı imzalayan anahtarın SHA-1 değeri Firebase'e eklendi. Android'de Google girişi gerçek cihazda henüz denenmedi.
- Yalnız Google ile açılan hesaplara şifre sıfırlama e-postası ulaşmadı; bu hesaplar Google ile girmelidir.

Sonraki kural değişikliklerinde aşağıdaki geçiş adımları izlenir ve yayın için açık onay gerekir.

1. `firebase.json`, `lib/firebase_options.dart`, Android paket adı ve `android/app/google-services.json` değerlerinin hedef proje `campusflow-71202` ile eşleştiğini doğrulayın. Canlı derlemede emülatör bayrağını kaldırın.
2. Authentication bölümünde e-posta/parola ve Google sağlayıcılarını, destek adresini, yetkili web alanlarını, doğrulama bağlantısını ve parola sıfırlama şablonunu kontrol edin. Android debug ve teslim anahtarlarının SHA-1/SHA-256 değerlerini karşılaştırın. Gerekiyorsa JSON'u yenileyip yeniden derleyin.
3. Yazmaları durdurun, eski kuralları ve veriyi yedekleyin. Her taslak için tasks içinde eventId eşleşmelerini sayın. clubId uyuşmazlığı ya da karşılığı olmayan görev varsa ayrıca inceleyin. Güvenilir yönetim erişimiyle yalnız doğrulanmış toplamı tamsayı olarak draftTaskCount alanına yazın. Otomatik sıfır atamayın. lastTaskId ilk görev işleminde yazılır. Sayıları tekrar karşılaştırın.
4. Sayaçsız taslak silinemez ve taslaktaki görev sayısı değiştirilemez. Yeni istemci ve kuralları birlikte devreye alın. Eski istemciyle yeni taslak oluşturma reddedilir. Geri dönüşte yazmaları durdurup sayaçları yeniden denetleyin.
5. Onay sonrası yalnız incelenen Firestore kurallarını yayımlayın. Test hesaplarıyla liste sorgularını çalıştırın, gerekli indeksleri hata bağlantılarından kontrol edin. İlk sistem yöneticisini doğrulanmış UID ile admins koleksiyonunda Console üzerinden tanımlayın. Profil alanından rol vermeyin.
6. İki cihazda gerçek e-posta, Google giriş/iptal/çıkış, görev ekleme ve silme, başka topluluğa erişim reddi ve ağ kesintisi sonrası tekrar denemeyi doğrulayın. Transaction çevrimdışıyken tamamlanamaz.

## Ders ölçütleri

Puanlar proje planındaki rubrikten alınmıştır. Bağımsız değerlendirme belgesiyle karşılaştırılmadı. Bunlar kazanılmış puan değildir. Dosya yolları lib altındadır.

| Ölçüt | Puan | Gösterilecek kanıt |
|---|---:|---|
| Fikir ve işlevsellik | 5 | DPÜ topluluk etkinliğinin başvurudan rapora ilerlemesi |
| Arayüz ve deneyim | 5 | Flutter Material, screens/student/student_shell.dart ve event_calendar_screen.dart, boş ekran örnekleri |
| Modüler yapı | 10 | Dart ve OOP için models/event_task.dart içinde EventTask ve TaskProgress, services/task_service.dart içinde veri erişimi |
| State ve iletişim | 10 | student_shell.dart içinde setState ve VoidCallback, screens/auth/auth_gate.dart içinde Navigator ve StreamBuilder, profile_form_screen.dart içinde onChoices |
| Form doğrulama | 5 | screens/auth/register_screen.dart, screens/manager/event_form_screen.dart ve task_form_screen.dart |
| Kimlik ve yetki | 10 | main.dart Firebase başlangıcı, services/auth_service.dart async/await, AuthGate ve firestore.rules |
| Kalıcılık ve CRUD | 10 | services/event_service.dart içinde create, watchEvent, update, delete. services/task_service.dart içinde transaction |
| Güvenlik ve hata yönetimi | 10 | firestore_tests/rules.test.js izin ve ret örnekleri, test/auth_flow_test.dart tekrar deneme |
| Sunum | 5 | Beş slayt hazırlandı: kapak, amaç, özellikler ve roller, teknolojiler ve yapı, ekranlar. Dosya depoda değildir. |
| Koda hâkimiyet | 30 | Her üye aşağıdaki sorulardan üçünü kod üzerinde açıklamalı |
| REST ek puanı | +10 | services/weather_service.dart içinde `http.get`, models/weather.dart içinde `fromJson`, event_detail_screen.dart içinde `FutureBuilder`, test/weather_test.dart |

## Kod savunması

**Görev sorgusu boşsa neden doğrudan silmiyoruz?** Sorgu ile silme arasında başka biri görev ekleyebilir. Firestore kuralı koleksiyonu sayamaz. TaskService görev ve sayacı birlikte yazar. Kural ilgili görev belgesinin önceki ve sonraki varlığını, etkinlik kimliğini ve sayaç farkını kontrol eder.

**Bir işlemde iki görev tek artışla eklenebilir mi?** Her görev kendi kimliğinin lastTaskId ile eşleşmesini gerektirir. İkinci kimlik eşleşmez ve işlem bütünüyle reddedilir.

**Menüyü gizlemek yeterli mi?** İstemci doğrudan yazmayı deneyebilir. Kural doğrulanmış UID'yi ilgili topluluğun adminUids listesiyle karşılaştırır. Sistem yöneticisi yetkisi ayrı admins belgesinden gelir.

**setState ile StreamBuilder nerede ayrılıyor?** Sekme seçimi yerel state ile değişir. Profil belgesinden yeni snapshot geldiğinde StreamBuilder ilgili ekranı yeniden kurar. Callback çocuk ekrandaki seçimi üst bileşene taşır.

**Çift kayıt nasıl engellenir?** Belge kimliği eventId ve UID'den oluşur. İkinci yazma aynı belgeyi hedefler. Öğrencinin yoklama güncelleme hakkı yoktur.

**İnternet yavaşken neden `timeout()` ile hata vermiyoruz?** `timeout()` yalnız beklemeyi bırakır, yazmayı iptal etmez. Firestore yazmayı sıraya alıp sonra gönderir. Hata deyip düğmeyi açsaydık kullanıcı aynı işlemi ikinci kez gönderebilirdi. `waitForWrite` 10 saniye sonra bilgi verir, düğme gerçek sonuca kadar kilitli kalır.

**Görev kaydında yanıt kaybolursa ikinci görev oluşur mu?** Hayır. Kimlik form açılırken belirlenir, yeniden deneme aynı belgeye yazar. `lastTaskId` aynıysa sayaç da ikinci kez artmaz.

**Hava tahmini nasıl geliyor?** `WeatherService` Open-Meteo adresine GET isteği atar. Yanıt 200 değilse hata fırlatır, 200 ise `jsonDecode` ile çözülüp `Weather.fromJson` ile nesneye çevrilir. `FutureBuilder` sonucu gösterir. Hata olursa yalnız bu satır gizlenir. İstek yalnız açık havadaki, yayında olan ve iki hafta içinde başlayacak etkinlikte atılır. Firestore verisi REST ile değil Firebase paketiyle okunur.

**İlerleme ve bildirimler nerede saklanır?** TaskProgress done sayısını toplama böler, görev yoksa sıfır verir. ClubStats mevcut kayıtlardan hesaplanır. NotificationCenter akışları birleştirir, models/app_notification.dart bildirimleri üretir. Okunma zamanı meta/notifications belgesindedir.

**Sunucu yanıt vermezse profil neden yeniden açılmaz?** Bekleyen okuma profilin bulunmadığını kanıtlamaz. Hata ve tekrar deneme yolu mevcut belgenin yanlışlıkla ezilmesini önler.

## Uçtan uca demo senaryosu

Bu bölüm prova planıdır. Üç ayrı oturum ve emülatörde gelecek, başlamış ve bitmiş etkinlikler hazırlayın. Saat kontrollerini değiştirmeyin.

1. Misafir olarak takvimden bir etkinlik açın. Favoriyi deneyin, kayıt olun, emülatör bağlantısıyla e-postayı doğrulayın ve profili tamamlayın. Aynı etkinliğe dönüşü gösterin.
2. Başkan adayı başvursun. Sistem yöneticisi danışman bilgisini kontrol edip onaylasın. Öğrenci topluluğu takip etsin ve üyelik istesin. Başkan onaylasın.
3. Başkan taslak açıp yerini düzenlesin. Üyeye görev atasın. Silmenin engellendiğini gösterin. Üye görevi başlatıp bitirsin. Başkan ilerlemeyi kontrol edip etkinliği yayımlasın.
4. Öğrenci etkinliği favorilesin, kaydolup iptal etsin ve tekrar kaydolsun. İkinci etkinliği başkan iptal etsin. Takvim, bildirim ve okunma durumunu gösterin.
5. Başlamış örnekte yoklama alın. Süresi bitmiş örneği tamamlayıp raporu kaydedin. Paneldeki üye, katılım ve görev sayılarını kaynak kayıtlarla karşılaştırın.
6. Ayrı bir taslakta son görevi kaldırıp taslağı silin. Başka topluluğun yöneticisiyle erişim reddini kural testinde gösterin. Çıkıştan sonra özel ekranların kapandığını kontrol edin.
