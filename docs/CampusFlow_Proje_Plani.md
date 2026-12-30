# CampusFlow — Proje Planı ve Yazılım Gereksinimleri

**Sürüm:** 1.3

**Ders:** İleri Mobil Programlama — Kütahya Dumlupınar Üniversitesi  
**Durum:** S0–S6 uygulandı. S7 (gerçek cihaz ve Google girişi) ile S8 (canlı demo ve sunum) sürüyor; sonuçlar [raporda](Teslim.md)

## 1. Amaç ve kapsam

CampusFlow, DPÜ öğrencilerinin kampüs topluluklarını ve etkinlikleri keşfetmesini, üyelik ve etkinlik katılımlarını yönetmesini; topluluk yöneticilerinin üye, etkinlik, organizasyon ve faaliyet raporlarını tek uygulama üzerinden takip etmesini sağlayan bir Flutter uygulamasıdır. Bir etkinliği planlamadan yayına, kayıt ve yoklamadan rapora kadar izlenebilir bir süreç sunar.

### Kesinleşen kararlar

- İlk sürüm yalnızca DPÜ odaklıdır. Gerçek üniversite bilgi sistemi, EBYS veya SKS sistemleriyle entegrasyon yapılmaz.
- Misafirler herkese açık içerikleri gezebilir. Doğrulanmış öğrenciler kendi verilerini yönetir. Onaylı üyeler atandıkları görevlerin durumunu değiştirebilir. Topluluk ve sistem yöneticilerinin ayrı panelleri vardır. Topluluk başkanlığı başvurusunu uygulamadaki sistem yöneticisi onaylar; ilk sistem yöneticisi Firebase Console üzerinden `admins/{uid}` belgesiyle tanımlanır. Öğrencinin kendi başvurusunu onaylama yetkisi yoktur. Üye olmayan öğrenciler etkinliklere katılabilir ve toplulukları takip edebilir. Bildirimler yalnız uygulama içindedir.
- Yoklama yönetici tarafından manuel olarak alınır. QR kod ve akademik takvim API entegrasyonu kapsam dışıdır. Açık havadaki etkinliklerin detayında Open-Meteo REST API'sinden günlük hava tahmini gösterilir.
- Flutter/Dart, Firebase Authentication, Cloud Firestore ve Security Rules kullanılır. Derste işlenen setState, callback, Navigator, Future, async/await ve StreamBuilder tercih edilir.
- Kapsam işlevsel olarak zengin tutulur; açıklanması gereksiz yere zor mimariler, ayrı backend, mesajlaşma ve push bildirim altyapısı ilk sürüm kapsamında değildir.
- Uygulama akademik prototiptir; önceden tanımlanan örnek topluluklar ve test hesaplarıyla gösterilir. Resmî topluluk kabulü veya SKS etkinlik onayı sağladığı iddia edilmez.

## 2. Kullanıcı rolleri ve yetkiler

| İşlem | Öğrenci | Topluluk yöneticisi |
|---|---|---|
| Profil, topluluk/etkinlik keşfi, favoriler, takvim | Kendi hesabı | Kendi hesabı |
| Üyelik başvurusu ve etkinliğe kayıt | Kendi adına | Kendi adına |
| Topluluk profilini düzenleme | Hayır | Yetkili olduğu topluluk |
| Üyelik kabul/ret ve üye çıkarma | Hayır | Yetkili olduğu topluluk |
| Etkinlik, hazırlık görevi, yayın ve iptal yönetimi | Hayır | Yetkili olduğu topluluk |
| Atanan görevi görüntüleme ve durum bildirimi | Onaylı üyeyse kendi görevi | Kendi topluluğunun görevleri |
| Katılımcı listesi ve manuel yoklama | Kendi katılım durumu | Kendi etkinliğinin katılımcıları |
| Faaliyet raporu ve istatistikler | Hayır | Kendi topluluğu |

Yönetici, normal öğrenci özelliklerini de kullanabilir. Yetki genel bir kullanıcı rolüyle değil, ilgili topluluğun güvenilir yönetici UID listesiyle belirlenir. Uygulamada adminUids listesini yalnız sistem yöneticisi değiştirebilir. Bu rol tek başına topluluk görevlerini okuma yetkisi vermez.

## 3. Fonksiyonel gereksinimler

### FR-01 — Hesap ve profil

E-posta/şifre ile hesap oluşturma, kayıt sonrası e-posta doğrulama, giriş, çıkış, şifre sıfırlama, Google ile giriş (web ve Android kodu mevcut, gerçek hesapla doğrulama açık) ve profil düzenleme. Oturum denetimini AuthGate yapar; giriş yapmadan etkinlikler ve topluluklar gezilebilir, işlem yapmak için giriş gerekir. Doğrulanmamış e-posta ile korumalı verilere erişilemez. Profil alanları: ad soyad, bölüm, sınıf, ilgi alanları. Üniversite DPÜ olarak sabittir. Parolalar Firestore'a yazılmaz.

Kabul koşulu: kullanıcı geçerli bilgilerle kayıt olur, doğrulama sonrası ana ekrana geçer, profilini günceller ve yeniden giriş yaptığında verileri korunur. Hatalı alanlar açıklayıcı mesajla reddedilir.

Yerel Auth emülatörü doğrulama bağlantısını çalıştırıldığı terminale yazar. Gerçek gelen kutusu ve bağlantı testi, fiziksel Android telefonda emülatör parametresi kullanılmadan ortak Firebase test projesiyle yapılır. Ayrıntılar README’de yer alır.

### FR-02 — Topluluk keşfi ve üyelik

Öğrenci önceden tanımlanmış toplulukları listeler; isim/kategoriyle filtreler, profilini, faaliyet alanını ve yayımlanmış etkinliklerini görür. Üyelik başvurusu oluşturur ve durumunu (pending, approved, rejected, removed) takip eder; onaylı üyeler Topluluklarım ekranında görünür. Yönetici kendi topluluğunun açıklama ve iletişim bilgilerini düzenler, başvuruları onaylar/reddeder ve üyelikleri sonlandırır. Aynı kullanıcı ve topluluk için tek üyelik kaydı bulunur. Yönetici üyeliği removed olarak sonlandırır; öğrenci rejected veya removed durumundaki kendi kaydını yeniden pending olarak başvuruya açabilir.

Kabul koşulu: A öğrencisinin başvurusu yöneticinin ekranında görünür, onay sonrası öğrencinin Topluluklarım ekranı canlı güncellenir. Başka topluluğun yöneticisi başvuruyu değiştiremez. Üyeliği sonlandırılan kişinin yeni üye içi işlemlere erişimi kesilir.

### FR-03 — Etkinlik yaşam döngüsü ve CRUD

Yönetici; ad, açıklama, kategori, başlangıç/bitiş zamanı, online/fiziksel türü, mekân veya bağlantı, isteğe bağlı konuşmacı ve görsel bilgisi girerek taslak oluşturur. Taslakları düzenler, yayımlar veya siler. Yayımlanan etkinliği güncelleyebilir, iptal edebilir ve etkinlik bittikten sonra tamamlandı işaretleyebilir. Öğrenci taslakları göremez; yayımlanan, iptal edilen ve tamamlanan kayıtların uygun durum etiketleri vardır. İptal edilen etkinliğe yeni kayıt alınmaz.

Durum geçişi: draft → published → completed; published → cancelled. Tamamlanmış/iptal edilmiş etkinlik arşiv olarak kalır. Silme işlemi yalnız taslaklar için sunulur; bağlı hazırlık görevleri varsa yönetici önce siler. Kayıt/rapor bulunan etkinlikler fiziksel olarak silinmez. Görsel bağlantısı verilen etkinliğin görseli kart ve detayda gösterilir; bağlantı yoksa veya görsel yüklenemezse kategori fotoğrafı kullanılır. Açık hava bilgisi detayda yer alır.

Kabul koşulu: yönetici bir taslak oluşturur, günceller, yayımlar ve ikinci kullanıcıda canlı görünür; ayrı bir boş taslağı siler. Yetkisiz yazma ve geçersiz tarih reddedilir.

### FR-04 — Kampüs keşfi ve favoriler

Öğrenci ana sayfada yaklaşan yayımlanmış etkinlikleri ve toplulukları görür. İsim, kategori ve tarih filtresi, etkinlik detay ekranı, favorilere ekleme/çıkarma ve Favorilerim listesi bulunur. Liste filtresi kaynağı silmez. Geçmiş etkinlikler ve iptal bilgisi ayrı durumlarla gösterilir.

Kabul koşulu: öğrenci teknoloji kategorisini seçtiğinde yalnız eşleşen etkinlikler görünür; favorisi hesabından çıkıp tekrar girdiğinde korunur. Boş filtre sonucu anlaşılır mesaj verir.

### FR-05 — Organizasyon görevleri

Yönetici etkinlik hazırlık görevlerini oluşturur, düzenler ve siler. Görev alanları: başlık, açıklama, son tarih, durum, isteğe bağlı onaylı üye UID'si. Atanan üye görevini görür ve sadece kendi görevinin durumunu değiştirir. Yönetici hazırlık ilerlemesini tamamlanan/toplam görevlerden hesaplar. Örnek: afiş, konuşmacı, mekân ve duyuru hazırlığı. Liste sıfır görevde yüzde sıfır gösterir. Tamamlanan veya iptal edilen etkinliğin görevleri salt okunurdur; ekleme, düzenleme, durum değişikliği ve silme arayüzde kapalıdır, kurallarda reddedilir.

Kabul koşulu: dört görevden ikisi tamamlanırsa ilerleme %50 olur; bir görevi tekrar tamamlamak sayıyı artırmaz. Üye başka kişinin görevini düzenleyemez. Onaylı üyeliği olmayan kişiye görev ataması kabul edilmez; üyeliği sonlandırılan kişinin görev erişimi kesilir.

### FR-06 — Kayıt ve manuel yoklama

Öğrenci yayımlanmış ve henüz başlamamış etkinliğe kayıt olur, başlangıç öncesi kaydını iptal edebilir. Kendi katılımları profilinde listelenir. Her etkinlik/öğrenci için tek kayıt tutulur. Yönetici yalnız kendi etkinliğinin katılımcılarını görür; etkinlik başlangıcından tamamlanmasına kadar manuel yoklama (katıldı/katılmadı) işaretler. Tamamlanmış etkinlikte yoklama salt okunurdur. İlk sürümde kontenjan/ödeme/biletleme yoktur.

Kabul koşulu: çift tıklama iki kayıt oluşturmaz, yönetici kayıt listesini canlı görür, öğrenci kendi yoklama sonucunu görür fakat değiştiremez. İptal edilmiş veya başlamış etkinliğe yeni kayıt alınmaz.

### FR-07 — Takvim

Aylık/haftalık tarih seçimi ve seçili güne ait Firestore etkinlikleri gösterilir. Öğrenci kayıtlı etkinliklerini, yönetici topluluğunun planlarını filtreleyebilir. Tarihler Türkiye saatine göre sunulur. Flutter'ın tarih seçici ve liste bileşenleri yeterlidir. Harici akademik takvim API entegrasyonu isteğe bağlı ayrı bir iş olarak değerlendirilir.

### FR-08 — Faaliyet raporu ve yönetim paneli

Tamamlanan etkinlik için yönetici amaç, yapılan çalışma, elde edilen çıktılar ve değerlendirme alanlarını içeren tek rapor oluşturur; düzenleyebilir. Yönetim panelinde onaylı üye, toplam/yayımlanmış/tamamlanmış etkinlik, kayıt ve gerçekleşen katılım, görev ilerleme sayıları mevcut kayıtlardan hesaplanır. Katılım yüzdesi, tamamlanan etkinliklerde "katıldı" işaretli kayıtların o etkinliklerdeki bütün kayıtlara oranıdır; gelecek, süren ve iptal edilen etkinlikler hesaba girmez. Sıfıra bölme önlenir. Raporlama üniversiteye otomatik gönderim değildir; topluluğun kendi kayıt ve hazırlık aracıdır.

Kabul koşulu: etkinlik tamamlanınca rapor formu erişilebilir olur; bir rapor oluşturulup düzenlenebilir, ilerleme ve katılım sayıları gerçek kayıtlarla tutarlıdır.

### FR-09 — Başkanlık, takip ve bildirimler

Kayıt tercihleri başvuru oluşturur. Sistem yöneticisi danışman bilgisini dışarıda doğrular. Onay veya yetki kaldırma sırasında başvuru ve topluluk birlikte yazılır. Ret gerekçesi zorunludur. Retten sonra tekrar başvurulabilir. Takip üyelikten bağımsızdır. Uygulama içi bildirimler canlı veriden türetilir, okuma zamanı kullanıcıya özeldir.

## 4. Ekran ve navigasyon planı

| Ekran | İçerik / geçiş |
|---|---|
| Giriş / Kayıt / Doğrulama | Uygulama ana sayfayla açılır; misafir Giriş sekmesinden girer, AuthGate oturuma göre ekranı seçer |
| Ana sayfa | Kampüs etkinlikleri, kategoriler, arama, yaklaşanlar |
| Topluluklar | Liste → topluluk detayı → üyelik başvurusu |
| Etkinlikler | Liste → etkinlik detayı → kayıt/favori |
| Takvim | Tarih seçimi → etkinlik listesi/detayı |
| Profil | Profil düzenle, Topluluklarım, Katılımlarım, Favorilerim, görevlerim, çıkış |
| Yönetim paneli | Yetkili topluluk seçimi ve özet sayılar |
| Üye yönetimi | Bekleyen başvurular, üyeler, durum değişimi |
| Etkinliklerim | Taslak/yayında/geçmiş liste → form veya detay |
| Etkinlik detay yönetimi | Hazırlık görevleri, kayıt listesi, manuel yoklama |
| Görev formu | Oluştur/düzenle; Navigator sonucu veya callback |
| Faaliyet raporu | Tamamlanan etkinliğe rapor gir/düzenle |

Öğrenci gezinmesi: Ana sayfa, Topluluklar, Etkinlikler, Takvim ve Profil. Yönetim görünümü: Dashboard, Üyeler ve Etkinlikler; organizasyon ve rapor ekranları etkinlik detayından açılır. Aynı kart ve form bileşenleri iki görünümde yeniden kullanılır. Yönetim menüsü yalnız UID'si yetkili topluluğa atanmış kullanıcıya gösterilir; asıl yetki kontrolü Security Rules tarafından yapılır.

## 5. Firestore veri modeli ve iş kuralları

Dart’ta `UserProfile`, `Club`, `Membership` ve `CampusEvent` modelleri mevcut. Favoriler, EventTask, Registration ve EventReport Firestore verileriyle çalışır. Gerekli `fromMap` ve `toMap` dönüşümleri kullanılır. Servisler Firestore `Timestamp` ve Dart `DateTime` arasında dönüşüm yapar. Belge kimlikleri referans olarak kullanılır. Parolalar ve servis hesabı anahtarları veri modeline dahil edilmez.

| Koleksiyon / belge yolu | Önemli alanlar |
|---|---|
| users/{uid} | displayName, email, university, department, year, interests, createdAt, updatedAt |
| clubs/{clubId} | name, description, category, contact, adminUids, logoUrl |
| memberships/{clubId_uid} | clubId, userId, displayName, status, createdAt |
| events/{eventId} | clubId, title, description, category, startsAt, endsAt, type, venue (mekân veya online bağlantı), outdoor (mevcut modelde isteğe bağlı etkinlik niteliği), speaker, imageUrl, status, createdAt, publishedAt, updatedAt, draftTaskCount, lastTaskId |
| tasks/{taskId} | eventId, clubId, title, description, assignedTo (nullable), assignedAt, dueAt, status |
| registrations/{eventId_uid} | eventId, clubId, userId, displayName, attendance, createdAt |
| users/{uid}/favorites/{eventId} | eventId, savedAt |
| reports/{eventId} | eventId, clubId, purpose, activities, outcomes, evaluation, updatedAt |
| admins/{uid} | yalnız Console'dan eklenir |
| clubRequests/{uid} | başvuru bilgileri, danışman, status, rejectReason, createdAt, decidedAt |
| users/{uid}/follows/{clubId} | clubId, followedAt |
| users/{uid}/meta/notifications | seenAt |

Bildirim zamanları için events `publishedAt`/`updatedAt`, memberships `updatedAt`, tasks `assignedAt` alanlarını da taşır.

Taslak silme için doğrulanmış görev sayısı sıfır olmalıdır. Ayrıntılar [S4](S4_Kod_Anlatimi.md) belgesindedir.

Tekil üyelik ve etkinlik kayıtları deterministik belge kimlikleriyle tutulur. clubId/eventId ve kullanıcı UID'si oluşturulduktan sonra değiştirilemez; referanslar üst kayıtlarla eşleşmelidir. İlişkili kayıtlardaki displayName, yalnız ilgili yöneticinin işini görecek isim bilgisidir; özel profil bilgisi ve e-posta paylaşılmaz. İsim anlık görüntüsünün güncellenmesi ayrı bir geliştirme konusu olabilir. Kayıt iptali başlangıç öncesinde kendi kaydını siler. Manuel yoklama değeri kayıt oluşturulurken unmarked, yönetici tarafından present/absent olur.

Mevcut kullanıcı belgesinde `email` Auth token’ındaki adresle eşleşir, `university` DPÜ olarak sabittir. `createdAt` oluşturma zamanı, `updatedAt` son profil güncellemesidir. Profil yalnız belge sahibine açıktır. Tablodaki bütün koleksiyonlar uygulamada Firestore’a bağlıdır. `lib/data/sample_clubs.dart` ve `sample_events.dart` yalnız testlerde kullanılır.

Filtreler Firestore sorgularında izin koşullarıyla uyumlu kurulur; örneğin üyelik ve kayıt sorguları öğrenci için userId, yönetici için yetkili clubId veya eventId ile sınırlandırılır. Gerekli bileşik indeksler gerçek sorgular üzerinden oluşturulur. Üye ve katılım sayıları gibi türetilmiş değerler ilk sürümde kayıt listesinden hesaplanır. İlişkili dokümanlar silindiğinde otomatik silinme varsayılmaz; boş taslak dışındaki etkinlikler iptal/arşiv durumunda saklanır. Taslakta bağlı görev varsa önce silinir.

## 6. Güvenlik ve hata yönetimi

- Firebase AuthGate e-posta doğrulama ve oturum durumunu kontrol eder. Korumalı Firestore yollarında request.auth ve doğrulanmış e-posta kontrol edilir.
- users belgesi yalnız sahibine okunur/yazılır; profil alanları dışındaki yetki alanları istemciden değiştirilemez. adminUids uygulamada sistem yöneticisi tarafından güncellenir; topluluk yöneticisi kendi listesini değiştiremez.
- Topluluklar herkesçe okunur. Taslak etkinlikleri yalnız ilgili yönetici okur; yayımlanmış/iptal/tamamlanmış etkinlikler giriş yapmadan da okunur. Yazma işlemleri doğrulanmış kullanıcı ister.
- Etkinlik oluşturma, güncelleme, yayınlama, iptal ve silme yalnız ilgili topluluk yöneticisine açıktır. Security Rules, alan tiplerini ve izinli durum geçişlerini doğrular. Tarih sırası ve gerekli alanlar formda ve mümkün olan kurallarda denetlenir.
- Üyelik ve katılım oluşturulurken userId oturum UID'siyle eşleşir; kullanıcı kendi başvurusunun onay durumunu veya kendi yoklama sonucunu değiştiremez. Yönetici yalnız yetkili topluluktaki kayıtların ilgili durum alanlarını değiştirebilir. Üyelik durum geçişleri ve öğrencinin yeniden başvuru istisnası kurallarla doğrulanır.
- Görev ataması geçerli onaylı üyeyi referans alır. Yönetici yetkili topluluğun görevlerini yönetir; atanan ve üyeliği hâlâ onaylı kullanıcı sadece status alanını değiştirebilir. Başka görevlerin listesi yetkisiz kişiye açılmaz.
- Favoriler yalnız ilgili UID'ye aittir. Rapor yalnız tamamlanmış, yetkili etkinlik için oluşturulur/düzenlenir.
- Güvenlik, arayüzde menü gizlemekle sağlanmış sayılmaz. İki kullanıcı ve en az iki farklı toplulukla izin/red senaryoları test edilir. Test amacıyla herkese açık yazma kuralı kullanılmaz.
- UI form doğrulaması: boş zorunlu alan, uygun e-posta, uzunluk sınırı, geçersiz tarih aralığı, online bağlantı veya fiziksel mekân gerekliliği. FormKey ve TextFormField validator kullanılır.
- Asenkron isteklerde loading, empty, error ve success durumu gösterilir. try/catch/finally, mounted ve controller dispose kullanılır. Ardışık işlem tıklamaları engellenir; hassas bilgiler loglanmaz. Firestore, internet yokken yazmayı sıraya alıp sonradan tamamlayabilir. Bu yüzden yavaş yazma iptal edilmiş sayılmaz: 10 saniye sonra kullanıcı bilgilendirilir, form düğmeleri gerçek sonuç gelene kadar kilitli kalır.

## 7. Teknik mimari ve ders uyumu

| Katman | Yaklaşım |
|---|---|
| Arayüz | Flutter Material, Scaffold, Card, ListView, form bileşenleri ve uyarlanabilir yerleşim |
| Yerel ekran durumu | StatefulWidget, setState, initState, dispose |
| Widget iletişimi | Constructor ile veri aktarımı, VoidCallback/ValueChanged, Navigator.push/pop ve sonuç |
| Canlı veri | Firestore snapshots ve StreamBuilder |
| Veri ve iş mantığı | models ve services; küçük, açıklanabilir fonksiyonlar |
| Auth / Firestore | firebase_core, firebase_auth, cloud_firestore; Google için gerekli paket/ayar (uyum kontrolü) |

Proje `lib/models/`, `lib/screens/`, `lib/widgets/`, `lib/services/` ve `lib/utils/` dizinlerini kullanır. Proje kökünde `test/`, `firestore.rules`, `pubspec.yaml`, `README.md` ve `docs/` bulunur. Mevcut `AuthService`, `ProfileService`, `ClubService` ve `MembershipService` korunur. Etkinlik, favori, görev, katılım, rapor, başvuru ve takip servisleri de aynı yapıdadır. Ekranlar Firestore işlemleri için servis metotlarını çağırır.

Platform hedefi Android ve Chrome ile test edilebilen ortak Flutter projesidir. iOS yapılandırması ekip imkanına göre eklenir. Flutter ve paket sürümleri ekipte kurulum sırasında doğrulanır; uyumlu pubspec.lock paylaşılır. Firebase özel anahtarları, service account JSON ve kullanıcı parolaları Git'e eklenmez; ekip aynı test Firebase projesine yetkili biçimde bağlanır. Normal Firebase istemci yapılandırması, erişim yetkisi yerine geçmez.

## 8. Geliştirme sırası ve ekip çalışması

| Aşama | Teslim edilecek çalışan çıktı |
|---|---|
| S0 | Repo, Flutter iskeleti, README, ortak tema ve örnek ekranlar |
| S1 | AuthGate, kayıt/giriş, doğrulama, profil, güvenli erişim temeli |
| S2 | Önceden tanımlanmış topluluklar, UID atama, liste ve üyelik |
| S3 | Etkinlik CRUD, durumlar, filtre, detay ve favori |
| S4 | Görev CRUD, atama, callback, ilerleme |
| S5 | Öğrenci kaydı/iptali, yönetici katılımcı listesi, manuel yoklama |
| S6 | Canlı etkinlik takvimi, faaliyet raporu, dinamik istatistikler |
| S7 | Cihaz bazında Google giriş doğrulaması ve platform kontrolleri |
| S8 | Rules testleri, hata senaryoları, canlı demo ve 3–5 slaytlık sunum |

S3, S2’deki topluluk ve yönetici yetkisine dayanır. S4, S3 etkinliklerini ve S2’deki onaylı üyeleri kullanır. S5, S3’ün etkinlik durumlarına ve tarihlerine dayanır. S6, etkinlik, üyelik, görev ve katılım verilerini birlikte kullanır.

GitHub’da `main` çalışan sürümü taşır. Etkinlik, görev, yoklama ve raporlama ayrı dallarda geliştirilir. Birleştirmeden önce Pull Request üzerinden ekip incelemesi yapılır, `flutter analyze` ve ilgili testler çalıştırılır. Her üye modülünde verinin nerede saklandığını, durumun nasıl güncellendiğini ve yetki kontrolünü ekibe açıklar.

## 9. Test ve canlı demo planı

| Test | Beklenen sonuç |
|---|---|
| T01 Kayıt, doğrulama, giriş, çıkış | Geçerli hesap girer; doğrulanmamış hesap korumalı veriye erişemez |
| T02 Hatalı form ve tarih | Açıklayıcı hata; kayıt oluşmaz |
| T03 Üyelik | Başvuru, yönetici onayı ve öğrencide canlı durum |
| T04 Etkinlik CRUD | Taslak oluştur/güncelle/sil ve yayımlanan kaydı ikinci hesapta gör |
| T05 Yetkisiz erişim | Öğrenci veya başka kulüp yöneticisi korumalı veriyi yazamaz/okuyamaz |
| T06 Görev ve ilerleme | 2/4 görev %50; tekrar tıklama ve yetkisiz görev değişimi engellenir |
| T07 Kayıt ve yoklama | Tekil kayıt, kayıt iptali, yönetici işaretleme; öğrenci yoklamayı değiştiremez |
| T08 Favori ve kalıcılık | Filtre doğru; favori ve profil yeniden açılışta korunur |
| T09 Takvim ve rapor | Tarihe göre liste; tamamlanan etkinlikte rapor ve doğru sayılar |
| T10 Doğrulama ortamları | Yerelde terminal bağlantısı, fiziksel telefonda canlı test projesinden gelen gerçek e-posta, oturum ve yeniden gönderim hata senaryoları |
| T11 UI | Dar ekran, uzun metin, boş liste ve bekleme durumlarında taşma/çökme yok |
| T12 Kod kalitesi | flutter analyze; uygun model, validator, widget ve Rules testleri |

Demo: yönetici A etkinlik taslağı oluşturur, hazırlık görevlerini ekler ve etkinliği yayımlar. Öğrenci B etkinliği keşfeder, kayıt olur ve favoriler. Yönetici A katılımcıyı görür, uygun demo tarihinde manuel yoklama alır, etkinliği tamamlar ve rapor yazar. Üçüncü hesapla başka topluluğun verilerini değiştirme girişimi reddedilir. Boş taslak silme, iptal ve bağlantı hatası senaryoları da gösterilir. Demo için geçmiş ve gelecek tarihli örnek etkinlikler hazırlanır, saat kontrolleri çalışır durumda kalır.

## 10. Değerlendirme kriteri izlenebilirliği

| Hocanın kriteri | Puan | Proje kanıtı |
|---|---:|---|
| Proje fikri, özgünlük ve işlevsellik | 5 | Uçtan uca topluluk organizasyonu |
| Kullanıcı arayüzü ve deneyimi | 5 | Tutarlı, okunabilir, uyarlanabilir ekranlar |
| Modüler kod yapısı | 10 | OOP modelleri, ekranlar, servisler, ortak widgetlar |
| State ve ekran iletişimi | 10 | setState, callback, Navigator sonucu, StreamBuilder |
| Veri girişi ve form doğrulama | 5 | Kayıt, etkinlik, görev ve rapor formları |
| Kimlik doğrulama ve yetkilendirme | 10 | AuthGate, e-posta doğrulama ve topluluğa özel yetki |
| Kalıcı veri ve CRUD | 10 | Firestore kayıtları; etkinlik/görev oluştur/oku/güncelle/sil |
| Veri güvenliği ve hata yönetimi | 10 | Security Rules izin/red testleri, async hata yönetimi |
| Proje tanıtım sunumu | 5 | Amaç, özellikler, teknolojiler, ekranlar (3–5 slayt) |
| Koda hâkimiyet | 30 | Her üye kodu açıklar; üç soru, her biri 10 puan |
| Normal toplam | 100 | Çalışan özellikler ve canlı değerlendirme |
| REST API entegrasyonu | +10 | Open-Meteo hava tahmini: `WeatherService`, `Weather.fromJson`, `FutureBuilder` |

Kaynak: Dersin “Proje Değerlendirme Kriterleri” belgesi ve 1–9. hafta sunum/laboratuvarları. Canlı çalışmayan özellik açıklanabilirse kriter puanının yarısı, açıklanamazsa sıfır verilir; kod sorgusunda AI araçları kullanılamaz. Puanlar hedef olup garanti değildir.

## 11. Codex çalışma talimatları

Bu doküman uygulama için kapsam referansıdır. Bir kerede bütün uygulamayı üretme. Her aşamada önce mevcut dosyaları oku ve yapılacak değişikliği, değişecek dosyaları, kullanılacak ders kavramını, testleri ve varsa yeni bağımlılığı yaz. Kullanıcı onayından sonra yalnız ilgili aşamayı geliştir. Mevcut çalışan özellikleri koru. Yeni paket, kapsam veya mimari değişikliği önerdiğinde gerekliliğini ve alternatifini belirt.

Her adım sonunda: değişen dosyaları ve önemli fonksiyonların ne yaptığını açıkla; çalıştırılan komutları, test sonuçlarını ve kalan sorunları bildir. Başarısız testi gizleme. Firestore Rules'u gevşetme, gerçek parola/özel anahtar ekleme, kullanıcı onayı olmadan push/merge yapma. İlk görev S0: repo içeriğini ve flutter doctor durumunu incele, uygulama iskeleti ve ortak dizin yapısı için minimal plan sun; onay alınana kadar kod düzenleme.

Koda hâkimiyet hazırlığı: her modül için “hangi veri nerede tutulur?”, “State nasıl güncellenir?”, “yetki nerede kontrol edilir?”, “async işlem başarısızsa ne olur?” ve “ekranlar arası veri nasıl aktarılır?” sorularını her ekip üyesinin cevaplayabilmesi gerekir.

### Teslim ve savunma

[Dosya eşleştirmeleri, demo senaryosu, savunma soruları ve platform sonuçları](Teslim.md).

## 12. Başvurulacak kaynaklar ve sonraki aşama

- Ders materyalleri: Sunumlar.zip (1–9. hafta) ve Proje Değerlendirme Kriterleri.docx.
- DPÜ SKS Etkinlik Başvuru sayfası: https://sks.dpu.edu.tr/tr/index/sayfa/13196/etkinlik-basvuru (organizasyon ve raporlama ihtiyacına referans; resmî entegrasyon yok).
