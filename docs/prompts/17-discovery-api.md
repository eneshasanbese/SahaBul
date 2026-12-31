# [17] Saha Arama ve Saha Sayfası API'si

## 1. Amaç ve kapsam

- **Hedef:** Giriş yapmamış kişi ve oyuncu saha arar, sahanın bilgilerini, fiyatlarını, yorumlarını ve bir günün boş ve dolu saatlerini görür. Oyuncu favorilerini yönetir.
- **Karşılanan gereksinimler:** FR-09, FR-17 (fiyatı eksik saha görünmez), FR-18 (saatin yeri ve fiyatı), FR-22, FR-23 (adres), FR-24, FR-26 (gösterilen günler), FR-46, FR-70 (sahibi askıdaki saha görünmez)
- **Kapsam dışı:**
  - Saat ayırma → 18
  - Değerlendirme ve cevap yazma → 24
  - Yorum ve cevabın şikâyet edilebilirliği, yorum kaldırma → 33
  - Saha arama ekranı → 20, saha sayfası → 21, Saha yorumları ekranı → 25

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `01-database-schema.md`, `02-backend-foundation.md`, `03-deployment.md`, `06-account-api.md`, `09-business-api.md`, `10-pitch-api.md`, `11-working-hours-api.md`, `12-calendar-api.md`
- **Diğer modüllerden kullandıkları:**
  - 01 → `Pitch`, `Business`, `Booking`, `SlotClosure`, `Review`, `ReviewReply`, `Favorite` ve repository'leri; `TurkishText.searchKey`; `uk_favorites_user_id_pitch_id` indeksi
  - 02 → `AccessRules`, `CurrentUser`, `ErrorCode` ve hata sınıfları, `PageQuery`, `PageResponse`, `Clock`, `TurkeyTime`, `TestUsers`
  - 09 → il ve ilçe listesi
  - 10 → fotoğraf adresleri ve kapak sorgusu, `ReviewRepository.ratings`, `IBusinessAccessService.requirePitch`, `TestBusinesses`
  - 11 → `IPitchHoursService.load`, `PitchHours`, `SlotPrices`
  - 12 → `BookingRepository` ve `SlotClosureRepository`'nin gün sorguları, `ISlotService.DAYS_AHEAD`, `DATE_OUT_OF_RANGE`
- **Diğer modüllere verdikleri:**
  - 18 → `IPitchVisibilityService.requireVisible`
  - 20, 21, 25 → 5. bölümdeki API
  - 24, 33 → `ReviewResponse` ve yorum sorguları

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/02](../02-functional-requirements.md) | FR-09, FR-15, FR-17, FR-18, FR-22, FR-23, FR-24, FR-26, FR-46, FR-63, FR-70 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Backend), 5. API ve hata kuralları, 7. Takvim ve süreler, 9. Fotoğraflar, 13. Test |
| [docs/04](../04-database-design.md) | 5.1 `pitches` (sahanın görünme koşulu), 5.5 `favorites`, 6.1 `bookings`, 7.1 `reviews`, 7.2 `review_replies` |
| [docs/05](../05-ui-ux-guidelines.md) | Ekran 7: Saha arama, Ekran 8: Saha sayfası, Ekran 9: Saha yorumları, Görünmeyen favori kartı |
| [docs/06](../06-authentication-authorization.md) | 3. İşletme ve saha tablosu, 5. Duruma bağlı yetkiler, 6. Backend'de uygulama |
| [01](01-database-schema.md) | 5. Teknik sözleşme: Türkçe arama ve sıralama |

## 4. Dosyalar

Yollar `backend/src/main/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `auth/AccessRules.java` | değişecek | 5. bölümdeki 7 adres |
| `repository/`: `PitchRepository`, `ReviewRepository`, `ReviewReplyRepository`, `FavoriteRepository` | değişecek | 5. bölümdeki sorgular |
| `dto/discovery/` | yeni | İstek ve cevap `record`'ları |
| `service/interfaces/` ve `service/impl/`: `IPitchVisibilityService` + `PitchVisibilityServiceImpl` | yeni | Sahanın görünüp görünmediği |
| `…/IDiscoveryService` + `DiscoveryServiceImpl` | yeni | Arama, saha sayfası, günün saatleri |
| `…/IReviewService` + `ReviewServiceImpl` | yeni | Yorumları okuma |
| `…/IFavoriteService` + `FavoriteServiceImpl` | yeni | Favoriler |
| `service/impl/PitchCards.java` | yeni | Arama ve favorilerin ortak kartını kurar |
| `controller/interfaces/` ve `controller/impl/`: `IDiscoveryController` + `DiscoveryControllerImpl` | yeni | `/api/pitches...` |
| `…/IFavoriteController` + `FavoriteControllerImpl` | yeni | `/api/favorites...` |

Testler `backend/src/test/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `support/TestBusinesses.java` | değişecek | Oyunculara görünen saha ve yorum ekleme |
| `discovery/PitchSearchTest.java` | yeni | Arama, filtre, sıra, sayfa, saatli arama |
| `discovery/PitchPageTest.java` | yeni | Saha sayfası, günün saatleri, yorumlar |
| `discovery/PitchVisibilityTest.java` | yeni | Görünmeyen saha ve yetki |
| `discovery/FavoriteTest.java` | yeni | Favoriler |
| `discovery/PitchSearchQueryTest.java` | yeni | Arama parametrelerinin kuralları; Spring açmaz |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Ortam değişkenleri:** Yok.
- **Migration:** Yok.

### API

| Metot ve adres | Roller | Başarılı cevap | Hata kodları |
|---|---|---|---|
| `GET /api/pitches` | girişsiz ve bütün roller | 200 `PageResponse<PitchCardResponse>` | 400 `VALIDATION_FAILED`, `INVALID_REQUEST` |
| `GET /api/pitches/{id}` | girişsiz ve bütün roller | 200 `PitchPageResponse` | 404 `NOT_FOUND` |
| `GET /api/pitches/{id}/slots?date=2026-12-26` | girişsiz ve bütün roller | 200 `DaySlotsResponse` | 400 `INVALID_REQUEST`; 404 `NOT_FOUND`; 422 `DATE_OUT_OF_RANGE` |
| `GET /api/pitches/{id}/reviews?page=0&size=20` | girişsiz ve bütün roller | 200 `PitchReviewsResponse` | 400 `VALIDATION_FAILED`; 404 `NOT_FOUND` |
| `GET /api/favorites?page=0&size=20` | oyuncu | 200 `PageResponse<PitchCardResponse>` | 400 `VALIDATION_FAILED` |
| `PUT /api/favorites/{pitchId}` | oyuncu | 204 | 404 `NOT_FOUND` |
| `DELETE /api/favorites/{pitchId}` | oyuncu | 204 | — |

Oyunculara görünmeyen saha 404 alır. Yorumlarda bunun bir istisnası vardır: sahanın sahibi ve çalışanı görür (docs/06, 5. bölüm). Bu durumda `requirePitch` çalışır ve [10'daki](10-pitch-api.md#api) 403 cevaplarını verir.

Arama parametreleri, hepsi isteğe bağlı:

| Parametre | Kural | Mesaj |
|---|---|---|
| `search` | `TurkishText.searchKey`'den geçer | — |
| `provinceId`, `districtId` | — | — |
| `date`, `hour` | Birlikte gelir; saat 0–23 | "Tarih ve saati birlikte seç.", "Bir saat seç." |
| | `provinceId` olmadan gelmez | "Tarih ve saat için önce il seç." |
| `minPrice`, `maxPrice` | 0 veya daha büyük, en çok 8 hane ve 2 kuruş hanesi | "Geçerli bir fiyat yaz." |
| | En çok, en azdan küçük olamaz | Ekran 7'deki yazı |
| `minRating` | 1–5 | "Geçerli bir puan seç." |
| `page`, `size` | `PageQuery` | 02'deki |

Cevaplar:

```json
// PitchCardResponse
{"id": 4, "businessName": "Merkez Halı Saha", "name": "A Sahası", "districtName": "Kadıköy", "coverPhotoId": 31, "averageRating": 4.7, "reviewCount": 38, "lowestPrice": 900, "highestPrice": 1800, "slotPrice": 1500, "visible": true}
// PitchPageResponse
{"id": 4, "businessName": "Merkez Halı Saha", "name": "A Sahası", "description": null, "covered": true, "playersPerSide": 7, "hasShower": true, "hasParking": false, "address": "Örnek Mah. 1. Sok. No: 1", "districtName": "Kadıköy", "provinceName": "İstanbul", "prices": {"weekdayDay": 900, "weekdayEvening": 1500, "weekendDay": 1200, "weekendEvening": 1800, "eveningStartHour": 18}, "photoIds": [31, 28], "averageRating": 4.7, "reviewCount": 38, "favorite": false, "latestReviews": []}
// DaySlotsResponse: "date" gönderilmezse bugün
{"date": "2026-12-26", "today": "2026-12-26", "closed": false, "slots": [{"startsAt": "2026-12-26T17:00:00Z", "price": 1800, "available": true}]}
// ReviewResponse
{"id": 12, "authorName": "Örnek Oyuncu", "createdAt": "2026-12-20T09:00:00Z", "rating": 5, "comment": "Zemin çok iyi.", "replies": [
  {"id": 7, "authorName": "Merkez Halı Saha", "businessReply": true, "createdAt": "2026-12-21T08:00:00Z", "text": "Teşekkür ederiz."}]}
// PitchReviewsResponse: "reviews" bir PageResponse<ReviewResponse>
{"businessName": "Merkez Halı Saha", "pitchName": "A Sahası", "averageRating": 4.7, "reviewCount": 38, "reviews": {"items": [], "page": 0, "size": 20, "totalItems": 38, "hasNext": true}}
```

- **Kart:** `slotPrice` yalnız `date` ve `hour` verilince doludur. `visible` aramada her zaman `true`'dur; görünmeyen favoride `false`, üç fiyat null'dur.
- **Saha sayfası:** `favorite` yalnız oturumu açık oyuncuda `true` olabilir. `latestReviews` en yeni 2 yorumdur. İşletmenin telefonu döndürülmez.
- **Saatler:** Başlamış saatler listede yoktur. `closed`, sahanın o gün hiç açık saati olmadığını bildirir; `closed` `false` ve liste boşsa bugünün saatleri bitmiştir. `available` `false` ise saat doludur; nedeni ve kimin aldığı döndürülmez.
- **Yorumlar:** Yeniden eskiye; cevaplar eskiden yeniye. İşletme cevabında `authorName` işletmenin adıdır. Kaldırılan yorum, onun cevapları ve kaldırılan cevap dönmez.

### Sahanın görünmesi

Koşul docs/04'ün 5.1 bölümündedir. `IPitchVisibilityService`:

| Metot | Davranış |
|---|---|
| `isVisible(pitch)` | İşletmesi ve sahibi okunmuş sahada koşulu denetler |
| `requireVisible(pitchId)` | Sahayı işletmesi, sahibi, ilçesi ve iliyle okur; saha yoksa veya görünmüyorsa `NOT_FOUND` |

Çalışma saati girilmemiş saha görünür, bütün günleri kapalıdır.

### Arama

`PitchRepository.search` tek `nativeQuery`'dir; sahanın kimliğini FR-22'deki sırayla döndürür. Görünme koşulu, ad, il, ilçe ve puan bu sorgudadır. Ortalama, `round(avg(rating), 1)` ile yuvarlandıktan sonra sıralanır ve filtrelenir.

| İstek | Nasıl çalışır |
|---|---|
| Tarih ve saat yok | Fiyat filtresi de sorgudadır: dört fiyatın en küçüğü (`least`). Sayfayı veritabanı böler |
| Tarih ve saat var | Sorgu o saati kapalı veya dolu olan sahaları ayıklar ve kalanların hepsini sırayla verir (`Pageable.unpaged()`). Service `PitchHours.slotAt` ile açık olanları, `SlotPrices` ile fiyatı uyanları seçer ve sayfayı böler |

- Çalışma saati ve saatin fiyatı SQL'de yeniden yazılmaz; 11'deki sınıflar kullanılır. İl zorunlu olduğu için okunan saha sayısı bir ilin sahalarıyla sınırlıdır.
- Kartlar, sayfadaki sahalar için kapak ve puanı birer sorguyla okur.

### Sorgular

- `PitchRepository`: `search`; verilen kimliklerin sahaları işletme, sahip, ilçe ve ille birlikte
- `ReviewRepository`: sahanın kaldırılmamış yorumları, rezervasyon ve oyuncusuyla, sayfalı (`createdAt`, sonra `id`; yeniden eskiye)
- `ReviewReplyRepository`: verilen yorumların kaldırılmamış cevapları, yazanıyla (`createdAt`, sonra `id`; eskiden yeniye)
- `FavoriteRepository`: oyuncunun favori saha kimlikleri, sayfalı (`createdAt`, sonra `id`; yeniden eskiye); saha favori mi; silme; `insert … on conflict (user_id, pitch_id) do nothing` ile ekleme

## 6. Adımlar

1. `AccessRules`'a adresleri ekle; DTO'ları, sorguları ve `IPitchVisibilityService`'i yaz.
   - Kontrol: `backend/` içinde `./mvnw -DskipTests package` → `BUILD SUCCESS`
2. `PitchCards`'ı ve aramayı yaz; önce tarihsiz, sonra saatli arama.
   - Kontrol: `./mvnw test -Dtest=PitchSearchTest` → geçer
3. `IReviewService`'i, saha sayfasını ve günün saatlerini yaz.
   - Kontrol: `./mvnw test -Dtest=PitchPageTest` → geçer
4. Favorileri yaz.
   - Kontrol: `./mvnw test` → bütün testler geçer

## 7. Uç durumlar

- **`nativeQuery`'de boş parametre:** `:provinceId is null` yazılırsa PostgreSQL parametrenin türünü bulamaz. `cast(:provinceId as bigint) is null` yazılır; diğer isteğe bağlı parametrelerde de böyledir.
- **Aynı ortalama:** 4,74 ve 4,70 ortalamaların ikisi de 4,7'dir; yorum sayısı çok olan üstte durur.
- **Seçilen saat başladıysa veya 14. günden sonraysa:** Aramada hata verilmez, sonuç boştur.
- **Gece yarısından sonraki saat:** `date` saatin takvim günüdür; saha önceki çalışma gününden dolayı açıksa sonuçta çıkar ve o günün akşam fiyatını alır.
- **Süresi dolmuş `HELD`:** Saat boştur; kayıt henüz `EXPIRED` yapılmamış olabilir.
- **Oyuncunun kendi ayırdığı saat:** O da dolu görünür.
- **Listedeki saha bu sırada görünmez olursa:** Saha sayfası ve favoriye ekleme 404 alır. Ekrandaki karşılığını 21 yazar.
- **İlçe seçilen ilde değilse:** Sonuç boştur.
- **Favoriye iki kez ekleme, olmayanı çıkarma:** 204; yeniden ekleme favorinin sırasını değiştirmez. Görünmeyen saha da favorilerden çıkarılır.
- **Yazanın adı:** O anki adıdır; kişi adını değiştirirse eski yorumunda da yenisi görünür.
- **Son sayfadan sonrası:** 200, boş liste ve doğru `totalItems`.
- **Geçersiz oturum anahtarı:** Girişsiz açık adreste de 401 alır (docs/06).

## 8. Sınırlar

- Uzaklığa göre arama, konum ve harita eklenmez; "Yol tarifi" adresle açılır (FR-23).
- Sıralama seçeneği eklenmez; sıra FR-22'dekidir.
- Dolu saatte rezervasyonun türü, müşterinin adı veya kapatan kişi döndürülmez.
- Yorum yazanın e-postası, telefonu ve kullanıcı kimliği döndürülmez.
- Ortalama puan, yorum sayısı ve görünürlük tabloda saklanmaz.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `./mvnw test` → önceki testler dahil hepsi geçer; `AccessRulesTest` 7 yeni adresi de denetler (FR-09, 10)
- [ ] `PitchSearchTest` (FR-22):
  - Sıra: yuvarlanmış ortalama, yorum sayısı, işletme adı, saha adı, eklenme; puansızlar sonda. Kaldırılmış yorum sayılmaz
  - "IRMAK" ve "ırmak" "Irmak Saha"yı bulur, "irmak" bulmaz; `%` ve `_` düz karakterdir; yalnız boşluk yazılırsa arama yapılmaz; ad hem işletmede hem sahada aranır
  - İl, ilçe, puan ve fiyat filtreleri; ortalaması 3,95 olan saha "4 ve üstü"nde çıkar, puansız saha çıkmaz
  - İki sayfa birlikte bütün sonuçları tekrarsız verir; saatli aramada da böyledir
  - 15 günün 24 saatinde saatli arama, sahaların `…/slots` cevabındaki boş saatlerle ve fiyatlarla aynıdır. Veride gece yarısını geçen, 24 saat açık ve kapalı saha; rezervasyon, süren ve süresi dolmuş ayırma, kapatılmış saat bulunur (FR-18)
  - Saatli aramada fiyat filtresi o saatin fiyatına bakar
  - Kurala uymayan arama 400 `VALIDATION_FAILED`, okunamayan tarih 400 `INVALID_REQUEST` alır
  - Sorgu sayısı 2 ve 7 sahada aynıdır; saatli aramada da böyledir. Her saha başka işletmenindir
- [ ] `PitchSearchQueryTest` (FR-22): Tablodaki her kural kendi mesajını verir; sınır değerler kabul edilir
- [ ] `PitchPageTest`:
  - Fotoğrafsız, yorumsuz sahanın sayfası 200 döner; cevapta işletmenin telefonu yoktur (FR-09)
  - Süren ayırma, rezervasyon ve kapatılmış saat dolu, süresi dolmuş ayırma boştur; bugünün başlamış saatleri yoktur
  - Bugün ve 14. gün 200, dün ve 15. gün 422 alır (FR-26)
  - Yorumlar ve cevaplar doğru sırada gelir; kaldırılmış yorum, onun cevabı ve kaldırılmış cevap gelmez, `totalItems`'a da girmez; işletme cevabında işletmenin adı yazar (FR-46, 63)
- [ ] `PitchVisibilityTest` (FR-15, 17, 70):
  - Yayında olmayan, bir fiyatı veya akşam başlangıcı eksik, işletmesi onaysız ve sahibi askıda olan saha aramada (saatli arama dahil) çıkmaz; sayfası, saatleri ve yorumları 404 alır. Engel kalkınca saha geri gelir
  - Görünmeyen sahanın yorumlarını kendi sahibi ve çalışanı görür, başka işletmenin sahibi 403 alır
  - Sahibi askıdaki çalışan yorumlarda 403 `OWNER_SUSPENDED` alır
- [ ] `FavoriteTest` (FR-24):
  - Son eklenen üsttedir; görünmeyen saha `visible: false` ile listede kalır ve çıkarılabilir
  - Aynı anda gelen 8 ekleme isteğinin hepsi 204 alır, tek kayıt oluşur
  - Sahip, çalışan ve yönetici 403, girişsiz istek 401 alır

## 10. Çıktılar

- Girişsiz kişiye de açık saha arama, saha sayfası, boş ve dolu saatler, yorumlar
- Oyuncunun favorileri
- Saat ayırmanın kullanacağı saha görünürlüğü kontrolü
