# [27] Katılma İsteği API'si

## 1. Amaç ve kapsam

- **Hedef:** Oyuncu ilandaki bir satıra katılma isteği gönderir, isteğini geri çeker veya kabul edildikten sonra vazgeçer. İlan sahibi isteği kabul veya reddeder, kabul ettiği oyuncuyu çıkarır. Kabul edilen oyuncu ve ilan sahibi birbirinin telefonunu görür. Bütün yerler dolunca ilan dolar, yer boşalınca yeniden açılır; ilan kapanınca bekleyen istekler düşer.
- **Karşılanan gereksinimler:** FR-51, FR-52, FR-53, FR-54, FR-55 (dolma, yeniden açılma, isteklerin düşmesi), FR-58 (istek, katılım ve ilanın iptali bildirimleri), FR-72, FR-73 (gönderdiği istekler)
- **Kapsam dışı:**
  - İlan açma, arama, ilanlarım, ilanın kapanması → 26
  - Oyuncu askıya alınınca gönderdiği isteklerin düşmesi ve ilanının kapanması → 32; yöneticinin ilanı kaldırması → 33
  - Ekranlar → 28, 29

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `01-database-schema.md`, `02-backend-foundation.md`, `03-deployment.md`, `06-account-api.md`, `08-notification-api.md`, `09-business-api.md`, `10-pitch-api.md`, `11-working-hours-api.md`, `12-calendar-api.md`, `17-discovery-api.md`, `18-booking-payment-api.md`, `19-booking-management-api.md`, `24-review-api.md`, `26-player-ad-api.md`
- **Diğer modüllerden kullandıkları:**
  - 01 → `JoinRequest`, `JoinRequestStatus`, `uk_join_requests_ad_id_player_id` indeksi
  - 02 → `AccessRules`, `CurrentUser`, `ErrorCode` ve hata sınıfları, `PageQuery`, `PageResponse`, `Clock`, `TestUsers`
  - 06 → `MutableClock`
  - 08 → `NotificationEvent`, `NotificationTexts`
  - 10, 17 → `TestBusinesses`
  - 18 → `UserRepository.lockActivePlayer`
  - 19 → `BOOKING_ALREADY_CANCELLED`, iptal metotları
  - 24 → `ReviewRule`: maçın süresi ve bitişi
  - 26 → `IAdService`, `IAdClosingService`, `AdRule`, `AdPositions`, `AdDetailResponse`, `PlayerAdRepository`, `AdPositionRepository`, `JoinRequestRepository`; testte `TestAds`
- **Diğer modüllere verdikleri:**
  - 28, 29 → 5. bölümdeki API ve alanlar
  - 30, 32 → `JoinRequestRepository`, `AdRule.status(istek, now)`
  - 32, 33 → isteklerin düşmesini ve bildirimi de yapan `IAdClosingService.close`

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/02](../02-functional-requirements.md) | FR-51 – FR-55, FR-58, FR-72, FR-73 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Backend), 5. API ve hata kuralları, 7. Takvim ve süreler, 10. E-posta ve bildirim, 13. Test |
| [docs/04](../04-database-design.md) | 8. Oyuncu ilanı, 9.1 `notifications` |
| [docs/05](../05-ui-ux-guidelines.md) | Ekran 6 (bildirim metinleri), Ekran 13: İlanlar (İsteklerim sekmesi), Ekran 14: İlan ayrıntısı |
| [docs/06](../06-authentication-authorization.md) | 3. bölümdeki ilan satırları, 4. Kaydın sahibine bağlı yetkiler, 7. bölümdeki 13. kriter |
| [26](26-player-ad-api.md) | 5. Teknik sözleşme, 7. Uç durumlar |

## 4. Dosyalar

Yollar `backend/src/main/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `auth/AccessRules.java` | değişecek | 5. bölümdeki 7 adres |
| `exception/ErrorCode.java` | değişecek | 5. bölümdeki 5 kod |
| `repository/`: `JoinRequestRepository`, `PlayerAdRepository` | değişecek | 5. bölümdeki sorgular |
| `dto/ad/` | değişecek | İstek kartı ve gövdesi; `AdDetailResponse`'un yeni alanları |
| `service/schedule/AdRule.java` | değişecek | 1 saat sınırı, isteğin geçerli durumu |
| `service/event/`: `JoinRequestReceivedEvent`, `JoinRequestAcceptedEvent`, `JoinRequestRejectedEvent`, `ParticipantLeftEvent`, `ParticipantRemovedEvent`, `AdCancelledEvent` | yeni | Bildirim olayları |
| `service/interfaces/` ve `service/impl/`: `IJoinRequestService` + `JoinRequestServiceImpl` | yeni | İsteğin bütün işlemleri, isteklerim |
| `service/impl/AdServiceImpl.java` | değişecek | Ayrıntının istek alanları; isteği olan oyuncuya kapanmış ilan |
| `service/impl/AdClosingServiceImpl.java` | değişecek | İsteklerin düşmesi, ilanın iptali bildirimi |
| `controller/interfaces/` ve `controller/impl/`: `IJoinRequestController` + `JoinRequestControllerImpl` | yeni | 5. bölümdeki 7 adres |

Testler `backend/src/test/java/com/sahabul/ad/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `../support/TestAds.java` | değişecek | Verilen oyuncunun isteğini kaydeden metot |
| `../exception/ErrorCodeTest.java` | değişecek | İstek indeksinin kodu |
| `AdRuleTest.java` | değişecek | 1 saat sınırı, isteğin geçerli durumu |
| `JoinRequestEventsTest.java` | yeni | Altı bildirimin alıcısı, hedefi ve metni; Spring açmaz |
| `JoinRequestTest.java` | yeni | Gönderme, kabul, ret, geri çekme, telefon, yetki |
| `ParticipationTest.java` | yeni | Dolma, vazgeçme, çıkarma, süre sınırları |
| `JoinRequestClosingTest.java` | yeni | İlan kapanınca istekler ve bildirimler |
| `JoinRequestListTest.java` | yeni | İsteklerim |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Ortam değişkenleri:** Yok.
- **Migration:** Yok.

### API

Yedi adres de yalnız oyuncuya açıktır. İşlemlerin hepsi ilanın güncel ayrıntısını (`AdDetailResponse`) döndürür.

| Metot ve adres | Kim | Başarılı cevap | Hata kodları |
|---|---|---|---|
| `POST /api/ads/{id}/requests` | İlan sahibi dışındaki oyuncu | 201 | 400 `VALIDATION_FAILED`; 403 `ACCESS_DENIED`; 404 `NOT_FOUND`; 409 `ALREADY_REQUESTED`, `POSITION_FULL` |
| `POST /api/join-requests/{id}/withdraw` | İsteği gönderen | 200 | 404 `NOT_FOUND`; 409 `JOIN_REQUEST_CHANGED` |
| `POST /api/join-requests/{id}/leave` | İsteği gönderen | 200 | 404 `NOT_FOUND`; 409 `JOIN_REQUEST_CHANGED`, `BOOKING_ALREADY_CANCELLED`; 422 `LAST_HOUR` |
| `POST /api/join-requests/{id}/accept` | İlan sahibi | 200 | 404 `NOT_FOUND`; 409 `JOIN_REQUEST_CHANGED`, `POSITION_FULL` |
| `POST /api/join-requests/{id}/reject` | İlan sahibi | 200 | 404 `NOT_FOUND`; 409 `JOIN_REQUEST_CHANGED` |
| `POST /api/join-requests/{id}/remove` | İlan sahibi | 200 | 404 `NOT_FOUND`; 409 `JOIN_REQUEST_CHANGED`; 422 `AD_CLOSED`, `LAST_HOUR` |
| `GET /api/join-requests?page=0&size=20` | Oyuncu, kendi istekleri | 200 `PageResponse<JoinRequestCardResponse>` | 400 `VALIDATION_FAILED` |

- **Gönderme:** Denetim sırası: ilan var mı, kendi ilanı mı, önceden isteği var mı, ilan kapanmış mı (404), satır bu ilanın mı (404), satırda yer var mı.
- **Durum değiştiren beş işlem:** Her biri istekte tek geçiş yapar. İstek zaten hedef durumdaysa hiçbir şey değişmez, bildirim gitmez ve cevap 200'dür; bağlantı kopunca yeniden denemek güvenlidir. Başka durumdaysa `JOIN_REQUEST_CHANGED` döner.

  | İşlem | Önceki | Sonraki |
  |---|---|---|
  | `withdraw` | `PENDING` | `WITHDRAWN` |
  | `leave` | `ACCEPTED` | `LEFT` |
  | `accept` | `PENDING` | `ACCEPTED` |
  | `reject` | `PENDING` | `REJECTED` |
  | `remove` | `ACCEPTED` | `REMOVED` |

```json
// POST /api/ads/9/requests
{"positionId": 21}
// AdDetailResponse'a eklenenler; kabul edilmiş oyuncuya
{"lastHour": false, "started": false, "ended": false, "myRequest": {"id": 6, "positionId": 21, "status": "ACCEPTED", "createdAt": "2026-12-27T10:07:31Z", "matchCancelled": false, "ownerPhone": "+905550000001"}, "requests": null, "participants": null, "totalRequestCount": null}
// İlan sahibine
{"lastHour": false, "started": false, "ended": false, "myRequest": null, "requests": [{"id": 7, "positionId": 21, "playerName": "Örnek Oyuncu"}], "participants": [{"id": 6, "positionId": 21, "playerName": "Diğer Oyuncu", "phone": "+905550000002"}], "totalRequestCount": 2}
// JoinRequestCardResponse
{"id": 6, "adId": 9, "status": "ACCEPTED", "matchCancelled": false, "businessName": "Merkez Halı Saha", "pitchName": "A Sahası", "districtName": "Kadıköy", "startsAt": "2026-12-29T17:00:00Z", "position": "FORWARD", "level": "ADVANCED"}
```

| Alan | Kural |
|---|---|
| `positionId` (istekte) | Zorunlu: "Bir satır seç." |
| `lastHour` | Maça 1 saatten az kaldıysa `true`. Maç başlayınca da `true` kalır. Ekran 14'teki uyarı, vazgeçme ve çıkarma bununla çizilir; uygulama telefonun saatine bakmaz |
| `started`, `ended` | Maç başladıysa ve bittiyse `true`; kabul edilmiş oyuncunun yazıları bunlarla seçilir |
| `status` | İsteğin geçerli durumu (`AdRule.status`): maça 30 dakikadan az kalmış `PENDING`, `DROPPED` döner |
| `matchCancelled` | Rezervasyon iptal edildiyse `true`; istek `ACCEPTED` kalır |
| `ownerPhone` | Yalnız istek `ACCEPTED` iken dolu |
| `requests` | Yalnız ilan sahibinde: geçerli durumu `PENDING` olan istekler, geliş sırasıyla. Telefon taşımaz |
| `participants` | Yalnız ilan sahibinde: `ACCEPTED` istekler, telefonlarıyla. İlan kapansa da kalır |
| `totalRequestCount` | Yalnız ilan sahibinde: ilana gelmiş bütün istekler; Ekran 14'teki iki "istek yok" yazısını ayırır |
| `closeReason` | Artık yalnız ilan sahibinde dolu |

Kapanmış ilanın ayrıntısını, ilan sahibinden başka, o ilana isteği olan oyuncu da görür; isteğin durumu fark etmez.

**İsteklerim** Ekran 13'teki sıradadır. Üstteki grup: `AdRule.status`'u `PENDING` olanlar ve maçı bitmemiş, iptal edilmemiş `ACCEPTED` istekler. Kalanlar maç tarihine göre yeniden eskiye sıralanır.

### Hata kodları

| Kod | HTTP | `detail` |
|---|---|---|
| `ALREADY_REQUESTED` | 409 | "Bu ilana daha önce istek gönderdin." |
| `POSITION_FULL` | 409 | "Bu yer az önce doldu. Başka bir satır seç." |
| `JOIN_REQUEST_CHANGED` | 409 | "İsteğin durumu değişti." |
| `AD_CLOSED` | 422 | "İlan kapandığı için oyuncu çıkarılamaz." |
| `LAST_HOUR` | 422 | "Maça 1 saatten az kaldığı için katılım değiştirilemez." |

`uk_join_requests_ad_id_player_id` ihlali de `ALREADY_REQUESTED` döner. Ekrandaki karşılıklarını 29 yazar.

### Kurallar

- **`AdRule`:** `lastHour(startsAt, now)`: maça tam 1 saat varken `false`, daha azında `true`. `status(istek, now)`: süresi geçmiş `PENDING` için `DROPPED`, yoksa kayıttaki durum.
- **Kilit:** İsteği veya kalan yeri değiştiren her işlem önce ilanın `player_ads` satırını kilitler, sonra isteği okur. Gönderme bundan da önce `lockActivePlayer`'ı çağırır; boşsa `UNAUTHENTICATED` fırlatır. İsteğin kimliğinden ilanın kimliği tek değer olarak bulunur; istek kilitten önce entity olarak okunmaz.
- **Dolma:** Kabulden sonra hiçbir satırda yer kalmadıysa ilan `FULL` olur; bekleyen istekler `PENDING` kalır.
- **Yeniden açılma:** Vazgeçme ve çıkarma yalnız `FULL` ilanı `OPEN` yapar; `CLOSED` ilan kapalı kalır.

`IAdClosingService`'in yeni davranışı:

| Metot | Davranış |
|---|---|
| `close(ad, reason)` | İlanı kapatır, `PENDING` istekleri `DROPPED` yapar ve sahiplerine "İlan kapandı" bildirimi gönderir. Maça 30 dakikadan az kaldıysa bildirim gitmez |
| `bookingCancelled(bookingId)` | Rezervasyonun **bütün** ilanlarını `id` sırasıyla kilitler. Açık veya dolmuş olanı `close` gibi kapatır. Her ilanın `ACCEPTED` oyuncularına ve bu sırada düşenlere "Maç iptal edildi" bildirimi gönderir |

### Bildirimler

Hedef her olayda ilandır; açıklama `NotificationTexts.match(pitch(…), startsAt)`.

| İşlem | Tür | Alıcı |
|---|---|---|
| Gönderme | `JOIN_REQUEST_RECEIVED` | İlan sahibi |
| Vazgeçme | `PARTICIPANT_LEFT` | İlan sahibi |
| Kabul, ret, çıkarma | `JOIN_REQUEST_ACCEPTED`, `JOIN_REQUEST_REJECTED`, `PARTICIPANT_REMOVED` | İsteği gönderen |
| İlanın kapanması | `AD_CANCELLED` | FR-58'deki tablo |

Geri çekme bildirim doğurmaz.

### Sorgular

- `PlayerAdRepository`: `lockById(id)`; 26'daki "rezervasyonun açık veya dolmuş ilanı" sorgusunun yerine rezervasyonun bütün ilanları, `id` sırasıyla. İkisi de `PESSIMISTIC_WRITE`
- `JoinRequestRepository`: isteğin ilan kimliği; oyuncunun o ilandaki isteği; ilanın bütün isteklerinin sayısı; satırın `ACCEPTED` sayısı; ilanın verilen durumlardaki istekleri oyuncusuyla, `id` sırasıyla; oyuncunun istekleri, sayfalı (satır, ilan, rezervasyon, saha, işletme ve ilçeyle birlikte)

## 6. Adımlar

1. Adresleri, hata kodlarını, DTO'ları, sorguları, olayları ve `AdRule`'un yeni metotlarını yaz.
   - Kontrol: `backend/` içinde `./mvnw test -Dtest=AdRuleTest` → geçer
2. Ayrıntının yeni alanlarını, göndermeyi, geri çekmeyi, kabulü ve reddi yaz. Beş durum geçişi, kilidi, sahipliği ve durumu denetleyen tek özel metottan geçer.
   - Kontrol: `./mvnw test -Dtest=JoinRequestTest` → geçer
3. Dolmayı, vazgeçmeyi ve çıkarmayı yaz.
   - Kontrol: `./mvnw test -Dtest=ParticipationTest` → geçer
4. `AdClosingServiceImpl`'i genişlet.
   - Kontrol: `./mvnw test -Dtest='JoinRequestClosingTest,AdClosingTest,CancellationTest'` → geçer
5. İsteklerim'i yaz.
   - Kontrol: `./mvnw test` → bütün testler geçer

## 7. Uç durumlar

- **Son yere iki kabul aynı anda:** İlanın kilidi sırayla işletir; ikincisi `POSITION_FULL` alır, istek `PENDING` kalır.
- **Kabul ile geri çekme aynı anda:** Önce işlenen geçerlidir; diğeri `JOIN_REQUEST_CHANGED` alır.
- **İlan kapanırken gelen istek veya kabul:** Kapanma önceyse gönderme 404, kabul `JOIN_REQUEST_CHANGED` alır. İstek önceyse kapanma onu da düşürür.
- **Son 1 saat:** Maça 30 dakika kalana kadar istek gönderilir, geri çekilir, kabul ve reddedilir; vazgeçme ve çıkarma kapalıdır.
- **Son 30 dakika:** `PENDING` istek kayıtta değişmez ama `DROPPED` sayılır; geri çekme, kabul ve ret `JOIN_REQUEST_CHANGED` alır.
- **Kapanmış ilan:** Kabul edilen oyuncu yine vazgeçer (FR-54). İlan sahibi oyuncu çıkaramaz (FR-72).
- **Önceden kapanmış ilanın rezervasyonu iptal edilirse:** Kabul edilmiş oyuncular yine haber alır (FR-58); ilanın `close_reason` değeri değişmez.
- **İptal edilmiş rezervasyonda vazgeçme:** `BOOKING_ALREADY_CANCELLED`; istek `ACCEPTED` kalır.
- **Yeni ilana istek:** Aynı rezervasyonun kapanan ilanındaki istek, yeni ilana istek göndermeyi engellemez.
- **Kilit sırası:** Rezervasyon iptali önce rezervasyonu, sonra ilanları kilitler. İstek işlemleri rezervasyonu kilitlemez, yalnız okur; ters sıra kilitlenmeye yol açardı.

## 8. Sınırlar

- Otomatik kabul, sıra numarası ve istekte mesaj alanı eklenmez.
- İsteğin satırını değiştirme ve sonuçlanmış isteği yeniden açma yoktur.
- Bekleyen, reddedilen veya ayrılan oyuncunun telefonu ilan sahibine; ilan sahibininki de onlara döndürülmez. E-posta ve kullanıcı kimliği hiç döndürülmez.
- Oyuncular birbirinin adını ve telefonunu görmez.
- Süresi dolan istekleri yazan zamanlanmış görev eklenmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

Süre durumları [26'daki](26-player-ad-api.md#9-testler-ve-kabul-kriterleri) gibi `MutableClock` ile kurulur.

- [ ] `./mvnw test` → önceki testler dahil hepsi geçer; `AccessRulesTest` 7 yeni adresi de denetler (FR-10)
- [ ] `AdRuleTest` (FR-54, 55): maça tam 1 saat varken `lastHour` `false`, bir saniye az kalınca ve maç başlayınca `true`. `PENDING` istek maça tam 30 dakika varken bekler, bir saniye az kalınca `DROPPED` sayılır; diğer durumlar değişmez
- [ ] `ErrorCodeTest` (FR-51): `uk_join_requests_ad_id_player_id` ihlali `ALREADY_REQUESTED` verir
- [ ] `JoinRequestEventsTest` (FR-58): her bildirimin türü, başlığı, alıcısı, hedefi ve açıklaması doğrudur; `AD_CANCELLED` başlığı maçın iptal edilip edilmediğine göre değişir
- [ ] `JoinRequestTest`:
  - İstek gönderilir, ilan sahibi geliş sırasıyla görür, kabul veya reddeder; her adımda doğru kişiye tek bildirim gider (FR-51, 52, 58)
  - Telefonlar yalnız kabulden sonra ve yalnız iki tarafa görünür; bekleyen istekte, başka oyuncuda, vazgeçince ve çıkarılınca hiçbir cevapta yoktur (FR-53)
  - Reddedilen, geri çeken, vazgeçen ve çıkarılan oyuncu yeniden gönderince `ALREADY_REQUESTED` alır; aynı anda gelen 8 aynı istekten biri 201 alır ve tek bildirim vardır
  - Aynı rezervasyonun kapanan ilanında isteği olan oyuncu, yeni ilana istek gönderir
  - Satırsız istek 400; kendi ilanı 403; başka ilanın satırı, olmayan satır ve olmayan ilan 404 alır. İsteği başkası değiştiremez, ilan sahibi isteği geri çekemez (404). Sahip, çalışan ve yönetici 7 adreste 403, girişsiz istek 401 alır
  - Beş işlem de iki kez gönderilince ikisi de 200, bildirim tektir; ters geçişlerin hepsi `JOIN_REQUEST_CHANGED` alır ve kayıt değişmez
  - Aynı anda gelen kabul ve geri çekmeden yalnız biri işlenir (8 tekrar)
  - Oyuncunun satırını kilitleyip rolünü çalışan yapan bir transaction sürerken gelen gönderme bekler, sonra 401 alır
- [ ] `ParticipationTest` (FR-52, 54, 55, 72):
  - İki satırlı ilan son yer dolunca `FULL` olur, aramadan çıkar ve bekleyen istek kalır; dolu satıra gönderme ve kabul `POSITION_FULL` alır
  - Çıkarma ve vazgeçme yeri boşaltır, ilan `OPEN` olur ve bekleyen istek kabul edilir
  - Son yere aynı anda gelen iki kabulden biri işlenir
  - Maça 61 dakika varken vazgeçilir; 59 dakika varken vazgeçme ve çıkarma `LAST_HOUR` alır, gönderme, geri çekme ve kabul çalışır
  - Maça 59 dakika varken yalnız `lastHour`, maç başlayınca `started`, bitince `ended` da `true` olur
  - Maça 29 dakika varken istek `DROPPED` görünür, kayıtta `PENDING` kalır; bildirim gitmez. Gönderme 404, geri çekme, kabul ve ret `JOIN_REQUEST_CHANGED` alır; kabul edilmiş oyuncu ilanı ve telefonu görmeyi sürdürür
- [ ] `JoinRequestClosingTest` (FR-55, 58):
  - Sahibi kapatınca bekleyen düşer ve "İlan kapandı" alır; kabul edilen katılımını, telefonu ve ilanı görmeyi sürdürür, bildirim almaz, vazgeçebilir; ilan yeniden açılmaz. Çıkarma `AD_CLOSED` alır
  - Oyuncunun ve işletmenin iptalinde bekleyen ve kabul edilen "Maç iptal edildi" alır; reddedilen, geri çeken, çıkarılan ve ilan sahibi almaz. Kabul edilen `matchCancelled` `true` görür, vazgeçemez
  - Önceden kapatılmış ilanın kabul edilen oyuncusu iptalde haber alır, önceden düşen oyuncusu almaz; ilanın `close_reason` değeri değişmez
  - Rezervasyonun hem kapanmış hem yeni ilanı varken iptalde, eskisinde kabul edilen ve yenisinde bekleyen oyuncu haber alır
  - Kapanmış ilanı, isteği hangi durumda olursa olsun gönderen görür ve `closeReason` ona null döner; isteği olmayan 404 alır
  - Maça 20 dakika kala iptalde yalnız kabul edilen haber alır
  - İlanı kilitleyip kapatan bir transaction sürerken gelen kabul ve gönderme bekler, sonra 409 ve 404 alır
  - Aynı anda gelen kapatma, kabul ve gönderme ile iptal ve kabulden sonra `PENDING` istek kalmaz, hiçbiri 500 almaz (8 tekrar)
- [ ] `JoinRequestListTest` (FR-73): bekleyenler ile oynanacak ve süren maçlar yakından uzağa; reddedilen, geri çekilen, süresi geçen, iptal edilen ve oynanan maçlar altta, yeniden eskiye. İkinci sayfa tekrarsızdır. Telefon ve ilan sahibinin adı dönmez. Sorgu sayısı 3 ve 9 istekte aynıdır; ilan ayrıntısında da böyledir

## 10. Çıktılar

- Satır seçerek katılma isteği, geri çekme ve vazgeçme
- İlan sahibi için kabul, ret ve oyuncu çıkarma
- Yalnız kabulden sonra karşılıklı telefon paylaşımı
- Kendiliğinden dolan ve yeniden açılan ilan
- İstek, katılım ve ilanın iptali bildirimleri; oyuncunun istek listesi
