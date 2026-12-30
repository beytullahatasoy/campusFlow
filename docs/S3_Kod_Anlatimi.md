# S3 — Etkinlik yönetimi ve kalıcı favoriler

## Ne yapıldı?

Etkinlikler artık örnek veri değil, Firestore `events` koleksiyonundan gelir.
Yetkili yönetici taslak oluşturur, düzenler, yayımlar, iptal eder, tamamlar veya
taslağı siler. Favoriler `users/{uid}/favorites/{eventId}` altında saklanır.

## Veri akışı

1. `AuthGate`, `EventService.watchPublic()` akışını açar ve `StreamBuilder` ile
   `StudentData` içine koyar. Ana sayfa, liste, takvim ve detay aynı veriyi kullanır.
2. Yönetim: Topluluk detayı veya Profil → **Yönetim paneli** → **Etkinliklerim**.
3. `EventFormScreen` formu doğrular, `CampusEvent` nesnesi kurar ve `onSave`
   callback'ini çağırır. Yeni kayıtta `create`, düzenlemede `update` verilir.
4. `ManageEventScreen` etkinliği `LiveData` ile canlı izler; durum değişince
   düğmeler kendiliğinden güncellenir.
5. Kalp düğmesi `Favorites.toggle` çağırır. Servis belgeyi ekler/siler; Firestore
   akışı yeni listeyi yayınlar.

6. `EventArtwork`, etkinliğin görsel bağlantısını `Image.network` ile gösterir.
   Yüklenirken ve hatada kategori fotoğrafı kalır (`frameBuilder`, `errorBuilder`).

## Durum geçişleri

`draft → published → completed` ve `published → cancelled`. İptal edilen ve
tamamlanan etkinlik değiştirilemez. Yalnızca taslak silinir. Süresi geçmiş taslak
yayımlanamaz; bitmemiş etkinlik tamamlanamaz.

## Güvenlik kuralları

- Taslağı yalnız yetkili yönetici okur. Öğrenci sorgusu `status` filtresi içermek
  zorundadır: kurallar filtre değildir, sorgunun tamamı izinli olmalıdır.
- `isValidEvent()` alan adlarını, türleri, uzunlukları, `endsAt > startsAt` şartını
  ve çevrimiçi etkinlikte `https://` bağlantısını denetler.
- `isEventUpdate()` durum geçişlerini denetler; `clubId` ve `createdAt` değişmez.
- Favoriler yalnız sahibine açıktır.

## Dosyalar

| Dosya | Görev |
|---|---|
| `services/event_service.dart` | Sorgular, yazmalar, `Timestamp` dönüşümü |
| `services/favorite_service.dart` | Favori belgeleri |
| `services/campus_services.dart` | Servisleri tek nesnede taşır |
| `screens/manager/*` | Panel, etkinlik listesi, form, etkinlik yönetimi |
| `widgets/live_data.dart` | Bekleme/hata/veri durumlu ortak `StreamBuilder` |
| `widgets/confirm_action.dart` | Geri alınamayan işlemler için onay |

## Hocanın sorabileceği sorular

**Etkinlik sorgusunda neden `whereIn` var?** Kural yalnız yayımlanmış, iptal ve
tamamlanmış kayıtlara izin verir. Filtresiz sorgu taslakları da isteyebileceği
için tamamen reddedilir.

**Tarih neden `Timestamp`?** Firestore'un tarih türüdür. Model Firebase bilmesin
diye dönüşüm serviste yapılır.

**Saat dilimi nasıl çözüldü?** Veri UTC saklanır; ekranda Türkiye saati (UTC+3)
gösterilir. Formda seçilen saatten 3 çıkarılarak UTC bulunur.

**Favori neden ayrı alt koleksiyon?** Her favori bağımsız yazılıp silinir ve yetki
yolun içindeki `uid` ile kolayca denetlenir.

**Düğmeyi gizlemek yeterli mi?** Hayır. Yetkisiz istek kurallarda reddedilir;
`firestore_tests/rules.test.js` bunu dener.

## Canlıya alma

Yeni kurallar ortak projeye yüklenmeden etkinlikler okunamaz:

```sh
firebase deploy --only firestore:rules --project campusflow-71202
```
