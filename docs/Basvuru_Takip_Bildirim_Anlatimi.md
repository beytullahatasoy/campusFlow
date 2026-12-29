# Sistem yönetimi, kayıt seçimleri, takip ve bildirimler

## Roller

| Kişi | Nasıl olunur? | Ek yetki |
|---|---|---|
| Öğrenci | Kayıt | Etkinliğe kayıt, favori, takip |
| Üye | Başvurur, topluluk başkanı onaylar | Görev alır |
| Başkan | Başvurur, sistem yöneticisi onaylar | Kendi topluluğunu yönetir |
| Sistem yöneticisi | Console'da `admins/{uid}` belgesi | Başkanlık başvurularına karar |

Kayıttaki "üyesiyim" ve "başkanıyım" seçimleri **yetki vermez**, yalnız başvuru açar.

## Akışlar

- **Kayıt:** `ProfileFormScreen` seçimleri `onChoices` callback'iyle verir.
  `AuthGate` önce profili kaydeder, sonra üyelik başvurularını gönderir;
  başkanlık seçildiyse başvuru formu açılır.
- **Başvuru:** `clubRequests/{uid}` belgesi. Danışman hocanın adı ve e-postası
  istenir; sistem yöneticisi uygulama dışından doğrular.
- **Onay:** `WriteBatch` ile topluluk (yeni ya da var olan) ve başvuru birlikte
  yazılır. Kural `getAfter` ile bunu zorunlu kılar.
- **Takip:** `users/{uid}/follows/{clubId}`.
- **Bildirim:** ayrıca saklanmaz. `NotificationCenter` kayıtları dinler,
  `buildNotifications` listeyi hesaplar. Okunma zamanı
  `users/{uid}/meta/notifications` belgesindedir.

Bildirimler yalnız uygulama içindedir; telefona anlık bildirim gönderilmez
(sunucu kodu ve ücretli plan gerektirir).

## İlk sistem yöneticisi

1. Kişi uygulamaya kaydolup e-postasını doğrular.
2. Console → Authentication → Users: UID'yi kopyala.
3. Console → Firestore: `admins` koleksiyonunda belge kimliği UID olan bir belge
   ekle (örneğin `addedAt` alanıyla).
4. Uygulamada Profil ekranında **Sistem yönetimi** görünür.

## Sınırlar

- Kişi başına tek başkanlık başvurusu; onaylı kişi ikinci topluluk için
  başvuramaz.
- DPÜ e-posta alan adı kısıtlaması yoktur.

## Hocanın sorabileceği sorular

**Biri kendini başkan yapabilir mi?** Hayır. `adminUids` yalnız sistem
yöneticisi (veya Console) tarafından değiştirilir.

**`getAfter` ne yapar?** Paket uygulandıktan sonraki belgeyi okur; onay ile
topluluk yazmasının birlikte yapıldığını denetler.

**Bildirimler neden tabloda tutulmuyor?** Başkasının hesabına güvenli yazmak
için sunucu gerekir. Var olan kayıtlardan hesaplamak bunu gereksiz kılar.
