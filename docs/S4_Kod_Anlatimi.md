# S4 — Organizasyon görevleri

## Ne yapıldı?

Yönetici bir etkinliğe hazırlık görevleri ekler, düzenler, siler ve onaylı bir
üyeye atar. Atanan üye **Profil → Görevlerim** ekranında görevini görür ve yalnız
durumunu değiştirir. İlerleme, tamamlanan/toplam görevden hesaplanır.

## Veri: `tasks/{taskId}`

`eventId`, `clubId`, `title`, `description`, `assignedTo` (boş olabilir), `dueAt`,
`status` (`todo`, `inProgress`, `done`).

## Akış

1. Etkinlik yönetimi → **Hazırlık görevleri** (`EventTasksScreen`).
2. Ekran önce üyelikleri, sonra görevleri dinler; atanan kişinin adı onaylı
   üyelik kaydından bulunur.
3. `TaskFormScreen` doğrulanmış `EventTask` nesnesini `onSave` callback'iyle verir.
4. `TaskCard` durum çiplerini gösterir; yönetici ve üye aynı bileşeni kullanır.
5. `MyTasksScreen`, onaylı her topluluk için `clubId` + `assignedTo` sorgusu yapar.

## İlerleme

`TaskProgress`: `done / total`, görev yoksa 0 (sıfıra bölme önlenir). Sayı kayıtlı
durumlardan hesaplandığı için aynı görevi tekrar tamamlamak artırmaz.

## Güvenlik kuralları

- Yönetici yalnız kendi topluluğunun taslak/yayındaki etkinliğine görev ekler.
- Atama yalnız `memberships/{clubId_uid}` belgesi `approved` olan kişiye yapılır.
- Üye yalnız `status` alanını değiştirir; üyeliği sonlanınca okuyamaz.
- Görevi olan taslak uygulamada silinmeden önce görevleri sildirilir. Kurallar
  sorgu yapamadığı için bu şart istemcide denetlenir.

## Hocanın sorabileceği sorular

**Görevlerim neden topluluk topluluk sorgulanıyor?** Kural, üyelik belgesini
`clubId` ile bulur. Sorguda `clubId` sabit olmazsa Firestore izni kanıtlayamaz ve
sorguyu reddeder.

**Üyelik sonlanınca ne olur?** Üyelik akışı değişir, o topluluğun bölümü ekrandan
kalkar; kural da okumayı ve yazmayı reddeder.

**`diff().affectedKeys().hasOnly(['status'])` ne yapar?** Güncellemede değişen
alanları bulur; yalnız `status` değiştiyse izin verir.

**Yeni görevde kimlik nereden gelir?** `add()` otomatik kimlik üretir; düzenlemede
var olan belgeye `set()` yapılır.
