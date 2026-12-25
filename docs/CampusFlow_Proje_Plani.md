# CampusFlow — Proje Planı ve Yazılım Gereksinimleri

**Sürüm:** 1.0 | **Tarih:** 23 Aralık 2026  
**Ders:** İleri Mobil Programlama — Kütahya Dumlupınar Üniversitesi  
**Durum:** Onaylanan kapsam; geliştirme öncesi teknik temel

## 1. Amaç ve kapsam

CampusFlow, DPÜ öğrencilerinin kampüs topluluklarını ve etkinlikleri keşfetmesini, üyelik ve etkinlik katılımlarını yönetmesini; topluluk yöneticilerinin üye, etkinlik, organizasyon ve faaliyet raporlarını tek uygulama üzerinden takip etmesini sağlayan bir Flutter uygulamasıdır. Bir etkinliği planlamadan yayına, kayıt ve yoklamadan rapora kadar izlenebilir bir süreç sunar.

### Kesinleşen kararlar

- İlk sürüm yalnızca DPÜ odaklıdır. Gerçek üniversite bilgi sistemi, EBYS veya SKS sistemleriyle entegrasyon yapılmaz.
- Öğrenci ve topluluk yöneticisi olmak üzere iki kullanım görünümü vardır. Topluluklar ve yönetici UID atamaları, yetkili ekip tarafından Firebase Console üzerinden önceden tanımlanır. Kullanıcı kendisine yönetici yetkisi veremez.
- Yoklama yönetici tarafından manuel olarak alınır. QR kod, temel sürüm tamamlandıktan sonra zaman kalırsa geliştirilir.
- Flutter/Dart, Firebase Authentication, Cloud Firestore, Security Rules ve REST API kullanılır. Derste işlenen setState, callback, Navigator, Future, async/await ve StreamBuilder tercih edilir.
- Kapsam işlevsel olarak zengin tutulur; açıklanması gereksiz yere zor mimariler, ayrı backend, mesajlaşma ve bildirim altyapısı ilk sürüm kapsamında değildir.
- Uygulama akademik prototiptir; önceden tanımlanan örnek topluluklar ve test hesaplarıyla gösterilir. Resmî topluluk kabulü veya SKS etkinlik onayı sağladığı iddia edilmez.

## 2. Kullanıcı rolleri ve yetkiler

| İşlem | Öğrenci | Topluluk yöneticisi |
|---|---|---|
| Profil, topluluk/etkinlik keşfi, favoriler, takvim | Kendi hesabı | Kendi hesabı |
| Üyelik başvurusu ve etkinliğe kayıt | Kendi adına | Kendi adına |
| Topluluk profilini düzenleme | Hayır | Yetkili olduğu topluluk |
| Üyelik kabul/ret ve üye çıkarma | Hayır | Yetkili olduğu topluluk |
| Etkinlik, hazırlık görevi, yayın ve iptal yönetimi | Hayır | Yetkili olduğu topluluk |
| Atanan görevi görüntüleme ve durum bildirimi | Kendi görevi | Kendi topluluğunun görevleri |
| Katılımcı listesi ve manuel yoklama | Kendi katılım durumu | Kendi etkinliğinin katılımcıları |
| Faaliyet raporu ve istatistikler | Hayır | Kendi topluluğu |

Yönetici, normal öğrenci özelliklerini de kullanabilir. Yetki genel bir kullanıcı rolüyle değil, ilgili topluluğun güvenilir yönetici UID listesiyle belirlenir. Yönetici listesini yalnız güvenilir Firebase yöneticisi değiştirebilir.

## 3. Fonksiyonel gereksinimler

### FR-01 — Hesap ve profil

E-posta/şifre ile hesap oluşturma, kayıt sonrası e-posta doğrulama, giriş, çıkış, şifre sıfırlama, Google ile giriş (temel akış çalıştıktan sonra doğrulanacak) ve profil düzenleme. Oturum denetimini AuthGate yapar; doğrulanmamış e-posta ile korumalı verilere erişilemez. Profil alanları: ad soyad, bölüm, sınıf, ilgi alanları. Üniversite DPÜ olarak sabittir. Parolalar Firestore'a yazılmaz.

Kabul koşulu: kullanıcı geçerli bilgilerle kayıt olur, doğrulama sonrası ana ekrana geçer, profilini günceller ve yeniden giriş yaptığında verileri korunur. Hatalı alanlar açıklayıcı mesajla reddedilir.

### FR-02 — Topluluk keşfi ve üyelik

Öğrenci önceden tanımlanmış toplulukları listeler; isim/kategoriyle filtreler, profilini, faaliyet alanını ve yayımlanmış etkinliklerini görür. Üyelik başvurusu oluşturur ve durumunu (pending, approved, rejected, removed) takip eder; onaylı üyeler Topluluklarım ekranında görünür. Yönetici kendi topluluğunun açıklama ve iletişim bilgilerini düzenler, başvuruları onaylar/reddeder ve üyelikleri sonlandırır. Aynı kullanıcı ve topluluk için tek üyelik kaydı bulunur. Yönetici üyeliği removed olarak sonlandırır; öğrenci rejected veya removed durumundaki kendi kaydını yeniden pending olarak başvuruya açabilir.

Kabul koşulu: A öğrencisinin başvurusu yöneticinin ekranında görünür, onay sonrası öğrencinin Topluluklarım ekranı canlı güncellenir. Başka topluluğun yöneticisi başvuruyu değiştiremez. Üyeliği sonlandırılan kişinin yeni üye içi işlemlere erişimi kesilir.

### FR-03 — Etkinlik yaşam döngüsü ve CRUD

Yönetici; ad, açıklama, kategori, başlangıç/bitiş zamanı, online/fiziksel türü, mekân veya bağlantı, isteğe bağlı konuşmacı ve görsel bilgisi girerek taslak oluşturur. Taslakları düzenler, yayımlar veya siler. Yayımlanan etkinliği güncelleyebilir, iptal edebilir ve etkinlik bittikten sonra tamamlandı işaretleyebilir. Öğrenci taslakları göremez; yayımlanan, iptal edilen ve tamamlanan kayıtların uygun durum etiketleri vardır. İptal edilen etkinliğe yeni kayıt alınmaz.

Durum geçişi: draft → published → completed; published → cancelled. Tamamlanmış/iptal edilmiş etkinlik arşiv olarak kalır. Silme işlemi yalnız taslaklar için sunulur; bağlı hazırlık görevleri varsa yönetici önce siler. Kayıt/rapor bulunan etkinlikler fiziksel olarak silinmez.

Kabul koşulu: yönetici bir taslak oluşturur, günceller, yayımlar ve ikinci kullanıcıda canlı görünür; ayrı bir boş taslağı siler. Yetkisiz yazma ve geçersiz tarih reddedilir.

### FR-04 — Kampüs keşfi ve favoriler

Öğrenci ana sayfada yaklaşan yayımlanmış etkinlikleri ve toplulukları görür. İsim, kategori ve tarih filtresi, etkinlik detay ekranı, favorilere ekleme/çıkarma ve Favorilerim listesi bulunur. Liste filtresi kaynağı silmez. Geçmiş etkinlikler ve iptal bilgisi ayrı durumlarla gösterilir.

Kabul koşulu: öğrenci teknoloji kategorisini seçtiğinde yalnız eşleşen etkinlikler görünür; favorisi hesabından çıkıp tekrar girdiğinde korunur. Boş filtre sonucu anlaşılır mesaj verir.

### FR-05 — Organizasyon görevleri

Yönetici etkinlik hazırlık görevlerini oluşturur, düzenler ve siler. Görev alanları: başlık, açıklama, son tarih, durum, isteğe bağlı onaylı üye UID'si. Atanan üye görevini görür ve sadece kendi görevinin durumunu değiştirir. Yönetici hazırlık ilerlemesini tamamlanan/toplam görevlerden hesaplar. Örnek: afiş, konuşmacı, mekân ve duyuru hazırlığı. Liste sıfır görevde yüzde sıfır gösterir.

Kabul koşulu: dört görevden ikisi tamamlanırsa ilerleme %50 olur; bir görevi tekrar tamamlamak sayıyı artırmaz. Üye başka kişinin görevini düzenleyemez. Onaylı üyeliği olmayan kişiye görev ataması kabul edilmez; üyeliği sonlandırılan kişinin görev erişimi kesilir.

### FR-06 — Kayıt ve manuel yoklama

Öğrenci yayımlanmış ve henüz başlamamış etkinliğe kayıt olur, başlangıç öncesi kaydını iptal edebilir. Kendi katılımları profilinde listelenir. Her etkinlik/öğrenci için tek kayıt tutulur. Yönetici yalnız kendi etkinliğinin katılımcılarını görür; etkinlik başlangıcından tamamlanmasına kadar manuel yoklama (katıldı/katılmadı) işaretler. Tamamlanmış etkinlikte yoklama salt okunurdur. İlk sürümde kontenjan/ödeme/biletleme yoktur.

Kabul koşulu: çift tıklama iki kayıt oluşturmaz, yönetici kayıt listesini canlı görür, öğrenci kendi yoklama sonucunu görür fakat değiştiremez. İptal edilmiş veya başlamış etkinliğe yeni kayıt alınmaz.

### FR-07 — Takvim

Aylık/haftalık tarih seçimi ve seçili güne ait etkinlikler gösterilir. Öğrenci kayıtlı etkinliklerini; yönetici topluluğunun planlarını filtreleyebilir. Tarihler aynı yerel gösterimle (Türkiye) sunulur. Doğrudan Flutter'ın tarih seçici ve liste bileşenleri yeterlidir; takvim paketi ancak gerçekten gerekli olursa eklenir.

### FR-08 — Faaliyet raporu ve yönetim paneli

Tamamlanan etkinlik için yönetici amaç, yapılan çalışma, elde edilen çıktılar ve değerlendirme alanlarını içeren tek rapor oluşturur; düzenleyebilir. Yönetim panelinde onaylı üye, toplam/yayımlanmış/tamamlanmış etkinlik, kayıt ve gerçekleşen katılım, görev ilerleme sayıları mevcut kayıtlardan hesaplanır. Sıfıra bölme önlenir. Raporlama üniversiteye otomatik gönderim değildir; topluluğun kendi kayıt ve hazırlık aracıdır.

Kabul koşulu: etkinlik tamamlanınca rapor formu erişilebilir olur; bir rapor oluşturulup düzenlenebilir, ilerleme ve katılım sayıları gerçek kayıtlarla tutarlıdır.

### FR-09 — REST API ve hava durumu

Açık havada gerçekleştirilecek fiziksel etkinlikler için Open-Meteo tahmin API'sinden DPÜ/Kütahya için yapılandırılmış konum kullanılarak ilgili tarihin sıcaklık ve yağış olasılığı alınır. İstek bir WeatherService içinde HTTP GET, async/await, durum kodu kontrolü ve JSON model dönüşümüyle yapılır. API tahmin aralığı dışında, internet kesildiğinde veya veri yoksa açıklayıcı mesaj gösterilir; etkinlik detayının diğer bölümleri kullanılabilir. Çevrimiçi veya kapalı alan etkinliğinde tahmin gösterilmesi zorunlu değildir.

Kabul koşulu: geçerli tahmin ve hata/boş veri senaryoları canlı veya kontrollü testle gösterilir. Tahmin verisi kesin bilgi sayılmaz, kaynak ve güncellenme zamanı belirtilir. API uygulaması henüz test edilmemiştir; geliştirme sırasında resmî doküman ve örnek yanıt doğrulanacaktır.

## 4. Ekran ve navigasyon planı

| Ekran | İçerik / geçiş |
|---|---|
| Giriş / Kayıt / Doğrulama | AuthGate oturuma göre uygun ekranı açar |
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

Dart'ta UserProfile, Club, Membership, CampusEvent, EventTask, Registration, Favorite ve EventReport sınıfları oluşturulur. Her modelde gerekli constructor, fromMap/fromFirestore ve toMap dönüşümü bulunur. Zaman alanları Firestore Timestamp ve Dart DateTime arasında tutarlı dönüştürülür. Belge kimlikleri referans olarak kullanılır; parolalar veya servis hesabı anahtarları tutulmaz.

| Koleksiyon / belge yolu | Önemli alanlar |
|---|---|
| users/{uid} | displayName, department, year, interests, createdAt |
| clubs/{clubId} | name, description, category, contact, adminUids, logoUrl |
| memberships/{clubId_uid} | clubId, userId, displayName, status, createdAt |
| events/{eventId} | clubId, title, description, category, startsAt, endsAt, type, venue (mekân veya online bağlantı), outdoor, speaker, imageUrl, status, createdAt |
| tasks/{taskId} | eventId, clubId, title, description, assignedTo (nullable), dueAt, status |
| registrations/{eventId_uid} | eventId, clubId, userId, displayName, attendance, createdAt |
| users/{uid}/favorites/{eventId} | eventId, savedAt |
| reports/{eventId} | eventId, clubId, purpose, activities, outcomes, evaluation, updatedAt |

Tekil üyelik ve etkinlik kayıtları deterministik belge kimlikleriyle tutulur. clubId/eventId ve kullanıcı UID'si oluşturulduktan sonra değiştirilemez; referanslar üst kayıtlarla eşleşmelidir. İlişkili kayıtlardaki displayName, yalnız ilgili yöneticinin işini görecek isim bilgisidir; özel profil bilgisi ve e-posta paylaşılmaz. İsim anlık görüntüsünün güncellenmesi ayrı bir geliştirme konusu olabilir. Kayıt iptali başlangıç öncesinde kendi kaydını siler. Manuel yoklama değeri kayıt oluşturulurken unmarked, yönetici tarafından present/absent olur.

Filtreler Firestore sorgularında izin koşullarıyla uyumlu kurulur; örneğin üyelik ve kayıt sorguları öğrenci için userId, yönetici için yetkili clubId veya eventId ile sınırlandırılır. Gerekli bileşik indeksler gerçek sorgular üzerinden oluşturulur. Üye ve katılım sayıları gibi türetilmiş değerler ilk sürümde kayıt listesinden hesaplanır. İlişkili dokümanlar silindiğinde otomatik silinme varsayılmaz; boş taslak dışındaki etkinlikler iptal/arşiv durumunda saklanır. Taslakta bağlı görev varsa önce silinir.

## 6. Güvenlik ve hata yönetimi

- Firebase AuthGate e-posta doğrulama ve oturum durumunu kontrol eder. Korumalı Firestore yollarında request.auth ve doğrulanmış e-posta kontrol edilir.
- users belgesi yalnız sahibine okunur/yazılır; profil alanları dışındaki yetki alanları istemciden değiştirilemez. adminUids yalnız yetkili Console işlemiyle atanır; topluluk yöneticisi kendi listesini değiştiremez.
- Topluluklar doğrulanmış kullanıcılarca okunur. Taslak etkinlikleri yalnız ilgili yönetici; yayımlanmış/iptal/tamamlanmış etkinlikleri doğrulanmış öğrenciler okuyabilir.
- Etkinlik oluşturma, güncelleme, yayınlama, iptal ve silme yalnız ilgili topluluk yöneticisine açıktır. Security Rules, alan tiplerini ve izinli durum geçişlerini doğrular. Tarih sırası ve gerekli alanlar formda ve mümkün olan kurallarda denetlenir.
- Üyelik ve katılım oluşturulurken userId oturum UID'siyle eşleşir; kullanıcı kendi başvurusunun onay durumunu veya kendi yoklama sonucunu değiştiremez. Yönetici yalnız yetkili topluluktaki kayıtların ilgili durum alanlarını değiştirebilir. Üyelik durum geçişleri ve öğrencinin yeniden başvuru istisnası kurallarla doğrulanır.
- Görev ataması geçerli onaylı üyeyi referans alır. Yönetici yetkili topluluğun görevlerini yönetir; atanan ve üyeliği hâlâ onaylı kullanıcı sadece status alanını değiştirebilir. Başka görevlerin listesi yetkisiz kişiye açılmaz.
- Favoriler yalnız ilgili UID'ye aittir. Rapor yalnız tamamlanmış, yetkili etkinlik için oluşturulur/düzenlenir.
- Güvenlik, arayüzde menü gizlemekle sağlanmış sayılmaz. İki kullanıcı ve en az iki farklı toplulukla izin/red senaryoları test edilir. Test amacıyla herkese açık yazma kuralı kullanılmaz.
- UI form doğrulaması: boş zorunlu alan, uygun e-posta, uzunluk sınırı, geçersiz tarih aralığı, online bağlantı veya fiziksel mekân gerekliliği. FormKey ve TextFormField validator kullanılır.
- Asenkron isteklerde loading, empty, error ve success durumu gösterilir. try/catch/finally, mounted ve controller dispose kullanılır. Ardışık işlem tıklamaları engellenir; hassas bilgiler loglanmaz.

## 7. Teknik mimari ve ders uyumu

| Katman | Yaklaşım |
|---|---|
| Arayüz | Flutter Material, Scaffold, Card, ListView, form bileşenleri ve uyarlanabilir yerleşim |
| Yerel ekran durumu | StatefulWidget, setState, initState, dispose |
| Widget iletişimi | Constructor ile veri aktarımı, VoidCallback/ValueChanged, Navigator.push/pop ve sonuç |
| Canlı veri | Firestore snapshots ve StreamBuilder |
| Veri ve iş mantığı | models ve services; küçük, açıklanabilir fonksiyonlar |
| Auth / Firestore | firebase_core, firebase_auth, cloud_firestore; Google için gerekli paket/ayar (uyum kontrolü) |
| REST | http, JSON decode, WeatherService, Future ve async/await |

Önerilen dizin: lib/main.dart, lib/models/, lib/screens/auth/, lib/screens/student/, lib/screens/manager/, lib/widgets/, lib/services/, lib/utils/. Proje kökünde test/, firestore.rules, pubspec.yaml, README.md ve docs/ bulunur. AuthService, ClubService, EventService, MembershipService, TaskService, RegistrationService, FavoriteService, ReportService ve WeatherService sorumlulukları ihtiyaç oldukça ayrılır; gereksiz soyutlama yapılmaz. UI'da doğrudan dağınık Firestore işlemleri yerine servis metotları çağrılır. Provider, BLoC ve ayrı API sunucusu zorunlu değildir.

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
| S6 | Takvim, faaliyet raporu, dinamik istatistikler |
| S7 | WeatherService ve uygun ekran durumları, Google giriş entegrasyonu doğrulaması |
| S8 | Rules testleri, hata senaryoları, canlı demo ve 3–5 slaytlık sunum |

GitHub: private campusflow repository, main çalışan sürüm, görev bazlı feature/auth, feature/clubs, feature/events, feature/tasks, feature/attendance, feature/reporting ve feature/weather gibi branch'ler. Birleştirmeden önce Pull Request üzerinden ekip incelemesi, flutter analyze ve ilgili testler çalıştırılır. README'ye kurulum ve demo adımları yazılır. Her üye kendi modülünü diğerlerine açıklayarak bütün ekip üyelerinin kodun tamamına hâkim olması sağlanır. Ekip kişi sayısı ve teslim tarihi henüz netleşmediği için isim/tarih bazlı görev dağılımı yerine aşama bazlı iş paketleri kullanılır.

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
| T10 REST API | Geçerli JSON tahmini; bağlantı hatası ve aralık dışı tarih güvenli gösterilir |
| T11 UI | Dar ekran, uzun metin, boş liste ve bekleme durumlarında taşma/çökme yok |
| T12 Kod kalitesi | flutter analyze; uygun model, validator, widget ve Rules testleri |

Demo: yönetici A hesabıyla bir etkinlik taslağı oluşturur, hazırlık görevlerini ekler ve yayımlar. Öğrenci B ile giriş yapıp etkinliği keşfeder, kayıt olur ve favoriler. Yönetici A katılımcıyı görür, uygun demo tarihiyle manuel yoklama alır, etkinliği tamamlayıp rapor yazar. Üçüncü test hesabıyla farklı topluluğun verilerini değiştirme girişiminin reddedildiği kanıtlanır. Boş bir taslak silme işlemi, API tahmini ve hata durumu da gösterilir. Demo için geçmiş/gelecek tarihli örnek etkinlikler hazır bulundurulur; saat/tarih engelleri devre dışı bırakılmaz.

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
| REST API entegrasyonu | +10 | HTTP GET, JSON, async/await ve hata gösterimi |

Kaynak: Dersin “Proje Değerlendirme Kriterleri” belgesi ve 1–9. hafta sunum/laboratuvarları. Canlı çalışmayan özellik açıklanabilirse kriter puanının yarısı, açıklanamazsa sıfır verilir; kod sorgusunda AI araçları kullanılamaz. Puanlar hedef olup garanti değildir.

## 11. Codex çalışma talimatları

Bu doküman uygulama için kapsam referansıdır. Bir kerede bütün uygulamayı üretme. Her aşamada önce mevcut dosyaları oku ve yapılacak değişikliği, değişecek dosyaları, kullanılacak ders kavramını, testleri ve varsa yeni bağımlılığı yaz. Kullanıcı onayından sonra yalnız ilgili aşamayı geliştir. Mevcut çalışan özellikleri koru. Yeni paket, kapsam veya mimari değişikliği önerdiğinde gerekliliğini ve alternatifini belirt.

Her adım sonunda: değişen dosyaları ve önemli fonksiyonların ne yaptığını açıkla; çalıştırılan komutları, test sonuçlarını ve kalan sorunları bildir. Başarısız testi gizleme. Firestore Rules'u gevşetme, gerçek parola/özel anahtar ekleme, kullanıcı onayı olmadan push/merge yapma. İlk görev S0: repo içeriğini ve flutter doctor durumunu incele, uygulama iskeleti ve ortak dizin yapısı için minimal plan sun; onay alınana kadar kod düzenleme.

Koda hâkimiyet hazırlığı: her modül için “hangi veri nerede tutulur?”, “State nasıl güncellenir?”, “yetki nerede kontrol edilir?”, “async işlem başarısızsa ne olur?” ve “ekranlar arası veri nasıl aktarılır?” sorularını her ekip üyesinin cevaplayabilmesi gerekir.

## 12. Başvurulacak kaynaklar ve sonraki aşama

- Ders materyalleri: Sunumlar.zip (1–9. hafta) ve Proje Değerlendirme Kriterleri.docx.
- DPÜ SKS Etkinlik Başvuru sayfası: https://sks.dpu.edu.tr/tr/index/sayfa/13196/etkinlik-basvuru (organizasyon ve raporlama ihtiyacına referans; resmî entegrasyon yok).
- Open-Meteo API dokümantasyonu: https://open-meteo.com/en/docs (S7'de doğrulanacak REST veri kaynağı).

Geliştirme başlamadan önce repo erişimleri, cihaz hedefi, Firebase test projesi ve öğretmenin son teslim tarihi kontrol edilir. QR kod ile yoklama ancak bütün zorunlu modüller çalıştıktan sonra ayrı bir geliştirme kararı olarak ele alınır.
