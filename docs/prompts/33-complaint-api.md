# [33] Şikâyet API'si

## 1. Amaç ve kapsam

- **Hedef:** Oyuncu yorum, cevap ve ilanı; sahip ve çalışan kendi işletmesindeki yorum ve cevapları şikâyet eder. Yönetici şikâyetleri listeler, inceler, reddeder veya içeriği kaldırır; bekleyen şikâyet sayısını görür.
- **Karşılanan gereksinimler:** FR-62, FR-63, FR-75 (bekleyen şikâyet sayısı)
- **Kapsam dışı:**
  - Kaldırılmış yorum ve cevabın listelerde, ortalamada ve rezervasyonda görünmemesi → 17, 24; burada yalnız uçtan uca sınanır
  - Bekleyen başvuru sayısı ve işletme listesi → 09
  - Şikâyetler ekranı, şikâyet bayrağı ve penceresi, menü rozeti → 35

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `01-database-schema.md`, `02-backend-foundation.md`, `03-deployment.md`, `06-account-api.md`, `08-notification-api.md`, `09-business-api.md`, `10-pitch-api.md`, `11-working-hours-api.md`, `17-discovery-api.md`, `18-booking-payment-api.md`, `19-booking-management-api.md`, `24-review-api.md`, `26-player-ad-api.md`, `27-join-request-api.md`, `30-employee-api.md`, `32-user-management-api.md`
- **Diğer modüllerden kullandıkları:**
  - 01 → `Complaint`, `ComplaintReason`, `ComplaintResult`
  - 02 → `AccessRules`, `ErrorCode` ve hata sınıfları, `PageQuery`, `PageResponse`, `Clock`, `TestUsers`
  - 06 → `MutableClock`
  - 09 → `PendingCountResponse`
  - 10, 17 → `IBusinessAccessService`, `IPitchVisibilityService`, `TestBusinesses`
  - 17, 24 → `IReviewService`, `ReviewResponse`, `ReviewRepository.lockVisible`
  - 26, 27 → `IAdService`, `IAdClosingService.close`, `PlayerAdRepository.lockById`, `AdRule`, `AdCardResponse`, `AdDetailResponse`
  - 30, 32 → davet kabulü ve askıya alma, yalnız testlerde
- **Diğer modüllere verdikleri:**
  - 35 → 5. bölümdeki API ve şikâyet alanları

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/02](../02-functional-requirements.md) | FR-62, FR-63, FR-75; ilanın kapanması için FR-55, bildirim için FR-58 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Backend), 5. API ve hata kuralları, 13. Test |
| [docs/04](../04-database-design.md) | 7. Yorum, 8.1 `player_ads` |
| [docs/05](../05-ui-ux-guidelines.md) | Ekran 9: Saha yorumları, Ekran 14: İlan ayrıntısı, Ekran 24: Şikâyetler |
| [docs/06](../06-authentication-authorization.md) | 3. bölümdeki şikâyet satırları, 4. Kaydın sahibine bağlı yetkiler, 5. Duruma bağlı yetkiler |

## 4. Dosyalar

Yollar `backend/src/main/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `auth/AccessRules.java` | değişecek | 5. bölümdeki 8 adres |
| `exception/ErrorCode.java` | değişecek | `COMPLAINT_ALREADY_RESOLVED` |
| `repository/ComplaintRepository.java` | değişecek | 5. bölümdeki sorgular |
| `repository/`: `ReviewRepository`, `ReviewReplyRepository` | değişecek | 5. bölümdeki sorgular |
| `dto/complaint/` | yeni | İstek ve cevap `record`'ları, `ComplaintType`, `ComplaintStatus` |
| `dto/discovery/`: `ReviewResponse` ve cevap satırı; `dto/ad/AdDetailResponse` | değişecek | `complainable`, `complained` |
| `service/impl/ComplaintRule.java` | yeni | Görülen içeriği kişinin şikâyet edip edemeyeceği |
| `service/interfaces/IBusinessAccessService.java`, `service/impl/BusinessAccessServiceImpl.java` | değişecek | `canManage` |
| `service/impl/BusinessServiceImpl.java` | değişecek | `approvedBusinessId`'nin hatası transaction'ı geri aldırmaz |
| `service/interfaces/` ve `service/impl/`: `IReviewService`, `IAdService` ve `...Impl`'leri | değişecek | Şikâyet alanları; `IAdService.card(ilan)` |
| `service/impl/`: `ReviewWritingServiceImpl`, `BookingServiceImpl`, `DiscoveryServiceImpl` | değişecek | Yorumu okurken kullanıcıyı da verir |
| `service/interfaces/` ve `service/impl/`: `IComplaintService` + `ComplaintServiceImpl` | yeni | Şikâyet etme |
| `…/IComplaintAdminService` + `ComplaintAdminServiceImpl` | yeni | Liste, sayı, ayrıntı, ret, kaldırma |
| `controller/interfaces/` ve `controller/impl/`: `IComplaintController`, `IComplaintAdminController` ve `...Impl`'leri | yeni | 5. bölümdeki adresler |

Testler `backend/src/test/java/com/sahabul/complaint/` altındadır; yolu `../` ile başlayanlar onun yanındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `ComplaintTest.java` | yeni | Şikâyet etme, yetki, doğrulama, şikâyet alanları |
| `ComplaintAdminTest.java` | yeni | Liste, ayrıntı, ret, kaldırma |
| `ComplaintRaceTest.java` | yeni | Aynı anda gelen işlemler |
| `../support/TestComplaints.java` | yeni | Yeni bir oyuncunun bekleyen şikâyetini kaydeder |
| `../discovery/PitchPageTest.java` | değişecek | Yorumun beklenen JSON'una iki şikâyet alanı |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Ortam değişkenleri:** Yok.
- **Migration:** Yok.

### Şikâyet etme

| Metot ve adres | Roller | Başarılı cevap | Hata kodları |
|---|---|---|---|
| `POST /api/reviews/{id}/complaints` | oyuncu, sahip, çalışan | 204 | 400 `VALIDATION_FAILED`, `INVALID_REQUEST`; 403 `ACCESS_DENIED`, `BUSINESS_NOT_APPROVED`, `OWNER_SUSPENDED`; 404 `NOT_FOUND` |
| `POST /api/replies/{id}/complaints` | oyuncu, sahip, çalışan | 204 | yorumdakiler |
| `POST /api/ads/{id}/complaints` | oyuncu | 204 | 400 `VALIDATION_FAILED`, `INVALID_REQUEST`; 403 `ACCESS_DENIED`; 404 `NOT_FOUND` |

```json
// Üç adreste aynı gövde
{"reason": "MISLEADING", "description": "Bu sahada hiç oynamamış."}
```

| Alan | Kural | Mesaj |
|---|---|---|
| `reason` | Zorunlu | "Bir neden seç." |
| `description` | Baştaki ve sondaki boşluk atılır; boşsa null | — |
| | En çok 300 karakter | "Açıklama en çok 300 karakter olabilir." |

Tek transaction'dadır, sırayla:

1. İçerik kilitlenir: yorumda ve cevapta yorum `lockVisible`, ilanda ilan `lockById` ile. Yoksa veya kaldırılmışsa 404. Cevaptan yorumun kimliği tek değer olarak bulunur, cevap kilitten sonra okunur.
2. Kişinin içeriği görebildiği denetlenir:
   - Yorum ve cevapta oyuncu için `requireVisible`, sahip ve çalışan için `requirePitch`.
   - İlanda, geçerli durumu `CLOSED` olan ilanı yalnız ona isteği olan oyuncu görür; diğerleri 404 alır. Kendi ilanı bundan önce denetlenir.
3. `ComplaintRule` izin vermiyorsa `ACCESS_DENIED`.
4. Kişi bu içeriği daha önce şikâyet ettiyse hiçbir şey değişmez, cevap yine 204'tür. İlk şikâyet reddedilmiş olsa da yenisi açılmaz.
5. Şikâyet, kişinin o anki adıyla kaydedilir. Bildirim gitmez.

`ComplaintRule` docs/06'nın 4. bölümündeki "Şikâyet" satırıdır. Kaldırılmış ilanda da `false` döner. Hem yukarıdaki işlem hem aşağıdaki alanlar bu sınıfı kullanır.

### Şikâyet alanları

`ReviewResponse`'a, içindeki her cevaba ve `AdDetailResponse`'a iki alan eklenir:

| Alan | Kural |
|---|---|
| `complainable` | Kişi içeriği şu an şikâyet edebiliyorsa `true` |
| `complained` | Kişi içeriği şikâyet ettiyse `true`; bu durumda `complainable` `false`'tur |

- Bayrak `complained` ise dolu, `complainable` ise boş çizilir; ikisi de `false` ise yoktur. Girişsiz kişide ve yöneticide ikisi de `false`'tur.
- Alanlar `ReviewResponse` dönen her adreste aynı kuralla dolar: saha yorumları, saha sayfası, rezervasyon ayrıntısı ve cevap yazma.
- Bir sayfadaki yorumların ve cevaplarının şikâyetleri tek sorguyla okunur.
- `IBusinessAccessService.canManage(user, pitchId)`, `requirePitch`'in `true` veya `false` dönen hâlidir; sahip ve çalışan dışındaki rolde `false`'tur. Aynı sınıfın `requirePitch` metodunu çağırıp `ForbiddenException`'ı yakalar. Hata başka bean'den yakalansaydı Spring transaction'ı geri alınacak diye işaretler, istek 500 alırdı. Onaysız sahibin hatası `IBusinessService.approvedBusinessId`'den geçer; bu metoda `noRollbackFor = ForbiddenException.class` yazılır.

### Yönetim

Beş adres de yalnız yöneticiye açıktır.

| Metot ve adres | Başarılı cevap | Hata kodları |
|---|---|---|
| `GET /api/admin/complaints?status=PENDING&type=&page=0&size=20` | 200 `PageResponse<ComplaintCardResponse>` | 400 `INVALID_REQUEST`, `VALIDATION_FAILED` |
| `GET /api/admin/complaints/pending-count` | 200 `PendingCountResponse` | — |
| `GET /api/admin/complaints/{id}` | 200 `ComplaintDetailResponse` | 404 `NOT_FOUND` |
| `POST /api/admin/complaints/{id}/reject` | 204 | 404 `NOT_FOUND`; 409 `COMPLAINT_ALREADY_RESOLVED` |
| `POST /api/admin/complaints/{id}/remove-content` | 200 `ContentRemovalResponse` | 404 `NOT_FOUND`; 409 `COMPLAINT_ALREADY_RESOLVED` |

| `status` | Sıra |
|---|---|
| `PENDING` | `createdAt`, en eski üstte |
| `RESOLVED` | `resolvedAt`, en yeni üstte |

Eşitlikte `id` aynı yönde sıralar. `status` zorunludur; `type` (`REVIEW`, `REPLY`, `AD`) boşsa bütün türler gelir. `totalItems` filtre satırındaki sayıdır; `pending-count` filtreden etkilenmez.

```json
// ComplaintCardResponse
{"id": 41, "type": "REPLY", "reason": "INSULT", "reporterName": "Örnek Oyuncu", "createdAt": "2026-12-22T09:00:00Z", "result": null, "resolvedAt": null, "authorName": "Merkez Halı Saha", "text": "Teşekkür ederiz.", "businessName": "Merkez Halı Saha", "startsAt": null}
// ComplaintDetailResponse, cevap şikâyeti
{"id": 41, "type": "REPLY", "reason": "INSULT", "description": null, "reporterName": "Örnek Oyuncu", "createdAt": "2026-12-22T09:00:00Z", "result": null, "resolvedAt": null, "businessName": "Merkez Halı Saha", "pitchName": "A Sahası",
  "review": {"id": 12, "authorName": "Diğer Oyuncu", "createdAt": "2026-12-20T09:00:00Z", "rating": 5, "comment": "Zemin çok iyi.", "complainable": false, "complained": false, "replies": []},
  "reply": {"id": 7, "authorName": "Merkez Halı Saha", "businessReply": true, "createdAt": "2026-12-21T08:00:00Z", "text": "Teşekkür ederiz.", "complainable": false, "complained": false},
  "ad": null, "otherPendingCount": 1, "replyPendingCount": 0}
// İlan şikâyetinde "ad"; "card" bir AdCardResponse
{"ownerName": "Diğer Oyuncu", "note": null, "card": {}}
// ContentRemovalResponse
{"closedComplaintIds": [41, 44]}
```

| Alan | Kural |
|---|---|
| `text` | Yorum, cevap veya ilanın notu; notsuz ilanda null. Kart o zaman `businessName` ve `startsAt` ile çizilir |
| `startsAt` | Yalnız ilanda: maçın başlangıcı |
| `authorName` | İçeriği yazan; işletme cevabında işletmenin adı |
| `review`, `reply`, `ad` | Yorum şikâyetinde yalnız `review`, cevapta `review` ve `reply`, ilanda yalnız `ad` doludur. Kaldırılmış içerik de döner. `review.replies` her zaman boştur |
| `ad.card` | `status` geçerli durumdur: `CLOSED` ise Ekran 24'teki "İlan zaten kapalı" yazısı seçilir. `pendingRequestCount` null'dur |
| `otherPendingCount` | Aynı içeriğin bekleyen diğer şikâyetleri; sonuçlanmış şikâyette 0 |
| `replyPendingCount` | Yorum şikâyetinde, yorumun cevaplarına gelmiş bekleyen şikâyetler; diğerlerinde ve sonuçlanmış şikâyette 0 |
| `closedComplaintIds` | Kaldırmayla kapanan bütün şikâyetler, istekteki dahil |

### Sonuçlandırma

Ret ve kaldırma tek transaction'dadır ve aynı metotla başlar:

1. Şikâyetten kilitlenecek içeriğin kimliği tek değer olarak bulunur; şikâyet yoksa 404.
2. Yorum (cevapta bağlı olduğu yorum) `ReviewRepository.lockById`, ilan `PlayerAdRepository.lockById` ile kilitlenir.
3. Şikâyet ancak şimdi entity olarak okunur; `result` doluysa `COMPLAINT_ALREADY_RESOLVED`.

Ret yalnız bu şikâyeti `REJECTED` yapar. Kaldırma, içeriğe göre:

| İçerik | Ne yapılır | Kapanan şikâyetler |
|---|---|---|
| Yorum | `removed_at` yazılır; cevapların satırı değişmez | Yorumun ve bütün cevaplarının bekleyenleri |
| Cevap | Cevabın `removed_at`'i yazılır | Yalnız o cevabın bekleyenleri |
| İlan | `IAdClosingService.close(ilan, REMOVED)` | İlanın bekleyenleri |

Kapananların hepsi `CONTENT_REMOVED` ve aynı `resolved_at` değerini alır. Kaldırmanın tek bildirimi, `close`'un bekleyen isteklerin sahiplerine gönderdiği "İlan kapandı"dır.

### Hata kodları

| Kod | HTTP | `detail` |
|---|---|---|
| `COMPLAINT_ALREADY_RESOLVED` | 409 | Ekran 24'teki yazı |

### Sorgular

- `ComplaintRepository`:
  - bekleyenler ve sonuçlananlar, türe göre, sayfalı; bir şikâyetin ayrıntısı. Üçü de içeriği, yazanı, rezervasyonu, sahayı ve işletmeyi (ilanda ilçeyi de) aynı sorguda okur
  - kişinin verilen yorumlara ve onların cevaplarına yaptığı şikâyetler; yalnız içerik kimlikleri
  - kişi bu yorumu, cevabı, ilanı şikâyet etmiş mi
  - şikâyetin kilitlenecek yorumunun veya ilanının kimliği
  - bir yorumun, bir yorumun cevaplarının, bir cevabın, bir ilanın bekleyen şikâyetleri
  - bekleyen şikâyet sayısı
- `ReviewRepository`: `lockById(id)`, kaldırılmış yorumu da döndürür, `PESSIMISTIC_WRITE`
- `ReviewReplyRepository`: cevabın yorumunun kimliği

## 6. Adımlar

1. Adresleri, hata kodunu, DTO'ları, sorguları ve `ComplaintRule`'u yaz.
   - Kontrol: `backend/` içinde `./mvnw test-compile` → derlenir
2. Şikâyet etmeyi ve şikâyet alanlarını yaz.
   - Kontrol: `./mvnw test -Dtest='ComplaintTest,ReviewReplyTest,AdListTest'` → geçer
3. Listeyi, sayıyı ve ayrıntıyı, sonra reddi ve kaldırmayı yaz.
   - Kontrol: `./mvnw test -Dtest=ComplaintAdminTest` → geçer
4. Aynı anda gelen işlemleri sına.
   - Kontrol: `./mvnw test` → bütün testler geçer

## 7. Uç durumlar

- **Kaldırılırken gelen şikâyet:** İkisi aynı kilidi alır. Şikâyet önceyse kaldırma onu da kapatır, sonraysa 404 alır. Kaldırılmış içeriğin bekleyen şikâyeti kalmaz.
- **Aynı şikâyetin iki kez gönderilmesi:** Bağlantı koptuktan sonra yeniden denemek güvenlidir; ilk neden ve açıklama kalır.
- **İki yöneticinin aynı şikâyeti sonuçlandırması:** İlki geçerlidir, ikincisi 409 alır; aynı sonucu istese de.
- **Kapanmış ilanın kaldırılması:** `close` burada da çağrılır. Bekleyen isteği kalmadığı için yalnız nedeni değişir, bildirim gitmez.
- **Maça 30 dakikadan az kalan ilan:** Tabloda `OPEN` veya `FULL` olabilir. Kaldırma onu `CLOSED` ve `REMOVED` yapar, bekleyen istekleri düşürür; bildirim gitmez.
- **Kaldırılan ilanın rezervasyonu:** Oyuncu süre varsa yeni ilan açabilir ([26](26-player-ad-api.md#7-uç-durumlar)). Yorumda ise yenisi yazılamaz (FR-63).
- **Rolü değişen kişi:** Kendi yazdığı içerik ve yaptığı şikâyet hesabına bağlıdır. Oyuncuyken kendi sahasına yorum yazmış çalışan, o yorumu şikâyet edemez.
- **Görünmeyen saha:** Oyuncu 404 alır, sahip ve çalışan şikâyet eder. Oyuncunun rezervasyon ayrıntısındaki yorumun cevaplarında da `complainable` `false`'tur.
- **Yorumla birlikte kapanan cevap şikâyeti:** Sonucu `CONTENT_REMOVED`'dır ama cevabın kendi `removed_at`'i boştur; cevap, yorumu kaldırıldığı için görünmez.

## 8. Sınırlar

- Şikâyet geri çekilmez, düzenlenmez; sonucu değiştirilmez, kaldırılan içerik geri getirilmez.
- Şikâyet edene, içeriği yazana ve yöneticiye bildirim gitmez.
- Yönetici, şikâyet edilmemiş içeriği kaldıramaz; bunun için adres eklenmez.
- Hangi yöneticinin sonuçlandırdığı saklanmaz.
- Şikâyet edenin kimliği, e-postası ve telefonu döndürülmez. Şikâyet edildiği, içeriği yazana gösterilmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `./mvnw test` → önceki testler dahil hepsi geçer; `AccessRulesTest` 8 yeni adresi de denetler (FR-10)
- [ ] `ComplaintTest` (FR-62):
  - Oyuncu yorumu, oyuncu cevabını ve işletme cevabını şikâyet eder; açıklamanın boşlukları atılır, kişinin o günkü adı yazılır. Kendi yorumu ve cevabı 403 alır
  - İkinci şikâyet 204 alır; kayıt sayısı ve ilk neden değişmez
  - Sahip ve çalışan kendi sahasındaki yorumu ve oyuncu cevabını şikâyet eder, işletme cevabında 403 alır. Başka işletmenin sahibi ve çalışanı `ACCESS_DENIED`, onaysız sahip `BUSINESS_NOT_APPROVED`, sahibi askıdaki çalışan `OWNER_SUSPENDED` alır
  - Yayından kaldırılmış sahada oyuncu 404, sahip 204 alır. Kaldırılmış yorum, onun cevabı, kaldırılmış cevap ve olmayan kayıt 404 alır
  - Oyuncuyken yorum ve cevap yazıp o işletmeye çalışan olan kişi, ikisinde de 403 alır; diğer yorumu şikâyet eder
  - Açık ve dolmuş ilan şikâyet edilir, kendi ilanı 403 alır. Kapatılmış ve maçına 29 dakika kalmış ilanda isteği olan 204, olmayan 404 alır. Kaldırılmış ilanda isteği olan da 404 alır
  - Neden yoksa "Bir neden seç.", tanınmayan nedende `INVALID_REQUEST`, 301 karakterde alan hatası döner; 300 Türkçe karakter yazılır, yalnız boşluk null olur
  - `complainable` ve `complained`, yukarıdaki her kişi ve içerik için doğrudur; girişsiz kişide, yöneticide ve başka işletmede ikisi de `false`'tur. Şikâyet eden cevap yazınca dönen yorumda `complained` `true` kalır; istek gönderdiği ilanda da
  - Rezervasyon ayrıntısındaki yorumun başkasınca yazılmış cevabında `complainable` `true`'dur, saha yayından kalkınca `false` olur
  - Yorum listesinin sorgu sayısı 3 ve 9 yorumda aynıdır; oyuncu, sahip, çalışan ve girişsiz kişiyle ayrı ayrı bakılır
- [ ] `ComplaintAdminTest` (FR-62, 63, 75):
  - Bekleyenler eskiden yeniye, sonuçlananlar sonuç tarihine göre yeniden eskiye gelir; eşit tarihlerde `id` aynı yöndedir. Tür filtresi, sayfalar ve `totalItems` doğrudur; `pending-count` filtreyle değişmez. `status` yoksa 400 döner
  - Kartta işletme cevabının yazanı işletme adıdır; notsuz ilanda `text` null, `businessName` ve `startsAt` doludur. Şikâyet eden adını değiştirince kart eski adı gösterir
  - Üç türün ayrıntısı doğrudur. Yorumunda 1, cevaplarında 3 bekleyen şikâyet daha varken sayılar 1 ve 3'tür; sonuçlanan şikâyette 0'dır. Maçına 29 dakika kalan ilanın durumu `CLOSED` gelir
  - Yorum kaldırılınca yorumun iki, cevaplarının iki şikâyeti aynı anda kapanır; önce reddedilmiş olan `REJECTED` kalır, başka yorumunki bekler. Yorum listeden ve ortalamadan çıkar, rezervasyonda görünmez, bildirim gitmez; ayrıntı içeriği göstermeyi sürdürür
  - Cevap kaldırılınca yorum, puanı ve diğer cevap kalır; onların şikâyetleri bekler
  - Bekleyen ve kabul edilmiş isteği olan ilan kaldırılınca neden `REMOVED`, istekler `DROPPED` ve `ACCEPTED` olur. "İlan kapandı" yalnız bekleyene gider; kabul edilen, telefonu görmeyi sürdürür. Aynı rezervasyona yeni ilan açılır
  - Dolmuş ilan kaldırılınca `CLOSED` olur. Sahibinin kapattığı ilanda yalnız neden değişir. Maçına 20 dakika kalmış ilanda neden değişir, istek düşer. Son ikisinde yeni bildirim gitmez
  - Ret yalnız o şikâyeti kapatır, içerik durur; şikâyet eden yeniden şikâyet edince yeni kayıt oluşmaz, başkası edebilir. Sonuçlanmış şikâyette, yorumu kaldırılmış olsa da, ret ve kaldırma 409 alır; sonuç değişmez
  - Liste sorgusu sayısı 6 ve 18 şikâyette aynıdır; her içerik ayrı işletmededir, yoksa eksik okuma fark edilmez
- [ ] `ComplaintRaceTest` (FR-62, 63); son üç madde 8–10 tekrar:
  - Test, yorumu veya ilanı bir transaction'da kilitler; istek beklemeli, transaction bitince sonuçlanmalıdır:
    - Kilit altında kaldırılan yoruma, cevaba ve ilana gelen şikâyet 404 alır, kayıt oluşmaz
    - Kilit altında eklenen yeni şikâyeti, bekleyen kaldırma da kapatır; kilit altında kabul edilen istek `ACCEPTED` kalır
    - Kilit altında sonuçlanan şikâyette ret ve kaldırma 409 alır, içerik değişmez
  - Aynı kişinin aynı anda gönderdiği 8 şikâyetin hepsi 204 alır, tek kayıt kalır
  - Kaldırma ile aynı anda gelen şikâyet, cevap ve ilan kapatmadan sonra bekleyen şikâyet kalmaz, ilanın nedeni `REMOVED` olur
  - Aynı şikâyete gelen iki kaldırma ve bir retten yalnız biri başarılı olur; sonuç, içeriğin durumuyla uyumludur
  - İki oyuncu birbirinin ilanını şikâyet ederken ikisi de askıya alınır ve ilanlardan biri kaldırılır; hiçbir istek 500 almaz

## 10. Çıktılar

- Yorum, cevap ve ilan için tek seferlik şikâyet
- Yorum, cevap ve ilan cevaplarında şikâyet bayrağının durumu
- Türe göre filtrelenen, sayfalı bekleyen ve sonuçlanan şikâyet listeleri, ayrıntısı ve bekleyen sayısı
- Şikâyeti reddetme; içeriği kaldırıp bekleyen bütün şikâyetlerini kapatma
