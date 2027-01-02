# [30] Çalışan API'si

## 1. Amaç ve kapsam

- **Hedef:** Sahip çalışan davet eder, davetlerin durumunu görür, yeni kod gönderir, bir kişinin davetini iptal eder ve çalışanı çıkarır. Davet edilen kişi e-postasına gelen kodla çalışan olur; kontenjan dolunca kalan kodlar geçersizleşir. Rolü değişen kişi yalnız yeni rolünün bildirimlerini görür.
- **Karşılanan gereksinimler:** FR-13, FR-14, FR-57 (rolü değişen kişinin bildirimleri), FR-66, FR-67, FR-70 (davetin kabulü)
- **Kapsam dışı:**
  - Pasif hesabın yeniden kaydolması → 06
  - Sahibin veya çalışanın askıya alınması → 32
  - Ekranlar → 31

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `01-database-schema.md`, `02-backend-foundation.md`, `03-deployment.md`, `06-account-api.md`, `08-notification-api.md`, `09-business-api.md`, `10-pitch-api.md`, `11-working-hours-api.md`, `12-calendar-api.md`, `17-discovery-api.md`, `18-booking-payment-api.md`, `19-booking-management-api.md`, `24-review-api.md`, `26-player-ad-api.md`, `27-join-request-api.md`
- **Diğer modüllerden kullandıkları:**
  - 01 → `Invitation`, `InvitationRecipient`, `Employee` ve repository'leri
  - 02 → `AccessRules`, `CurrentUser`, `ErrorCode` ve hata sınıfları, `Clock`, `TurkeyTime`, `TestUsers`
  - 06 → `ISessionService.open`, `ISessionService.closeAll`, `SessionResponse`, `IMailService`, `MailDeliveryException`, `OneTimeCodes`, doğrulama anotasyonları, kullanıcıyı e-postayla ve kimlikle (`lockById`) kilitleme ve telefon sorguları, `FakeMailService`, `MutableClock`
  - 08 → `NotificationType`, `INotificationService`
  - 10 → `IBusinessAccessService.businessId`, hata cevabına liste ekleme (`conflicts` gibi), `TestBusinesses`
  - 18 → `UserRepository.lockActivePlayer`
  - 26, 27 → `AdRule`, `PlayerAdRepository`, `JoinRequestRepository`
- **Diğer modüllere verdikleri:**
  - 31 → 5. bölümdeki API ve kodlar
  - 32, 33 ve sonrası → testte `TestInvitations`
  - 38 → rolü değişen kişinin süzülmüş bildirim listesi

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/02](../02-functional-requirements.md) | FR-01, FR-03, FR-13, FR-14, FR-57, FR-66, FR-67, FR-70 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Backend), 5. API ve hata kuralları, 6. Oturum, 7. Takvim ve süreler (oyuncunun kilidi), 10. E-posta, 13. Test |
| [docs/04](../04-database-design.md) | 3.1 `users`, 4.4 `invitations`, 4.5 `invitation_recipients`, 4.6 `employees` |
| [docs/05](../05-ui-ux-guidelines.md) | Ekran 4: Daveti kabul et, Ekran 20: Çalışanlar |
| [docs/06](../06-authentication-authorization.md) | 1. Roller, 2. Hesap durumları, 3. bölümdeki davet satırları, 4. Kaydın sahibine bağlı yetkiler, 7. bölümdeki 4–9 ve 11. kriterler |

## 4. Dosyalar

Yollar `backend/src/main/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `auth/AccessRules.java` | değişecek | 5. bölümdeki 8 adres |
| `exception/ErrorCode.java` | değişecek | 5. bölümdeki 10 kod |
| `exception/InvalidInputException.java` | yeni | Service'in bulduğu alan hataları; 400 `VALIDATION_FAILED` |
| `enums/NotificationType.java` | değişecek | Her tür, alıcısının rollerini verir |
| `repository/`: `InvitationRepository`, `InvitationRecipientRepository`, `EmployeeRepository`, `UserRepository`, `VerificationCodeRepository`, `BookingRepository`, `PlayerAdRepository`, `JoinRequestRepository`, `NotificationRepository`, `SessionRepository` | değişecek | 5. bölümdeki sorgular |
| `validation/OptionalPhone.java` | yeni | Boş (`null`) olabilen, doluysa `@ValidPhone` kuralına uyan telefon |
| `validation/ValidPhone.java` | değişecek | Hata yazısı sabit olur; `OptionalPhone` ve service de kullanır |
| `dto/staff/` | yeni | İstek ve cevap `record`'ları |
| `service/interfaces/` ve `service/impl/`: `IStaffService` + `StaffServiceImpl` | yeni | Sahibin beş işlemi |
| `…/IInvitationService` + `InvitationServiceImpl` | yeni | Kodun doğrulanması ve davetin kabulü |
| `service/impl/InvitationMails.java` | yeni | Davet e-postalarının metni ve aynı anda gönderimi; gönderilebilenleri döndürür |
| `…/INotificationService` + `NotificationServiceImpl` | değişecek | Role ve işe başlama anına göre süzme |
| `controller/interfaces/` ve `controller/impl/`: `IStaffController` + `StaffControllerImpl`, `IInvitationController` + `InvitationControllerImpl` | yeni | 5. bölümdeki 8 adres |

Testler `backend/src/test/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `support/TestInvitations.java` | yeni | Kodu bilinen daveti kaydeder; sonraki modüller de kullanır |
| `support/FakeMailService.java` | değişecek | Yalnız bir adrese hata verme, gönderimi bekletme, "gitmedi" sayılan e-postanın kodu |
| `staff/StaffInvitationTest.java` | yeni | Davet, alan hataları, gönderilemeyen kodlar, yeni kod, iptal, durumlar, yetki |
| `staff/InvitationAcceptTest.java` | yeni | Doğrulama, kabul, kabul edemeyen hesaplar, kontenjan, yarışlar |
| `staff/InvitationBlockerTest.java` | yeni | Oyuncunun engelleri |
| `staff/EmployeeRemovalTest.java` | yeni | Çıkarma, pasif hesap, oyuncuya dönüş |
| `notification/RoleNotificationTest.java` | yeni | Rolü değişen kişinin bildirimleri |
| `notification/NotificationApiTest.java` | değişecek | Üç rolü deneyen test, bildirimi o rolün türüyle kaydeder |
| `enums/NotificationTypeTest.java` | değişecek | Her rolün bildirim türleri |
| `validation/OptionalPhoneTest.java` | yeni | Boş, doğru ve yanlış telefon |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Ortam değişkenleri:** Yok.
- **Migration:** Yok.

### API: sahip

Beş adres de yalnız sahibe açıktır ve kadronun güncel hâlini (`StaffResponse`) döndürür. İşletme `IBusinessAccessService.businessId`'den gelir; [10'daki](10-pitch-api.md#api) 403 cevapları geçerlidir. Başka işletmenin kaydı 404 alır.

| Metot ve adres | Başarılı cevap | Hata kodları |
|---|---|---|
| `GET /api/business/staff` | 200 | — |
| `POST /api/business/invitations` | 201 | 400 `VALIDATION_FAILED`; 409 `ALREADY_EMPLOYEE`; 422 `INVITATION_NOT_SENT` |
| `POST /api/business/invitation-recipients/{id}/resend` | 200 | 404 `NOT_FOUND`; 409 `INVITATION_CHANGED`; 422 `EMAIL_NOT_SENT` |
| `POST /api/business/invitation-recipients/{id}/cancel` | 200 | 404 `NOT_FOUND`; 409 `INVITATION_CHANGED` |
| `POST /api/business/employees/{id}/remove` | 200 | 404 `NOT_FOUND` |

```json
// POST /api/business/invitations
{"wantedCount": 1, "people": [{"fullName": "Örnek Çalışan", "email": "calisan@example.com"}, {"fullName": "Diğer Çalışan", "email": "diger@example.com"}]}
// StaffResponse
{"employees": [{"id": 3, "fullName": "Eski Çalışan", "email": "eski@example.com", "startedAt": "2026-09-10T08:00:00Z"}],
 "invitations": [{"id": 7, "wantedCount": 1, "acceptedCount": 0, "status": "OPEN", "expiresAt": "2027-01-03T11:31:00Z", "recipients": [
   {"id": 11, "fullName": "Örnek Çalışan", "email": "calisan@example.com", "status": "WAITING"},
   {"id": 12, "fullName": "Diğer Çalışan", "email": "diger@example.com", "status": "WAITING"}]}]}
```

- `employees` süren çalışanlardır, işe giriş sırasıyla; `id`, `employees` satırınındır. `invitations` yeniden eskiye sıralanır. Kod hiçbir cevapta dönmez.
- İptal ve çıkarma yinelenebilir: zaten iptal edilmiş kişi veya ayrılmış çalışan için hiçbir şey değişmez, cevap 200'dür.

| Davetin `status`'u | Ne zaman |
|---|---|
| `FULL` | Kabul eden sayısı `wantedCount`'a ulaştı; süresi geçse de böyle kalır |
| `OPEN` | Dolmadı, süresi geçmedi |
| `EXPIRED` | Dolmadan süresi geçti |

| Kişinin `status`'u | Ne zaman (ilk uyan) |
|---|---|
| `ACCEPTED` | `accepted_at` dolu; kişi sonradan çıkarılsa da |
| `CANCELLED` | `cancelled_at` dolu |
| `FULL`, `EXPIRED` | Daveti öyle |
| `NOT_SENT` | `code_sent_at` boş |
| `LOCKED` | 5 yanlış deneme yapıldı |
| `WAITING` | Kalan durum |

Yeni kod yalnız `NOT_SENT`, `LOCKED` ve `WAITING` kişiye gönderilir. Davetin 201 cevabında kodu gitmeyenler `NOT_SENT` görünür. İptal, kabul etmiş kişide `INVITATION_CHANGED` alır.

| Alan | Kural | Mesaj |
|---|---|---|
| `wantedCount` | Zorunlu, en az 1 | "Kaç çalışan aradığını yaz." |
| | Kişi sayısından fazla olamaz | Ekran 20'deki yazı |
| `people` | En az 1 kişi | "En az bir kişi ekle." |
| | En çok 10 kişi | "En çok 10 kişi davet edilir." |
| `people[i].fullName` | FR-01'deki ad kuralı | 06'daki yazılar |
| `people[i].email` | `@ValidEmail` | Ortak alan hatası |
| | Listede yinelenemez; büyük-küçük harf ve kenar boşluğu fark etmez | Ekran 20'deki yazı, ikinci satırda |

Aranan sayının kişi sayısını aşmasını ve e-postanın yinelenmesini service denetler; ikisini tek cevapta döndürür. `ALREADY_EMPLOYEE` da hangi satırdaysa `fieldErrors`'a `people[i].email` olarak eklenir; yalnız davet eden işletmenin çalışanına bakar. E-postanın başka işletmede çalıştığı veya sahip hesabı olduğu sahibe söylenmez.

### API: davet edilen kişi

| Metot ve adres | Roller | Başarılı cevap | Hata kodları |
|---|---|---|---|
| `POST /api/invitations/verify` | girişsiz | 200 `InvitationStepResponse` | 400 `VALIDATION_FAILED`; kabul engelleri |
| `POST /api/invitations/accept` | girişsiz | 200 `SessionResponse` | 400 `VALIDATION_FAILED`; 409 `PHONE_ALREADY_REGISTERED`; 422 `LOGIN_REQUIRED`; kabul engelleri |
| `POST /api/invitations/accept-as-player` | oyuncu | 204 | 400 `VALIDATION_FAILED`; 409 `INVITATION_BLOCKED`; kabul engelleri |

```json
// verify
{"email": "calisan@example.com", "code": "012345"}
// InvitationStepResponse
{"nextStep": "REGISTER"}
// accept: pasif hesapta "phone" gönderilmez
{"email": "calisan@example.com", "code": "012345", "phone": "+905550000001", "password": "parola12"}
// accept-as-player
{"code": "012345"}
// INVITATION_BLOCKED: hata cevabına "blockers" eklenir, maç sırasıyla
{"code": "INVITATION_BLOCKED", "blockers": [{"type": "BOOKING", "businessName": "Merkez Halı Saha", "pitchName": "A Sahası", "startsAt": "2026-12-28T18:00:00Z"}]}
```

| `nextStep` | Hesap | `accept` ne yapar |
|---|---|---|
| `REGISTER` | Yok veya doğrulanmamış | Adı davetten, telefonu ve parolayı istekten alır; rolü `EMPLOYEE`, hesap aktif olur. Bekleyen kayıt kodu silinir. Telefon boşsa 400 |
| `SET_PASSWORD` | Pasif | Yalnız parolayı değiştirir, hesabı `EMPLOYEE` olarak açar. Gelen telefona bakmaz |
| `LOGIN` | Aktif oyuncu | `LOGIN_REQUIRED` |

`accept` ile açılan hesapta giriş kilidi kalkar, yanlış parola sayısı sıfırlanır.

`accept-as-player` e-postayı oturumdaki kullanıcının kimliğinden bulur ve tek değer olarak okur; kullanıcı kilitten önce entity olarak okunursa kilitten sonra da eski hâli kalır. Metot rolü `EMPLOYEE`, `returns_to_player`'ı `true` yapar ve bütün oturumları kapatır. Parola, ad ve telefon değişmez.

| `blockers[].type` | Kayıt |
|---|---|
| `HOLD` | Süresi dolmamış ayırma |
| `BOOKING` | Başlamamış kesinleşmiş rezervasyon |
| `AD` | Açık ilan (`AdRule`) |
| `JOIN_REQUEST` | Cevap bekleyen istek (`AdRule.status`) |
| `PARTICIPATION` | Başlamamış, iptal edilmemiş maça kabul edilmiş istek |

### Hata kodları

Kabul engelleri üç adreste de aynı sırayla denetlenir:

| Sıra | Kod | HTTP | `detail` | Ne zaman |
|---|---|---|---|---|
| 1 | `INVALID_CODE` | 422 | 06'daki | Kod yanlış, iptal edilmiş, kilitlenmiş veya süresi geçmiş |
| 2 | `ACCOUNT_SUSPENDED` | 422 | 06'daki | Hesap askıda; durumu ne olursa olsun |
| 3 | `OWNER_CANNOT_JOIN` | 422 | "İşletme hesabı çalışan olamaz." | Aktif sahip |
| | `ADMIN_CANNOT_JOIN` | 422 | "Yönetici hesabı çalışan olamaz." | Yönetici |
| | `ALREADY_WORKING` | 422 | "Zaten bir işletmede çalışıyorsun." | Aktif çalışan |
| 4 | `INVALID_CODE` | 422 | 06'daki | Kod daha önce kabul edilmiş |
| 5 | `INVITATION_UNAVAILABLE` | 422 | "Bu davet şu an kabul edilemez. Davet eden işletmeyle görüş." | Davet eden sahip askıda |
| 6 | `INVITATION_FULL` | 409 | "Kontenjan doldu." | Aranan sayı doldu |

Diğer yeni kodlar:

| Kod | HTTP | `detail` |
|---|---|---|
| `LOGIN_REQUIRED` | 422 | "Önce giriş yap." |
| `INVITATION_BLOCKED` | 409 | "Daveti henüz kabul edemezsin." |
| `ALREADY_EMPLOYEE` | 409 | "Bu kişi zaten çalışanın." |
| `INVITATION_CHANGED` | 409 | "Davetin durumu değişti." |
| `INVITATION_NOT_SENT` | 422 | "Davet gönderilemedi." |

Ekrandaki karşılıklarını 31 yazar.

### Kurallar

- **Kodu arama:** E-postanın süresi geçmemiş davetleri `id` sırasıyla kilitlenir. Sıra olmazsa iki istek birbirini bekleyip kilitlenebilir. Kod, iptal edilmemiş ve 5 yanlış denemeye ulaşmamış satırların hepsiyle karşılaştırılır. Hiçbiri tutmazsa hepsinin `attempt_count`'u artar; bunun kalıcı olması için sınıf `@Transactional(noRollbackFor = AppException.class)` taşır.
- **Kilit sırası:** Önce davet, sonra kullanıcı satırı. Davet, kişi satırlarını da korur. Yeni kod, iptal ve çıkarma da aynı sırayı izler.
- **Engeller**, kullanıcı satırı kilitlendikten sonra okunur; docs/03'teki oyuncu kilidiyle birlikte yeni ayırma ve isteği dışarıda bırakır.
- **Çıkarma:** `ended_at` yazılır; `returns_to_player` `true` ise rol `PLAYER`, değilse hesap `PASSIVE` olur; oturumlar kapanır. `accepted_at` değişmez.
- **E-posta:** Kodların BCrypt özeti transaction'dan önce üretilir. Hesabı uzun sürer; içeride yapılsa veritabanı bağlantısı boşuna tutulurdu. Davet kaydedilip transaction bittikten sonra e-postalar sanal iş parçacıklarıyla aynı anda gönderilir. Metin docs/03'ün 10. bölümündedir; bitiş `TurkeyTime` ile, "3 Ocak 2027, 14:31" biçiminde yazılır.
- **Gönderim sonucu:** Satır `code_sent_at` boş kaydedilir. Bir e-postanın hatası diğerlerini durdurmaz. Hepsi sonuçlanınca, gidenlerin `code_sent_at`'i yeni bir transaction'da yazılır: önce davet kilitlenir, satırlar davetin kimliği ve `code_hash` ile bulunur.
- **Hiç kimseye gitmeyen davet:** Satırlarıyla birlikte silinir ve `INVITATION_NOT_SENT` döner. Bu arada bir kişi kabul ettiyse davet kalır ve cevap 201'dir.
- **Yeni kod:** `code_hash` ile birlikte `code_sent_at` boşaltılır, e-posta gidince dolar. Gitmezse `EMAIL_NOT_SENT` döner; yeni kod kayıtta, kişi `NOT_SENT` kalır, eski kod geçersizdir.

### Bildirimler

FR-57'nin rol kuralı:

- `NotificationType.getRoles()`: sahibe ve çalışana gidenler `NEW_BOOKING` ve `BOOKING_CANCELLED_FOR_BUSINESS`; yalnız sahibe gidenler `APPLICATION_DECIDED` ve `NEW_REVIEW`; kalanlar oyuncuya. `NotificationType.of(role)` rolün türlerini verir.
- Liste, okunmamış sayısı ve "tümünü okundu say", kişinin şimdiki rolünün türleriyle sınırlanır. Çalışanda ayrıca işe başladığı an ve sonrası alınır.
- Telefon bildirimi yalnız o anki rolü türün rollerinden biri olan kişiye gider. Kayıt her durumda yazılır.

### Sorgular

- `InvitationRepository`: işletmenin davetleri; e-postanın süresi geçmemiş davetleri, `id` sırasıyla `PESSIMISTIC_WRITE`; `lockById`
- `InvitationRecipientRepository`: davetlerin kişileri; davetlerde e-postanın iptal edilmemiş satırları; satırın davet kimliği, işletmesiyle; davetin kabul edilmiş kişi sayısı; `code_hash`'leri verilen satırlara `code_sent_at` yazma; davetin satırlarını silme
- `EmployeeRepository`: süren çalışanlar, kullanıcısıyla; satırın kullanıcı kimliği, işletmesiyle; kişinin süren işinin başlangıcı
- `UserRepository`: kullanıcının e-postası, tek değer olarak
- `VerificationCodeRepository`: kullanıcının kodlarını silme
- `BookingRepository`, `PlayerAdRepository`, `JoinRequestRepository`: oyuncunun engelleri, saha ve işletmesiyle tek sorguda
- `NotificationRepository`, `SessionRepository`: rol türleri ve başlangıç anı ölçütü

## 6. Adımlar

1. Adresleri, hata kodlarını, `InvalidInputException`'ı, `OptionalPhone`'u, DTO'ları ve sorguları yaz.
   - Kontrol: `backend/` içinde `./mvnw -DskipTests package` → `BUILD SUCCESS`
2. `InvitationMails`'i ve `StaffServiceImpl`'in davet, liste, yeni kod ve iptal metotlarını yaz. E-posta gönderen metotların kendisinde `@Transactional` yoktur; `TransactionTemplate` kullanılır.
   - Kontrol: `./mvnw test -Dtest=StaffInvitationTest` → geçer
3. `InvitationServiceImpl`'i yaz. Üç adres kodu arayan ve engelleri denetleyen aynı iki özel metottan geçer.
   - Kontrol: `./mvnw test -Dtest='InvitationAcceptTest,InvitationBlockerTest'` → geçer
4. Çıkarmayı yaz.
   - Kontrol: `./mvnw test -Dtest=EmployeeRemovalTest` → geçer
5. Bildirimleri role göre süz.
   - Kontrol: `./mvnw test` → bütün testler geçer

## 7. Uç durumlar

- **Son yer için aynı anda gelen kabuller:** Davetin kilidi sırayla işletir; ilki çalışan olur, diğerleri `INVITATION_FULL` alır ve hesapları değişmez. Girişsiz ve oyuncu kabulü birbirini de bekler.
- **Kabul ile iptal aynı anda:** Önce işlenen geçerlidir; kabul `INVALID_CODE` veya iptal `INVITATION_CHANGED` alır.
- **Aynı kişinin iki işletmenin davetini aynı anda kabul etmesi:** Biri geçer, diğeri 4xx alır; kişinin tek süren işi olur.
- **Kabul sürerken saat ayırma veya istek gönderme:** Ya önce ayırma yapılır ve kabul `INVITATION_BLOCKED` alır ya da kabul önce biter ve ayırma 401 alır.
- **Kabul sürerken hesabın askıya alınması:** Askı önceyse kabul `ACCOUNT_SUSPENDED` alır ve rol değişmez.
- **Çift dokunma:** İkinci `accept`, `ALREADY_WORKING` alır. Oyuncunun ikinci isteği, oturumu kapandığı için 401 alır.
- **E-postalar giderken yanlış kod denenirse:** Deneme, satırı davet kilitliyken okuyup yazar. `code_sent_at` da aynı kilitle yazılır; kilitsiz yazılırsa deneme onu boş değerle ezer ve kodu giden kişi `NOT_SENT` görünür.
- **"Gitmedi" sayılan e-posta sonradan ulaşırsa** (ör. Brevo zaman aşımı): Kod çalışır; `code_sent_at` kabulü engellemez.
- **Gönderim yarıda kesilirse** (sunucu yeniden başlarsa): Davet kalır ve herkes `NOT_SENT` görünür. Gitmiş kodlar çalışır, sahip gerekene yeni kod gönderir.
- **Kod doğrulandıktan sonra durum değişirse:** `accept` her şeyi yeniden denetler; `verify` yer ayırmaz.
- **Yarım kalmış kayıt:** Rolü, adı ve telefonu davetle değişir; eski kayıt kodu artık çalışmaz.
- **Çıkarılan çalışanın eski kodu:** `INVALID_CODE`; yeri eski davetle dolmaz (FR-14).
- **Pasifken oyuncu olarak açılan hesap:** Daveti oyuncu gibi kabul eder, çıkarılınca oyuncuya döner.
- **Sahibin kendi e-postasını davet etmesi:** Davet gider, kod girilince `OWNER_CANNOT_JOIN` çıkar.
- **Rolü değiştikten sonra gelen oyuncu bildirimi** (ör. yorumuna cevap): Kaydı yazılır, telefona gitmez; oyuncuya dönünce görünür.

## 8. Sınırlar

- Daveti yeniden açma, süresini uzatma, aranan sayıyı değiştirme ve davetin tamamını iptal etme yoktur.
- Davet bağlantısı (URL) ve e-posta dışında davet yolu eklenmez; davet için uygulama bildirimi gönderilmez.
- Kod, parola ve telefon loga ve cevaplara yazılmaz.
- Çalışana yetki seviyesi, vardiya veya ücret alanı eklenmez. Çalışan işten kendisi ayrılamaz.
- E-posta sırası, yeniden deneme görevi ve Brevo'nun toplu gönderimi kullanılmaz.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

Süreler `MutableClock` ile ileri alınır; kod `FakeMailService`'teki e-postadan okunur.

- [ ] `./mvnw test` → önceki testler dahil hepsi geçer; `AccessRulesTest` 8 yeni adresi de denetler (FR-10)
- [ ] `StaffInvitationTest` (FR-13):
  - Davet kaydedilir, her kişiye docs/03'teki metinle ayrı kod aynı anda gider; e-posta küçük harfli, ad boşluksuz saklanır, kod BCrypt özetidir ve cevapta yoktur
  - Boş, 0 ve kişi sayısından fazla aranan sayı, yinelenen e-posta, boş ad, bozuk e-posta ve 11 kişi doğru alan hatasını alır, e-posta gitmez; 10 kişi davet edilir. Süren çalışan `ALREADY_EMPLOYEE` alır, başka işletme aynı kişiyi davet eder
  - Üç kişiden birinin e-postası gitmeyince cevap 201'dir; yalnız o kişi `NOT_SENT`, diğerleri `WAITING` görünür ve kodları çalışır. Yeni kodla `WAITING` olur, iptal edilebilir; e-postası sonradan ulaşırsa kodu kabul edilir
  - Hiçbir e-posta gitmeyince `INVITATION_NOT_SENT` döner, davet kaydı kalmaz ve kodlar çalışmaz; bu sırada biri kabul ettiyse davet kalır, cevap 201'dir
  - Yeni kod gönderilemezse `EMAIL_NOT_SENT` döner, kişi `NOT_SENT` olur, eski kod çalışmaz
  - Davet başka bir transaction'da kilitliyken `code_sent_at` yazımı bekler; o transaction satırı eski değeriyle yazsa da kişi `WAITING` görünür
  - 5 yanlış denemeden sonra doğru kod da reddedilir ve kişi `LOCKED` görünür, diğer kişi etkilenmez; yeni kod sayıyı sıfırlar, davetin bitişini değiştirmez
  - İptal edilen kodla girilmez, aranan sayı değişmez; ikinci iptal 200, kabul etmiş kişiyi iptal ve ona yeni kod 409 alır
  - 7 gün dolmadan 1 dakika önce kod geçerli, 1 dakika sonra geçersizdir; iki tablodaki bütün durumlar doğru görünür
  - Çalışan, oyuncu ve yönetici 403, girişsiz istek 401, onaysız sahip `BUSINESS_NOT_APPROVED`, başka işletmenin kaydı 404 alır
  - Liste, 1 ve 5 davette aynı sayıda sorgu çalıştırır
- [ ] `InvitationAcceptTest` (FR-66, 67, 70):
  - Hesabı olmayan kişi telefon ve parolayla çalışan olur, dönen oturumla takvimi görür; telefonsuz istek 400, kayıtlı telefon 409 alır ve hesap açılmaz
  - `verify` art arda iki kez çağrılınca da `REGISTER` döner; yer dolmaz, hesap açılmaz
  - Yarım kalmış kayıt çalışan hesabına döner, eski kayıt kodu geçersizdir
  - Oyuncu `LOGIN` alır; girişsiz kabulü `LOGIN_REQUIRED`, başkasının koduyla kabulü `INVALID_CODE` alır. Kendi koduyla rolü değişir, parolası değişmez, bütün oturumları kapanır
  - Sahip, yönetici, çalışan ve askıdaki hesap yalnız doğru kodda kendi kodunu alır, yanlış kodda `INVALID_CODE`. Davet eden sahip askıdayken `INVITATION_UNAVAILABLE`, askı kalkınca kabul geçer
  - Oyuncunun satırını kilitleyip `suspended_at` yazan bir transaction sürerken gelen `accept-as-player` bekler, sonra `ACCOUNT_SUSPENDED` alır; hesap oyuncu ve askıda kalır
  - Son yere aynı anda gelen iki girişsiz ve bir oyuncu kabulünden yalnız biri geçer (6 tekrar)
  - İki işletmeden gelen iki kod da çalışır; aynı anda gelen 5 yanlış deneme ikisinde de 5 sayılır
  - Aynı anda gelen kabul ve iptalden yalnız biri işlenir; iki davetini aynı anda kabul eden kişinin tek işi olur (6 tekrar)
- [ ] `InvitationBlockerTest` (FR-67):
  - Beş engel türü maç sırasıyla döner ve rol değişmez. Başlamış maç, süresi dolmuş ayırma ve reddedilmiş istek listede yoktur
  - Maçına 30 dakikadan az kalan ilan ve istek engel sayılmaz; aynı maçın rezervasyonu `BOOKING` engelidir (FR-55)
  - Engeller bitince kabul geçer
  - Aynı anda gelen kabul, saat ayırma ve istek göndermeden sonra çalışanın etkin ayırması veya isteği kalmaz (8 tekrar)
- [ ] `EmployeeRemovalTest` (FR-14):
  - Çıkarılan çalışanın oturumu, oyuncuya dönse de hemen 401 alır. Davetle açılan hesap giriş yapamaz; eski kodu çalışmaz, davette yeri dolu kalır
  - Pasif hesap yeni davette `SET_PASSWORD` alır; adı ve telefonu değişmeden açılır. Önceki işletmenin ikinci çıkarma isteği bu hesabı etkilemez
  - Oyuncudan gelen çalışan çıkarılınca eski rezervasyonlarıyla oyuncu olur. Pasifken oyuncu olarak kaydolup yeniden çalışan olan hesap da oyuncuya döner
- [ ] `RoleNotificationTest` (FR-57):
  - Oyuncu çalışan olunca hem eski hem çalışırken gelen oyuncu bildirimleri listede ve sayıda görünmez; "tümünü okundu say" onları okunmuş yapmaz. Çıkarılınca okunmamış olarak görünürler
  - İkinci işletmede işe başlayan kişi ilk işletmenin bildirimlerini görmez
  - Çalışana oyuncu türünde telefon bildirimi gitmez, işletme türünde gider; oyuncunun telefonuna işletme türü gitmez
- [ ] `NotificationTypeTest` (FR-57): çalışan 2, sahip 4, oyuncu kalan 10 türü alır; yönetici hiçbirini almaz
- [ ] `OptionalPhoneTest` (FR-67): `null` ve cep telefonu geçer; boş metin ve başka numara geçmez
- [ ] Yayındaki backend'de proje sahibi kendi ikinci e-postasını davet eder → e-posta gelir, içindeki kod kabul edilir

## 10. Çıktılar

- Çalışan daveti, kontenjan, kodu gitmeyen kişinin işaretlenmesi, yeni kod ve kişinin davetini iptal etme
- Koda ve hesabın durumuna göre üç kabul yolu
- Çalışan çıkarma; oyuncuya dönüş veya pasif hesap
- Rolü değişen kişide role göre süzülen bildirimler
