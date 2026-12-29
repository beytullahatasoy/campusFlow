# Misafir gezinme: kod anlatımı

Uygulama artık giriş ekranıyla değil ana sayfayla açılır. Giriş yapmamış kişi
(misafir) bakabilir; bir işlem yapmak istediğinde giriş istenir.

| Misafir yapabilir | Giriş ister |
| --- | --- |
| Etkinlikleri ve detaylarını görme | Etkinliğe kayıt |
| Toplulukları görme | Favori, takip, üyelik, başkanlık başvurusu |
| Arama, filtre, takvim | Bildirimler, profil, görevler |

## Akış

1. `AuthGate`, oturum yoksa `_guestShell()` döndürür. Aynı `StudentShell`
   kullanılır; `onSignIn` doluysa ekran misafir modundadır.
2. Misafir bir işlem isterse `showSignInPrompt` alttan bir pencere açar:
   **Giriş yap** veya **Kayıt ol**.
3. Bakılan etkinlik veya topluluk `_returnEvent` / `_returnClub` içinde tutulur.
   Giriş tamamlanınca aynı sayfa yeniden açılır. Vazgeçilirse unutulur.
4. Çıkış yapınca açık sayfalar kapanır ve misafir ana sayfası görünür.

İlgili dosyalar: `lib/screens/auth/auth_gate.dart`,
`lib/screens/student/student_shell.dart`, `lib/widgets/sign_in_prompt.dart`.

## Güvenlik kuralları

Arayüzde düğmeyi gizlemek güvenlik sağlamaz. Asıl sınır `firestore.rules`
dosyasındadır:

- Topluluklar ve yayımlanmış, iptal edilmiş, tamamlanmış etkinlikler herkese açık
  okunur.
- Taslak etkinlikleri yalnız topluluk yöneticisi okur.
- Misafir hiçbir belgeye yazamaz; kayıtlar, görevler, profiller ve üyelikler
  misafire kapalıdır.

Topluluk belgesi herkese açık olduğu için içindeki `adminUids` listesi de okunur.
Listede ad veya e-posta yoktur, yalnız kullanıcı kimlikleri vardır.

## Hocanın sorabileceği sorular

**Giriş yapmadan veri nasıl okunuyor?** Kural, okuma için kimlik istemiyor:
`allow get, list: if true`. Yazma kuralları değişmedi.

**Okuma açıksa güvenlik nerede?** Açık olan yalnız duyurulmak istenen bilgidir.
Kişiye ait veriler ve tüm yazma işlemleri kimlik doğrulaması ister.

**Giriş sonrası aynı sayfaya nasıl dönülüyor?** Hedef, `AuthGate` durumunda
saklanır ve `StudentShell`'e `initialEvent` / `initialClub` olarak verilir.

**Testi var mı?** `test/guest_test.dart` misafirin gezinmesini ve giriş sonrası
dönüşü, `firestore_tests/rules.test.js` misafirin yazamadığını ve taslakları
okuyamadığını dener.
