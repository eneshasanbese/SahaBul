# [07] Hesap Ekranları

## 1. Amaç ve kapsam

- **Hedef:** Kişi telefondan kaydolur, giriş yapar, parolasını sıfırlar, hesap bilgilerini ve temayı değiştirir, çıkış yapar. Uygulama kapatılıp açılınca oturum sürer; oturum düşünce Giriş ekranı nedeniyle birlikte açılır.
- **Karşılanan gereksinimler:** FR-01, FR-02, FR-03, FR-04, FR-05, FR-06, FR-07, FR-08, FR-74
- **Kapsam dışı:**
  - Daveti kabul et ve Çalışanlar ekranları → 31; İşletmem → 13. Bu prompt yalnız onları açan düğme ve satırları yazar, geçici ekran açılır
  - Saha sayfasındaki "Giriş yap" penceresi → 21; bu prompt girişten sonra dönülecek adresi destekler
  - FCM anahtarının oturum açılınca kaydedilmesi, çıkışta silinmesi → 38

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/04-mobile-foundation.md`, `05-mobile-components.md`, `06-account-api.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `SessionProvider`, `SessionUser`, `ThemeProvider`, `ApiClient`, `AppRouter`, `AppRoutes`, `screenBuilders`, `RefreshOnReturn`, `TestApp`
  - 05 → `FormBody`, `InnerHeader`, `StepLine`, alanlar, düğmeler, satırlar, pencereler, `AppStrip`, `StatusView`, `ActionState`, `FormErrors`, `Formats`, `TurkishText`
  - 06 → 11 adresli hesap API'si ve hata kodları
- **Diğer modüllere verdikleri:**
  - `SessionUser`'ın ad, e-posta ve telefonu → adı gösteren ekranlar
  - `FieldRules` → ad, e-posta, telefon veya parola isteyen formlar (13, 16, 31)
  - `FormProvider`, `StepFormProvider`, `FormSender` → form gönderen sonraki ekranlar
  - `Countdown` → 22'deki ödeme süresi
  - `AppRoutes.loginThen`, `registerThen` → 21
  - `FakeApi` → sonraki bütün ekran testleri
  - `AuthRepository` ve oturum açma akışı → 31

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | 2. Alt menü (ilk ekranlar ve geçiş kuralları), Ortak bileşenler, 4. Ortak durumlar (Açılış, Oturum düşmesi, İşlem hatası), 5. Hesap ekranları: ortak alan hataları, Ekran 1, 2, 3, 5 |
| [docs/02](../02-functional-requirements.md) | FR-01 – FR-08, FR-74 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Mobil), 5. API ve hata kuralları (Mobil istekler dahil), 6. Oturum |
| [docs/06](../06-authentication-authorization.md) | 1. Roller, 2. Hesap durumları |
| [06](06-account-api.md) | 5. Teknik sözleşme: API ve hata kodları |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `android/app/src/main/res/values/colors.xml`, `values-night/colors.xml` | yeni | `launch_background`: Açılış zemininin açık ve karanlık rengi |
| `android/app/src/main/res/values/styles.xml`, `values-night/styles.xml` | değişecek | `LaunchTheme`'in `windowBackground` değeri `@color/launch_background`; artık kullanılmayan `drawable/launch_background.xml` ve `drawable-v21/launch_background.xml` silinir |
| `lib/app.dart` | değişecek | `builder`'da `AppFrame`'in içine `SessionGate` |
| `lib/core/routing/app_routes.dart` | değişecek | `loginThen`, `registerThen` |
| `lib/core/routing/screen_builders.dart` | değişecek | 1, 2, 3 ve 5. ekranlar |
| `lib/core/field_rules.dart` | yeni | Ad, e-posta, telefon, yeni parola ve kod kontrolü |
| `lib/core/countdown.dart` | yeni | Saniyelik geri sayım |
| `lib/core/form_provider.dart`, `step_form_provider.dart` | yeni | Formun gönderilmesi ve hataları; adımlı form |
| `lib/models/session_user.dart` | değişecek | `fullName`, `email`, `phone`, `fromJson`; `UserRole`'e Türkçe ad ve `fromCode` |
| `lib/models/registration_form.dart` | yeni | Kayıt formunun değerleri; ad ve e-postanın kenar boşluklarını atar |
| `lib/repositories/auth_repository.dart`, `account_repository.dart` | yeni | 06'nın `/api/auth` ve `/api/account` adresleri |
| `lib/providers/session_provider.dart` | değişecek | `start`, `startState`, `takeExpired` |
| `lib/providers/login_provider.dart`, `register_provider.dart`, `password_reset_provider.dart`, `account_provider.dart` | yeni | Ekranların durumu |
| `lib/widgets/session_gate.dart` | yeni | Oturum belli olana kadar açılış görünümü |
| `lib/widgets/account/login_header.dart`, `splash_view.dart`, `brand_spinner.dart`, `profile_header.dart` | yeni | Giriş başlığı, Açılış görünümü, Yükleniyor işareti, Profil başı |
| `lib/widgets/account/new_code_link.dart` | yeni | "Yeni kod iste" bağlantısı ve kalan süre; Kayıt ve Parola sıfırlama kullanır |
| `lib/screens/form_sender.dart` | yeni | Form sayfalarının gönderme ve şerit davranışı |
| `lib/screens/account/login_screen.dart`, `register_screen.dart`, `password_reset_screen.dart`, `account_screen.dart` | yeni | Dört ekran |
| `lib/screens/account/step_scaffold.dart` | yeni | Adımlı formun sayfası: iç başlık, "1/2", ilerleme çizgisi, geri tuşu |
| `lib/screens/account/account_sheets.dart` | yeni | Ad, telefon, parola ve tema pencereleri |
| `test/support/fake_api.dart` | yeni | `ApiClient`'a `adapter` olarak verilen sahte `HttpClientAdapter` |
| `test/support/form_tester.dart`, `test_clock.dart` | yeni | Alanı başlığıyla bulup dolduran ve hatasını okuyan yardımcı; `Countdown.now`'u testin saatine bağlayan yardımcı |
| `test/support/test_app.dart` | değişecek | İsteğe bağlı `FakeApi` alır; `screens` verilen testte adresler o ekranları açar |
| `test/support/account_screens.dart` | yeni | `accountScreens`: `screenBuilders`'ın dört hesap ekranı. Hesap testleri `screens` olarak bunu verir; diğer adresler istek göndermeyen geçici ekran açar, sayılan istekler yalnız hesap ekranlarınındır |
| `test/support/gallery.dart` | değişecek | Dört yeni bileşen |
| `test/core/field_rules_test.dart`, `test/core/countdown_test.dart`, `test/models/session_user_test.dart`, `test/screens/account/` | yeni | 9. bölümdeki testler |

## 5. Teknik sözleşme

- **Paketler, ortam değişkenleri, migration:** Yok.
- **API:** Yeni adres yok; [06'nın 5. bölümündeki](06-account-api.md#api) adresler kullanılır.

### Oturumun başlaması

- **`SessionProvider.start(loadUser)`:** Saklanan anahtarı okur. Anahtar yoksa biter; varsa `loadUser()` (`GET /api/account`) ile kişiyi ister. `startState`:

  | Durum | Ne zaman | `SessionGate` ne çizer |
  |---|---|---|
  | `Starting` | Başlangıç ve istek sürerken | Açılış görünümü |
  | `StartFailed(error)` | Bağlantı veya sunucu hatası; anahtar silinmez | O hatanın `StatusView`'ı; "Yeniden dene" `start`'ı yeniden çağırır |
  | `Started` | Anahtar yok, kişi geldi veya 401 geldi | Uygulama |

- **`SessionGate(child)`:** `initState`'te `start`'ı çağırır. `Started` olmadan `child`'ı (yönlendiriciyi) ağaca koymaz; böylece Giriş ekranı bir an görünüp kaybolmaz.
- **`takeExpired()`:** `expired` değerini döndürür ve `false` yapar. Giriş ekranı ilk açıldığında bunu okur; `true` ise oturum düşmesi şeridini gösterir.
- **`SessionUser`:** `AccountResponse`'un beş alanını tutar. Eşitlik bütün alanlara bakar; bilgiler aynıysa `updateUser` haber vermez. `fromJson` beklenmeyen veride `ServerError` fırlatır.
- **`UserRole` adları:** docs/06'daki rol adları. Rol etiketi bunu yazar. `UserRole.fromCode(kod)` tanınmayan kodda `ServerError` fırlatır; rol taşıyan bütün cevaplar bununla okunur.

### Girişten sonra dönülecek adres

- `AppRoutes.loginThen('/pitches/5?date=…')` → `/login?returnTo=<kodlanmış adres>`; `registerThen` aynısını `/register` için yapar.
- Giriş ekranı `returnTo`'yu `session.open`'a ve "Kayıt ol" bağlantısına aktarır; kayıt ekranı da `session.open`'a verir. Adresin role açık olup olmadığına 04'teki `AppRouter` bakar.

### Repository'ler

| Sınıf | Metotlar |
|---|---|
| `AuthRepository` | `register(form)` → kalan saniye; `verifyRegistration(email, code, password)` ve `login(email, password)` → anahtar ve `SessionUser`; `logout()`; `requestReset(email)`; `verifyReset(email, code)`; `confirmReset(email, code, password)` |
| `AccountRepository` | `get()`, `changeName(ad)`, `changePhone(telefon)` → `SessionUser`; `changePassword(mevcut, yeni)` |

Ekran, provider'ını oluştururken repository'yi `ApiClient`'tan üretir; bu iki repository uygulama genelinde durmaz.

### Form gönderme

- **`FormProvider`:** Bir `ActionState` ve bir `FormErrors` taşır, ikisinin değişikliğini kendi dinleyicilerine duyurur.
  - `send(kontroller, istek)`: `kontroller`, alan adı → hata yazısı veya `null` eşlemesidir. Eski alan hatalarının hepsi silinir; hatalı alan varsa yazıları konur ve istek gönderilmez. İstek sürerken yeniden çağrılırsa bir şey yapmaz. Başarılıysa `true` döndürür.
  - `ApiError`'ın `fieldErrors`'ı alanlara yazılır. Alt sınıf, koda özel alan hatasını `fieldErrorsOf(hata)` ile verir.
  - `failure`: alanlara yazılmayan hata. Sayfa şeritte, pencere ana düğmenin üstünde gösterir.
  - Form kapandıktan sonra gelen hata yok sayılır.
- **`StepFormProvider(alan → adım)`:** `FormProvider`'dan türer; `step`, `openStep(adım)`, `back()`. Alan hatası gelince hatalı alanların en küçük adımını açar. `INVALID_CODE`'u `code` alanının hatası yapar.
- **`FormSender`:** Form sayfalarının `State`'ine eklenen mixin. `send(form, istek, {errorText})` klavyeyi kapatır, isteği çalıştırır, `failure` varsa şeridi gösterir; `errorText` koda özel şerit yazısını verir. "Yeniden dene" formu alanlarda o an yazan değerlerle yeniden gönderir; ilk denemenin değerleri saklanmaz.
- **`StepScaffold(form, titles, builder)`:** Adım değişince yeni adım en üstten başlar.

### Provider'lar

İlk provider `FormProvider`'dan, sonraki ikisi `StepFormProvider`'dan türer; form pencerelerinin her biri kendi `FormProvider`'ını kullanır. Alanlar `FieldRules` ile kontrol edilir.

| Provider | Tuttuğu durum | İşlemler |
|---|---|---|
| `LoginProvider` | — | `submit(email, password)`, `fieldChanged(alan)` |
| `RegisterProvider` | adım (1–2), form, `Countdown` | `submit(form)`, `requestCode()`, `verify(code)`, `back()` |
| `PasswordResetProvider` | adım (1–3), e-posta, kod, `Countdown` | `requestCode(email)`, `verify(code)`, `confirm(password)`, `back()` |
| `AccountProvider` | çıkışın `ActionState`'i | `refresh()`, `changeName`, `changePhone`, `changePassword`, `logout()` |

- **`FieldRules`:** `name`, `email`, `phone`, `newPassword`, `code`; hata yazısını veya `null` döndürür. Kurallar 06'daki doğrulama tablosuyla aynıdır: harf `\p{L}` (`unicode: true`), üst sınır `utf8.encode(parola).length`.
- **`Countdown`:** `start(saniye)`, `startUntil(bitiş)`, `seconds`, `label` ("0:45", "4:32"). Bitiş zamanını tutar, her saniye haber verir; uygulama arka planda kalsa da kalan süre doğrudur. Saati değiştirilebilen `Countdown.now` işlevinden okur (varsayılanı `DateTime.now`).
- **Yeni kod:** Kayıtta `requestCode()` aynı formla `register`'ı yeniden çağırır; süre cevaptaki `resendAfterSeconds`'tır. Parola sıfırlamada cevap süre taşımaz, 60 saniye başlatılır.

### Hataların gösterilmesi

Yazılar docs/05'tedir. Tabloda olmayan hatalarda 05'teki genel kural geçerlidir.

| Ekran | Kod | Görünüm |
|---|---|---|
| 1 | `INVALID_CREDENTIALS`, `ACCOUNT_LOCKED`, `ACCOUNT_UNVERIFIED`, `ACCOUNT_PASSIVE`, `ACCOUNT_SUSPENDED` | İki alan da hatalı; e-postanın `error`'ı boş metin, yazı parolanın altında. Alanlardan biri değişince ikisi de düzelir |
| 2 | `EMAIL_ALREADY_REGISTERED`, `PHONE_ALREADY_REGISTERED` | `fieldErrors` alanlara yazılır. 2. adımda gelirse 1. adıma dönülür |
| 2 | `EMAIL_NOT_SENT` | Bulunulan adımda kalınır; şerit "Kod gönderilemedi.", "Yeniden dene" |
| 2, 3 | `INVALID_CODE` | Kod alanı hatalı. Ekran 3'te 3. adımda gelirse 2. adıma dönülür |
| 5 | `PHONE_ALREADY_REGISTERED`, `WRONG_CURRENT_PASSWORD` | `fieldErrors` penceredeki alana yazılır |
| Hepsi | `VALIDATION_FAILED` | `fieldErrors` alanlara yazılır |

### Test desteği

`FakeApi` cevapları sırayla verir: `reply(durum, gövde)`, `error(kod, {status, fields})`, `offline()`, `hold()` (testin sonradan tamamladığı cevap). Gönderilen istekleri metot, adres, gövde ve `Authorization` ile `requests` listesinde tutar. Sırada cevap yokken gelen istek testi düşürür.

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. `FieldRules`, `Countdown` ve testlerini yaz.
   - Kontrol: `flutter test test/core/field_rules_test.dart test/core/countdown_test.dart` → geçer
2. `SessionUser`'ı genişlet, iki repository'yi, `FakeApi`'yi ve `SessionProvider.start`'ı yaz.
   - Kontrol: `flutter analyze` → sorun yok; `flutter test` → önceki testler geçer
3. Dört bileşeni ve `SessionGate`'i yaz, `app.dart`'a ve galeriye ekle. Android'in açılış rengini değiştir, şablonun açılış çizimlerini sil.
   - Kontrol: `flutter test test/screens/account/session_start_test.dart test/widgets/gallery_test.dart` → geçer
4. `FormProvider`'ı, `FormSender`'ı, Giriş ekranını ve `returnTo` desteğini yaz, `screenBuilders`'a ekle.
   - Kontrol: `flutter test test/screens/account/login_screen_test.dart` → geçer
5. `StepFormProvider`'ı, `StepScaffold`'u, Kayıt ve parola sıfırlama ekranlarını yaz.
   - Kontrol: `flutter test test/screens/account/register_screen_test.dart test/screens/account/password_reset_screen_test.dart` → geçer
6. Hesabım ekranını ve pencerelerini yaz.
   - Kontrol: `flutter test test/screens/account/account_screen_test.dart` → geçer
7. Uygulamayı çalışan backend'le telefonda veya emülatörde dene.
   - Kontrol: `flutter analyze` → sorun yok; `flutter test` → bütün testler geçer; 9. bölümdeki telefon maddeleri geçer

## 7. Uç durumlar

- **Açılışta 401:** `ApiClient` anahtarı `expire` ile siler, `startState` `Started` olur; Giriş ekranı şeritle açılır.
- **Açılışta tanınmayan 4xx:** Sunucu hatası gibi gösterilir; anahtar silinmez.
- **`start` ve `initState`:** Durum zaten `Starting` ise dinleyicilere haber verilmez; yoksa Flutter "setState during build" hatası verir.
- **Yönlendirici ağaçta yokken:** `openFromHome` yalnız `Started` olduktan sonra çağrılır.
- **Şeridin yeri:** Giriş ekranında bilgi şeridi ikincil düğme çiftinin üstünde durur (`above`) ve ilk çizimden sonra gösterilir.
- **Şerit bir kez çıkar:** `takeExpired` okununca değer sıfırlanır; Saha arama'dan Giriş'e dönünce yazı yeniden çıkmaz.
- **Parola değişti yazısı:** Parola sıfırlama `context.pop(true)` ile kapanır; onu açan Giriş ekranı sonucu bekleyip şeridi gösterir. Böylece `returnTo` da korunur.
- **Geri tuşu:** Adımlı formda `PopScope(canPop: adım == 1)`; engellenen geri `provider.back()` çağırır. İç başlığın geri simgesi `Navigator.maybePop` çağırır, iki yol aynı davranır. İstek sürerken `back()` bir şey yapmaz.
- **1. adıma dönüp yeniden göndermek:** 60 saniye dolmadıysa eldeki kod geçerlidir; geri sayım cevaptaki süreden sürer. Bilgi değiştiyse son gönderilen form geçerlidir.
- **Yeni kod isteyince:** Kod alanı ve hatası temizlenir. İstek sürerken bağlantıya dokunulmaz; kod doğrulanırken de böyledir, yoksa yazılan kod silinir.
- **Rol değişince:** Parçalı seçici yazılan alanları silmez.
- **Kapanan ekranın girişi:** Ekran kapandıktan sonra gelen başarılı giriş cevabı oturum açmaz.
- **Klavye:** Ana düğmeye basınca klavye kapanır; şerit ve hata yazısı görünür.
- **Çıkışta bağlantı yok:** Oturum backend'de kapanmadan telefondan silinmez (FR-06). Ekranda kalınır, işlem hatası şeridi çıkar.
- **Çıkışta 401:** Oturum zaten kapanmıştır; Giriş ekranı oturum düşmesi şeridiyle açılır.
- **Hesabım yenilenirken onay gelirse:** `updateUser` onaylanmamış sahibi `owner` yapar; 04'teki kuralla menü değişir ve Takvim açılır.
- **Hesabım yenilenemezse:** Eski bilgiler kalır, hata gösterilmez. Eski oturumun geç gelen cevabı yeni oturuma yazılmaz; yenileme sürerken ad veya telefon değiştiyse eski cevap yeni bilgiyi ezmez.
- **Durum çubuğu:** Giriş ve açılış kendi `AnnotatedRegion<SystemUiOverlayStyle>`'ını verir; diğer ekranlarda 04'teki ayar geçerlidir.
- **Kısa ekran:** 320 × 480'de Giriş başlığı da içerikle kayar (`FormBody.header`).
- **Android 12 ve üstü:** Açılış ekranının zemini, `windowBackground` tek renkse ondan alınır; bu yüzden çizim dosyası değil renk verilir.

## 8. Sınırlar

- Parola ve kod telefona kaydedilmez; yalnız ekran açıkken bellekte durur.
- Rol, onay ve hesap bilgisi güvenli depoya yazılmaz; her açılışta backend'den istenir.
- Kayıt ve sıfırlamada kod kendiliğinden gönderilmez veya doğrulanmaz; kişi düğmeye basar.
- Kapalı ekranların (4, 13, 20) içeriği yazılmaz.
- Çıkış için onay penceresi, "beni hatırla", biyometrik giriş ve sosyal giriş eklenmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → bütün testler geçer
- [ ] `field_rules_test` (FR-01, 03): 7 karakter, harfsiz, rakamsız ve 73 baytlık parola hatalıdır; "şifre123" geçerlidir; `a@b`, boşluklu ve uzantısız e-posta hatalıdır
- [ ] `countdown_test`: 45 saniye her saniye azalır, 0'da durur, dolmamış saniye de sayılır; saat 30 saniye ileri atlayınca kalan süre de atlar
- [ ] `session_user_test`: beş alan okunur; bilinmeyen rol ve eksik alan `ServerError` olur
- [ ] `session_start_test` (FR-06):
  - Anahtar yoksa istek gitmeden Giriş açılır
  - Anahtar varken cevap gelene kadar açılış görünümü durur, Giriş ekranı hiç çizilmez; sonra rolün ilk ekranı açılır
  - 401 → Giriş, oturum düşmesi şeridi, anahtar silinmiş
  - Bağlantı yok ve 500 → ilgili durum görünümü, anahtar duruyor; "Yeniden dene" oturumu açar
- [ ] `login_screen_test` (FR-05, 07):
  - Boş form istek göndermez, iki hata yazar
  - Beş hata kodunun her biri kendi yazısıyla görünür; iki alanın kenarı hata rengindedir, biri değişince ikisi de düzelir
  - Bağlantı hatasında şerit çıkar; "Yeniden dene" formu yeniden gönderir, alan değiştiyse yeni değerle; istek sürerken düğme ikinci istek göndermez
  - `returnTo` ile girişten sonra saha sayfası açılır, geri tuşu Saha arama'yı açar; "Kayıt ol" `returnTo`'yu taşır
  - İstek sürerken ekran kapanırsa geç gelen başarılı cevap oturum açmaz, anahtar saklanmaz
- [ ] `register_screen_test` (FR-01, 02, 03, 04):
  - Boş form dört alan hatası yazar; iki çakışma hatası birlikte görünür
  - İstek gövdesi 06'daki biçimdedir; doğrulamada parola da gider
  - `EMAIL_NOT_SENT` 1. adımda şerit çıkarır; "Yeniden dene" 2. adımı açar
  - Yeni kod gönderilemezse 2. adımda kalınır ve şerit çıkar; "Yeniden dene" kodu yeniden ister
  - Okunamayan kayıt cevabı sunucu hatası şeridi çıkarır, 1. adım dolu kalır
  - Süre "Yeni kod iste (0:45)" gibi yazılır, bitince bağlantı açılır ve yeni istek gönderir
  - Geri tuşu 1. adımı dolu alanlarla açar; doğrulama sürerken geri tuşu ve "Yeni kod iste" etkisizdir, yazılan kod kalır
  - Kısa ekranda kaydırılmış 1. adımdan sonra 2. adım en üstten başlar
  - 2. adımda telefon çakışması 1. adımı telefon hatasıyla açar
  - İşletme sahibi kaydı İşletmem'i, oyuncu kaydı Saha arama'yı açar
- [ ] `password_reset_screen_test` (FR-05): üç adım; 3. adımda geçersiz kod 2. adımı hatayla açar; bitince Giriş ve "Parolan değişti…" şeridi
- [ ] `password_reset_screen_test` (FR-05): 1. adımda geri basınca Giriş şeritsiz açılır
- [ ] `account_screen_test` (FR-06, 08, 74):
  - Dört rolde görünen satırlar docs/05'teki gibidir; yöneticide ad ve telefon satırı yoktur
  - Ad ve telefon değişince pencere kapanır, ekrandaki bilgi değişir; dolu telefon ve yanlış mevcut parola pencerede alan hatası olur
  - Tema seçilince hemen uygulanır ve satırdaki değer değişir; çıkıştan sonra da geçerlidir
  - Çıkışta bağlantı yoksa oturum sürer ve şerit çıkar; başarılı çıkış şeritsiz Giriş açar ve anahtarı siler
  - Pencere açıkken ve çıkışta 401 gelirse Giriş yalnız oturum düşmesi şeridiyle açılır; "Bir sorun oluştu" bir an bile görünmez
  - Geç gelen yenileme cevabı, bu arada değişen adı ve yeni açılan oturumu ezmez
- [ ] Dört ekran ve üç form penceresi 320 × 480, 360 × 640 ve 1000 × 700 boyutlarda, 2 kat yazı boyutunda ve iki temada taşmaz (FR-65)
- [ ] Durum çubuğunun simgeleri Giriş'te açık, açık temadaki Kayıt'ta koyu renktir
- [ ] Telefonda: kayıt → e-postadaki kod → ilk ekran; uygulama kapatılıp açılınca oturum sürer; çıkıştan sonra açılınca Giriş gelir (FR-04, 06)
- [ ] Telefonda: uçak modunda açılınca "Bağlantı kurulamadı" ve "Yeniden dene" görünür
- [ ] Telefonda: uygulama açılırken beyaz ekran görünmez

## 10. Çıktılar

- Çalışan Giriş, Kayıt, Parola sıfırlama ve Hesabım ekranları
- Uygulama kapatılınca süren, düşünce nedeni söylenen oturum
- Seçilebilen tema
- Sonraki ekranların kullanacağı alan kuralları, form gönderme kodu, geri sayım ve sahte API
