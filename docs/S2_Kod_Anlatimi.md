# S2 — Topluluk ve üyelik yönetimi

S2, öğrenci topluluklarını Firestore’dan okur. Öğrenci bir topluluğa başvurup
başvurusunun durumunu takip eder. Topluluğa atanmış yönetici başvurulara karar
verir, üyeliği sonlandırır ve topluluğun iletişim bilgilerini günceller.
Etkinlikler S3’e kadar mevcut örnek veri kaynağından gelir.

## Veri akışı

1. `AuthGate` doğrulanmış oturumu ve tamamlanmış profili kontrol eder. Ardından
   `ClubService.watchAll()` akışını bir kez açar. Firestore’dan gelen
   topluluklar mevcut `StudentData` nesnesinde öğrenci ekranlarına aktarılır.
   Uygulama oturum değiştiğinde eski akışı ve açık ekranları kapatır.
2. Topluluk listesinde isim ve kategoriyle arama Flutter tarafında yapılır.
   `StudentShell` ilgili `Club` nesnesini `Navigator` ile detay ekranına aktarır.
   Açık detay ekranı o topluluğun belgesini dinlediği için düzenlemeler geri
   dönüldüğünde görünür.
3. `ClubMembershipCard` öğrencinin kendi üyeliklerini dinler ve seçili
   topluluk için başvuru düğmesini veya güncel durum etiketini gösterir.
4. `MyClubsScreen` yalnız `approved` kayıtların `clubId` değerlerini topluluk
   listesiyle eşleştirir. Yönetici onaylar veya üyeliği sonlandırırsa açık
   ekrandaki liste canlı güncellenir.
5. `ClubMembersScreen` seçili topluluğun kayıtlarını dinler. Bekleyen
   başvuruları ve onaylı üyeleri ayrı gösterir. `ClubEditScreen` açıklama ve
   iletişim alanlarını doğrular, güncellemeyi servis üzerinden gönderir.

## Firestore belgeleri

| Yol | Alanlar |
|---|---|
| `clubs/{clubId}` | `name`, `description`, `category`, `contact`, `adminUids`, isteğe bağlı `logoUrl` |
| `memberships/{clubId_uid}` | `clubId`, `userId`, `displayName`, `status`, `createdAt` |

Belge kimliği topluluk ve öğrenci UID’sinden türetilir. Çift tıklama veya iki
cihazdan başvuru aynı belgeye gider. Rules, var olan `pending` veya
`approved` kaydın yeniden oluşturulmasına izin vermez. İlk oluşturma tarihi
Firestore sunucu saatinden gelir. Yeniden başvuruda yalnız `status` değişir.
Başvuru adı kişinin profilinden doğrulanır ve anlık görüntü olarak saklanır.
E-posta, bölüm ve diğer profil bilgileri üyelik belgesine yazılmaz.

### İşlemler

| İşlem yapan | İzinli geçiş |
|---|---|
| Öğrenci, kendi adına | İlk başvuru → `pending` |
| Yetkili topluluk yöneticisi | `pending` → `approved` veya `rejected` |
| Yetkili topluluk yöneticisi | `approved` → `removed` |
| Öğrenci, kendi kaydında | `rejected` veya `removed` → `pending` |

## Security Rules

- Topluluklar doğrulanmış hesaplara okunur. Topluluk oluşturma ve
  `adminUids` atama işlemleri yetkili ekip üyesi tarafından Firebase Console
  üzerinden yapılır. Yönetici istemciden yalnız kendi topluluğunun geçerli
  `description` ve `contact` değerlerini değiştirebilir.
- Öğrenci üyelik sorgusunu kendi `userId` değeriyle sınırlar. Yönetici
  sorgusu seçili ve yetkili `clubId` ile sınırlıdır. Firestore kuralları bu
  sınırların dışındaki sorguları ve yazmaları reddeder. Menü görünürlüğü
  ekranda kolaylık sağlar, veritabanı yetkisini kurallar belirler.
- Üyelik silinmez. Kimlik, ilişkiler, başvuru adı ve ilk oluşturma tarihi
  değiştirilemez. Sonraki aşamalarda üyelere özel işlemlerin yetkisi
  güncel `approved` durumuna bağlanmalıdır.
- S1 profil kuralları korunur. Etkinlik, görev, katılım ve rapor
  koleksiyonlarına istemci erişimi bu aşamada kapalı kalır.

## Derste kullanılan kavramlar

| Kavram | S2’de kullanımı |
|---|---|
| Model ve OOP | `Club`, `Membership` ve `MembershipStatus` ile veriyi ve durumları tanımlama |
| `Stream` ve `StreamBuilder` | Firestore `snapshots()` akışını ekrana bağlama, bekleme/hata/boş durumlarını gösterme |
| `Future`, `async/await`, `try/catch/finally` | Başvuru ve yönetici kararında yazmayı bekleme, hatayı gösterme, işlem sonrası düğmeyi açma |
| `StatefulWidget`, `setState`, `dispose` | Form alanları, filtre, işlem durumu ve `TextEditingController` yaşam döngüsü |
| `Navigator.push/pop` ve callback | Liste, detay, yönetim ve düzenleme ekranları arasında model ve işlem aktarma |
| `Form` ve validator | Açıklama ve iletişim alanlarının boşluk ve uzunluk denetimi |

## Değişen dosyalar

| Dosya veya grup | Görev |
|---|---|
| `lib/models/membership.dart` | Üyelik durumu, belge kimliği ve model dönüşümü |
| `lib/services/club_service.dart`, `membership_service.dart` | Firestore sorgularını ve yazmaları ekranlardan ayrı tutar |
| `lib/screens/auth/auth_gate.dart`, `lib/main.dart` | Doğrulanmış oturuma topluluk akışını bağlar. Yerel test için varsayılan dışındaki emülatör portları seçilebilir. |
| `lib/screens/student/student_shell.dart`, `student_home_screen.dart`, `club_list_screen.dart`, `club_detail_screen.dart` | Canlı topluluklar, arama, detay ve yönetim geçişi |
| `lib/screens/student/club_membership_card.dart`, `my_clubs_screen.dart` | Başvuru, durum takibi ve canlı onaylı üyelik listesi |
| `lib/screens/student/student_profile_screen.dart` | Profildeki Topluluklarım bağlantısının güncel açıklaması |
| `lib/screens/manager/club_members_screen.dart`, `club_edit_screen.dart` | Bekleyen başvurular, kararlar, üyelik sonlandırma ve topluluk profili düzenleme |
| `lib/widgets/club_load_state.dart`, `app_text_field.dart` | Mevcut temayla bekleme/hata sunumu ve çok satırlı açıklama alanı |
| `firestore.rules`, `firestore_tests/rules.test.js` | İzinler ve iki topluluklu kural testleri |
| `test/clubs_memberships_test.dart`, `test/fakes.dart`, S1 widget testleri | S2 ekran akışları ve S1 regresyon kontrolleri |

## Yerel demo ve test

1. README’deki Auth ve Firestore emülatörlerini başlat. Emulator UI’da
   doğrulanmış bir öğrenci ve iki yönetici hesabı oluştur.
2. Firestore Emulator UI’da `clubs/yazilim` ve `clubs/fotograf` belgelerini
   yukarıdaki alanlarla ekle. Her belgeye farklı bir yönetici UID’si ata.
   Örnek etkinliklerde kullanılan topluluk kimlikleri `yazilim`, `fotograf`
   ve `spor`. Bu kimlikler korunursa mevcut örnek etkinlikler doğru
   toplulukla eşleşir.
3. Uygulamayı `--dart-define=USE_FIREBASE_EMULATOR=true` ile başlat. Bir
   öğrenci başvursun, ilgili yönetici cevaplasın. Öğrencinin detay durumu
   ve onay sonrası **Topluluklarım** listesi yenileme gerektirmeden değişir.
4. `flutter analyze` ve `flutter test` komutlarını proje kökünde çalıştır.
   Ayrı bir test terminalinde `firestore_tests` dizininden `npm test` çalıştır.
   Kural testi emülatörü aynı portta çalışıyorsa demo oturumunu kapat veya
   test için ayrı portlar kullan.

Varsayılan Auth ve Firestore emülatör portları `9099` ve `8080`.
Bağımsız doğrulama oturumunda aynı portları paylaşmamak için uygulamaya
`FIREBASE_AUTH_EMULATOR_PORT` ve `FIREBASE_FIRESTORE_EMULATOR_PORT` değerleri
`--dart-define` ile verilebilir. Android emülatörü, yerel bilgisayarın
servislerine `10.0.2.2` üzerinden ulaşır.
