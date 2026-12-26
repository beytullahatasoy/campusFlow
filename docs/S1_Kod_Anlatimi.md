# S1 — Kod Anlatımı

Bu doküman S1 aşamasında yazılan kodun nasıl çalıştığını anlatır. Ezberlemek yerine, her bölümü okurken ilgili dosyayı açıp satırları takip edin.

## 1. Büyük resim

```
main()
 └─ StartupScreen        Firebase'i başlatır
     └─ AuthGate         Kullanıcının durumuna bakar
         ├─ LoginScreen → RegisterScreen / ForgotPasswordScreen
         ├─ VerifyEmailScreen     e-posta doğrulanmadıysa
         ├─ ProfileFormScreen     profil eksikse
         └─ StudentShell          her şey tamamsa
```

Katmanlar:

```
Ekranlar (lib/screens)  →  Servisler (lib/services)  →  Firebase
         ↑                          ↓
         └──── Modeller (lib/models) ────┘
```

Ekranlar Firebase'i doğrudan çağırmaz. Giriş işleri `AuthService`, profil işleri `ProfileService` üzerinden yapılır.

## 2. Firebase nedir, neden kullanıyoruz?

Firebase, Google'ın hazır sunucu hizmetidir. Kendi sunucumuzu yazmadan şunları kullanırız:

- **Authentication:** kayıt, giriş, şifre sıfırlama. Şifreler Firebase'de saklanır, biz görmeyiz.
- **Cloud Firestore:** veritabanı.
- **Security Rules:** veritabanında kimin ne yapabileceğini sunucu tarafında denetleyen kurallar.

Alternatif, ayrı bir REST sunucusu yazmaktı. Proje planı bunu kapsam dışı bırakıyor.

## 3. Firebase nasıl başlatılıyor? `main.dart`

```dart
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(
    const CampusFlowApp(
      home: StartupScreen(initialize: initializeFirebase, child: AuthGate()),
    ),
  );
}
```

- `ensureInitialized()`: Flutter ile telefonun yerel kodu arasındaki bağlantıyı kurar. Eklentiler (Firebase gibi) bu bağlantı olmadan çalışmaz.
- `initializeFirebase()`: `Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform)` çağırır. `firebase_options.dart` FlutterFire CLI tarafından üretilmiştir; Android ve Web için ayrı kimlikler içerir. Bu değerler gizli parola değildir, uygulamanın hangi projeye bağlanacağını söyler. Güvenliği kurallar sağlar.
- `_useEmulator`: `--dart-define=USE_FIREBASE_EMULATOR=true` ile çalıştırılırsa bilgisayardaki sahte Firebase'e bağlanır.

`StartupScreen` (`screens/auth/startup_screen.dart`) başlatmayı bir `FutureBuilder` ile bekler. Hata olursa uygulamaya girilmez, "Tekrar dene" gösterilir. `Future` bir değişkende (`_ready`) tutulur; `build()` içinde oluşturulsaydı her çizimde Firebase yeniden başlatılmaya çalışılırdı.

## 4. StatelessWidget ve StatefulWidget

- **StatelessWidget:** Kendi içinde değişen bilgisi yoktur. Ne verilirse onu çizer. Örnek: `AppButton`, `AuthPage`, `CampusFlowApp`.
- **StatefulWidget:** Zamanla değişen bilgiyi bir `State` sınıfında tutar. Örnek: `LoginScreen` (yükleniyor mu, hata var mı), `PasswordField` (şifre gizli mi).

`State` sınıfının yaşam döngüsü: `initState()` bir kez çalışır (hazırlık), `build()` her değişiklikte çalışır (çizim), `dispose()` ekran kapanırken çalışır (temizlik). `TextEditingController` ve `Timer` nesnelerini `dispose()` içinde kapatırız; yoksa bellekte kalırlar.

## 5. `setState` ne işe yarar?

Değişkeni değiştirip Flutter'a "bu ekranı yeniden çiz" der.

```dart
onPressed: () => setState(() => _hidden = !_hidden),   // password_field.dart
```

`setState` olmadan değişken değişir ama ekran eski halinde kalır.

## 6. `Future`, `async`, `await`

İnternet işlemleri zaman alır. `Future`, "sonucu sonra gelecek işlem" demektir. `await`, sonucu beklerken arayüzü dondurmaz.

`register_screen.dart` içindeki kalıp bütün formlarda aynıdır:

```dart
if (_busy || !_formKey.currentState!.validate()) return;  // çift tıklama ve hatalı form
setState(() { _busy = true; _error = null; });
try {
  await widget.authService.register(...);
} catch (error) {
  if (mounted) setState(() => _error = errorMessage(error));
} finally {
  if (mounted) setState(() => _busy = false);
}
```

- `try/catch`: hata olursa uygulama çökmez, Türkçe mesaj gösterilir.
- `finally`: başarılı da olsa hatalı da olsa yükleniyor durumu kapanır.
- `mounted`: `await` beklerken ekran kapanmış olabilir. Kapanmış ekranda `setState` çağırmak hatadır.

## 7. `AuthGate` nedir?

Uygulamanın kapısıdır (`screens/auth/auth_gate.dart`). Hangi ekranın açılacağına yalnızca burada karar verilir. `build()` metodu sırayla sorar:

1. Oturum bilgisi geldi mi? Gelmediyse yükleniyor.
2. `user == null` mı? → `LoginScreen`
3. `!user.emailVerified` mi? → `VerifyEmailScreen`
4. Profil var ve tam mı? Değilse → `ProfileFormScreen`
5. Hepsi tamam → `StudentShell`

Ekranlar birbirine `Navigator.push` ile "giriş yaptım, ana sayfaya git" demez. Giriş başarılı olunca Firebase kullanıcı akışı yeni değer yayınlar, `AuthGate` bunu dinler ve kendisi ekran değiştirir.

```dart
_subscription = _auth.userChanges.listen(_onUserChanged);
```

## 8. `Stream` ve `StreamBuilder`

`Future` tek sonuç verir. `Stream` zaman içinde birden çok değer verir.

- `AuthGate`, kullanıcı akışını `listen` ile dinler (çünkü değişimde açık sayfaları kapatmak gibi bir iş de yapar).
- Profil belgesini `StreamBuilder` ile dinler. Profil düzenlenip kaydedilince Firestore yeni değeri gönderir ve ana ekran kendiliğinden güncellenir; elle "yenile" demek gerekmez.

`snapshot` durumları: `waiting` (henüz veri yok), `hasError` (hata), aksi halde `snapshot.data`.

## 9. Firebase Authentication nasıl çalışır?

`services/auth_service.dart`:

| Metot | Firebase çağrısı |
|---|---|
| `register` | `createUserWithEmailAndPassword`, sonra `updateDisplayName` |
| `signIn` | `signInWithEmailAndPassword` |
| `sendEmailVerification` | `currentUser.sendEmailVerification` |
| `checkEmailVerified` | `currentUser.reload`, sonra `getIdToken(true)` |
| `sendPasswordReset` | `sendPasswordResetEmail` |
| `signOut` | `signOut` |

Firebase oturumu cihazda saklar; uygulama yeniden açılınca tekrar şifre sorulmaz.

`AuthUser` sınıfı, Firebase'in büyük `User` nesnesinden yalnızca ihtiyacımız olan dört bilgiyi taşır. Bunun bir yararı da testlerde sahte kullanıcı oluşturabilmek.

## 10. UID nedir?

Firebase'in her hesaba verdiği benzersiz kimliktir. E-posta değişebilir, UID değişmez. Profil belgesinin adı UID'dir: `users/{uid}`. Güvenlik kuralı "istek yapanın UID'si belge adıyla aynı mı?" diye bakar.

## 11. E-posta doğrulama

1. Kayıttan sonra `VerifyEmailScreen` açılır ve bağlantıyı gönderir.
2. Kullanıcı e-postadaki bağlantıya tıklar. Doğrulama Firebase sunucusunda olur; telefondaki bilgi henüz eskidir.
3. "E-postamı doğruladım" → `reload()` hesabı sunucudan yeniler.
4. `getIdToken(true)` yeni **kimlik token'ı** alır.

Token nedir? Firebase'in verdiği, "ben şu kullanıcıyım, e-postam doğrulandı" bilgisini taşıyan imzalı bir belgedir. Güvenlik kuralları telefondaki değişkene değil bu token'a bakar. Token yenilenmezse ekran "doğrulandı" sanır ama veritabanı reddeder. `AuthGate._openProfile` bu yüzden profili okumadan önce token'ı yeniler.

"Tekrar gönder" düğmesi 60 saniyelik bir `Timer.periodic` ile kilitlenir.

## 12. Firestore: koleksiyon ve belge

Firestore tablo yerine **koleksiyon** ve **belge** kullanır. Belge, alan–değer çiftlerinden oluşur.

```
users                      (koleksiyon)
 └─ 8fKq...  (belge, adı = UID)
     ├─ displayName: "Ayşe Yılmaz"
     ├─ email: "ayse@..."
     ├─ university: "Kütahya Dumlupınar Üniversitesi"
     ├─ department: "Bilgisayar Mühendisliği"
     ├─ year: 3                     (0 = Hazırlık)
     ├─ interests: ["Müzik"]
     ├─ createdAt: Timestamp
     └─ updatedAt: Timestamp
```

Şifre hiçbir zaman Firestore'a yazılmaz.

## 13. Model sınıfları, `fromMap` ve `toMap`

Firestore veriyi `Map<String, dynamic>` olarak verir. `map['yeer']` gibi bir yazım hatası ancak çalışırken fark edilir. Model sınıfı (`UserProfile`) ile `profile.year` yazarız ve hata derlemede yakalanır.

- `fromMap`: veritabanından gelen Map → Dart nesnesi.
- `toMap`: Dart nesnesi → veritabanına yazılacak Map.

`UserProfile.fromMap` her alanın türünü kontrol eder:

```dart
year: year is int ? year : -1,
```

Belge eksik veya bozuksa uygulama çökmez; `isComplete` `false` olur ve kullanıcıdan profili tamamlaması istenir.

## 14. `Timestamp` dönüşümü

Firestore tarihleri kendi `Timestamp` türüyle saklar, Dart `DateTime` kullanır. Model Firebase'den habersiz kalsın diye dönüşüm serviste yapılır:

```dart
value is Timestamp ? value.toDate() : value      // ProfileService.fromFirestore
```

Yazarken `FieldValue.serverTimestamp()` kullanılır: saati telefon değil sunucu yazar. Telefonun saati yanlış olabilir veya bilerek değiştirilebilir.

## 15. `ProfileService`: okuma ve kaydetme

**Okuma** (`watch`): `snapshots()` belgeyi canlı izler. Bir incelik var: internet yokken Firestore boş önbelleğinden "belge yok" diyebilir. Buna inansaydık kayıtlı kullanıcıya "profilini tamamla" derdik. Bu yüzden:

```dart
.where((snapshot) => snapshot.exists || !snapshot.metadata.isFromCache)
```

Yani "yok" cevabına yalnızca sunucu söylerse inanırız. Cevap gecikirse 10 saniye sonra "Tekrar dene" görünür (`SlowLoadingScreen`).

**Kaydetme** (`save`): `runTransaction` önce belgeyi okur, sonra yazar. Böylece ilk `createdAt` korunur ve internet yoksa işlem hata verir. `.timeout` ile 15 saniyeden uzun beklenmez.

## 16. Security Rules (`firestore.rules`)

Arayüzde düğme gizlemek güvenlik değildir; biri veritabanına doğrudan istek gönderebilir. Kurallar sunucuda çalışır ve izin verilmeyen her şeyi reddeder.

- `isVerified()`: oturum var ve token'da `email_verified` doğru.
- `isOwner(userId)`: ayrıca UID belge adıyla aynı.
- `allow get`: yalnızca kendi belgesini okuyabilir. `list` izni olmadığı için kullanıcılar listelenemez.
- `hasAll` / `hasOnly`: alanlar tam olarak bu sekizi olmalı. `isAdmin` gibi bir alan eklenemez.
- `data.email == request.auth.token.email`: başkasının adresi yazılamaz.
- `createdAt == resource.data.createdAt`: `resource` eski belge, `request.resource` yazılmak istenen belgedir.
- Silme izni yok; diğer koleksiyonlar kapalı.

Kurallar `firestore_tests/rules.test.js` ile emülatörde denenir. **Kurallar Firebase projesine ayrıca yüklenmelidir (deploy); dosyanın depoda olması yetmez.**

Yönetici yetkisi ileride `clubs/{clubId}.adminUids` listesiyle verilecek ve bu liste yalnızca Firebase Console'dan yazılacak.

## 17. Çıkış yapınca ne olur?

1. `AuthService.signOut()` → Firebase oturumu silinir (Android'de Google hesabı seçimi de sıfırlanır).
2. Kullanıcı akışı `null` yayınlar.
3. `AuthGate` üstte açık sayfaları kapatır (`popUntil`), profil akışını bırakır.
4. `LoginScreen` çizilir. `StudentShell` yok edildiği için favoriler de silinir ve geri tuşuyla dönülemez.

## 18. Google ile giriş

Web ve Android farklıdır (`AuthService.signInWithGoogle`):

- **Web:** `signInWithPopup(GoogleAuthProvider())`. Firebase bir açılır pencere gösterir.
- **Android:** `GoogleSignIn.instance.authenticate()` telefondaki hesap seçiciyi açar, bize bir `idToken` verir. `GoogleAuthProvider.credential(idToken:)` ile bunu Firebase'e veririz.

Kullanıcı vazgeçerse metot `false` döner, hata sayılmaz. İlk girişte profil belgesi olmadığı için `AuthGate` profil tamamlama ekranını açar. Belge varsa hiçbir şey yazılmaz.

## 19. Hesap ayarları, favoriler ve gezinme

**Şifre değiştirme** (`AuthService.changePassword`): önce `reauthenticateWithCredential` ile mevcut şifre doğrulanır, sonra `updatePassword` çağrılır. Firebase hassas işlemlerde yakın zamanda giriş ister; açık kalmış bir telefondan şifre değiştirilemesin diye. Google hesabının Firebase'de şifresi olmadığı için bu seçenek gösterilmez (`AuthUser.hasPassword`).

**Çıkış onayı** (`widgets/confirm_sign_out.dart`): `showDialog` bir `Future<bool>` döndürür. Onay `AuthGate._signOut` içinde sorulduğu için bütün çıkış düğmeleri aynı davranır.

**Favoriler** (`models/favorites.dart`): `ValueNotifier<Set<String>>`. Her kalp düğmesi `ValueListenableBuilder` ile dinler; bir yerde eklenen favori diğer ekranlarda da dolu görünür. Nesne `StudentShell`'in State'inde durur, `StudentShell`'e `ValueKey(user.uid)` verildiği için başka hesap girince sıfırdan oluşur.

**Aynı sayfayı iki kez açmama** (`StudentShell._push`): açık sayfanın anahtarı bir `Set` içinde tutulur.

**Geri tuşu:** `PopScope` ana sekmede değilken çıkışı engeller ve ana sekmeye döner.

**Responsive:** genişlik 1000 pikselden büyükse alt menü yerine `NavigationRail` kullanılır; kart sütun sayısı `LayoutBuilder` ile belirlenir.

**Takvim:** hazır `CalendarDatePicker` etkinlik günlerini işaretleyemediği için ay ve hafta görünümü 7'şerli satırlarla çizilir.

## 20. S1 öncesi düzeltilen davranışlar

- **Saat:** `StudentShell`, `ValueNotifier<DateTime>` tutar ve 30 saniyede bir günceller.
- **Durum etiketi:** `CampusEvent.statusLabel(now)` → Yaklaşan / Devam ediyor / Sona erdi / İptal edildi.
- **Arama:** `turkishSearchKey` hem aranan hem aranılan metni sadeleştirir ("Fotoğraf" → "fotograf").
- **Doğrulama:** kurallar `utils/validators.dart` içinde; hata varsa mesaj, yoksa `null` döner.

## 21. Dosyalar ve kimlerle konuştukları

| Dosya | Görevi | İletişim |
|---|---|---|
| `main.dart` | Uygulamayı ve Firebase'i başlatır | `StartupScreen`, `AuthGate` |
| `screens/auth/startup_screen.dart` | Başlatmayı bekler, hata gösterir | `main.dart`, `StatusScreen` |
| `screens/auth/auth_gate.dart` | Ekran seçimi | İki servis, tüm auth ekranları, `StudentShell` |
| `screens/auth/login_screen.dart` | Giriş | `AuthService` |
| `screens/auth/register_screen.dart` | Kayıt | `AuthService` |
| `screens/auth/forgot_password_screen.dart` | Sıfırlama e-postası | `AuthService` |
| `screens/auth/verify_email_screen.dart` | Doğrulama ve bekleme süresi | `AuthService`, `AuthGate` (`onVerified`) |
| `screens/auth/profile_form_screen.dart` | Profil tamamlama ve düzenleme | `AuthGate` (`onSave`) |
| `screens/student/account_settings_screen.dart` | Giriş yöntemi, şifre, çıkış | `AuthGate`, `ChangePasswordScreen` |
| `screens/student/change_password_screen.dart` | Şifre değiştirme | `AuthService` |
| `models/favorites.dart`, `widgets/favorite_button.dart` | Favori listesi ve kalp düğmesi | `StudentShell`, etkinlik kartları |
| `services/auth_service.dart` | Authentication işlemleri | Firebase Auth, Google Sign-In |
| `services/profile_service.dart` | `users` okuma/yazma | Firestore, `UserProfile` |
| `utils/validators.dart` | Form kuralları | Formlar |
| `utils/error_messages.dart` | Hata kodu → Türkçe mesaj | Formlar, `AuthGate` |
| `widgets/auth_page.dart` | Ortak form yerleşimi | Auth ekranları |
| `widgets/password_field.dart` | Göster/gizle şifre alanı | Giriş, kayıt |
| `widgets/status_screen.dart` | Yükleme ve hata görünümü | `StartupScreen`, `AuthGate` |
| `data/sample_clubs.dart`, `sample_events.dart` | Henüz örnek olan veriler | `AuthGate` → `StudentData` |

## 22. Testler

Testler gerçek Firebase'e bağlanmaz. `test/fakes.dart` içindeki `FakeAuthService implements AuthService` gerçek servisin yerine geçer; `AuthGate` servisleri constructor ile aldığı için bu mümkün.

```sh
flutter test
```

```sh
cd firestore_tests && npm install && npm test
```

## 23. Hocanın sorabileceği 25 soru

**1. Neden `ensureInitialized()` çağırıyorsunuz?**
Firebase eklentisi telefonun yerel koduyla konuşur. Bu kanal `runApp` öncesinde kendiliğinden hazır olmayabilir.

**2. Firebase başlamazsa ne olur?**
`StartupScreen` hata ve "Tekrar dene" gösterir. Uygulamaya girilmez.

**3. `AuthGate` neden var?**
Yetki kontrolü tek yerde dursun diye. Her ekran ayrı ayrı "giriş yapılmış mı?" diye bakmaz.

**4. Giriş başarılı olunca ana sayfaya nasıl geçiliyor? `Navigator.push` görmüyorum.**
`AuthGate` kullanıcı akışını dinliyor. Değer değişince `setState` ile başka ekran döndürüyor.

**5. `Future` ile `Stream` farkı nedir?**
`Future` bir kez sonuç verir (giriş işlemi). `Stream` sürekli değer verir (oturum durumu, profil belgesi).

**6. `FutureBuilder` ve `StreamBuilder` nerede kullanıldı?**
`FutureBuilder`: Firebase başlatma. `StreamBuilder`: profil belgesi.

**7. `Future`'ı neden `build()` içinde oluşturmadınız?**
`build()` defalarca çalışır; her seferinde işlem baştan başlardı.

**8. `mounted` kontrolü neden var?**
`await` sırasında ekran kapanabilir. Kapalı ekranda `setState` hata verir.

**9. `dispose()` içinde ne yapıyorsunuz?**
Controller, `Timer` ve akış aboneliğini kapatıyoruz; bellek sızıntısını önlüyoruz.

**10. Şifreyi nerede saklıyorsunuz?**
Hiçbir yerde. Firebase Authentication'a gönderiyoruz; Firestore'a yazmıyoruz, kurallar da fazladan alanı reddediyor.

**11. UID neden e-posta yerine belge adı?**
Benzersizdir, değişmez ve kurallarda `request.auth.uid` ile doğrudan karşılaştırılır.

**12. Doğrulamadan sonra token'ı neden yeniliyorsunuz?**
Eski token'da `email_verified: false` yazar ve kurallar token'a bakar.

**13. `reload()` ne yapar?**
Kullanıcı bilgisini sunucudan tekrar çeker.

**14. Doğrulanmamış biri uygulamayı değiştirip ana ekranı açarsa veriye erişebilir mi?**
Hayır. Kural `email_verified == true` ister ve sunucuda denetlenir.

**15. Başka birinin profilini okuyabilir miyim?**
Hayır. `request.auth.uid == userId` şartı sağlanmaz. Test: `nobody can touch another profile`.

**16. Kullanıcı kendini yönetici yapabilir mi?**
Hayır. `hasOnly` fazladan alanı reddeder, `clubs` koleksiyonu da tamamen kapalı.

**17. `fromMap` içinde neden tür kontrolü var?**
Belge elle değiştirilmiş veya eksik olabilir. `as String` kullansaydık uygulama çökerdi.

**18. Neden `serverTimestamp()`?**
Cihaz saati yanlış olabilir. Kural da `request.time` ile eşitlik istiyor.

**19. İnternet yokken profil kaydederseniz ne olur?**
Transaction hata verir veya 15 saniyede zaman aşımına uğrar; mesaj gösterilir, form dolu kalır.

**20. "Şifremi unuttum" neden hep aynı mesajı veriyor?**
"Bu e-posta kayıtlı değil" demek, kimin hesabı olduğunu yabancılara açıklar.

**21. Yanlış şifre ile olmayan e-posta için mesaj neden aynı?**
Aynı sebep: hangi bilginin yanlış olduğunu söylemiyoruz.

**22. Çift tıklama nasıl engelleniyor?**
`_busy` bayrağı: işlem sürerken metot hemen döner ve düğme devre dışıdır.

**23. `GlobalKey<FormState>` ne işe yarıyor?**
`validate()` çağrısıyla formdaki bütün `validator` fonksiyonlarını birden çalıştırır.

**24. Testlerde Firebase olmadan giriş akışını nasıl deniyorsunuz?**
Sahte servisleri `AuthGate`'e constructor ile veriyoruz.

**25. Etkinlik ve topluluklar da Firestore'da mı?**
Hayır. Henüz örnek veridir ve ana sayfada bu belirtilir. Katılım formu kayıt oluşturmaz, favoriler uygulama kapanınca silinir.
