# [06] Hesap API'si

## 1. Amaç ve kapsam

- **Hedef:** Kişi backend'e kaydolur, e-postasını kodla doğrular, giriş ve çıkış yapar, parolasını sıfırlar, hesap bilgilerini değiştirir. İlk sistem yöneticisi kendiliğinden oluşur; süresi geçmiş oturum ve kodlar silinir.
- **Karşılanan gereksinimler:** FR-01, FR-02, FR-03, FR-04, FR-05, FR-06, FR-07, FR-08
- **Kapsam dışı:**
  - Giriş, kayıt, parola sıfırlama ve Hesabım ekranları → 07
  - FCM anahtarının oturuma yazılması → 08 ve 38
  - Davetle hesap açılması ve rol değişimi → 30
  - Hesabın askıya alınması → 32

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `01-database-schema.md`, `02-backend-foundation.md`, `03-deployment.md`
- **Diğer modüllerden kullandıkları:**
  - 01 → `User`, `Session`, `VerificationCode`, `Business` ve repository'leri; `uk_users_email`, `uk_users_phone` indeksleri
  - 02 → `AccessRules`, `CurrentUser`, `ErrorCode` ve hata sınıfları, `ISessionService`, `SessionTokens`, `Clock`, `TestUsers`
  - 03 → Render servisi
- **Diğer modüllere verdikleri:**
  - 07 → 5. bölümdeki API
  - 30 → `ISessionService.open`, `ISessionService.closeAll`, `IMailService`, `OneTimeCodes`, doğrulama anotasyonları, telefon kontrolü, `UserRepository.lockById`
  - 32 → `ISessionService.closeAll`, `UserRepository.lockById`
  - 09 ve sonrası → `@ValidEmail`, `@ValidPhone`

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/02](../02-functional-requirements.md) | FR-01 – FR-08, FR-14 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Backend), 5. API ve hata kuralları, 6. Oturum, 7'deki `users` satırı ve `scheduler/` maddeleri, 10. E-posta, 11. Ayarlar, 13. Test |
| [docs/04](../04-database-design.md) | 3.1 `users`, 3.2 `sessions`, 3.3 `verification_codes` |
| [docs/05](../05-ui-ux-guidelines.md) | 5. Hesap ekranları: ortak alan hataları, Ekran 1, 2, 3 ve 5'in hata yazıları |
| [docs/06](../06-authentication-authorization.md) | 2. Hesap durumları, 3. Yetki tablosu |

## 4. Dosyalar

Yollar `backend/src/main/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `config/MailProperties.java`, `config/AdminProperties.java` | yeni | `app.mail` ve `app.admin` ayarları |
| `config/PasswordConfig.java` | yeni | `BCryptPasswordEncoder` bean'i |
| `config/SchedulingConfig.java` | yeni | `@EnableScheduling` |
| `config/AdminInitializer.java` | yeni | İlk yöneticiyi oluşturan `ApplicationRunner` |
| `validation/ValidEmail.java`, `ValidPhone.java`, `ValidPassword.java`, `SelfRegistrationRole.java` | yeni | Doğrulama anotasyonları |
| `auth/OneTimeCodes.java` | yeni | `SecureRandom` ile 6 haneli kod üretir; baştaki sıfırlar korunur. İstekteki kodun biçimi ve hata yazısı da buradadır |
| `util/Emails.java` | yeni | `normalize(email)`: `trim()` ve `toLowerCase(Locale.ROOT)` |
| `auth/AccessRules.java` | değişecek | 5. bölümdeki 11 adres |
| `exception/ErrorCode.java` | değişecek | Yeni kodlar ve isteğe bağlı alan adı |
| `exception/AppException.java`, `exception/GlobalExceptionHandler.java` | değişecek | Kodun alan adından `fieldErrors` satırı üretme; `withFieldOf(ErrorCode)` ikinci kodun satırını da ekler |
| `exception/MailDeliveryException.java` | yeni | E-posta gönderilemedi; cevaba doğrudan yazılmaz |
| `repository/UserRepository.java`, `SessionRepository.java`, `VerificationCodeRepository.java`, `BusinessRepository.java` | değişecek | 5. bölümdeki sorgular |
| `dto/account/` | yeni | İstek ve cevap `record`'ları |
| `service/interfaces/` ve `service/impl/`: `IMailService` + `BrevoMailServiceImpl` | yeni | E-posta gönderimi; gönderilemezse `MailDeliveryException` |
| `…/IVerificationCodeService` + `VerificationCodeServiceImpl` | yeni | Kod üretme, yenileme, bekleme süresi, deneme sayma |
| `…/IRegistrationService` + `RegistrationServiceImpl` | yeni | Kayıt ve kod doğrulama |
| `…/ILoginService` + `LoginServiceImpl` | yeni | Giriş ve kilit |
| `…/IPasswordResetService` + `PasswordResetServiceImpl` | yeni | Üç adımlı sıfırlama |
| `…/IAccountService` + `AccountServiceImpl` | yeni | Hesap bilgileri ve değişiklikleri; `toResponse(User)` → `AccountResponse` |
| `…/ISessionService` + `SessionServiceImpl` | değişecek | `open(User)` → `SessionResponse`; `close(sessionId)`, `closeAll(userId)` |
| `controller/interfaces/IAuthController.java`, `controller/impl/AuthControllerImpl.java` | yeni | `/api/auth/...` |
| `controller/interfaces/IAccountController.java`, `controller/impl/AccountControllerImpl.java` | yeni | `/api/account...` |
| `scheduler/CleanupTask.java` | yeni | Oturum ve kod temizliği |

Testler `backend/src/test/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `resources/config/application.properties` | yeni | `app.mail.api-key`, `app.mail.from`, `app.admin.email`, `app.admin.password` boş |
| `java/com/sahabul/support/FakeMailService.java`, `support/MutableClock.java` | yeni | Gönderileni saklayan ve istenince hata veren e-posta; ileri alınabilen saat |
| `java/com/sahabul/account/RegistrationTest.java`, `LoginTest.java`, `PasswordResetTest.java`, `AccountTest.java` | yeni | API testleri |
| `java/com/sahabul/account/AdminInitializerTest.java`, `CleanupTaskTest.java` | yeni | İlk yönetici ve temizlik |
| `java/com/sahabul/account/BrevoMailServiceTest.java` | yeni | Yerel sahte sunucuya giden istek |
| `java/com/sahabul/validation/AccountValidationTest.java`, `auth/OneTimeCodesTest.java`, `exception/ErrorCodeTest.java` | yeni | Spring açmayan unit testler: alan kuralları, kodun biçimi, indeksten hata kodu bulma |
| `java/com/sahabul/exception/GlobalExceptionHandlerTest.java` | değişecek | Aynı e-posta artık `CONFLICT` değil `EMAIL_ALREADY_REGISTERED` döner |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok. Brevo'nun kendi kütüphanesi eklenmez; `RestClient` kullanılır.
- **Migration:** Yok.
- **Ortam değişkenleri** (`backend/.env` ve Render paneli):

| Ad | Nasıl elde edilir |
|---|---|
| `BREVO_API_KEY` | Brevo → SMTP & API → API Keys |
| `MAIL_FROM` | Brevo → Senders bölümünde doğrulanmış gönderen adresi |
| `ADMIN_EMAIL`, `ADMIN_PASSWORD` | Proje sahibi belirler; FR-01 ve FR-03'e uyar |

### API

| Metot ve adres | Roller | Başarılı cevap | Hata kodları |
|---|---|---|---|
| `POST /api/auth/register` | girişsiz | 200 `CodeSentResponse` | 409 `EMAIL_ALREADY_REGISTERED`, `PHONE_ALREADY_REGISTERED`; 422 `EMAIL_NOT_SENT` |
| `POST /api/auth/register/verify` | girişsiz | 200 `SessionResponse` | 409 `PHONE_ALREADY_REGISTERED`; 422 `INVALID_CODE` |
| `POST /api/auth/login` | girişsiz | 200 `SessionResponse` | 422 `INVALID_CREDENTIALS`, `ACCOUNT_LOCKED`, `ACCOUNT_SUSPENDED`, `ACCOUNT_UNVERIFIED`, `ACCOUNT_PASSIVE` |
| `POST /api/auth/password-reset` | girişsiz | 204 | — |
| `POST /api/auth/password-reset/verify` | girişsiz | 204 | 422 `INVALID_CODE` |
| `POST /api/auth/password-reset/confirm` | girişsiz | 204 | 422 `INVALID_CODE` |
| `POST /api/auth/logout` | bütün roller | 204 | — |
| `GET /api/account` | bütün roller | 200 `AccountResponse` | — |
| `PUT /api/account/name` | oyuncu, sahip, çalışan | 200 `AccountResponse` | — |
| `PUT /api/account/phone` | oyuncu, sahip, çalışan | 200 `AccountResponse` | 409 `PHONE_ALREADY_REGISTERED` |
| `PUT /api/account/password` | bütün roller | 204 | 422 `WRONG_CURRENT_PASSWORD` |

Her adres ayrıca geçersiz alanda 400 `VALIDATION_FAILED` döndürür.

İstekler:

```json
// register
{"role": "PLAYER", "fullName": "Örnek Oyuncu", "email": "oyuncu@example.com", "phone": "+905550000001", "password": "parola12"}
// password-reset
{"email": "oyuncu@example.com"}
// register/verify
{"email": "oyuncu@example.com", "code": "012345", "password": "parola12"}
// login
{"email": "oyuncu@example.com", "password": "parola12"}
// password-reset/verify
{"email": "oyuncu@example.com", "code": "012345"}
// password-reset/confirm
{"email": "oyuncu@example.com", "code": "012345", "password": "yeniparola1"}
// account/name, account/phone, account/password
{"fullName": "Yeni Ad"}
{"phone": "+905550000002"}
{"currentPassword": "parola12", "newPassword": "yeniparola1"}
```

Cevaplar:

```json
// CodeSentResponse: yeni kod istenebilmesine kalan saniye
{"resendAfterSeconds": 60}
// SessionResponse
{"token": "<43 karakter>", "account": {"fullName": "Örnek Oyuncu", "email": "oyuncu@example.com", "phone": "+905550000001", "role": "PLAYER", "businessApproved": false}}
// AccountResponse: yukarıdaki "account" nesnesi. Yöneticide "phone" null'dur.
```

Yeni kod için ayrı adres yoktur: uygulama aynı bilgilerle `register`'ı yeniden çağırır. 60 saniye dolmadıysa kod gönderilmez, `resendAfterSeconds` kalan süreyi verir.

`businessApproved` yalnız `APPROVED` işletmesi olan sahipte `true`'dur.

### Hata kodları

| Kod | `detail` | İndeks | Alan |
|---|---|---|---|
| `EMAIL_ALREADY_REGISTERED` | FR-01'deki yazı | `uk_users_email` | `email` |
| `PHONE_ALREADY_REGISTERED` | FR-01'deki yazı | `uk_users_phone` | `phone` |
| `WRONG_CURRENT_PASSWORD` | Ekran 5'teki yazı | — | `currentPassword` |
| `INVALID_CREDENTIALS`, `ACCOUNT_LOCKED`, `ACCOUNT_UNVERIFIED`, `ACCOUNT_PASSIVE`, `ACCOUNT_SUSPENDED` | Ekran 1'deki yazılar | — | — |
| `INVALID_CODE` | Kod yanlış veya süresi dolmuş. | — | — |
| `EMAIL_NOT_SENT` | Kod gönderilemedi. | — | — |

- Alanı olan kod `fieldErrors`'a kendi satırını ekler; indeks ihlalinden doğan cevapta da.
- Giriş ve mevcut parola hataları 401 değil 422'dir. Mobil uygulama 401'i oturum düşmesi sayar.
- `EMAIL_NOT_SENT` 500 değil 422'dir. Mobil uygulama 500 ve üstünde koda bakmaz.

### Doğrulama

Mesajlar docs/05'in 5. bölümündeki ortak alan hatalarıdır.

| Anotasyon | Kural |
|---|---|
| `@ValidEmail` | Baştaki ve sondaki boşluk sayılmadan en çok 254 karakter; `ad@alan.uzantı` biçimi |
| `@ValidPhone` | `+905` ve 9 rakam |
| `@ValidPassword` | FR-03. Harf Unicode harfidir, rakam 0–9'dur; üst sınır UTF-8 bayt sayısıyla ölçülür ve kendi mesajını verir |
| `@SelfRegistrationRole` | Yalnız `PLAYER` veya `OWNER` |

- E-posta `trim()` ve `toLowerCase(Locale.ROOT)` ile, ad `trim()` ile saklanır. Parolaya dokunulmaz.
- Giriş ve kod doğrulamadaki parola ile mevcut parola yalnız boş olmamalıdır; FR-03 aranmaz.

### Sorgular

- `UserRepository`: e-postayla ve kimlikle (`lockById`) `PESSIMISTIC_WRITE` kilidiyle bulma; telefonun dolu olup olmadığı (`status` `UNVERIFIED` değil, isteğe bağlı olarak bir hesap hariç); rolde kullanıcı var mı; e-posta var mı
- `VerificationCodeRepository`: kullanıcı ve amaçla `PESSIMISTIC_WRITE` kilidiyle bulma; süresi geçmişleri silme
- `SessionRepository`: birini silme, kullanıcının hepsini silme, belirli zamandan beri kullanılmayanları silme
- `BusinessRepository`: sahibin belirli durumda işletmesi var mı

### E-posta

`POST https://api.brevo.com/v3/smtp/email`, `api-key` başlığıyla:

```json
{"sender": {"name": "SahaBul", "email": "<MAIL_FROM>"}, "to": [{"email": "<alıcı>"}], "subject": "<konu>", "textContent": "<metin>"}
```

Süre sınırları, konu ve metinler docs/03'ün 10. bölümündedir. Sunucu adresi `MailProperties.baseUrl` alanıdır; varsayılanı `https://api.brevo.com`'dur, yalnız test değiştirir.

## 6. Adımlar

1. `ErrorCode`, `AppException` ve `GlobalExceptionHandler`'ı genişlet, doğrulama anotasyonlarını yaz, `GlobalExceptionHandlerTest`'i güncelle.
   - Kontrol: `backend/` içinde `./mvnw test -Dtest="GlobalExceptionHandlerTest,ErrorCodeTest,AccountValidationTest"` → geçer
2. Test ayar dosyasını, `MailProperties`, `AdminProperties`, `PasswordConfig`, `IMailService` ve `BrevoMailServiceImpl`'i yaz.
   - Kontrol: `./mvnw test -Dtest=BrevoMailServiceTest` → geçer
3. `AdminInitializer`'ı yaz.
   - Kontrol: `./mvnw test -Dtest=AdminInitializerTest` → geçer
4. Repository sorgularını, `OneTimeCodes`'u, kod service'ini ve `ISessionService`'in yeni metotlarını yaz.
   - Kontrol: `./mvnw -DskipTests package` → `BUILD SUCCESS`
5. Kaydı yaz:
   1. Kullanıcı satırını kilitleyerek oku, FR-01'deki kontrolleri yap. İki hata birlikte varsa tek `ConflictException` ikisini de taşır; kodu `EMAIL_ALREADY_REGISTERED` olur.
   2. Hesap yoksa veya doğrulanmamışsa bilgileri `users`'a, pasifse `pending_...` alanlarına yaz.
   3. Kod yoksa veya 60 saniye geçtiyse kodu yenile; geçmediyse kalan saniyeyi döndür.
   4. Transaction bittikten sonra e-postayı gönder. Gönderilemezse kodun `createdAt` değerini 60 saniye geri al ve `EMAIL_NOT_SENT` döndür.
   5. Doğrulamada kodu, parolayı ve telefonu kontrol et; hesabı aç, kod satırını sil, oturum aç.
   - Kontrol: `./mvnw test -Dtest=RegistrationTest` → geçer
6. Girişi yaz; sırası şudur:
   1. E-posta yoksa parolayı sabit bir BCrypt özetiyle karşılaştır, `INVALID_CREDENTIALS` döndür. Karşılaştırma atlanırsa hızlı gelen cevap, e-postanın kayıtlı olmadığını belli eder.
   2. Hesap kilitliyse parolaya bakmadan `ACCOUNT_LOCKED` döndür.
   3. Parola yanlışsa sayıyı artır. 5. yanlışta hesabı kilitle, sayıyı sıfırla ve `ACCOUNT_LOCKED` döndür.
   4. Parola doğruysa sayıyı sıfırla; sırayla askıda, doğrulanmamış ve pasif durumunu kontrol et; engel yoksa oturum aç.
   - Kontrol: `./mvnw test -Dtest=LoginTest` → geçer
7. Parola sıfırlamayı yaz. İlk adres işi `applicationTaskExecutor`'a verip hemen 204 döndürür; hesabı arama, kodu yenileme ve gönderme arka planda yapılır. Yoksa cevabın süresi, e-postanın kayıtlı olduğunu belli eder.
   - Kontrol: `./mvnw test -Dtest=PasswordResetTest` → geçer
8. Hesap adreslerini, çıkışı ve `CleanupTask`'ı yaz. Ad, telefon ve parola değiştirme kullanıcıyı `lockById` ile okur. Temizlik açılıştan 1 dakika sonra, ardından 24 saatte bir çalışır.
   - Kontrol: `./mvnw test` → bütün testler geçer
9. Proje sahibi Brevo hesabını açar, gönderen adresini doğrular, dört değişkeni `backend/.env`'e ve Render paneline yazar; değerler sohbete yazılmaz.
   - Kontrol: `./mvnw spring-boot:run` ile açılan backend'e kendi e-postasıyla kayıt isteği gönderir → kod e-postası gelir

## 7. Uç durumlar

- **Yanlış denemenin sayılması:** Hata fırlatılınca transaction geri alınır ve sayı kaybolur. Sayan metotlar `@Transactional(noRollbackFor = AppException.class)` taşır.
- **Aynı anda yanlış deneme:** Kullanıcı ve kod satırı kilitlendiği için hiçbir deneme sayılmadan geçmez.
- **Bilgi değişirken askı veya rol değişimi:** Kullanıcı kilitsiz okunursa değişiklik, o sırada yazılan askıyı siler ([docs/03, 7. bölüm](../03-technical-architecture.md#7-takvim-ve-süreler)).
- **Aynı anda aynı e-postayla kayıt:** Biri kaydolur; diğeri indeks ihlalinden `EMAIL_ALREADY_REGISTERED` alabilir. Tek e-posta gider.
- **Aynı telefonla iki doğrulanmamış hesap:** Kodu ilk doğrulayan numarayı alır. Aynı anda doğrularlarsa ikincisini indeks durdurur; cevap yine 409 `PHONE_ALREADY_REGISTERED`'dır.
- **Kayıtlı e-posta ve kendi telefonuyla yeniden kayıt:** E-posta doluysa telefon kontrolünde o hesap hariç tutulmaz; iki hata birlikte döner.
- **Askıdaki hesap:** Durumu ne olursa olsun kayıtta `EMAIL_ALREADY_REGISTERED`, kod doğrulamada `INVALID_CODE` alır.
- **Kod doğru, parola farklı:** `INVALID_CODE` döner; [nedeni docs/03'ün 6. bölümündedir](../03-technical-architecture.md#6-oturum). Pasif hesapta parola `pending_password_hash` ile karşılaştırılır.
- **5 yanlış denemeden sonra:** Doğru kod da reddedilir; yeni kod sayıyı sıfırlar.
- **Kilitli hesabın kaydı tamamlanırsa:** Kod ve parola doğru olduğu için kilit kalkar, yanlış deneme sayısı sıfırlanır.
- **Sıfırlama kodunun iki kez kontrolü:** `verify` kodu tüketmez, `confirm` yeniden kontrol eder ve siler. Yanlış denemeler ikisinde ortak sayılır.
- **Sıfırlama arka planda hata verirse:** Loga yazılır; kod ve e-posta adresi loga yazılmaz.
- **Kısa parolalı eski istek:** Girişte FR-03 aranmaz; yanlış parola her zaman `INVALID_CREDENTIALS` alır.
- **Zaman:** Kod ve kilit süreleri `Clock` bean'inden hesaplanır; kodun `createdAt` alanını service yazar.
- **Render'da eksik değişken:** Tanımlanmamış değişkenin yerine `${ADMIN_EMAIL}` yazısı kalır ve backend açılmaz. Yönetici istenmiyorsa değişken boş değerle tanımlanır. `main`'e gönderilen kod kendiliğinden yayınlandığı için dört değişken, kod gönderilmeden önce Render'a girilir.
- **Yönetici bilgilerinden yalnız biri doluysa:** Sistemde yönetici yoksa backend açılmaz; ikisi de boşsa uyarı loglanır ve açılır.
- **Çıkış:** Yalnız isteği gönderen oturumu siler; hesabın diğer telefonlardaki oturumları açık kalır.
- **Testte gizli değer:** `resources/config/application.properties` asıl dosyayı ezer. Yoksa geliştiricinin `.env`'i testte yönetici oluşturur ve gerçek e-posta gönderebilir.

## 8. Sınırlar

- Parola, kod ve oturum anahtarı loga yazılmaz; kod hiçbir cevapta dönmez.
- Var olan yöneticinin e-postası ve parolası, ortam değişkeni değişse bile değiştirilmez.
- Mevcut paroladaki yanlış deneme giriş kilidine sayılmaz.
- `@EnableAsync` eklenmez; 08'in işidir. Temizlikten başka zamanlanmış görev yazılmaz.
- IP adresine göre istek sınırı, CAPTCHA, "beni hatırla" ve sosyal giriş eklenmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `./mvnw test` → önceki testler dahil hepsi geçer; `AccessRulesTest` 11 yeni adresi de denetler (FR-10)
- [ ] `RegistrationTest` (FR-01, 02, 03, 04):
  - Kayıt, kod ve doğrulamadan sonra gelen anahtarla `GET /api/account` 200 döner; e-posta küçük harfli, ad boşluksuzdur
  - Dolu e-posta ve telefon tek cevapta iki `fieldErrors` satırı döndürür, e-posta gitmez
  - 60 saniye dolmadan yeniden kayıt bilgileri değiştirir, ikinci e-posta göndermez; eldeki kod yeni parolayla çalışır
  - 20. saniyedeki yeniden kayıt `resendAfterSeconds` olarak yaklaşık 40 döndürür; 61. saniyedeki yeni kod gönderir
  - 5 yanlış denemeden sonra doğru kod ve 10 dakikası dolan kod `INVALID_CODE` alır
  - Doğru kod, farklı parola `INVALID_CODE` alır
  - Aynı telefonlu iki hesap aynı anda doğrulanınca biri 200, diğeri 409 alır
  - Pasif hesabın bilgileri kod doğrulanana kadar değişmez; doğrulanınca yeni rol, telefon ve parolayla açılır
  - Pasif hesabın sahibi kendi eski telefonuyla da kaydolabilir
  - Askıdaki hesabın e-postasıyla kayıt 409 alır; kod beklenirken askıya alınan hesap doğru kodla `INVALID_CODE` alır
  - Giriş kilidi varken kayıt tamamlanırsa kilit kalkar
  - `ADMIN` ve `EMPLOYEE` rolü 400 alır; 73 baytlık parola "Parola çok uzun." alır
  - E-posta gönderilemezse `EMAIL_NOT_SENT` döner ve hemen ardından gelen kayıt yeni kod gönderir
- [ ] `LoginTest` (FR-06, 07):
  - 4 yanlış deneme `INVALID_CREDENTIALS`, 5. yanlış ve sonrasındaki doğru parola `ACCOUNT_LOCKED` alır; 15 dakika sonra giriş açılır ve yanlış denemeler baştan sayılır
  - Aynı anda gelen 8 yanlış denemenin 4'ü `INVALID_CREDENTIALS`, 4'ü `ACCOUNT_LOCKED` alır
  - Kayıtsız e-posta ile yanlış parolanın cevabı aynıdır
  - Doğrulanmamış, pasif ve askıdaki hesap doğru parolayla kendi kodunu, yanlış parolayla `INVALID_CREDENTIALS` alır
  - Çıkıştan sonra eski anahtar 401 alır
  - Çıkış, aynı hesabın başka telefondaki oturumunu kapatmaz
- [ ] `PasswordResetTest` (FR-05):
  - Kayıtlı, kayıtsız ve doğrulanmamış e-postanın cevabı aynıdır; kod yalnız ilkine gider
  - Yeni parolayla giriş yapılır, eski oturumlar 401 alır, başka kullanıcının oturumu açık kalır, giriş kilidi kalkar, kod ikinci kez kullanılamaz
  - Pasif ve askıdaki hesap sıfırlamadan sonra da giriş yapamaz
  - `verify`'da 3, `confirm`'de 2 yanlış denemeden sonra doğru kod `INVALID_CODE` alır
- [ ] `AccountTest` (FR-08, 10):
  - Ad, telefon ve parola ayrı ayrı değişir; başka hesabın telefonu 409, kendi telefonu 200 alır
  - Yanlış mevcut parola 422 ve `currentPassword` satırı döndürür; parola değişince diğer oturumlar açık kalır
  - Yanlış mevcut parola, girişteki yanlış deneme sayısını artırmaz (FR-07)
  - Yönetici ad ve telefon değiştirmede 403 alır
  - Test, kullanıcının satırını bir transaction'da kilitleyip `suspended_at` yazar. Bu sırada gelen ad, telefon ve parola değişikliği bekler; sonunda hesap hâlâ askıdadır
  - Onaylı işletmesi olan sahipte `businessApproved` `true`, başvurusu bekleyen sahipte `false`'tur
- [ ] `AdminInitializerTest` (FR-02): boş değerlerde yönetici oluşmaz; geçersiz parolada, yalnız e-posta doluyken ve başka hesabın e-postasında `IllegalStateException`; ikinci çalışmada yeni yönetici oluşmaz, var olan değişmez
- [ ] `CleanupTaskTest`: 30 günü geçen oturum ve süresi geçmiş kod silinir, diğerleri kalır
- [ ] `AccountValidationTest`, `OneTimeCodesTest`, `ErrorCodeTest` (FR-01, 02, 03, 04): alan kuralları sınır değerleriyle; kod hep 6 hanedir; koda bağlı olmayan indeks `CONFLICT` verir
- [ ] `BrevoMailServiceTest`: istek 5. bölümdeki biçimdedir; 401 cevabı ve 10 saniyede gelmeyen cevap `MailDeliveryException` olur
- [ ] Gerçek Brevo anahtarıyla kayıt → kod gelen kutusuna veya spam klasörüne düşer (FR-04)
- [ ] Yayındaki backend'de `ADMIN_EMAIL` ile giriş → `"role":"ADMIN"`

## 10. Çıktılar

- Kayıt, giriş, çıkış, parola sıfırlama ve hesap bilgileri için 11 adres
- Brevo ile e-posta gönderimi
- İlk sistem yöneticisi
- Günlük oturum ve kod temizliği
