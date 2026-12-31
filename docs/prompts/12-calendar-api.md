# [12] Takvim API'si

## 1. Amaç ve kapsam

- **Hedef:** Sahip, çalışan ve yönetici bir sahanın seçilen günündeki bütün saatleri durumlarıyla görür. Sahip ve çalışan saat kapatır, kapalı saati açar ve telefon rezervasyonu girer. Bir saatin ayrılabilir olup olmadığı tek yerde kontrol edilir.
- **Karşılanan gereksinimler:** FR-20, FR-21, FR-26, FR-27, FR-30, FR-69, FR-70
- **Kapsam dışı:**
  - Takvim ekranı → 16
  - Oyuncunun gördüğü boş ve dolu saatler → 17
  - Oyuncunun saat ayırması ve ödeme → 18
  - Rezervasyon ayrıntısı ve iptali → 19

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `01-database-schema.md`, `02-backend-foundation.md`, `03-deployment.md`, `06-account-api.md`, `08-notification-api.md`, `09-business-api.md`, `10-pitch-api.md`, `11-working-hours-api.md`
- **Diğer modüllerden kullandıkları:**
  - 01 → `Booking`, `SlotClosure` ve repository'leri, `uk_bookings_pitch_id_starts_at` indeksi
  - 02 → `AccessRules`, `CurrentUser`, `ErrorCode` ve hata sınıfları, `Clock`, `TurkeyTime`, `TestUsers`
  - 06 → `@ValidPhone`
  - 10 → `IBusinessAccessService`, `IPitchScheduleService`, `PITCH_HAS_BOOKINGS` ve `conflicts` biçimi, `TestBusinesses`
  - 11 → `IPitchHoursService.load`, `PitchHours`, `SlotPrices`
- **Diğer modüllere verdikleri:**
  - 16 → 5. bölümdeki API
  - 18 → `ISlotService.lockBookable`, `SLOT_TAKEN`, `SLOT_NOT_BOOKABLE`
  - 19 → `IBusinessAccessService.requireCalendar`

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/02](../02-functional-requirements.md) | FR-15, FR-18, FR-20, FR-21, FR-26, FR-27, FR-30, FR-69, FR-70 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Backend), 5. API ve hata kuralları, 7. Takvim ve süreler, 13. Test |
| [docs/04](../04-database-design.md) | 5.1 `pitches`, 5.4 `slot_closures`, 6.1 `bookings` |
| [docs/05](../05-ui-ux-guidelines.md) | Ekran 17: Takvim |
| [docs/06](../06-authentication-authorization.md) | 3. Rezervasyon ve ödeme tablosu, 4–6. bölümler |

## 4. Dosyalar

Yollar `backend/src/main/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `auth/AccessRules.java` | değişecek | 5. bölümdeki 6 adres |
| `exception/ErrorCode.java` | değişecek | 5. bölümdeki 5 kod |
| `repository/BookingRepository.java`, `SlotClosureRepository.java` | değişecek | 5. bölümdeki sorgular |
| `dto/calendar/` | yeni | İstek ve cevap `record`'ları, `SlotType` |
| `service/interfaces/IBusinessAccessService.java`, `service/impl/BusinessAccessServiceImpl.java` | değişecek | Askıdayken de çalışan takvim yetkisi |
| `service/interfaces/ISlotService.java`, `service/impl/SlotServiceImpl.java` | yeni | Saatin ayrılabilir olduğunun kontrolü |
| `service/interfaces/ICalendarService.java`, `service/impl/CalendarServiceImpl.java` | yeni | Takvim, kapatma, açma, telefon rezervasyonu |
| `controller/interfaces/ICalendarController.java`, `controller/impl/CalendarControllerImpl.java` | yeni | 5. bölümdeki adresler |

Testler `backend/src/test/java/com/sahabul/` altındadır; yalnız adı yazılanlar `calendar/` klasöründedir:

| Yol | Durum | İçerik |
|---|---|---|
| `support/TestBusinesses.java` | değişecek | Kapalı saat ekleyen `addClosure` |
| `support/MutableClock.java` | değişecek | Saati verilen ana getiren `set` |
| `exception/ErrorCodeTest.java` | değişecek | Rezervasyon indeksinin kodu |
| `CalendarDayTest.java` | yeni | Günün saatleri, sınırlar |
| `ClosureTest.java` | yeni | Kapatma ve açma |
| `PhoneBookingTest.java` | yeni | Telefon rezervasyonu, aynı anda gelen istekler |
| `CalendarAccessTest.java` | yeni | Rol, işletme ve askı |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Ortam değişkenleri:** Yok.
- **Migration:** Yok.

### API

| Metot ve adres | Roller | Başarılı cevap | Hata kodları |
|---|---|---|---|
| `GET /api/business/calendar` | sahip, çalışan | 200 `CalendarResponse` | — |
| `GET /api/admin/businesses/{id}/calendar` | yönetici | 200 `CalendarResponse` | 404 `NOT_FOUND` |
| `GET /api/pitches/{id}/calendar?date=2026-12-26` | sahip, çalışan, yönetici | 200 `CalendarDayResponse` | 400 `INVALID_REQUEST`; 404 `NOT_FOUND`; 422 `DATE_OUT_OF_RANGE` |
| `POST /api/business/pitches/{id}/closures` | sahip, çalışan | 204 | 400 `VALIDATION_FAILED`; 404 `NOT_FOUND`; 409 `PITCH_HAS_BOOKINGS`, `SLOT_NOT_BOOKABLE` |
| `DELETE /api/business/pitches/{id}/closures/{closureId}` | sahip, çalışan | 204 | 404 `NOT_FOUND`; 409 `SLOT_NOT_BOOKABLE` |
| `POST /api/business/pitches/{id}/phone-bookings` | sahip, çalışan | 201 `{"id": 91}` | 400 `VALIDATION_FAILED`; 404 `NOT_FOUND`; 409 `SLOT_TAKEN`, `SLOT_NOT_BOOKABLE`; 422 `PITCH_NOT_PUBLISHED`, `PRICES_MISSING` |

- Sahip ve çalışan [10'daki](10-pitch-api.md#api) 403 cevaplarını alır. Üç `GET` adresi `OWNER_SUSPENDED` vermez; sahibi askıdaki çalışan takvimi görür (FR-70).
- 409 `PITCH_HAS_BOOKINGS` cevabının `conflicts` alanı 10'dakiyle aynıdır.

İstekler:

```json
// POST .../closures: ilk saatin başlangıcı ve art arda kaç saat kapanacağı
{"startsAt": "2026-12-28T17:00:00Z", "hourCount": 3}
// POST .../phone-bookings
{"startsAt": "2026-12-28T17:00:00Z", "customerName": "Örnek Müşteri", "customerPhone": "+905550000009"}
```

Cevaplar:

```json
// CalendarResponse: sahalar ekleniş sırasıyla
{"businessName": "Merkez Halı Saha", "ownerSuspended": false, "pitches": [{"id": 4, "name": "A Sahası"}]}
// CalendarDayResponse: "date" gönderilmezse bugün; saatler sırayla
{"date": "2026-12-28", "today": "2026-12-26", "published": true, "hoursEntered": true, "slots": [
  {"startsAt": "2026-12-28T13:00:00Z", "started": false, "type": "PHONE", "bookingId": 91, "customerName": "Örnek Müşteri", "price": 900, "holdExpiresAt": null, "closureId": null, "closedByName": null}
]}
```

`type`, Ekran 17'deki saat tablosunun beş satırıdır. Türe göre dolu alanlar aşağıdadır, diğerleri null'dur:

| `type` | Satır | Dolu alanlar |
|---|---|---|
| `APP` | Uygulama rezervasyonu | `bookingId`, `customerName` (oyuncunun adı), `price` |
| `PHONE` | Telefon rezervasyonu | `bookingId`, `customerName`, `price` |
| `HELD` | Ödeme bekliyor | `holdExpiresAt` |
| `CLOSED` | Kapalı | `closureId`, `closedByName` |
| `FREE` | Boş | `price`; sahanın fiyatı eksikse null |

- `slots` boşsa saha o gün kapalıdır. `hoursEntered` `false` ise sahanın çalışma saatleri hiç girilmemiştir.
- `published`, sahanın yayında olup olmadığıdır; saat penceresi telefon rezervasyonu satırını buna göre gösterir.
- `started`, saatin başladığını backend'in saatiyle bildirir. Gün özetindeki sayıları uygulama `type` ve `started`'dan bulur.
- `today`, gün seçicinin ve "Bugün" yazısının dayanağıdır.

### Hata kodları

| Kod | HTTP | `detail` | İndeks |
|---|---|---|---|
| `SLOT_TAKEN` | 409 | Ekran 17'deki "az önce doldu" yazısı | `uk_bookings_pitch_id_starts_at` |
| `SLOT_NOT_BOOKABLE` | 409 | Ekran 17'deki "artık seçilemez" yazısı | — |
| `DATE_OUT_OF_RANGE` | 422 | Bu tarih takvimde gösterilmez. | — |
| `PITCH_NOT_PUBLISHED` | 422 | Yayında olmayan sahaya telefon rezervasyonu girilemez. | — |
| `PRICES_MISSING` | 422 | Fiyatlar girilmeden telefon rezervasyonu girilemez. | — |

### Doğrulama

| Alan | Kural | Mesaj |
|---|---|---|
| Kapatmada `startsAt` | Boş olamaz | "Başlangıç saatini seç." |
| `hourCount` | 1–24 | "Bitiş saatini seç." |
| Telefon rezervasyonunda `startsAt` | Boş olamaz | "Bir saat seç." |
| `customerName` | Baştaki ve sondaki boşluk atılır; boş olamaz, en çok 100 karakter | Ekran 17'deki yazılar |
| `customerPhone` | `@ValidPhone` | Ekran 17'deki yazı |

### Günün saatleri

Saatler `startsAt`'e göre tek listede toplanır; sonraki adım öncekinin üstüne yazar:

1. `PitchHours.slots(date)` → `FREE`, fiyatı `SlotPrices`'tan
2. O güne ait `slot_closures` → `CLOSED`, yalnız 1. adımda olan saatlerde
3. O güne ait `CONFIRMED` ve süresi dolmamış `HELD` rezervasyonlar → `APP`, `PHONE` veya `HELD`. Saat 1. adımda yoksa da eklenir.

`date`, bugünden 30 gün öncesi ile 14 gün sonrası arasındadır (FR-26, FR-30). Gün `Europe/Istanbul` ile başlar ve biter.

### Yetki ve saat kontrolü

| Metot | Davranış |
|---|---|
| `IBusinessAccessService.calendarBusinessId(user)` | `businessId` gibi; sahip askıdaysa da işletmeyi döndürür |
| `IBusinessAccessService.requireCalendar(user, pitchId)` | Saha yoksa `NOT_FOUND`. Yöneticiye her saha açıktır; diğerlerinde saha `calendarBusinessId`'nin değilse `ACCESS_DENIED` |
| `ISlotService.lockBookable(pitchId, startsAt)` | Sahayı `IPitchScheduleService.lock` ile kilitler. Saat çalışma saatlerinde değilse, başladıysa veya 14. günden sonraysa `SLOT_NOT_BOOKABLE`; kapalıysa veya etkin rezervasyonu varsa `SLOT_TAKEN`. Uygunsa `OpenSlot` döndürür |
| `ISlotService.requireSelectable(hours, startsAt)` | `lockBookable`'ın dolu saate bakmayan kısmı: yalnız `SLOT_NOT_BOOKABLE` fırlatır. Kapatma her saatini bununla kontrol eder |

14 gün sınırı `ISlotService.DAYS_AHEAD` sabitidir; takvim ve 17 de onu kullanır. `ISlotService` açık bir transaction ister (`Propagation.MANDATORY`). `IPitchScheduleService`'e eklenmez: `IPitchHoursService` onu kullandığı için iki sınıf birbirine bağlanırdı.

### Sorgular

- `BookingRepository`: sahanın bir aralıktaki `CONFIRMED` ve süresi dolmamış `HELD` kayıtları, oyuncusuyla birlikte; bir saatte `HELD` veya `CONFIRMED` kayıt var mı
- `SlotClosureRepository`: sahanın bir aralıktaki kapalı saatleri; bir saat kapalı mı; kimlik ve sahayla bir kayıt

## 6. Adımlar

1. `ErrorCode`'a kodları, `AccessRules`'a adresleri ekle; DTO'ları, sorguları ve takvim yetkisini yaz.
   - Kontrol: `backend/` içinde `./mvnw -DskipTests package` → `BUILD SUCCESS`
2. Üç `GET` adresini yaz.
   - Kontrol: `./mvnw test -Dtest=CalendarDayTest` → geçer
3. Kapatma ve açmayı yaz. Kapatma, sahayı kilitledikten sonra şu sırayla çalışır:
   1. Saatlerden biri başladıysa, çalışma saatlerinde değilse veya 14. günden sonraysa `SLOT_NOT_BOOKABLE` fırlat.
   2. `upcoming` kayıtlarından bu saatlerde olanlar varsa `PITCH_HAS_BOOKINGS` hatasına `conflicts` olarak ekle.
   3. Henüz kapalı olmayan her saat için bir satır yaz; `closed_by_name` o andaki addır.
   - Kontrol: `./mvnw test -Dtest=ClosureTest` → geçer
4. `ISlotService`'i ve telefon rezervasyonunu yaz. Sahanın yayında olduğu `lockBookable`'dan sonra kontrol edilir; değilse `PITCH_NOT_PUBLISHED` fırlatılır. Fiyat, `lockBookable`'ın döndürdüğü saatle `SlotPrices`'tan hesaplanır; istekten alınmaz.
   - Kontrol: `./mvnw test` → bütün testler geçer

## 7. Uç durumlar

- **Aynı saate aynı anda iki istek:** Saha kilidi sıraya sokar; ikincisi `SLOT_TAKEN` alır. İndeks son güvencedir ve aynı koda bağlıdır.
- **Aynı anda kapatma ve telefon rezervasyonu:** Yalnız biri olur; diğeri 409 alır.
- **Aralıkta zaten kapalı saat varsa:** Kapatma kabul edilir; o saatin satırı ve kapatanın adı değişmez.
- **Kapatmada saatler gece yarısını geçerse:** Ertesi günün saatleri de açıksa kabul edilir. Ekran en geç gece yarısını seçtirir.
- **Kapalı saat çalışma saatlerinin dışında kaldıysa:** Takvimde görünmez, kaydı durur.
- **Çalışma saati bugün değiştiyse:** Yeni saatlerin dışında kalan başlamış rezervasyon listede kalır.
- **Süresi dolmuş `HELD`:** Kayıt henüz `EXPIRED` yapılmamış olsa da saat `FREE` görünür. Okuma kaydı değiştirmez.
- **Yayında olmayan saha:** Takvimi görünür ve saat kapatılır; telefon rezervasyonu girilemez.
- **Aynı anda yayından kaldırma ve telefon rezervasyonu:** Önce rezervasyon işlenirse yayından kaldırma `PITCH_HAS_BOOKINGS`, önce yayından kaldırma işlenirse rezervasyon `PITCH_NOT_PUBLISHED` alır.
- **Pencere açıkken fiyat değişirse:** Rezervasyon, kaydedildiği andaki fiyatla yazılır; takvim yenilenince bu fiyat görünür.
- **Geçmiş boş saatin fiyatı:** Sahanın bugünkü fiyatıyla gelir; eski fiyatlar saklanmaz.
- **`startsAt` tam saat değilse:** `SLOT_NOT_BOOKABLE`.

## 8. Sınırlar

- Oyuncuya takvim adresi açılmaz; müşteri adı yalnız FR-69 ve docs/06'daki rollere döner.
- Müşteri telefonu takvimde döndürülmez; 19'daki ayrıntıda döner.
- Telefon rezervasyonu bildirim doğurmaz; `NEW_BOOKING` yalnız uygulamadan yapılan rezervasyondadır.
- Telefon rezervasyonunu düzenleme ve birden çok saati tek rezervasyonda alma eklenmez.
- Tekrarlanan (her hafta) kapatma eklenmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `./mvnw test` → önceki testler dahil hepsi geçer; `AccessRulesTest` 6 yeni adresi de denetler (FR-10)
- [ ] `ErrorCodeTest`: `uk_bookings_pitch_id_starts_at` indeksi `SLOT_TAKEN` kodunu verir (FR-27)
- [ ] `CalendarDayTest`:
  - Saati girilmemiş sahada `hoursEntered` `false` ve liste boştur; saatleri yarın başlayan sahada bugün `true` ve liste boştur
  - Uygulama rezervasyonu, telefon rezervasyonu, süresi dolmamış ayırma, kapalı ve boş saat doğru tür ve alanlarla, saat sırasıyla gelir; süresi dolmuş ayırma `FREE`'dir (FR-30)
  - Gece yarısından sonraki saat gerçek tarihinde ve önceki günün akşam fiyatıyla gelir (FR-18)
  - 30 gün öncesi ve 14 gün sonrası 200, 31 gün öncesi ve 15 gün sonrası 422 alır (FR-26, 30)
  - Bugün saatleri değişen sahada başlamış rezervasyon listede kalır
  - Dolu ve boş günün sorgu sayısı aynıdır
- [ ] `ClosureTest` (FR-20, 21):
  - Dört saatten ikisinde rezervasyon ve süren ayırma varsa 409 ile ikisi listelenir, hiçbir saat kapanmaz
  - Aralıktaki kapalı saatin kapatanı aynı kalır, diğerleri kapanır; kapalı saati yeniden kapatmak hata vermez
  - O sırada sahanın kilidini tutan işlemin rezervasyonu da çakışma sayılır
  - Başlamış saat ve çalışma saati dışındaki saat kapanmaz, başlamış kapalı saat açılmaz: 409 `SLOT_NOT_BOOKABLE`
  - Açılan saat `FREE` olur; ikinci açma isteği ve başka sahanın adresiyle açma 404 alır
  - Yayında olmayan sahanın saati de kapanır
- [ ] `PhoneBookingTest` (FR-26, 27, 30):
  - Kayıt `PHONE`, `CONFIRMED`, o andaki fiyat ve girenin adıyla yazılır; sonraki fiyat değişikliği kaydı değiştirmez
  - Dolu ve kapalı saat `SLOT_TAKEN`; başlamış saat, 15. gün, yarım saat ve çalışma saati dışı `SLOT_NOT_BOOKABLE`; yayında olmayan saha `PITCH_NOT_PUBLISHED`, fiyatı eksik saha `PRICES_MISSING` alır
  - Aynı numarayla ikinci rezervasyon kabul edilir; `+902…` ile başlayan numara 400 alır
  - Telefon rezervasyonu hiç bildirim kaydı oluşturmaz (FR-56)
  - Aynı saate aynı anda gelen 8 isteğin yalnız biri 201 alır, diğerleri `SLOT_TAKEN`; aynı saate aynı anda gelen kapatma ve rezervasyondan yalnız biri olur
  - Aynı anda gelen yayından kaldırma ve rezervasyondan yalnız biri olur; yayında olmayan sahada gelecek rezervasyon kalmaz
- [ ] `CalendarAccessTest`:
  - Yönetici her işletmenin takvimini görür; kapatma ve telefon rezervasyonu istekleri 403 alır (FR-69)
  - Sahibi askıdaki çalışan takvimi görür, `ownerSuspended` `true` gelir; kapatma, açma ve telefon rezervasyonu `OWNER_SUSPENDED` alır (FR-70)
  - Başka işletmenin sahası 403, olmayan saha 404; onaysız sahip `BUSINESS_NOT_APPROVED`; oyuncu 403, girişsiz istek 401 alır (FR-10)

## 10. Çıktılar

- Sahip, çalışan ve yönetici için günlük saha takvimi
- Saat kapatma ve açma
- Telefon rezervasyonu
- Oyuncunun saat ayırmasında da kullanılacak saat kontrolü
