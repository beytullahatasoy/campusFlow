# S5 — Etkinlik kaydı ve manuel yoklama

## Ne yapıldı?

Örnek katılım formunun yerini gerçek kayıt aldı. Öğrenci başlamamış, yayındaki
etkinliğe kayıt olur ve başlangıçtan önce iptal edebilir. Yönetici katılımcıları
görür ve **katıldı / katılmadı** işaretler.

## Veri: `registrations/{eventId_uid}`

`eventId`, `clubId`, `userId`, `displayName`, `attendance`
(`unmarked`, `present`, `absent`), `createdAt`.

Belge kimliği etkinlik ve öğrenciden türetilir; bu yüzden çift tıklama veya iki
cihaz iki kayıt oluşturamaz. Ayrıca düğme işlem sürerken kapalıdır.

## Akış

- `RegistrationCard` (etkinlik detayı) öğrencinin kayıtlarını canlı dinler.
- `MyRegistrationsScreen` (Profil → Katılımlarım) yoklama sonucunu salt okunur
  gösterir. Takvimdeki **Katılımlarım** filtresi de aynı kayıtları kullanır.
- `ParticipantsScreen` (etkinlik yönetimi) sayıları ve katılımcıları gösterir.
  Yoklama yalnız etkinlik başladıktan sonra ve tamamlanana kadar açıktır.

## Güvenlik kuralları

- Oluşturma: kendi UID'in, profildeki adın, `unmarked`, etkinlik yayında ve
  başlamamış. Saat denetimi sunucu saatiyle (`request.time`) yapılır.
- Silme: yalnız kendi kaydın ve etkinlik başlamadan.
- Güncelleme: yalnız yetkili yönetici, yalnız `attendance` alanı.

## Hocanın sorabileceği sorular

**Cihaz saati geri alınırsa kayıt olunabilir mi?** Düğme görünebilir ama kural
sunucu saatine baktığı için yazma reddedilir.

**Öğrenci yoklamasını değiştirebilir mi?** Hayır; `update` yalnız yöneticiye açık.

**İptal edilen etkinliğin kayıtları silinir mi?** Hayır, arşiv olarak kalır ve
listede "İptal edildi" görünür.

**Demo için yoklama nasıl gösterilir?** Birkaç dakika sonra başlayan etkinlik
yayımlanır, öğrenci kayıt olur, saat gelince yönetici işaretler.
