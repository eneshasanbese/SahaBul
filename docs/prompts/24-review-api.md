# [24] Değerlendirme ve Cevap Yazma API'si

## 1. Amaç ve kapsam

- **Hedef:** Oyuncu, oynadığı maç için bir kez puan ve yorum yazar. Oyuncular bütün yorumlara, işletme sahibi kendi sahalarının yorumlarına cevap yazar. Rezervasyon listesi ve ayrıntısı, verilen puanı veya değerlendirme hakkını gösterir.
- **Karşılanan gereksinimler:** FR-45, FR-47, FR-58 (yeni yorum ve yoruma cevap bildirimleri), FR-63 (kaldırılan yorumun yerine yenisi yazılamaz, ona cevap yazılamaz)
- **Kapsam dışı:**
  - Yorumları okuma, ortalama puan → 17
  - Ekranlar → 25
  - Yorum ve cevap şikâyeti, içerik kaldırma → 33

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `01-database-schema.md`, `02-backend-foundation.md`, `03-deployment.md`, `06-account-api.md`, `08-notification-api.md`, `09-business-api.md`, `10-pitch-api.md`, `11-working-hours-api.md`, `12-calendar-api.md`, `17-discovery-api.md`, `18-booking-payment-api.md`, `19-booking-management-api.md`
- **Diğer modüllerden kullandıkları:**
  - 01 → `Booking`, `Review`, `ReviewReply`, `uk_reviews_booking_id` indeksi
  - 02 → `AccessRules`, `CurrentUser`, `ErrorCode` ve hata sınıfları, `Clock`, `TestUsers`
  - 08 → `NotificationEvent`, `NotificationTexts`
  - 10 → `IBusinessAccessService.requirePitch`, `TestBusinesses`
  - 17 → `ReviewResponse`, `IReviewService`, `ReviewRepository`, `ReviewReplyRepository`, `IPitchVisibilityService.requireVisible`
  - 18 → `BookingRepository.lockOwn`
  - 19 → `IBookingService`, `BookingCardResponse`, `BookingDetailResponse`
- **Diğer modüllere verdikleri:**
  - 25 → 5. bölümdeki API ve alanlar
  - 33 → `ReviewRepository.lockVisible`

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/01](../01-project-overview.md) | 4. bölümdeki Kural 7 |
| [docs/02](../02-functional-requirements.md) | FR-45, FR-46, FR-47, FR-58, FR-63 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Backend), 5. API ve hata kuralları, 13. Test |
| [docs/04](../04-database-design.md) | 6.1 `bookings`, 7.1 `reviews`, 7.2 `review_replies` |
| [docs/05](../05-ui-ux-guidelines.md) | Ekran 6 (bildirim metinleri), Ekran 9: Saha yorumları, Ekran 11: Rezervasyonlarım, Ekran 12: Rezervasyon ayrıntısı |
| [docs/06](../06-authentication-authorization.md) | 3. bölümdeki yorum tablosu, 4. Kaydın sahibine bağlı yetkiler, 5. Duruma bağlı yetkiler |

## 4. Dosyalar

Yollar `backend/src/main/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `auth/AccessRules.java` | değişecek | 5. bölümdeki 2 adres |
| `exception/ErrorCode.java` | değişecek | 5. bölümdeki 2 kod |
| `repository/`: `ReviewRepository`, `ReviewReplyRepository` | değişecek | 5. bölümdeki sorgular |
| `dto/review/`: `ReviewRequest`, `ReviewReplyRequest` | yeni | İki isteğin `record`'ları |
| `dto/booking/`: `BookingCardResponse`, `BookingDetailResponse` | değişecek | 5. bölümdeki alanlar |
| `service/schedule/ReviewRule.java` | yeni | Değerlendirme hakkı, maçın süresi ve bitişi |
| `service/event/`: `NewReviewEvent`, `ReviewRepliedEvent` | yeni | Bildirim olayları |
| `service/interfaces/IReviewService.java`, `service/impl/ReviewServiceImpl.java` | değişecek | Tek yorumu cevaplarıyla `ReviewResponse`'a çeviren metot |
| `service/impl/BookingServiceImpl.java` | değişecek | Kart ve ayrıntının yeni alanları |
| `service/interfaces/` ve `service/impl/`: `IReviewWritingService` + `ReviewWritingServiceImpl` | yeni | Değerlendirme ve cevap yazma |
| `controller/interfaces/` ve `controller/impl/`: `IReviewController` + `ReviewControllerImpl` | yeni | 5. bölümdeki 2 adres |

Testler `backend/src/test/java/com/sahabul/review/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `ReviewRuleTest.java` | yeni | Maçın bitiş sınırı |
| `ReviewWritingTest.java` | yeni | Hak, doğrulama, tek değerlendirme, rezervasyon alanları |
| `ReviewReplyTest.java` | yeni | Cevap, yetki, bildirim |
| `ReviewEventsTest.java` | yeni | İki bildirimin alıcısı, hedefi ve metni; Spring açmaz |
| `../exception/ErrorCodeTest.java` | değişecek | Değerlendirme indeksinin kodu |
| `../booking/`: `BookingListTest.java`, `BookingDetailTest.java` | değişecek | Cevabın tamamını denetleyen testlere yeni alanlar |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Ortam değişkenleri:** Yok.
- **Migration:** Yok.

### API

| Metot ve adres | Roller | Başarılı cevap | Hata kodları |
|---|---|---|---|
| `POST /api/bookings/{id}/review` | oyuncu | 201 `BookingDetailResponse` | 400 `VALIDATION_FAILED`; 404 `NOT_FOUND`; 409 `ALREADY_REVIEWED`; 422 `REVIEW_NOT_ALLOWED` |
| `POST /api/reviews/{id}/replies` | oyuncu, sahip | 201 `ReviewResponse` | 400 `VALIDATION_FAILED`; 403 `ACCESS_DENIED`, `BUSINESS_NOT_APPROVED`; 404 `NOT_FOUND` |

- **Değerlendirme:** Oyuncu yalnız kendi rezervasyonuna ulaşır. Başkasınınki, telefon rezervasyonu, `HELD` ve `EXPIRED` kayıt 404 alır.
- **Cevap:** Oyuncu, sahanın kendisine görünmesi koşuluyla (`requireVisible`) her yoruma yazar. Sahip `requirePitch`'ten geçer; sahası görünmese de yazar. Kaldırılmış yorum 404 alır.
- `ReviewResponse` yorumu bütün cevaplarıyla döndürür; uygulama kartı bununla değiştirir.

```json
// POST /api/bookings/40/review
{"rating": 4, "comment": "Zemin iyi, soyunma odası küçük."}
// POST /api/reviews/12/replies
{"text": "Teşekkür ederiz."}
```

| Alan | Kural | Mesaj |
|---|---|---|
| `rating` | Zorunlu | "Puan seç." |
| | 1–5 | "Puan 1 ile 5 arasında olmalı." |
| `comment` | Baştaki ve sondaki boşluk atılır; boş olamaz | "Yorumunu yaz." |
| | En çok 500 karakter | "Yorum en çok 500 karakter olabilir." |
| `text` | `comment` gibi | "Cevabını yaz.", "Cevap en çok 500 karakter olabilir." |

### Rezervasyon cevaplarına eklenen alanlar

| Cevap | Alan | Kural |
|---|---|---|
| `BookingCardResponse` | `rating` | Oyuncunun verdiği puan; yoksa veya yorum kaldırıldıysa null |
| | `reviewable` | Değerlendirme hakkı varsa `true` |
| `BookingDetailResponse` | `review` | Oyuncuya, yazdığı yorum cevaplarıyla (`ReviewResponse`); yoksa veya kaldırıldıysa null. Diğer rollerde her zaman null |
| | `reviewable` | Oyuncuda hak varsa `true`; diğer rollerde `false` |

Hak, `ReviewRule` izin veriyorsa ve rezervasyonun `reviews` satırı yoksa vardır; kaldırılmış yorumun satırı da sayılır. `ReviewRule.canReview(booking, now)`: kaynak `APP`, durum `CONFIRMED` ve maç bitmiş. Maçın bitişi 19'daki `ended` ile aynı hesaptır.

### Hata kodları

| Kod | HTTP | `detail` |
|---|---|---|
| `REVIEW_NOT_ALLOWED` | 422 | "Bu rezervasyon değerlendirilemez." |
| `ALREADY_REVIEWED` | 409 | "Bu rezervasyonu zaten değerlendirdin." |

`uk_reviews_booking_id` ihlali de `ALREADY_REVIEWED` döner.

### Sorgular

- `ReviewRepository`: verilen rezervasyonların yorumları, kaldırılmışlar dahil, oyuncusuyla; rezervasyonun yorumu var mı; `lockVisible(id)`: kaldırılmamış yorum, `PESSIMISTIC_WRITE`
- `ReviewReplyRepository`: kişinin bir yorumdaki en yeni kaldırılmamış cevabı

### Bildirimler

| Olay | Tür | Alıcı | Açıklama |
|---|---|---|---|
| Değerlendirme yazıldı | `NEW_REVIEW` | Yalnız işletmenin sahibi | Saha adı |
| Cevap yazıldı | `REVIEW_REPLIED` | Yorumu yazan oyuncu; cevabı kendisi yazdıysa kimse | `NotificationTexts.pitch(…)` |

Başlıklar docs/05 Ekran 6'dadır. Hedef, iki olayda da yorumdur.

## 6. Adımlar

1. Adresleri, hata kodlarını, istekleri, sorguları ve `ReviewRule`'u yaz.
   - Kontrol: `backend/` içinde `./mvnw test -Dtest=ReviewRuleTest` → geçer
2. Tek yorumu çeviren metodu yaz; kartın ve ayrıntının yeni alanlarını doldur. Kartların yorumları sayfa başına tek sorguyla okunur.
   - Kontrol: `./mvnw test -Dtest='BookingListTest,BookingDetailTest'` → geçer
3. Değerlendirmeyi yaz. Tek transaction'da, sırayla: `lockOwn`, `ReviewRule`, yorumun olmadığının kontrolü, kayıt, `NewReviewEvent`. Cevap `IBookingService`'in ayrıntısıdır.
   - Kontrol: `./mvnw test -Dtest=ReviewWritingTest` → geçer
4. Cevabı yaz. Tek transaction'da, sırayla: `lockVisible`, role göre yetki, yinelenen cevap kontrolü (FR-47), kayıt, gerekiyorsa `ReviewRepliedEvent`. Sahipte `is_business_reply` `true` yazılır.
   - Kontrol: `./mvnw test` → bütün testler geçer

## 7. Uç durumlar

- **Aynı değerlendirme iki kez gönderilirse:** İkincisi `ALREADY_REVIEWED` alır; tek yorum ve tek bildirim kalır. Bağlantı koptuktan sonra yeniden deneyen oyuncu da bunu alır; ekrandaki karşılığını 25 yazar.
- **Yinelenen cevap (FR-47):** Kişinin o yorumdaki son cevabı aynı metinse kayıt ve bildirim oluşmaz, cevap yine 201 ve güncel yorumdur. Araya başka cevabı girdiyse veya son cevabı kaldırıldıysa aynı metin yeniden yazılır. Başkasının aynı metni engel olmaz.
- **Yorumun kilitlenmesi:** `lockVisible` iki işe yarar: aynı anda gelen aynı cevaplardan biri yazılır; 33'teki kaldırma aynı kilidi aldığı için kaldırılmış yoruma cevap eklenmez.
- **Saha sonradan görünmez olduysa veya sahibi askıdaysa:** Değerlendirme hakkı sürer, çünkü Kural 7 yalnız rezervasyona bakar. Oyuncu o sahanın yorumlarına cevap yazamaz (404).
- **Kaldırılan yorum:** Rezervasyonun `rating` ve `review` alanları null, `reviewable` `false` olur; yeni yorum `ALREADY_REVIEWED` alır.
- **Süren maç:** `reviewable` `false`'tur; istek `REVIEW_NOT_ALLOWED` alır.
- **Servislerin bağı:** Yazma ayrı servistedir. `BookingServiceImpl`, `IReviewService`'i kullanır; yazma da ayrıntı için `IBookingService`'i kullanır. İkisi tek serviste olsaydı Spring döngüsel bağımlılık yüzünden açılmazdı.
- **Emoji:** `@Size` Java'nın `length()` değerine bakar; bir emoji en az 2 sayılır. Uygulamadaki sayaç da böyle sayar ([05](05-mobile-components.md)).

## 8. Sınırlar

- Değerlendirmeyi veya cevabı düzenleme ve silme eklenmez.
- Cevaba cevap, beğeni ve fotoğraflı yorum eklenmez.
- Çalışan ve yönetici cevap yazamaz.
- Yorum yazanın kullanıcı kimliği, e-postası ve telefonu döndürülmez.
- Ortalama puan ve yorum sayısı tabloda saklanmaz.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `./mvnw test` → önceki testler dahil hepsi geçer; `AccessRulesTest` 2 yeni adresi de denetler (FR-10)
- [ ] `ReviewRuleTest` (FR-45): bitiş saatinden bir saniye önce `false`, tam bitişte `true`; iptal edilmiş ve telefonla girilmiş rezervasyonda `false`
- [ ] `ReviewEventsTest`: Sahibe giden metinde yalnız saha adı, yorumu yazana gidende işletme adı da yazar (FR-58)
- [ ] `ErrorCodeTest`: `uk_reviews_booking_id` ihlali `ALREADY_REVIEWED` verir (FR-45)
- [ ] `BookingListTest`, `BookingDetailTest`: Kart ve ayrıntı yeni alanlarla birlikte denetlenir
- [ ] `ReviewWritingTest`:
  - Bitmiş maç değerlendirilir; yorumun boşlukları atılır; yorum 17'deki listede, ortalamada ve rezervasyonun kart ve ayrıntısında görünür, hak biter (FR-45, 46)
  - Gelecek, süren ve iptal edilmiş rezervasyon 422; ayrılmış, süresi dolmuş, telefonla girilmiş ve başkasının rezervasyonu 404 alır
  - Puan yoksa, 0 veya 6 ise; yorum boş, yalnız boşluk veya 501 karakterse 400 alır. İkisi birlikte eksikse iki alan hatası da gelir. 500 Türkçe karakter yazılır
  - Aynı anda gelen 8 istekten biri 201, diğerleri `ALREADY_REVIEWED` alır; tek yorum ve tek bildirim vardır
  - Kaldırılan yorumdan sonra yeni yorum 409 alır; kartta ve ayrıntıda ne puan ne hak vardır (FR-63)
  - Yayından kaldırılmış ve sahibi askıya alınmış sahada oynanmış maç değerlendirilir
  - `NEW_REVIEW` yalnız sahibe gider, çalışana gitmez (FR-58)
  - Sahip ve çalışanın ayrıntısında `review` null, `reviewable` `false`'tur
  - Liste sorgusu sayısı 3 ve 9 kayıtta aynıdır. Yorumlar bu testte doğrudan veritabanına eklenir; API ile eklenirse arka plandaki telefon bildirimi sorguları sayıya karışır
- [ ] `ReviewReplyTest`:
  - Başka oyuncu, yorumu yazan ve sahip cevap yazar; cevaplar yazılma sırasıyla döner, sahibinki işletme adı ve `businessReply: true` ile gelir (FR-46, 47)
  - Boş, yalnız boşluk ve 501 karakterlik cevap 400 alır
  - Kişi art arda aynı metni gönderince tek cevap kalır; aynı anda gelen 8 aynı istekte de böyledir. Farklı metinli 8 isteğin hepsi yazılır. Araya başka cevabı girince veya son cevabı kaldırılınca aynı metin yeniden yazılır (FR-47)
  - `REVIEW_REPLIED` yorumu yazana gider; kendi cevabında ve yinelenen cevapta gitmez (FR-58)
  - Başka işletmenin sahibi, çalışan ve yönetici 403, girişsiz istek 401 alır (FR-10)
  - İşletmesi onaylı olmayan sahip `BUSINESS_NOT_APPROVED` alır (FR-12)
  - Yayında olmayan sahada oyuncu 404 alır, sahibi yazar; kaldırılmış yorumda herkes 404 alır
  - Test, yorumun satırını bir transaction'da kilitleyip `removed_at` yazar. Bu sırada gelen cevap bekler, transaction bitince 404 alır; cevap ve bildirim oluşmaz (FR-63)

## 10. Çıktılar

- Oynanan maç için tek seferlik puan ve yorum
- Yorumlara oyuncu ve işletme cevapları
- Rezervasyon listesi ve ayrıntısında verilen puan ve değerlendirme hakkı
- Sahibe yeni yorum, oyuncuya yorumuna gelen cevap bildirimi
