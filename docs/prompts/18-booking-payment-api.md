# [18] Saat Ayırma ve Ödeme API'si

## 1. Amaç ve kapsam

- **Hedef:** Oyuncu boş bir saati 5 dakikalığına ayırır, bırakır veya test kartıyla öder. Ödeme alınınca rezervasyon kesinleşir, oyuncuya ve işletmeye bildirim gider. Bağlantı koparsa ödemenin sonucu sorulur.
- **Karşılanan gereksinimler:** FR-19 (ayrılan saatin fiyatı), FR-25–29, FR-32–39, FR-58 (rezervasyonun kesinleşmesi), FR-70 (önceden ayrılmış saatin ödenmesi)
- **Kapsam dışı:**
  - Rezervasyon listesi, ayrıntısı, iptal ve iade → 19
  - Saat seçimi → 21, ödeme ekranı ve geri sayım → 22
  - Telefon rezervasyonu → 12

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `01-database-schema.md`, `02-backend-foundation.md`, `03-deployment.md`, `06-account-api.md`, `08-notification-api.md`, `09-business-api.md`, `10-pitch-api.md`, `11-working-hours-api.md`, `12-calendar-api.md`, `17-discovery-api.md`
- **Diğer modüllerden kullandıkları:**
  - 01 → `Booking`, `Payment`, enum'ları ve `uk_bookings_pitch_id_starts_at`, `uk_bookings_player_id`, `uk_payments_request_id`, `uk_payments_booking_id` indeksleri
  - 02 → `AccessRules`, `CurrentUser`, `ErrorCode` ve hata sınıfları, `Clock`, `TestUsers`
  - 08 → `NotificationEvent`, `NotificationTexts`
  - 10 → `IPitchScheduleService.lock`, `TestBusinesses`
  - 11 → `SlotPrices`
  - 12 → `ISlotService.lockBookable`, `SLOT_TAKEN`, `SLOT_NOT_BOOKABLE`
  - 17 → `IPitchVisibilityService.requireVisible`
- **Diğer modüllere verdikleri:**
  - 19 → `CancellationRule`, `BookingRepository.lockOwn`, `EmployeeRepository.currentUserIds`, `PaymentRepository`
  - 21, 22 → 5. bölümdeki API
  - 27 → `UserRepository.lockActivePlayer`

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/02](../02-functional-requirements.md) | FR-19, FR-25 – FR-29, FR-32 – FR-39, FR-41, FR-58, FR-70 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Backend), 5. API ve hata kuralları, 7. Takvim ve süreler, 8. Ödeme, 13. Test |
| [docs/04](../04-database-design.md) | 6.1 `bookings`, 6.2 `payments` |
| [docs/05](../05-ui-ux-guidelines.md) | Ekran 6 (bildirim metinleri), Ekran 10: Ödeme (hata yazıları) |
| [docs/06](../06-authentication-authorization.md) | 3. bölümdeki yetki tabloları, 4. Kaydın sahibine bağlı yetkiler |

## 4. Dosyalar

Yollar `backend/src/main/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `auth/AccessRules.java` | değişecek | 5. bölümdeki 4 adres |
| `exception/ErrorCode.java` | değişecek | 5. bölümdeki 3 kod |
| `config/BookingProperties.java` | yeni | `app.booking.hold-minutes` |
| `repository/`: `BookingRepository`, `PaymentRepository`, `EmployeeRepository`, `UserRepository` | değişecek | 5. bölümdeki sorgular |
| `validation/`: `ValidCardNumber`, `ValidCardExpiry` | yeni | Kart alanlarının kontrolü |
| `dto/booking/` | yeni | İstek ve cevap `record`'ları |
| `service/schedule/CancellationRule.java` | yeni | 3 saat kuralı |
| `service/payment/TestCards.java` | yeni | Test kartlarının sonuçları |
| `service/event/`: `BookingConfirmedEvent`, `NewBookingEvent` | yeni | Bildirim olayları |
| `service/interfaces/` ve `service/impl/`: `IHoldService` + `HoldServiceImpl` | yeni | Saat ayırma ve bırakma |
| `…/IPaymentService` + `PaymentServiceImpl` | yeni | Ödeme ve sonucunu sorma |
| `controller/interfaces/` ve `controller/impl/`: `IPaymentController` + `PaymentControllerImpl` | yeni | 5. bölümdeki 4 adres |

Testler `backend/src/test/java/com/sahabul/booking/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `HoldTest.java` | yeni | Ayırma, tek ayırma, bırakma, yetki |
| `PaymentTest.java` | yeni | Kart kontrolü, sonuçlar, süre, 3 saat onayı, tekrar gelen istek, bildirimler |
| `PaymentLogTest.java` | yeni | Kart bilgisinin loga ve cevaba yazılmaması |
| `CancellationRuleTest.java` | yeni | 3 saat sınırı |
| `TestCardsTest.java` | yeni | Test kartlarının sonuçları |
| `ValidCardNumberTest.java` | yeni | 16 rakam ve Luhn |
| `PaymentRequestTest.java` | yeni | İsteğin metninde kart bilgisi olmaması |
| `BookingEventsTest.java` | yeni | İki bildirimin alıcısı, hedefi ve metni |

Son beşi Spring açmaz.

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Ortam değişkenleri:** Yok.
- **Migration:** Yok.

### API

| Metot ve adres | Roller | Başarılı cevap | Hata kodları |
|---|---|---|---|
| `POST /api/bookings` | oyuncu | 201 `HoldResponse` | 400 `VALIDATION_FAILED`; 404 `NOT_FOUND`; 409 `SLOT_TAKEN`, `SLOT_NOT_BOOKABLE`, `CONFLICT` |
| `DELETE /api/bookings/{id}/hold` | oyuncu | 204 | 404 `NOT_FOUND`; 409 `BOOKING_ALREADY_PAID` |
| `POST /api/bookings/{id}/payments` | oyuncu | 200 `PaymentResponse` | 400 `VALIDATION_FAILED`; 404 `NOT_FOUND`; 409 `HOLD_EXPIRED`, `BOOKING_ALREADY_PAID`, `CONFLICT`; 422 `NON_REFUNDABLE_NOT_ACCEPTED` |
| `GET /api/bookings/{id}/payments/{requestId}` | oyuncu | 200 `PaymentResponse` | 404 `NOT_FOUND` |

Oyuncu yalnız kendi kaydına ulaşır; başkasınınki 404 alır.

```json
// POST /api/bookings
{"pitchId": 4, "startsAt": "2026-12-28T17:00:00Z"}
// HoldResponse
{"id": 40, "businessName": "Merkez Halı Saha", "pitchName": "A Sahası", "districtName": "Kadıköy", "startsAt": "2026-12-28T17:00:00Z", "price": 1500, "remainingSeconds": 300, "nonRefundable": false}
// POST /api/bookings/40/payments
{"requestId": "0b9f6c1e-5d0a-4c39-9d53-3b0c1f1f7a11", "cardHolder": "Örnek Oyuncu", "cardNumber": "4111111111111111", "expiry": "12/30", "cvv": "123", "nonRefundableAccepted": false}
// PaymentResponse
{"status": "SUCCEEDED", "declineReason": null}
{"status": "DECLINED", "declineReason": "INSUFFICIENT_FUNDS"}
```

- **`nonRefundable`:** Maça 3 saatten az kaldığını bildirir; ödeme ekranı onay kutusunu buna göre açar.
- **Reddedilen kart** hata değildir, 200 döner. Rezervasyon `HELD` kalır, süre uzamaz.
- **Sonuç sorma:** 404, bu `requestId` ile ödeme alınmadığını ve denenmediğini bildirir.

Ödeme isteğinin alanları:

| Alan | Kural |
|---|---|
| `requestId` | UUID, zorunlu; boşsa "Ödeme isteğinin kimliği eksik." |
| `cardHolder` | Boş olamaz |
| `cardNumber` | Boşluksuz 16 rakam (0–9), Luhn'a uyar |
| `expiry` | `AA/YY`, ay 01–12; içinde bulunulan ay geçerlidir (Türkiye tarihi) |
| `cvv` | 3 rakam |
| `nonRefundableAccepted` | `Boolean`; gönderilmezse onay verilmemiş sayılır |

Kart alanlarının mesajları docs/05 Ekran 10'daki hata tablosundadır. Ayırmada eksik alanın mesajı "Bir saha seç." veya "Bir saat seç."tir.

### Hata kodları

| Kod | HTTP | `detail` | Ne zaman |
|---|---|---|---|
| `HOLD_EXPIRED` | 409 | "Süre doldu." | Ayırma `EXPIRED` veya `CANCELLED`, ya da süresi geçmiş |
| `BOOKING_ALREADY_PAID` | 409 | "Bu saatin ödemesi alındı." | Rezervasyon `CONFIRMED` |
| `NON_REFUNDABLE_NOT_ACCEPTED` | 422 | "Ödemek için bu kutuyu işaretle." | Maça 3 saatten az var, onay gelmedi |

### Kurallar ve sorgular

- `CancellationRule.playerCanCancel(startsAt, now)`: maça 3 saat veya daha çok varsa `true` (FR-41).
- `TestCards.decline(cardNumber)`: ödeme alınıyorsa boş, alınmıyorsa `DeclineReason` (docs/03, 8. bölüm).
- `BookingRepository`:
  - `releaseHolds(playerId)`: oyuncunun `HELD` kayıtlarını, süresine bakmadan `EXPIRED` yapar
  - `lockOwn(id, playerId)`: oyuncunun kaydını `PESSIMISTIC_WRITE` ile okur
- `PaymentRepository.findByRequestId(requestId)`
- `UserRepository.lockActivePlayer(id)`: rolü oyuncu, hesabı aktif ve askıda olmayan kullanıcıyı `PESSIMISTIC_READ` ile okur; docs/03'ün 7. bölümündeki oyuncu kilididir
- `EmployeeRepository.currentUserIds(businessId)`: `ended_at`'i boş olan çalışanların kullanıcı kimlikleri

### Bildirimler

| Olay | Alıcı | Hedef |
|---|---|---|
| `BookingConfirmedEvent` → `BOOKING_CONFIRMED` | Oyuncu | Rezervasyon |
| `NewBookingEvent` → `NEW_BOOKING` | Sahip ve o an çalışanlar | Rezervasyon |

Başlık ve açıklama docs/05 Ekran 6'daki tablodandır. İkisi de rezervasyonu kesinleştiren transaction'da yayınlanır.

## 6. Adımlar

1. Adresleri, hata kodlarını, `BookingProperties`'i, sorguları, DTO'ları ve kart kontrollerini yaz. `ValidCardExpiry`, `Clock`'u constructor ile alır.
   - Kontrol: `backend/` içinde `./mvnw -DskipTests package` → `BUILD SUCCESS`
2. `CancellationRule` ve `TestCards`'ı yaz.
   - Kontrol: `./mvnw test -Dtest=CancellationRuleTest` → geçer
3. `HoldServiceImpl.hold`'u yaz. Metodun kendisinde `@Transactional` yoktur; `TransactionTemplate` ile art arda iki transaction açar:
   1. Birincisi `releaseHolds`'u çalıştırır.
   2. İkincisi önce `lockActivePlayer`'ı çağırır; boşsa `UNAUTHENTICATED` fırlatır. Sonra sırayla `IPitchScheduleService.lock`, `requireVisible` ve `lockBookable`'ı çağırır, fiyatı `SlotPrices`'tan alır ve `HELD` kaydı yazar. Bitiş zamanı kilit alındıktan sonraki andan hesaplanır. Yoksa kilit beklenirken geçen süre oyuncunun 5 dakikasından düşer.
4. Bırakmayı yaz: kayıt `lockOwn` ile kilitlenir; `HELD` ise `EXPIRED` olur, `CONFIRMED` ise hata verilir, diğer durumlarda bir şey değişmez.
   - Kontrol: `./mvnw test -Dtest=HoldTest` → geçer
5. Ödemeyi yaz. Tek transaction'da, sırayla:
   1. Kaydı `lockOwn` ile kilitle.
   2. Bu `requestId` ile ödeme varsa ilk sonucu döndür. Ödeme başka rezervasyonunsa `CONFLICT` fırlat.
   3. Durumu, süreyi ve 3 saat onayını kontrol et. "Şimdi" kilitten sonra okunur. Kilit beklenirken ayırmanın süresi dolmuş olabilir.
   4. Kartın sonucunu `TestCards`'tan al, `payments` satırını rezervasyondaki fiyatla yaz.
   5. Başarılıysa rezervasyonu `CONFIRMED` yap ve iki olayı yayınla.
6. Sonuç sormayı yaz. O da önce `lockOwn` ile kilitler; bu yüzden salt okunur transaction kullanılmaz.
   - Kontrol: `./mvnw test` → bütün testler geçer

## 7. Uç durumlar

- **Eski ayırmanın bırakılması:** İki iş tek transaction'da olsaydı, yeni saat doluysa eskisi de geri gelirdi. Aynı sınıftaki `@Transactional` metodu içeriden çağırmak yeni transaction açmaz; bu yüzden `TransactionTemplate` kullanılır.
- **Eksik alanlı ayırma isteği (400):** Eski ayırmaya dokunulmaz. Diğer bütün hatalarda eskisi boşalmıştır.
- **Aynı oyuncudan iki sahaya aynı anda istek:** Biri 201, diğeri `uk_bookings_player_id` yüzünden 409 `CONFLICT` alır; tek ayırma kalır.
- **Oyuncu kendi ayırdığı saati yeniden isterse:** Eskisi boşalır, saat yeniden 5 dakika ayrılır.
- **Ayırma ile yayından kaldırma aynı anda gelirse:** Saha kilidi sıraya sokar. Ya ayırma 404 ya da yayından kaldırma `PITCH_HAS_BOOKINGS` alır.
- **İstek sürerken rolü değişen veya askıya alınan oyuncu:** Oturum denetiminden geçmiş istek `lockActivePlayer`'da durur ve 401 alır.
- **Ödeme yalnız rezervasyonu kilitler, sahayı kilitlemez.** Süresi dolan ayırmayı kapatan işlem aynı satırı bekler ve kesinleşen kaydı değiştirmez.
- **Ödeme beklerken sahibin askıya alınması veya fiyatın değişmesi:** Ödeme alınır, ayrıldığı andaki fiyat geçerlidir (FR-19, 70).
- **Maç 5 dakika dolmadan başlarsa:** Ödeme yine alınır (FR-28); saatin başlayıp başlamadığına bakılmaz. FR-29'daki onay bu durumda da gerekir.
- **Aynı istek aynı anda iki kez gelirse:** İkincisi kilidi bekler ve ilk sonucu alır. Tek ödeme ve tek bildirim oluşur.
- **Aynı `requestId` başka kartla gelirse:** Kart denenmez, ilk sonuç döner. Uygulama yeni kart için yeni UUID üretir.
- **Bağlantı koparsa:** Backend'e ulaşmış istek tamamlanır. Sonuç, ödeme sürerken sorulursa kilit sayesinde bitmesi beklenir ve doğru sonuç döner.
- **Sonuç 404 dönüp istek sonradan ulaşırsa:** İlk ödeme alınır; oyuncunun ikinci denemesi veya saati bırakması `BOOKING_ALREADY_PAID` alır. 22 bu kodda rezervasyonun kesinleştiğini gösterir.
- **Ödenen rezervasyon iptal edildikten sonra aynı istek gelirse:** Yine ilk sonuç döner.
- **`nonRefundableAccepted` türü:** `boolean` yazılırsa alanı göndermeyen istek `INVALID_REQUEST` alır ve kart alanlarının hataları dönmez.

## 8. Sınırlar

- Dış ödeme servisi, kart saklama, taksit ve cüzdan eklenmez.
- Kart numarası, son kullanma, CVV ve karttaki isim tabloya, loga, hata cevabına veya olaya yazılmaz (FR-39). `PaymentRequest.toString()` yalnız `requestId`'yi yazar.
- `org.springframework.web` için DEBUG log ve `spring.mvc.log-resolved-exception` açılmaz; ikisi de doğrulamadan geçmeyen kart numarasını loga yazar.
- Uygulamadan gelen tutar okunmaz; istekte tutar alanı yoktur (FR-34).
- Süresi dolan ayırmalar için zamanlanmış görev yazılmaz (docs/03, 7. bölüm).
- Ayırma süresi uzatılmaz ve oyuncunun ayırmasını listeleyen adres eklenmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

Süresi dolan ayırma testte `hold_expires_at` geçmişe çekilerek kurulur.

- [ ] `./mvnw test` → önceki testler dahil hepsi geçer; `AccessRulesTest` 4 yeni adresi de denetler (FR-10)
- [ ] `CancellationRuleTest`: Tam 3 saat kala `true`, bir saniye sonra `false` (FR-29, 41)
- [ ] `TestCardsTest`, `ValidCardNumberTest`: Üç test kartı ve başka kart doğru sonucu verir; eksik, fazla, boşluklu, harfli ve Luhn'a uymayan numara reddedilir (FR-33, 36, 37)
- [ ] `PaymentRequestTest`: `toString()` yalnız `requestId`'yi yazar (FR-39)
- [ ] `BookingEventsTest`: Oyuncuya giden metinde işletmenin adı da yazar, işletmeye gidende yazmaz (FR-58)
- [ ] `HoldTest`:
  - Boş saat 201, 300 saniye ve o saatin fiyatıyla ayrılır; sonraki fiyat değişikliği kaydı değiştirmez (FR-19, 28)
  - Dolu ve kapalı saat `SLOT_TAKEN`; süresi dolmuş ayırmanın saati yeniden ayrılır (FR-27, 28)
  - 14. gün ayrılır; başlamış saat, 15. gün ve yarım saat `SLOT_NOT_BOOKABLE` alır (FR-25, 26)
  - Başka saat seçilince eski ayırma `EXPIRED` olur; yeni saat doluysa veya saha görünmüyorsa da böyledir. Kesinleşmiş rezervasyona dokunulmaz (FR-28)
  - Oyuncu kendi ayırdığı saati 3 dakika sonra yeniden isteyince 300 saniye baştan başlar, eski kayıt `EXPIRED` olur
  - Aynı saate aynı anda gelen 8 oyuncudan yalnız biri 201 alır (FR-27)
  - Aynı oyuncunun iki sahaya aynı anda gelen isteklerinden sonra tek ayırması vardır
  - Aynı anda gelen ayırma ve yayından kaldırmadan yalnız biri olur
  - Bırakılan saat hemen boşalır; ikinci bırakma ve iptal edilmiş rezervasyonu bırakma 204, ödenmiş rezervasyonu bırakma `BOOKING_ALREADY_PAID` alır
  - Aynı anda gelen ödeme ve bırakmadan yalnız biri olur
  - Oyuncunun satırını kilitleyip rolünü çalışan yapan bir transaction sürerken gelen ayırma bekler, sonra 401 alır ve kayıt oluşmaz; oyuncu o sırada askıya alınırsa da böyledir
  - Başka oyuncunun kaydı 404; sahip, çalışan ve yönetici 403, girişsiz istek 401 alır (FR-10)
- [ ] `PaymentTest`:
  - Üç test kartı ve test kartı olmayan geçerli numara doğru sonucu verir. Retten sonra başka kartla ödenir (FR-36, 37)
  - Boş alanlar, Luhn'a uymayan ve boşluklu numara, `13/40`, geçen ay ve 2 haneli CVV doğru alan hatasını alır; bu ay geçerlidir (FR-32–34)
  - İstekte tutar gönderilse de ödeme rezervasyondaki fiyatla yazılır (FR-34)
  - Aynı UUID'yle aynı anda gelen 6 istek aynı sonucu alır; tek ödeme ve oyuncuya tek bildirim oluşur (FR-35)
  - Rezervasyon iptal edildikten sonra aynı UUID'yle gelen istek ilk sonucu alır (FR-35)
  - Başka rezervasyonun ödemesinde kullanılmış UUID `CONFLICT` alır, saat `HELD` kalır (FR-35)
  - Farklı UUID'lerle aynı anda gelen 6 istekten yalnız biri ödeme alır, diğerleri `BOOKING_ALREADY_PAID`
  - Süresi dolmuş ve bırakılmış ayırma `HOLD_EXPIRED` alır, ödeme satırı yazılmaz (FR-28)
  - Ayrıldıktan sonra maça 3 saatten az kalırsa onaysız ödeme 422, onaylı ödeme 200 alır (FR-29)
  - Süresi dolmadan maçı başlayan ayırmada da onaysız ödeme 422 alır, onaylı ödeme rezervasyonu kesinleştirir (FR-28, 29)
  - Sahibi sonradan askıya alınan sahada ayrılmış saat ödenir (FR-70)
  - Sonuç sorma: biten ödemenin sonucu, süren ödemenin bitince sonucu döner; bilinmeyen UUID ve başkasının ödemesi 404 alır (FR-38)
  - İstek gönderilip bağlantı kapatılırsa ödeme yine tamamlanır. Bu test gerçek portta (`RANDOM_PORT`) çalışır (FR-38)
  - Bildirim oyuncuya, sahibe ve süren çalışana gider; işten ayrılmış çalışana gitmez. Reddedilen kartta bildirim yoktur (FR-58)
- [ ] `PaymentLogTest`: Başarılı, reddedilen, doğrulamadan geçmeyen, bozuk JSON'lu ve 500 ile biten ödemede logda ve hata cevabında kart numarası, son kullanma, CVV ve isim yoktur (FR-39)

Kilidi elle tutan testte bağlantı, iş parçacığı havuzundan sonra açılır ve önce kapanır. Yoksa test düşünce havuz, bırakılmayan kilidi sonsuza dek bekler.

## 10. Çıktılar

- 5 dakikalık saat ayırma ve bırakma
- Test kartlarıyla çalışan ödeme modülü ve ödeme sonucunu sorma
- Rezervasyonun kesinleşmesi ve iki bildirimi
- İptalde de kullanılacak 3 saat kuralı
