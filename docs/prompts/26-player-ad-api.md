# [26] Oyuncu İlanı API'si

## 1. Amaç ve kapsam

- **Hedef:** Oyuncu, kesinleşmiş rezervasyonu için oyuncu arama ilanı açar ve kapatır. Diğer oyuncular açık ilanları filtreleyip ayrıntısını görür. Süresi gelen veya rezervasyonu iptal edilen ilan kapanır. Rezervasyon listesi ve ayrıntısı ilanın durumunu gösterir.
- **Karşılanan gereksinimler:** FR-48, FR-49, FR-50, FR-53 (ilanı açanın adı), FR-55 (ilanın kapanması), FR-73 (açtığı ilanlar)
- **Kapsam dışı:**
  - Katılma isteği, kabul, telefon paylaşımı, gönderilen istekler listesi → 27
  - İlan kapanınca isteklerin düşmesi ve ilanın iptali bildirimi; isteği olan oyuncunun kapanmış ilanı görmesi; ilanın dolması ve yeniden açılması → 27
  - Sahibi askıya alınınca kapanma → 32; şikâyet ve yöneticinin kaldırması → 33
  - Ekranlar → 28, 29

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `01-database-schema.md`, `02-backend-foundation.md`, `03-deployment.md`, `06-account-api.md`, `08-notification-api.md`, `09-business-api.md`, `10-pitch-api.md`, `11-working-hours-api.md`, `12-calendar-api.md`, `17-discovery-api.md`, `18-booking-payment-api.md`, `19-booking-management-api.md`, `24-review-api.md`
- **Diğer modüllerden kullandıkları:**
  - 01 → `PlayerAd`, `AdPosition`, `JoinRequest` ve enum'ları, `uk_player_ads_booking_id` indeksi
  - 02 → `AccessRules`, `CurrentUser`, `ErrorCode` ve hata sınıfları, `PageQuery`, `PageResponse`, `Clock`, `TurkeyTime`, `TestUsers`
  - 06 → `MutableClock`
  - 10, 17 → `TestBusinesses`
  - 18 → `BookingRepository.lockOwn`, `UserRepository.lockActivePlayer`
  - 19 → `BookingServiceImpl`, `BookingCardResponse`, `BookingDetailResponse`, `CancellationServiceImpl`'deki ortak iptal metodu, `BOOKING_ALREADY_CANCELLED`
- **Diğer modüllere verdikleri:**
  - 27, 32, 33 → `IAdClosingService.close`, `PlayerAdRepository`, `AdRule`
  - 27, 32, 33 → testte `TestAds`
  - 27 → `AdPositions`, `JoinRequestRepository`, `AdDetailResponse`'a eklenecek alanlar
  - 28, 29 → 5. bölümdeki API ve alanlar

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/01](../01-project-overview.md) | 4. bölümdeki Kural 8 |
| [docs/02](../02-functional-requirements.md) | FR-48 – FR-55, FR-73 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Backend), 5. API ve hata kuralları, 7. Takvim ve süreler, 13. Test |
| [docs/04](../04-database-design.md) | 8. Oyuncu ilanı |
| [docs/05](../05-ui-ux-guidelines.md) | Ekran 11 ve 12'nin ilan parçaları, Ekran 13: İlanlar, Ekran 14: İlan ayrıntısı, Ekran 15: İlan aç |
| [docs/06](../06-authentication-authorization.md) | 3. bölümdeki ilan satırları, 4. Kaydın sahibine bağlı yetkiler, 5. Duruma bağlı yetkiler |

## 4. Dosyalar

Yollar `backend/src/main/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `auth/AccessRules.java` | değişecek | 5. bölümdeki 5 adres |
| `exception/ErrorCode.java` | değişecek | 5. bölümdeki 2 kod |
| `repository/`: `PlayerAdRepository`, `AdPositionRepository`, `JoinRequestRepository` | değişecek | 5. bölümdeki sorgular |
| `dto/ad/` | yeni | İstek ve cevap `record`'ları |
| `dto/booking/`: `BookingCardResponse`, `BookingDetailResponse` | değişecek | 5. bölümdeki alanlar |
| `service/schedule/AdRule.java` | yeni | 30 dakika sınırı ve ilanın geçerli durumu |
| `service/impl/AdPositions.java` | yeni | İlanların satırlarını kalan yerleriyle kurar |
| `service/interfaces/` ve `service/impl/`: `IAdService` + `AdServiceImpl` | yeni | Arama, ilanlarım, ayrıntı, açma, kapatma |
| `…/IAdClosingService` + `AdClosingServiceImpl` | yeni | İlanı bir nedenle kapatan ortak metot |
| `service/impl/`: `BookingServiceImpl`, `CancellationServiceImpl` | değişecek | İlan alanları; iptalde ilanın kapanması |
| `controller/interfaces/` ve `controller/impl/`: `IAdController` + `AdControllerImpl` | yeni | 5. bölümdeki 5 adres |

Testler `backend/src/test/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `support/TestAds.java` | yeni | İlanı, satırlarını ve katılma isteklerini kaydeder; sonraki modüller de kullanır |
| `ad/AdRuleTest.java` | yeni | 30 dakika sınırı |
| `ad/AdOpeningTest.java` | yeni | Açma, doğrulama, yetki, rezervasyon alanları |
| `ad/AdClosingTest.java` | yeni | Kapatma, süre, rezervasyon iptali |
| `ad/AdListTest.java` | yeni | Arama, filtre, sıra, ilanlarım, ayrıntı |
| `exception/ErrorCodeTest.java` | değişecek | İlan indeksinin kodu |
| `booking/`: `BookingListTest.java`, `BookingDetailTest.java` | değişecek | Cevabın tamamını denetleyen testlere yeni alanlar |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Ortam değişkenleri:** Yok.
- **Migration:** Yok.

### API

Beş adres de yalnız oyuncuya açıktır.

| Metot ve adres | Başarılı cevap | Hata kodları |
|---|---|---|
| `GET /api/ads?page=0&size=20` | 200 `PageResponse<AdCardResponse>` | 400 `VALIDATION_FAILED`, `INVALID_REQUEST` |
| `GET /api/ads/mine?page=0&size=20` | 200 `PageResponse<AdCardResponse>` | 400 `VALIDATION_FAILED` |
| `GET /api/ads/{id}` | 200 `AdDetailResponse` | 404 `NOT_FOUND` |
| `POST /api/ads` | 201 `AdDetailResponse` | 400 `VALIDATION_FAILED`, `INVALID_REQUEST`; 404 `NOT_FOUND`; 409 `AD_ALREADY_OPEN`, `BOOKING_ALREADY_CANCELLED`; 422 `AD_WINDOW_CLOSED` |
| `POST /api/ads/{id}/close` | 200 `AdDetailResponse` | 404 `NOT_FOUND` |

- **Arama:** Ekran 13'ün "Tüm ilanlar" listesidir. İsteğe bağlı parametreler `provinceId`, `districtId`, `date`, `position`, `level`. `date`, maçın Türkiye'deki takvim günüdür. `totalItems`, filtre satırındaki sayıdır.
- **İlanlarım:** Sırası Ekran 13'tedir; iki grupta da maç tarihine bakılır.
- **Ayrıntı:** İlan sahibi her durumda, diğer oyuncular `OPEN` ve `FULL` iken görür. Kapanmış ilan diğerlerine 404'tür.
- **Açma:** Oyuncu yalnız kendi rezervasyonuna açar. Başkasınınki, telefon rezervasyonu, `HELD` ve `EXPIRED` kayıt 404 alır.
- **Kapatma:** Başkasının ilanı 404 alır. Zaten kapanmış ilanda hiçbir şey değişmez, cevap yine 200 ve ilanın o anki ayrıntısıdır; bağlantı kopunca yeniden denemek güvenlidir.

```json
// POST /api/ads
{"bookingId": 40, "note": "Maçtan 15 dakika önce sahada olalım.", "positions": [
  {"position": "GOALKEEPER", "level": "INTERMEDIATE", "neededCount": 1, "feePerPerson": 0},
  {"position": "FORWARD", "level": "ADVANCED", "neededCount": 2, "feePerPerson": 150}]}
// AdDetailResponse
{"id": 9, "own": true, "ownerName": "Örnek Oyuncu", "status": "OPEN", "closeReason": null, "businessName": "Merkez Halı Saha", "pitchName": "A Sahası", "districtName": "Kadıköy", "provinceName": "İstanbul", "startsAt": "2026-12-29T17:00:00Z", "note": null, "positions": [
  {"id": 21, "position": "FORWARD", "level": "ADVANCED", "neededCount": 2, "openCount": 1, "feePerPerson": 150}]}
// AdCardResponse; "positions" aynı biçimde
{"id": 9, "status": "OPEN", "businessName": "Merkez Halı Saha", "pitchName": "A Sahası", "districtName": "Kadıköy", "startsAt": "2026-12-29T17:00:00Z", "pendingRequestCount": null, "positions": []}
```

| Alan | Kural |
|---|---|
| `status` | İlanın geçerli durumu (`AdRule.status`), tablodaki değer değil |
| `closeReason` | `player_ads.close_reason`. `status` `CLOSED` ve bu alan null ise ilan maça 30 dakikadan az kaldığı için kapanmıştır |
| `openCount` | `needed_count` eksi satırın `ACCEPTED` istekleri |
| `pendingRequestCount` | Yalnız ilanlarım'da dolu: cevap bekleyen istek sayısı, kapanmış ilanda 0. Aramada null'dur; başkasının ilanına kaç istek geldiği gösterilmez |
| `positions` | Yazılma sırasıyla |

İstek kuralları:

| Alan | Kural | Mesaj |
|---|---|---|
| `bookingId` | Zorunlu | "Bir rezervasyon seç." |
| `note` | Baştaki ve sondaki boşluk atılır; boşsa null | — |
| | En çok 500 karakter | "Not en çok 500 karakter olabilir." |
| `positions` | En az 1, en çok 5 satır | "En az bir oyuncu satırı ekle.", "Bir ilanda en çok 5 satır olur." |
| | Satırın kendisi null olamaz | "En az bir oyuncu satırı ekle." |
| `positions[0].position`, `level` | Zorunlu | "Mevki seç.", "Seviye seç." |
| `positions[0].neededCount`, `feePerPerson` | Zorunlu, sınırları Ekran 15'te | Ekran 15'teki yazılar |

Satır hatasında `fieldErrors.field` satırın sırasını taşır: `positions[1].feePerPerson` ikinci satırdır.

### Rezervasyon cevaplarına eklenen alanlar

| Cevap | Alan | Kural |
|---|---|---|
| `BookingCardResponse` | `adStatus` | `UPCOMING` sekmesinde açık veya dolmuş ilanın durumu: `OPEN`, `FULL`; yoksa null. Diğer sekmelerde null |
| `BookingDetailResponse` | `ad` | Açık veya dolmuş ilanı varsa `{"id": 9, "status": "OPEN", "openCount": 2}`; `openCount` satırların toplamıdır. Yoksa null |
| | `adAllowed` | İlan açılabiliyorsa `true`: rezervasyon `CONFIRMED`, `AdRule` süreye izin veriyor ve `ad` null |

`ad` ve `adAllowed` yalnız oyuncuda doludur; diğer rollerde null ve `false`.

### İlanın durumu

`service/schedule/AdRule`:

| Metot | Davranış |
|---|---|
| `earliestMatch(now)` | `now` + 30 dakika; maçı bundan önce başlayan ilan kapanmıştır. Sorgular da bu değeri alır |
| `inTime(startsAt, now)` | Maça tam 30 dakika varken `true`, daha azında `false` |
| `status(ad, now)` | Süre dolduysa `CLOSED`, dolmadıysa tablodaki `status` |

`IAdClosingService` (`Propagation.MANDATORY`):

| Metot | Davranış |
|---|---|
| `close(ad, reason)` | Kilitlenmiş ilanı `CLOSED` yapar ve nedenini yazar. 27 isteklerin düşmesini ve bildirimi buraya ekler |
| `bookingCancelled(bookingId)` | Rezervasyonun `OPEN` veya `FULL` ilanını kilitler ve `BOOKING_CANCELLED` ile kapatır; ilan yoksa bir şey yapmaz |

### Hata kodları

| Kod | HTTP | `detail` |
|---|---|---|
| `AD_ALREADY_OPEN` | 409 | "Bu rezervasyonun zaten açık bir ilanı var." |
| `AD_WINDOW_CLOSED` | 422 | "Maça 30 dakikadan az kaldığı için ilan açılamaz." |

`uk_player_ads_booking_id` ihlali de `AD_ALREADY_OPEN` döner. Ekrandaki karşılıklarını 28 yazar.

### Sorgular

- `PlayerAdRepository`:
  - Arama: `OPEN`, maçı `earliestMatch`'ten önce olmayan, sahibi isteği yapan olmayan ilanların kimlikleri, sayfalı; `startsAt`, sonra `id`. Mevki ve seviye **aynı satırda** aranır (FR-50): satırın kalan yeri vardır, mevkisi istenen veya `ANY`'dir, seviyesi istenendir
  - Verilen kimliklerin ilanları ve oyuncunun ilanları (sayfalı); saha, işletme ve ilçeyle birlikte
  - Ayrıntı: il ve ilan sahibiyle birlikte
  - Verilen rezervasyonların süresi geçmemiş `OPEN` ve `FULL` ilanları
  - Rezervasyonun kapanmamış ilanı var mı
  - `lockOwn(id, playerId)` ve rezervasyonun açık veya dolmuş ilanı, `PESSIMISTIC_WRITE`
- `AdPositionRepository`: verilen ilanların satırları, `id` sırasıyla
- `JoinRequestRepository`: satır başına `ACCEPTED`, ilan başına `PENDING` sayısı

## 6. Adımlar

1. Adresleri, hata kodlarını, DTO'ları, sorguları ve `AdRule`'u yaz.
   - Kontrol: `backend/` içinde `./mvnw test -Dtest=AdRuleTest` → geçer
2. Açmayı ve ayrıntıyı yaz. Açma tek transaction'dadır, sırayla: `lockActivePlayer` (boşsa `UNAUTHENTICATED`), `lockOwn`, rezervasyonun durumu, `AdRule.inTime`, açık ilanın olmadığının kontrolü, ilan ve satırların kaydı.
   - Kontrol: `./mvnw test -Dtest=AdOpeningTest` → rezervasyon alanları dışındaki testler geçer
3. Aramayı ve ilanlarım'ı yaz. Satırlar ve sayılar sayfa başına birer sorguyla okunur.
   - Kontrol: `./mvnw test -Dtest=AdListTest` → geçer
4. `IAdClosingService`'i, kapatmayı ve ortak iptal metoduna `bookingCancelled` çağrısını yaz.
   - Kontrol: `./mvnw test -Dtest='AdClosingTest,CancellationTest'` → geçer
5. Rezervasyon kartının ve ayrıntısının yeni alanlarını doldur.
   - Kontrol: `./mvnw test` → bütün testler geçer

## 7. Uç durumlar

- **Süresi geçen ilan:** Tabloda `OPEN` veya `FULL` kalır; zamanlanmış görev yazılmaz. Kapatma isteği de onu `OWNER` yapmaz.
- **Aynı rezervasyona aynı anda iki ilan:** İkincisi rezervasyonun kilidini bekler ve `AD_ALREADY_OPEN` alır.
- **İlan açılırken rezervasyon iptal edilirse:** İkisi de rezervasyonu kilitler. İptal önceyse açma `BOOKING_ALREADY_CANCELLED` alır; açma önceyse iptal, ilanı kapatır. İptal edilmiş rezervasyonda açık ilan kalmaz.
- **Kilit sırası:** Önce oyuncu, sonra rezervasyon, en son ilan kilitlenir. Kilitlenecek kayıt aynı transaction'da önceden okunmaz ([19](19-booking-management-api.md#7-uç-durumlar)).
- **Kapanmış ilanın yerine yenisi:** Süre varsa açılır; eskisi ilanlarım'da kalır. Rezervasyon sonra iptal edilirse yalnız yeni ilanın nedeni `BOOKING_CANCELLED` olur.
- **Gece yarısı:** 00:00'daki maç yeni günündür; `date` filtresi `TurkeyTime` ile hesaplanır.
- **Boş parametre:** Gün filtresi JPQL'de `cast(:from as timestamp) is null` ile denetlenir; `:from is null` yazılırsa PostgreSQL parametrenin türünü bulamaz.
- **İlçe seçilen ilde değilse, sayfa sondan sonraysa:** 200 ve boş liste; ikincisinde `totalItems` doğru kalır.
- **Saha sonradan görünmez olduysa:** İlan etkilenmez (docs/06, 5. bölüm).
- **Servislerin bağı:** `BookingServiceImpl` `IAdService`'i, `CancellationServiceImpl` `IAdClosingService`'i kullanır. İlan servisleri rezervasyon servislerini kullanmaz; kullansaydı döngüsel bağımlılık oluşurdu.

## 8. Sınırlar

- İlanı düzenleme, kapanmış ilanı yeniden açma ve ilana fotoğraf ekleme yoktur.
- Ücret tahsil edilmez, ödeme kaydı oluşmaz.
- İlan sahibinin telefonu, e-postası ve kullanıcı kimliği döndürülmez.
- İlan açılınca kimseye bildirim gitmez.
- Kapanmış ilan silinmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

`starts_at` tam saat olmak zorundadır; "maça 29 dakika kala" gibi durumlar maç taşınarak değil, `MutableClock` ileri alınarak kurulur. İstek satırları bu prompt'ta doğrudan veritabanına eklenir.

- [ ] `./mvnw test` → önceki testler dahil hepsi geçer; `AccessRulesTest` 5 yeni adresi de denetler (FR-10)
- [ ] `AdRuleTest` (FR-55): maça tam 30 dakika varken açık, 30 dakikadan bir saniye az kalınca kapalı; süresi olsa da kapatılmış ilan kapalı
- [ ] `ErrorCodeTest` (FR-48): `uk_player_ads_booking_id` ihlali `AD_ALREADY_OPEN` verir
- [ ] `AdOpeningTest` (FR-48, 49):
  - Üç satırlı ilan açılır; satırlar gönderildiği sırada döner, ücret 0 olabilir, notun boşlukları atılır, yalnız boşluk not null'dur
  - Eksik rezervasyon, satırsız ve 6 satırlı ilan; boş satır alanları; 0 ve 11 kişi; eksi, 3 kuruş haneli ve 9 haneli ücret; 501 karakterlik not 400 alır. Tanınmayan mevki `INVALID_REQUEST` alır. Alan adları satırın sırasını taşır. 5 satır, 10 kişi ve 500 Türkçe karakterlik not kabul edilir
  - Başkasının, telefonla girilmiş, ayrılmış ve süresi dolmuş rezervasyon 404; iptal edilmiş 409; oynanmış ve maçına 29 dakika kalmış 422 alır; 31 dakika kalmış açılır
  - Aynı anda gelen 8 istekten biri 201, diğerleri `AD_ALREADY_OPEN` alır; tek ilan ve yalnız onun satırları vardır. Dolmuş ilan varken de 409'dur; kapatılınca yenisi açılır
  - Oyuncunun satırını kilitleyip `suspended_at` yazan bir transaction sürerken gelen açma bekler, sonra 401 alır; ilan kaydı oluşmaz
  - Kartta `adStatus`, ayrıntıda `ad` ve `adAllowed` ilan açılınca, dolunca, kapanınca ve süresi geçince doğrudur; `openCount` yalnız kabul edilenlerle azalır. İptal edilmiş rezervasyonda `adAllowed` `false`'tur. Sahip, çalışan ve yöneticide `ad` null, `adAllowed` `false`'tur
  - Sahip, çalışan ve yönetici 5 adreste 403, girişsiz istek 401 alır
- [ ] `AdClosingTest` (FR-55):
  - Sahibi açık ve dolmuş ilanı kapatır; başkası 404 alır. Kapanan ilanı sahibi görür, başkası 404 alır
  - Kapanmış ilanı yeniden kapatmak nedenini değiştirmez; süresi geçmiş ilanın kaydına bir şey yazılmaz
  - Oyuncunun ve işletmenin iptali açık ve dolmuş ilanı `BOOKING_CANCELLED` yapar; önceden kapatılmış ilanın nedeni kalır; ilansız rezervasyon da iptal edilir
  - Test, rezervasyonu bir transaction'da kilitleyip iptal eder; bu sırada gelen açma isteği bekler, sonra 409 alır. İlanı kilitleyip `REMOVED` yazan transaction'dan sonra gelen kapatma nedeni değiştirmez
  - Aynı anda gelen kapatma, iptal ve açmadan sonra açık ilan kalmaz, hiçbiri 500 almaz (12 tekrar)
- [ ] `AdListTest` (FR-50, 73):
  - Aramada kendi, dolmuş, kapanmış ve maçına 29 dakika kalmış ilan yoktur; 31 dakika kalmış vardır. Sıra, sayfa ve `totalItems` doğrudur
  - İl, ilçe, gün (00:00 ve 23:00 maçları), mevki ve seviye tek tek ve birlikte süzer. `ANY` satırı her mevkiye uyar. Kaleci · Orta ve Forvet · İyi satırlı ilan "Forvet, Orta" ile çıkmaz
  - Tanınmayan mevki, seviye ve gün `INVALID_REQUEST`, 51 kayıtlık sayfa `VALIDATION_FAILED` alır
  - Son yeri dolan satır filtreye uymaz; ilanın diğer satırı uymaya devam eder ve kartta dolu satır `openCount` 0 ile görünür
  - Saha yayından kaldırılınca ve işletme sahibi askıya alınınca ilan listede kalır
  - İlanlarım: açık ve dolmuşlar maçı yakın olandan uzağa, sonra kapananlar maçı yeni olandan eskiye; süresi geçen ilan `CLOSED`'dır. Bekleyen istek sayısı dolmuş ilanda görünür, kapanmışta 0'dır; aramada null'dur
  - Ayrıntıda başkası `own` `false` ve ilan sahibinin adını görür; cevapta telefon ve e-posta yoktur (FR-53). Dolmuş ilan herkese, kapanmış ilan yalnız sahibine açılır; olmayan ilan 404'tür
  - Sorgu sayısı arama, ilanlarım ve rezervasyon listesinde 3 ve 9 kayıtta aynıdır

## 10. Çıktılar

- Kesinleşmiş rezervasyon için ilan açma ve kapatma
- Filtrelenebilen açık ilan listesi, ilan ayrıntısı ve oyuncunun kendi ilanları
- Süre dolunca ve rezervasyon iptal edilince kapanan ilan
- Rezervasyon listesi ve ayrıntısında ilanın durumu
