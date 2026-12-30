# CampusFlow demo veri planı

HSD DPÜ odaklı demo verisinin `campusflow-71202` projesine eklenmesi için hazırlanmıştır. Projeye yönetim erişimi olan ekip üyesi bu dosyayı kendi Codex oturumuna verebilir. Bu belge yazılırken canlı Firebase'e bağlanılmadı. Betik ve veriler yalnız yerel emülatörde denendi.

## 1. Codex için talimat

Bu belgedeki işi sırayla yap. **ONAY** yazan her adımda dur, sonucu göster ve kullanıcının açık onayını bekle.

- Yalnız `campusflow-71202` projesinde çalış. Yeni Firebase projesi veya kullanıcı hesabı oluşturma.
- Var olan hiçbir belgeyi silme, değiştirme veya üzerine yazma.
- Uygulama kodunu ve `firestore.rules` dosyasını değiştirme. Commit, push veya merge yapma.
- Hesaplara yetki verme. `adminUids` ve `admins` işlemleri 8. bölümde, daha sonra yapılacak.
- Anahtar dosyasını, parolayı ve kullanıcıların e-posta adreslerini ekrana, depoya veya kayda yazma.
- Listedeki verilerle mevcut veriler çakışırsa kendin karar verme, kullanıcıya sor.
- Gerçek etkinliklere uydurma katılımcı, konuşmacı, rapor veya sayı ekleme.

### Başlamadan önce gereken bilgiler

| Bilgi | Ne için | Durum |
|---|---|---|
| Sunum tarihi ve saati (T) | Aşama 2'deki bütün etkinlikler | Kullanıcıya sor |
| HSD Game Jam 2026'nın başlangıç günü ve saati | 1 numaralı etkinlik | Kullanıcıya sor; haberlerde yazmıyor |

Bilgi yoksa tahmin etme. Game Jam günü bilinmiyorsa o etkinlik atlanır, T bilinmiyorsa Aşama 2 bekler.

## 2. İşlem sırası

| Adım | İş | Yazma var mı |
|---|---|---|
| 1 | Güncel `main` dalını çek, `flutter analyze` ve kural testlerini çalıştır | Hayır |
| 2 | Canlı kuralları oku, yedekle, `firestore.rules` ile karşılaştır | Hayır |
| 3 | 6. bölümdeki betiği `--yaz` olmadan çalıştır, mevcut veriyi incele | Hayır |
| 4 | **ONAY:** yalnız Firestore kurallarını yayımla | Kurallar |
| 5 | Misafir olarak etkinlik ve toplulukların okunabildiğini doğrula | Hayır |
| 6 | **ONAY:** Aşama 1 verisini ekle | 9–10 belge |
| 7 | **ONAY:** T kesinleşince Aşama 2 verisini ekle | 15 belge |
| 8 | 7. bölümdeki kontrolleri yap ve sonucu raporla | Hayır |

Kural testleri (Java 21 ve Node.js gerekir):

```sh
cd firestore_tests
npm ci
npm test
```

Kuralları yayımlama (4. adım, onaydan sonra, depo kökünde):

```sh
npx --prefix firestore_tests firebase deploy --only firestore:rules --project campusflow-71202
```

**Yayımlamadan önce dur ve sor:** 3. adımda `draftTaskCount` alanı eksik veya gerçek görev sayısından farklı bir taslak çıkarsa. Yeni kurallarda bu taslak silinemez ve görev sayısı değiştirilemez. Ayrıntı [Teslim.md](Teslim.md#canlı-firebase) içindedir. Yayından sonra eski uygulama sürümü yeni taslak oluşturamaz; ekip güncel sürümü kurmalıdır.

## 3. Topluluklar

`clubs/{belge kimliği}`

| Belge kimliği | Ad | Kategori | Demodaki yeri |
|---|---|---|---|
| `hsd-dpu` | HSD DPÜ (Huawei Student Developers) | `technology` | Ana topluluk |
| `rock-kultur` | Rock Kültür Topluluğu | `arts` | Keşif ve arşiv |
| `fotografcilik-sinema` | Fotoğrafçılık ve Sinema Topluluğu | `arts` | Keşif, açık hava etkinliği |
| `dagcilik` | Dağcılık Topluluğu | `sports` | Keşif ve arşiv |
| `pazarlar-aktif` | Pazarlar MYO Aktif Öğrenci Topluluğu | `sports` | Arşiv |

- HSD, [haberlere göre](https://www.haberler.com/teknoloji/kutahya-da-36-saatlik-hsd-game-jam-2026-maratonunu-20570904-haberi/) Uzay ve Havacılık Topluluğu bünyesindedir. Diğer dört ad [DPÜ'nün resmî listesinden](https://sks.dpu.edu.tr/tr/index/sayfa/12582/ogrenci-topluluklari) alınmıştır.
- **Yapay Zeka ve Bilişim Teknolojileri Topluluğu eklenmez.** Demoda başkanlık başvurusuyla canlı oluşturulacaktır.
- `adminUids` şimdilik boş listedir. Topluluk bu hâliyle görünür, ama yönetilemez.

## 4. Etkinlikler

`events/{belge kimliği}` · Saatler Türkiye saatidir (UTC+3). **T** sunumun başlama saatidir.

| # | Belge kimliği | Etkinlik | Zaman | Konum | Durum | Tür | Aşama |
|---|---|---|---|---|---|---|---|
| 1 | `hsd-game-jam-2026` | HSD Game Jam 2026 | Öğrenilecek, 36 saat | Kütahya Tasarım Teknokent | `completed` | [Gerçek](https://www.kutahyaninsesi.com/haber/29418207/kutahyada-36-saatlik-oyun-gelistirme-maratonunda-kazananlar-belli-oldu) | 1 |
| 2 | `kampus-fest-2026` | Kampüs Fest | 3 Kasım 2026 18.00 – 4 Kasım 22.00* | DPÜ Amfitiyatro | `completed` | [Gerçek](https://dpu.edu.tr/index/etkinlik/5537/kampus-fest) | 1 |
| 3 | `dpu-geekfest-2026` | DPÜ GeekFest | 20 Mayıs 2026 11.00–17.00* | Sosyopark | `completed` | [Gerçek](https://dpu.edu.tr/index/etkinlik/5246/dpu-geekfest) | 1 |
| 4 | `dagcilik-egitim-kampi-2025` | Yaz Temel Eğitim Kampı | 26 Nisan 2025 09.00* – 27 Nisan 17.00* | Emre Kuruoğlu Tırmanma Duvarı | `completed` | [Gerçek](https://dpu.edu.tr/index/etkinlik/3745/yaz-temel-egitim-kampi) | 1 |
| 5 | `pazarlar-doga-yuruyusu-2026` | Doğa Yürüyüşü | 5 Haziran 2026 10.00–13.00* | Pazarlar MYO çevresi | `completed` | [Gerçek](https://dpu.edu.tr/index/etkinlik/5330/doga-yuruyusu) | 1 |
| 6 | `demo-ict-competition` | Huawei ICT Competition Bilgilendirme | T + 23 saat, 2 saat | Bilgisayar Laboratuvarı | `published` | Örnek | 2 |
| 7 | `demo-git-github` | Git ve GitHub ile Takım Çalışması | T − 30 dk ile T + 2 saat | Bilgisayar Laboratuvarı | `published` | Örnek | 2 |
| 8 | `demo-huawei-cloud-giris` | Huawei Cloud'a Giriş | T − 4 saat ile T − 2 saat | Bilgisayar Laboratuvarı | `published` | Örnek | 2 |
| 9 | `demo-huawei-cloud-atolye` | Huawei Cloud Uygulama Atölyesi | T + 9 gün, 2 saat | Bilgisayar Laboratuvarı | `draft` | Örnek | 2 |
| 10 | `demo-fotograf-yuruyusu` | Kampüs Fotoğraf Yürüyüşü | T + 4 gün, 2 saat | Evliya Çelebi Yerleşkesi | `published` | Örnek | 2 |
| 11 | `demo-tirmanma-antrenmani` | Tırmanma Duvarı Tanışma Antrenmanı | T + 6 gün, 2 saat | Emre Kuruoğlu Tırmanma Duvarı | `published` | Örnek | 2 |

\* Duyuruda yazmayan, tahminî saat. Bu etkinliklerin açıklamasında belirtilir. Tarihler duyurulardan alınmıştır; etkinliklerin yapıldığı ayrıca doğrulanmamıştır.

- 1 ve 6–9 numaralar HSD'ye, 2 Rock Kültür'e, 3 ve 10 Fotoğrafçılık ve Sinema'ya, 4 ve 11 Dağcılık'a, 5 Pazarlar MYO'ya aittir.
- GeekFest'i Bilim Kurgu ve Fantezi ile İngiliz Dili ve Edebiyatı toplulukları birlikte düzenlemiştir; açıklamada belirtilir.
- ICT Competition 2026–2027 başvuruları Türkiye'de 31 Ocak 2027'de kapanır ([duyuru](https://seng.tedu.edu.tr/en/whats-happening-tedu/huawei-ict-competition-2026-2027-applications-are-still-open-0)). T bu tarihten sonraysa 6 numarayı eklemeden önce kullanıcıya sor.
- Örnek etkinliklerin açıklaması "Örnek etkinlik" diye başlar. Bu ifade kaldırılmaz.

### Örnek üyelik, görev ve kayıtlar (Aşama 2)

Örnek kişilerin Firebase hesabı yoktur ve açılmaz. Kimlikleri `ornek-uye-1`, `ornek-uye-2` ve `ornek-uye-3` olur.

| Koleksiyon | Belge kimliği | İçerik |
|---|---|---|
| `memberships` | `hsd-dpu_ornek-uye-1`, `hsd-dpu_ornek-uye-2` | HSD'nin onaylı örnek üyeleri |
| `tasks` | `demo-gorev-afis` | "Duyuru afişini hazırla", 6 numaralı etkinlik, Örnek Öğrenci 1, `done` |
| `tasks` | `demo-gorev-notlar` | "Soru-cevap notlarını hazırla", 6 numaralı etkinlik, atanmamış, `todo` |
| `registrations` | `demo-git-github_ornek-uye-1` ve `_ornek-uye-2` | Yoklaması alınmamış (`unmarked`) |
| `registrations` | `demo-huawei-cloud-giris_ornek-uye-1`, `_ornek-uye-2`, `_ornek-uye-3` | `present`, `present`, `absent` |

Bildirim ve rapor eklenmez. Bildirimleri uygulama kayıtlardan hesaplar, rapor demoda yazılır.

## 5. Veri alanları

Fazladan veya eksik alan, sonraki düzenlemelerin güvenlik kurallarınca reddedilmesine yol açar.

| Koleksiyon | Alanlar |
|---|---|
| `clubs` | `name`, `description`, `category`, `contact` (metin); `adminUids` (liste); `logoUrl` (`null`) |
| `events` | `clubId`, `title`, `description`, `category`, `type`, `venue`, `status` (metin); `startsAt`, `endsAt`, `createdAt` (Timestamp); `outdoor` (boolean); `speaker`, `imageUrl` (`null`); `draftTaskCount` (tamsayı, 0). Yayındakilerde ayrıca `publishedAt` (Timestamp) |
| `memberships` | `clubId`, `userId`, `displayName`, `status` (metin); `createdAt` (Timestamp) |
| `tasks` | `eventId`, `clubId`, `title`, `description`, `status` (metin); `assignedTo` (metin veya `null`); `dueAt` (Timestamp). Atanmışsa ayrıca `assignedAt` (Timestamp) |
| `registrations` | `eventId`, `clubId`, `userId`, `displayName`, `attendance` (metin); `createdAt` (Timestamp) |

- `category`: `technology`, `arts`, `sports`
- `type`: `physical`, `online`. Bu planda hepsi `physical`.
- `events.status`: `draft`, `published`, `cancelled`, `completed`
- `tasks.status`: `todo`, `inProgress`, `done`
- `attendance`: `unmarked`, `present`, `absent`
- Tarihler metin değil, Firestore Timestamp olmalıdır.

Uygulama geçmiş tarihli etkinlik oluşturmaya ve tamamlanmış etkinlik eklemeye izin vermez. Bu yüzden veriler yönetici yetkili bir betikle eklenir.

## 6. Ekleme betiği

Betik varsayılan olarak **yalnız okur**. Veri yazması için `--yaz` gerekir. Yazma tek pakettedir ve `create` kullanır: eklenecek belgelerden biri bile varsa hiçbir şey yazılmaz.

### Hazırlık

1. Depo dışında boş bir klasör aç. Aşağıdaki kodu orada `demo-veri.mjs` adıyla kaydet.
2. Aynı klasörde `npm init -y` ve `npm install firebase-admin@14` çalıştır.
3. Kimlik için iki yoldan biri:
   - Google Cloud CLI kuruluysa `gcloud auth application-default login` (anahtar dosyası oluşmaz, önerilen yol).
   - Proje sahibi Firebase Console → Proje ayarları → Hizmet hesapları bölümünden anahtar indirir. Dosya depo dışında tutulur, yolu `GOOGLE_APPLICATION_CREDENTIALS` ortam değişkenine yazılır, iş bitince anahtar Console'dan iptal edilir.

### Çalıştırma

```sh
# İnceleme: mevcut veriyi ve eklenecekleri listeler, yazmaz
node demo-veri.mjs --asama 1
node demo-veri.mjs --asama 2 --sunum "2027-01-15T14:00:00+03:00"

# ONAY sonrası yazma
node demo-veri.mjs --asama 1 --gamejam "2026-12-26T10:00:00+03:00" --yaz
node demo-veri.mjs --asama 2 --sunum "2027-01-15T14:00:00+03:00" --yaz
```

Komutlardaki tarihler yalnız biçim örneğidir, gerçek değerlerle değiştirilmelidir. Aşama 2, Aşama 1'deki topluluklar varken çalışır. Game Jam günü sonradan öğrenilirse 1 numaralı etkinlik `--yalniz-gamejam` ile tek başına eklenir.

### Kod

```js
import { applicationDefault, initializeApp } from 'firebase-admin/app';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';

const PROJE = 'campusflow-71202';
const arg = (ad) => {
  const i = process.argv.indexOf(ad);
  return i < 0 ? null : process.argv[i + 1];
};
const yaz = process.argv.includes('--yaz');
const yalnizGameJam = process.argv.includes('--yalniz-gamejam');
const asama = arg('--asama');

function dur(mesaj) {
  console.error(`DURDU: ${mesaj}`);
  process.exit(1);
}

// Saat dilimi zorunlu; yoksa bilgisayarın saatine göre kayma olur.
function tarih(ad) {
  const metin = arg(ad);
  if (!metin) return null;
  const an = new Date(metin);
  if (!/(Z|[+-]\d\d:\d\d)$/.test(metin) || Number.isNaN(an.getTime())) {
    dur(`${ad} saat dilimiyle yazılmalı: 2027-01-15T14:00:00+03:00`);
  }
  return an;
}

if (!['1', '2'].includes(asama)) dur('--asama 1 veya --asama 2 gerekli.');
const T = tarih('--sunum');
const gameJam = tarih('--gamejam');
if (asama === '2' && !T) dur('Aşama 2 için --sunum gerekli.');
if (yalnizGameJam && !gameJam) dur('--yalniz-gamejam için --gamejam gerekli.');

const emulator = process.env.FIRESTORE_EMULATOR_HOST;
initializeApp(
  emulator
    ? { projectId: PROJE }
    : { projectId: PROJE, credential: applicationDefault() },
);
const db = getFirestore();
console.log(`Hedef: ${PROJE} ${emulator ? '(YEREL EMÜLATÖR)' : '(CANLI)'}`);

const simdi = Timestamp.now();
const saat = (n) => new Date(T.getTime() + n * 3600 * 1000);
const an = (metin) => new Date(`${metin}:00+03:00`);
const kayitlar = new Map();
const ekle = (yol, veri) => kayitlar.set(yol, veri);

const kategori = {
  'hsd-dpu': 'technology',
  'rock-kultur': 'arts',
  'fotografcilik-sinema': 'arts',
  dagcilik: 'sports',
  'pazarlar-aktif': 'sports',
};

const topluluk = (id, name, description) =>
  ekle(`clubs/${id}`, {
    name,
    description,
    category: kategori[id],
    contact: 'Demo kaydı',
    adminUids: [],
    logoUrl: null,
  });

const etkinlik = (id, clubId, title, description, startsAt, endsAt, venue, status, outdoor = false) =>
  ekle(`events/${id}`, {
    clubId,
    title,
    description,
    category: kategori[clubId],
    startsAt: Timestamp.fromDate(startsAt),
    endsAt: Timestamp.fromDate(endsAt),
    type: 'physical',
    venue,
    outdoor,
    speaker: null,
    imageUrl: null,
    status,
    draftTaskCount: 0,
    createdAt: simdi,
    ...(status === 'published' ? { publishedAt: simdi } : {}),
  });

if (asama === '1') {
  if (!yalnizGameJam) {
    topluluk('hsd-dpu', 'HSD DPÜ (Huawei Student Developers)',
      'Uzay ve Havacılık Topluluğu bünyesinde yazılım, bulut teknolojileri ve yarışma hazırlığı üzerine çalışan öğrenci topluluğu.');
    topluluk('rock-kultur', 'Rock Kültür Topluluğu',
      'Kampüste konser ve müzik etkinlikleri düzenleyen öğrenci topluluğu.');
    topluluk('fotografcilik-sinema', 'Fotoğrafçılık ve Sinema Topluluğu',
      'Fotoğraf ve sinemayla ilgilenen öğrencileri bir araya getiren topluluk.');
    topluluk('dagcilik', 'Dağcılık Topluluğu',
      'Kampçılık ve tırmanış üzerine eğitim ve doğa etkinlikleri düzenleyen topluluk.');
    topluluk('pazarlar-aktif', 'Pazarlar MYO Aktif Öğrenci Topluluğu',
      'Pazarlar Meslek Yüksekokulu öğrencilerinin sosyal ve sportif etkinlik topluluğu.');

    etkinlik('kampus-fest-2026', 'rock-kultur', 'Kampüs Fest',
      'Rock Kültür Topluluğu tarafından düzenlenen iki günlük kampüs konseri. Bitiş saati tahminîdir. Kaynak: dpu.edu.tr etkinlik duyurusu.',
      an('2026-11-03T18:00'), an('2026-11-04T22:00'), 'DPÜ Amfitiyatro', 'completed', true);
    etkinlik('dpu-geekfest-2026', 'fotografcilik-sinema', 'DPÜ GeekFest',
      'Bilim Kurgu ve Fantezi, İngiliz Dili ve Edebiyatı ile Fotoğrafçılık ve Sinema topluluklarının ortak festivali. Bitiş saati tahminîdir. Kaynak: dpu.edu.tr etkinlik duyurusu.',
      an('2026-05-20T11:00'), an('2026-05-20T17:00'), 'Sosyopark', 'completed');
    etkinlik('dagcilik-egitim-kampi-2025', 'dagcilik', 'Yaz Temel Eğitim Kampı',
      'Dağcılık Topluluğu tarafından düzenlenen iki günlük temel eğitim kampı. Saatler tahminîdir. Kaynak: dpu.edu.tr etkinlik duyurusu.',
      an('2025-04-26T09:00'), an('2025-04-27T17:00'), 'Emre Kuruoğlu Tırmanma Duvarı', 'completed', true);
    etkinlik('pazarlar-doga-yuruyusu-2026', 'pazarlar-aktif', 'Doğa Yürüyüşü',
      'Pazarlar MYO Aktif Öğrenci Topluluğu tarafından düzenlenen doğa yürüyüşü. Bitiş saati tahminîdir. Kaynak: dpu.edu.tr etkinlik duyurusu.',
      an('2026-06-05T10:00'), an('2026-06-05T13:00'), 'Pazarlar MYO çevresi', 'completed', true);
  }
  if (gameJam) {
    const bitis = new Date(gameJam.getTime() + 36 * 3600 * 1000);
    if (bitis > new Date()) dur('Game Jam bitişi gelecekte görünüyor; tarihi kontrol et.');
    etkinlik('hsd-game-jam-2026', 'hsd-dpu', 'HSD Game Jam 2026',
      '5 ilden 14 takımın katıldığı 36 saatlik oyun geliştirme maratonu. Kaynak: İhlas Haber Ajansı, 29 Aralık 2026.',
      gameJam, bitis, 'Kütahya Tasarım Teknokent', 'completed');
  } else {
    console.log('NOT: --gamejam verilmedi, HSD Game Jam 2026 atlandı.');
  }
} else {
  const lab = 'Evliya Çelebi Yerleşkesi · Bilgisayar Laboratuvarı';
  etkinlik('demo-ict-competition', 'hsd-dpu', 'Huawei ICT Competition Bilgilendirme',
    'Örnek etkinlik. Yarışmanın alanlarını, başvuru adımlarını ve hazırlık sürecini konuşuyoruz.',
    saat(23), saat(25), lab, 'published');
  etkinlik('demo-git-github', 'hsd-dpu', 'Git ve GitHub ile Takım Çalışması',
    'Örnek etkinlik. Dal açma, commit ve pull request adımlarını küçük bir ekip projesinde uyguluyoruz.',
    saat(-0.5), saat(2), lab, 'published');
  etkinlik('demo-huawei-cloud-giris', 'hsd-dpu', "Huawei Cloud'a Giriş",
    'Örnek etkinlik. Bulut bilişimin temel kavramlarını ve temel Huawei Cloud servislerini tanıyoruz.',
    saat(-4), saat(-2), lab, 'published');
  etkinlik('demo-huawei-cloud-atolye', 'hsd-dpu', 'Huawei Cloud Uygulama Atölyesi',
    'Örnek etkinlik. Bulutta ilk sanal sunucuyu birlikte kuruyoruz.',
    saat(9 * 24), saat(9 * 24 + 2), lab, 'draft');
  etkinlik('demo-fotograf-yuruyusu', 'fotografcilik-sinema', 'Kampüs Fotoğraf Yürüyüşü',
    'Örnek etkinlik. Kampüste kısa bir rotada ışık ve kadraj denemeleri yapıyoruz.',
    saat(4 * 24), saat(4 * 24 + 2), 'Evliya Çelebi Yerleşkesi', 'published', true);
  etkinlik('demo-tirmanma-antrenmani', 'dagcilik', 'Tırmanma Duvarı Tanışma Antrenmanı',
    'Örnek etkinlik. Yeni başlayanlar için temel güvenlik ve tırmanma çalışması.',
    saat(6 * 24), saat(6 * 24 + 2), 'Emre Kuruoğlu Tırmanma Duvarı', 'published', true);

  for (const n of [1, 2]) {
    ekle(`memberships/hsd-dpu_ornek-uye-${n}`, {
      clubId: 'hsd-dpu', userId: `ornek-uye-${n}`,
      displayName: `Örnek Öğrenci ${n}`, status: 'approved', createdAt: simdi,
    });
  }

  const gorev = {
    eventId: 'demo-ict-competition', clubId: 'hsd-dpu', dueAt: Timestamp.fromDate(saat(20)),
  };
  ekle('tasks/demo-gorev-afis', {
    ...gorev, title: 'Duyuru afişini hazırla', description: 'Etkinlik duyurusu için afiş tasarımı.',
    assignedTo: 'ornek-uye-1', assignedAt: simdi, status: 'done',
  });
  ekle('tasks/demo-gorev-notlar', {
    ...gorev, title: 'Soru-cevap notlarını hazırla', description: 'Sık sorulan başvuru sorularını derle.',
    assignedTo: null, status: 'todo',
  });

  const katilim = (eventId, n, attendance) =>
    ekle(`registrations/${eventId}_ornek-uye-${n}`, {
      eventId, clubId: 'hsd-dpu', userId: `ornek-uye-${n}`,
      displayName: `Örnek Öğrenci ${n}`, attendance, createdAt: simdi,
    });
  katilim('demo-git-github', 1, 'unmarked');
  katilim('demo-git-github', 2, 'unmarked');
  katilim('demo-huawei-cloud-giris', 1, 'present');
  katilim('demo-huawei-cloud-giris', 2, 'present');
  katilim('demo-huawei-cloud-giris', 3, 'absent');
}

// ---- Yalnız okuma: mevcut durum ----
const [topluluklar, etkinlikler, gorevler] = await Promise.all(
  ['clubs', 'events', 'tasks'].map((ad) => db.collection(ad).get()),
);
console.log(`\nMevcut: ${topluluklar.size} topluluk, ${etkinlikler.size} etkinlik, ${gorevler.size} görev`);
for (const d of topluluklar.docs) console.log(`  topluluk ${d.id}: ${d.get('name')}`);
for (const d of etkinlikler.docs) console.log(`  etkinlik ${d.id}: ${d.get('title')} [${d.get('status')}]`);

const uyarilar = [];
for (const d of etkinlikler.docs) {
  if (d.get('status') !== 'draft') continue;
  const gercek = gorevler.docs.filter((g) => g.get('eventId') === d.id).length;
  if (d.get('draftTaskCount') !== gercek) {
    uyarilar.push(`Taslak ${d.id}: draftTaskCount=${d.get('draftTaskCount')}, gerçek görev=${gercek}`);
  }
}

// ---- Çakışma denetimi ----
const cakismalar = [];
const sade = (metin) => String(metin ?? '').trim().toLocaleLowerCase('tr');
const refler = [...kayitlar.keys()].map((yol) => db.doc(yol));
for (const d of await db.getAll(...refler)) {
  if (d.exists) cakismalar.push(`${d.ref.path} zaten var`);
}
for (const [yol, veri] of kayitlar) {
  const liste = yol.startsWith('clubs/') ? topluluklar : yol.startsWith('events/') ? etkinlikler : null;
  const alan = yol.startsWith('clubs/') ? 'name' : 'title';
  for (const d of liste?.docs ?? []) {
    if (d.ref.path !== yol && sade(d.get(alan)) === sade(veri[alan])) {
      cakismalar.push(`${yol}: aynı adlı kayıt var (${d.ref.path})`);
    }
  }
}
const eksik = [...new Set([...kayitlar.values()].map((v) => v.clubId).filter(Boolean))].filter(
  (id) => !topluluklar.docs.some((d) => d.id === id) && !kayitlar.has(`clubs/${id}`),
);
for (const id of eksik) cakismalar.push(`clubs/${id} yok; önce Aşama 1 eklenmeli`);

console.log(`\nEklenecek: ${kayitlar.size} belge`);
for (const [yol, veri] of kayitlar) {
  const zaman = veri.startsAt
    ? ` | ${veri.startsAt.toDate().toLocaleString('tr-TR', { timeZone: 'Europe/Istanbul' })} | ${veri.status}`
    : '';
  console.log(`  ${yol}${zaman}`);
}
for (const u of uyarilar) console.log(`UYARI: ${u}`);
for (const c of cakismalar) console.log(`ÇAKIŞMA: ${c}`);

if (!yaz) {
  console.log('\nİnceleme bitti, hiçbir şey yazılmadı.');
} else if (cakismalar.length) {
  dur('Çakışma var, hiçbir şey yazılmadı. Kullanıcıya sor.');
} else {
  const paket = db.batch();
  for (const [yol, veri] of kayitlar) paket.create(db.doc(yol), veri);
  await paket.commit();
  const sonra = await db.getAll(...refler);
  console.log(`\nYazıldı ve okundu: ${sonra.filter((d) => d.exists).length}/${kayitlar.size}`);
}
```

## 7. Ekleme sonrası kontrol

| Kontrol | Beklenen |
|---|---|
| Aşama 1 çıktısı | `Yazıldı ve okundu: 10/10` (Game Jam atlandıysa 9/9) |
| Aşama 2 çıktısı | `Yazıldı ve okundu: 15/15` |
| Misafir ana sayfası | Topluluklar ve yaklaşan etkinlikler görünür |
| Etkinlikler → Geçmiş ve iptal | Aşama 1'in tamamlanan etkinlikleri görünür |
| Huawei Cloud Uygulama Atölyesi | Misafirde ve öğrencide görünmez (taslak) |
| Kampüs Fotoğraf Yürüyüşü | Detayda "Açık havada" yazar |

Kullanıcıya şunları raporla: yayımlanan kurallar, eklenen belge kimlikleri, atlanan kayıtlar, uyarılar.

**Geri alma:** Eklenen belgeler 3. ve 4. bölümdeki kimliklerle bellidir. Silme yalnız kullanıcının açık onayıyla ve yalnız bu kimlikler için yapılır. Sunum tarihi değişirse Aşama 2 yeniden yazılamaz; etkinlik saatlerini güncellemek için ayrıca onay alınır.

## 8. Daha sonra yapılacaklar

Hesaplar kesinleşince, her yetki için ayrı onayla yapılır:

| Rol | İşlem |
|---|---|
| HSD başkanı | Hesabın UID'si `clubs/hsd-dpu` belgesindeki `adminUids` listesine eklenir |
| Sistem yöneticisi | Console'da `admins/{UID}` belgesi oluşturulur; içi boş olabilir |
| Öğrenci | Yetki gerekmez. HSD'ye üye olmayan bir hesap seçilir |

Hesapların e-postası doğrulanmış, profili tamamlanmış ve şifreyle girişi açık olmalıdır.

**Sunumdan önce, uygulama üzerinden:**

1. Öğrenci, sunumdan en az 4 saat önce 7 ve 8 numaralı etkinliklere kaydolur. Başlayan etkinliğe kayıt alınmaz.
2. HSD başkanı, 8 numaralı etkinlik başlayınca öğrenciyi "Katıldı" işaretler.

Böylece demoda 8 numaralı etkinlik tamamlandığında katılım %0'dan %75'e çıkar (4 kayıttan 3'ü).
