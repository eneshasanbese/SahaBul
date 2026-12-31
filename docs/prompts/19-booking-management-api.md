# [19] Rezervasyon Listesi, Ayrıntısı ve İptal API'si

## 1. Amaç ve kapsam

- **Hedef:** Oyuncu gelecek, geçmiş ve iptal edilmiş rezervasyonlarını görür, süresi içinde iptal eder. Sahip, çalışan ve yönetici rezervasyonu müşterisiyle görür, maç başlayana kadar gerekçe yazarak iptal eder. Uygulama rezervasyonunun ücreti iptalle birlikte iade edilir.
- **Karşılanan gereksinimler:** FR-23 (adres), FR-30 (müşteri bilgisi), FR-31, FR-41, FR-42, FR-43, FR-44, FR-58 (iptal ve iade bildirimleri), FR-69, FR-70 (sahibi askıdaki çalışanın iptali)
- **Kapsam dışı:**
  - Saat ayırma ve ödeme → 18; işletme takvimi → 12
  - Kartta ve ayrıntıda değerlendirme bilgisi → 24; ilan bilgisi ve iptalde ilanın kapanması → 26; ilanın isteklerinin düşmesi ve onlara giden bildirim → 27
  - Ekranlar → 23

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `01-database-schema.md`, `02-backend-foundation.md`, `03-deployment.md`, `06-account-api.md`, `08-notification-api.md`, `09-business-api.md`, `10-pitch-api.md`, `11-working-hours-api.md`, `12-calendar-api.md`, `17-discovery-api.md`, `18-booking-payment-api.md`
- **Diğer modüllerden kullandıkları:**
  - 01 → `Booking`, `Payment`, `Refund` ve enum'ları, `uk_refunds_payment_id` indeksi
  - 02 → `AccessRules`, `CurrentUser`, `ErrorCode` ve hata sınıfları, `PageQuery`, `PageResponse`, `Clock`, `TestUsers`
  - 08 → `NotificationEvent`, `NotificationTexts`
  - 10 → `TestBusinesses`
  - 12 → `IBusinessAccessService.requireCalendar`, telefon rezervasyonu
  - 18 → `CancellationRule`, `BookingRepository.lockOwn`, `EmployeeRepository.currentUserIds`, `PaymentRepository`, saat ayırma ve ödeme
- **Diğer modüllere verdikleri:**
  - 23 → 5. bölümdeki API
  - 24, 26 → `BookingCardResponse` ve `BookingDetailResponse`'a eklenecek alanlar
  - 26, 27 → `CancellationServiceImpl`'deki ortak iptal metodu

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/01](../01-project-overview.md) | 4. bölümdeki Kural 5 ve 6 |
| [docs/02](../02-functional-requirements.md) | FR-23, FR-30, FR-31, FR-41 – FR-44, FR-58, FR-69, FR-70 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Backend), 5. API ve hata kuralları, 8. Ödeme, 13. Test |
| [docs/04](../04-database-design.md) | 6.1 `bookings`, 6.2 `payments`, 6.3 `refunds` |
| [docs/05](../05-ui-ux-guidelines.md) | Ekran 6 (bildirim metinleri), Ekran 11: Rezervasyonlarım, Ekran 12: Rezervasyon ayrıntısı |
| [docs/06](../06-authentication-authorization.md) | 3. bölümdeki rezervasyon tablosu, 4. Kaydın sahibine bağlı yetkiler, 5. Duruma bağlı yetkiler |

## 4. Dosyalar

Yollar `backend/src/main/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `auth/AccessRules.java` | değişecek | 5. bölümdeki 4 adres |
| `exception/ErrorCode.java` | değişecek | 5. bölümdeki 3 kod |
| `repository/`: `BookingRepository`, `PaymentRepository`, `RefundRepository` | değişecek | 5. bölümdeki sorgular |
| `dto/booking/` | değişecek | Liste, ayrıntı ve iptal `record`'ları, `BookingTab` |
| `service/event/`: `BookingCancelledEvent`, `RefundIssuedEvent`, `BusinessBookingCancelledEvent` | yeni | Bildirim olayları |
| `service/interfaces/` ve `service/impl/`: `IBookingService` + `BookingServiceImpl` | yeni | Liste ve ayrıntı |
| `…/ICancellationService` + `CancellationServiceImpl` | yeni | Oyuncunun ve işletmenin iptali, iade |
| `controller/interfaces/` ve `controller/impl/`: `IBookingController` + `BookingControllerImpl` | yeni | 5. bölümdeki 4 adres |

Testler `backend/src/test/java/com/sahabul/booking/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `BookingListTest.java` | yeni | Sekmeler, sıra, sayfa |
| `BookingDetailTest.java` | yeni | Role göre ayrıntı ve yetki |
| `CancellationTest.java` | yeni | İptal, iade, bildirim, aynı anda gelen istekler |
| `CancellationEventsTest.java` | yeni | Üç bildirimin alıcısı, hedefi ve metni; Spring açmaz |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Ortam değişkenleri:** Yok.
- **Migration:** Yok.

### API

| Metot ve adres | Roller | Başarılı cevap | Hata kodları |
|---|---|---|---|
| `GET /api/bookings?tab=UPCOMING&page=0&size=20` | oyuncu | 200 `PageResponse<BookingCardResponse>` | 400 `VALIDATION_FAILED`, `INVALID_REQUEST` |
| `GET /api/bookings/{id}` | bütün roller | 200 `BookingDetailResponse` | 404 `NOT_FOUND` |
| `POST /api/bookings/{id}/cancel` | oyuncu | 200 `BookingDetailResponse` | 404 `NOT_FOUND`; 409 `BOOKING_ALREADY_CANCELLED`; 422 `CANCEL_WINDOW_CLOSED` |
| `POST /api/bookings/{id}/staff-cancel` | sahip, çalışan, yönetici | 200 `BookingDetailResponse` | 400 `VALIDATION_FAILED`; 404 `NOT_FOUND`; 409 `BOOKING_ALREADY_CANCELLED`; 422 `MATCH_STARTED` |

- Oyuncu yalnız kendi rezervasyonuna ulaşır; başkasınınki ve telefon rezervasyonu 404 alır.
- Sahip ve çalışan `requireCalendar`'dan geçer: başka işletmenin rezervasyonu 403 alır, sahibi askıdaki çalışan görür ve iptal eder (FR-70).
- `HELD` ve `EXPIRED` kayıtlar rezervasyon değildir; dört adreste de hiçbir role görünmez, 404 alır.

`tab` gönderilmezse `UPCOMING`'dir. Maç, başlangıcından 1 saat sonra biter:

| `tab` | İçerik | Sıra |
|---|---|---|
| `UPCOMING` | `CONFIRMED`, maçı bitmemiş | Başlangıç, sonra `id`; yakından uzağa |
| `PAST` | `CONFIRMED`, maçı bitmiş | Yeniden eskiye |
| `CANCELLED` | `CANCELLED` | Maç tarihine göre yeniden eskiye |

```json
// BookingCardResponse
{"id": 40, "businessName": "Merkez Halı Saha", "pitchName": "A Sahası", "districtName": "Kadıköy", "startsAt": "2026-12-28T17:00:00Z", "price": 1500, "cancelledByRole": null}
// BookingDetailResponse, oyuncuya; işletme iptal etmiş
{"id": 40, "status": "CANCELLED", "source": "APP", "startsAt": "2026-12-28T17:00:00Z", "price": 1500, "pitchId": 4, "businessName": "Merkez Halı Saha", "pitchName": "A Sahası", "districtName": "Kadıköy", "provinceName": "İstanbul", "address": "Örnek Mah. 1. Sok. No: 1",
 "started": false, "ended": false, "cancellable": false, "customer": null,
 "cancellation": {"cancelledAt": "2026-12-26T18:51:46Z", "role": "EMPLOYEE", "name": null, "reason": "Zemin bakımı"},
 "refund": {"amount": 1500, "refundedAt": "2026-12-26T18:51:46Z"}}
// Diğer rollerde "customer"; "enteredByName" yalnız telefon rezervasyonunda dolu
{"fullName": "Örnek Müşteri", "phone": "+905550000009", "enteredByName": "Örnek Çalışan"}
// POST /api/bookings/40/staff-cancel
{"reason": "Zemin bakımı"}
```

| Alan | Kural |
|---|---|
| `started`, `ended` | Maç başladıysa ve bittiyse `true`; uygulama telefonun saatine bakmaz |
| `cancellable` | `CONFIRMED` ve oyuncuda `CancellationRule.playerCanCancel`, diğer rollerde maç başlamamış |
| `customer` | Oyuncuda null. Uygulama rezervasyonunda oyuncunun güncel adı ve telefonu |
| `cancellation` | İptal edilmediyse null. `name` oyuncuda null: işletmede kimin iptal ettiği ona gösterilmez |
| `refund` | Yalnız oyuncuda ve iptal edilmişse dolu |
| `reason` | İstekte baştaki ve sondaki boşluk atılır. Boşsa "Gerekçeyi yaz.", 500 karakterden uzunsa "Gerekçe en çok 500 karakter olabilir." |

### Hata kodları

| Kod | HTTP | `detail` |
|---|---|---|
| `BOOKING_ALREADY_CANCELLED` | 409 | "Bu rezervasyon zaten iptal edilmiş." |
| `CANCEL_WINDOW_CLOSED` | 422 | "Maça 3 saatten az kaldığı için iptal edilemez." |
| `MATCH_STARTED` | 422 | "Maç başladığı için iptal edilemez." |

### Sorgular

- `BookingRepository`: üç sekmenin sayfalı sorguları (saha, işletme ve ilçe birlikte okunur); ayrıntı (saha, işletme, ilçe, il, oyuncu birlikte); `lockById(id)`, `PESSIMISTIC_WRITE`
- `PaymentRepository`: rezervasyonun `SUCCEEDED` ödemesi
- `RefundRepository`: rezervasyonun iadesi

### Bildirimler

| İptal eden | Oyuncuya | Sahibe ve süren çalışanlara |
|---|---|---|
| Oyuncu | `REFUND_ISSUED` | `BOOKING_CANCELLED_FOR_BUSINESS` |
| Sahip, çalışan | `BOOKING_CANCELLED`, sonra `REFUND_ISSUED` | — |
| Yönetici | `BOOKING_CANCELLED`, sonra `REFUND_ISSUED` | `BOOKING_CANCELLED_FOR_BUSINESS` |

Telefon rezervasyonunda oyuncu sütunu geçerli değildir. Metinler docs/05 Ekran 6'dadır; hedef rezervasyondur.

## 6. Adımlar

1. Adresleri, hata kodlarını, DTO'ları ve sorguları yaz.
   - Kontrol: `backend/` içinde `./mvnw -DskipTests package` → `BUILD SUCCESS`
2. Listeyi yaz.
   - Kontrol: `./mvnw test -Dtest=BookingListTest` → geçer
3. Ayrıntıyı yaz: kaydı bul, durumunu ve yetkiyi denetle, role göre alanları doldur.
   - Kontrol: `./mvnw test -Dtest=BookingDetailTest` → geçer
4. İki iptal metodunu yaz. Tek transaction'da, sırayla:
   1. Kaydı kilitle: oyuncuda `lockOwn`, diğerlerinde `lockById` ve ardından `requireCalendar`.
   2. Durumu, sonra süreyi denetle. "Şimdi" kilitten sonra okunur. Kilit beklenirken iptal süresi dolmuş veya maç başlamış olabilir.
   3. Ortak metot kaydı `CANCELLED` yapar; iptal edenin kimliğini, o anki adını ve rolünü, varsa gerekçeyi yazar.
   4. Uygulama rezervasyonunda başarılı ödemenin tutarıyla `refunds` satırını yazar.
   5. Tablodaki olayları yayınlar ve ayrıntıyı döndürür.
   - Kontrol: `./mvnw test` → bütün testler geçer

## 7. Uç durumlar

- **Aynı rezervasyonu iki kişi aynı anda iptal ederse:** İkincisi kilidi bekler ve `BOOKING_ALREADY_CANCELLED` alır. Tek iade ve tek bildirim grubu oluşur; `uk_refunds_payment_id` son güvencedir.
- **Kilitten önce okuma:** İptalde kayıt kilitlenmeden önce okunmaz. Hibernate aynı transaction'da okunmuş kaydı kilitlerken yenilemez; eski durumla karar verilirdi.
- **İptal sahayı kilitlemez:** Yalnız rezervasyon satırı kilitlenir. Aynı anda gelen saat ayırma, iptal bitmediyse `SLOT_TAKEN` alır.
- **İptal edilen saat (FR-43):** Ek işlem gerekmez; koşullu indeks yalnız `HELD` ve `CONFIRMED` kayıtlara bakar.
- **Fiyat sonradan değiştiyse:** İade, ödemenin tutarıdır.
- **Süren maç:** `UPCOMING`'dedir, `started` `true`, `ended` `false`, `cancellable` hiçbir rolde `true` değildir.
- **Sonradan görünmez olan saha:** Rezervasyon ve ayrıntısı açılmaya devam eder.
- **Askıya alınmış oyuncunun rezervasyonu:** İşletme görür ve iptal eder; iade ve bildirim kayıtları yine yazılır (FR-61).
- **İptal edenin adı sonradan değişirse:** Kayıtta iptal anındaki ad kalır.

## 8. Sınırlar

- Kısmi iade, iptal ücreti ve iptali geri alma eklenmez.
- Rezervasyonun saatini veya sahasını değiştirme eklenmez.
- Sahip, çalışan ve yönetici için rezervasyon listesi eklenmez; rezervasyona takvimden ve bildirimden ulaşırlar.
- Müşterinin e-postası hiçbir cevapta dönmez.
- Telefon rezervasyonunun müşterisine bildirim veya SMS gitmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `./mvnw test` → önceki testler dahil hepsi geçer; `AccessRulesTest` 4 yeni adresi de denetler (FR-10)
- [ ] `BookingListTest` (FR-31):
  - Süren ve gelecek maçlar `UPCOMING`'de yakından uzağa, bitmiş maçlar `PAST`'ta, iptaller `CANCELLED`'da yeniden eskiye gelir
  - Ayrılmış, süresi dolmuş ve başka oyuncunun kaydı hiçbir sekmede yoktur
  - Sahası sonradan yayından kalkan rezervasyon listede kalır
  - Aynı saatte iki sahada rezervasyonu olan oyuncunun sayfaları birlikte bütün kayıtları tekrarsız verir
  - Sorgu sayısı 3 ve 9 kayıtta aynıdır; tanınmayan `tab` 400 alır
- [ ] `BookingDetailTest`:
  - Oyuncuda `customer` ve iptal edenin adı null'dur; sahip, çalışan ve yönetici müşterinin adını ve telefonunu görür (FR-30, 69)
  - Telefon rezervasyonunda girilen müşteri ve girenin adı gelir; oyuncu 404 alır
  - Sahası sonradan yayından kalkan rezervasyonun ayrıntısı oyuncuya açılır
  - `cancellable`: maça 2 saat kala oyuncuda `false`, çalışanda `true`; başlamış maçta ikisinde de `false`. Gelecek maçta `started` ve `ended` `false`; süren maçta yalnız `started`, bitmiş maçta ikisi de `true`
  - Başka oyuncu 404, başka işletme 403, girişsiz istek 401 alır; ayrılmış ve süresi dolmuş kayıt bütün rollerde 404'tür (FR-10)
  - Sahibi askıdaki çalışan ayrıntıyı görür ve iptal eder (FR-70)
- [ ] `CancellationEventsTest`: Oyuncuya giden iptal metninde işletmenin adı da yazar, işletmeye gidende yazmaz; iade metninde tutar yazar (FR-58)
- [ ] `CancellationTest`:
  - Oyuncu maça 3 saatten çok varken iptal eder; daha az kaldıysa 422 alır, kayıt ve iade değişmez (FR-41). Tam 3 saat sınırını 18'deki `CancellationRuleTest` denetler
  - İade tutarı ödenen tutardır; saha fiyatı sonradan değişse de aynıdır. Reddedilen kart denemesi iade edilmez (FR-44)
  - İptal edilen saati başka oyuncu hemen ayırır, çalışan telefon rezervasyonu girer (FR-43)
  - Sahip, çalışan ve yönetici gerekçeyle iptal eder; boş, yalnız boşluk ve 501 karakterlik gerekçe 400, başlamış maç 422 alır (FR-42, 69)
  - Telefon rezervasyonunun iptalinde iade satırı ve müşteriye bildirim yoktur
  - Bildirimler tablodaki gibi gider; işten ayrılmış çalışana gitmez. Askıya alınmış oyuncunun iadesi ve bildirimi yine yazılır (FR-58, 61)
  - İptal edilmiş rezervasyon, maç başlamış olsa da `BOOKING_ALREADY_CANCELLED` verir; iptal edenin adı sonradan değişse de kayıtta kalır
  - Oyuncu ve işletme aynı anda iptal edince biri 200, diğeri `BOOKING_ALREADY_CANCELLED` alır; tek iade vardır. Aynı oyuncunun 8 isteğinde de böyledir
  - Oyuncu `staff-cancel`'da, çalışan `cancel`'da 403 alır (FR-10)

## 10. Çıktılar

- Oyuncunun üç sekmeli rezervasyon listesi
- Role göre rezervasyon ayrıntısı
- Oyuncu, işletme ve yönetici iptali; iade kaydı ve bildirimleri
