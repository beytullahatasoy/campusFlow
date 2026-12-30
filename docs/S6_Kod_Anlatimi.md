# S6 — Takvim, faaliyet raporu ve istatistikler

## Ne yapıldı?

- Takvim Firestore etkinliklerini gösterir. Yönetici **Topluluğum** filtresiyle
  taslaklar dahil kendi topluluğunun planlarını görür.
- Tamamlanan etkinliğe tek bir faaliyet raporu yazılır ve düzenlenir.
- Yönetim panelinde özet sayılar canlı hesaplanır.

## Rapor: `reports/{eventId}`

`eventId`, `clubId`, `purpose`, `activities`, `outcomes`, `evaluation`,
`updatedAt`. Belge kimliği etkinlik kimliği olduğu için ikinci rapor oluşmaz.

## İstatistikler

`ClubStats` dört listeden (üyelik, etkinlik, kayıt, görev) sayıları hesaplar.
`ClubStatsView` bu listeleri iç içe `LiveData` (StreamBuilder) ile dinler.
Katılım yüzdesi yalnız tamamlanan etkinliklerin kayıtlarından bulunur: katıldı /
bütün kayıtlar. Yoklaması alınmamış kayıt katılmamış sayılır.
Kayıt yoksa katılım yüzdesi 0, görev yoksa ilerleme 0'dır.

## Güvenlik kuralları

- Rapor yalnız yetkili yönetici tarafından, `completed` durumundaki etkinliğe
  yazılır; bütün alanlar zorunludur, silinemez.
- Rapor henüz yokken okuma yetkisi etkinliğin `clubId` değerinden denetlenir.
- Panel sorguları `clubId` ile sınırlıdır.

## Hocanın sorabileceği sorular

**Sayaçları neden veritabanında tutmadınız?** Sayaç ile kayıtlar tutarsız
kalabilir; küçük veri için listeden hesaplamak daha basit ve doğrudur.

**Yönetici takvimde taslağa dokununca ne olur?** Öğrenci detayı değil yönetim
ekranı açılır (`onPlan` callback'i).

**`whereIn` ne için kullanıldı?** Birden fazla topluluk yöneten kişinin
planlarını tek sorguda almak için.

**Rapor üniversiteye gönderiliyor mu?** Hayır, topluluğun kendi kaydıdır.
