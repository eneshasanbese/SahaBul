# [10] Saha API'si

## 1. Amaç ve kapsam

- **Hedef:** Sahip saha ekler, fiyat girer, sahayı yayına alır ve yayından kaldırır. Sahip ve çalışan saha bilgilerini ve fotoğraflarını yönetir. Her sahanın durumu, ortalama puanı ve yorum sayısı hesaplanır. Yönetici işletmenin sahalarını görür.
- **Karşılanan gereksinimler:** FR-15, FR-17, FR-19, FR-21, FR-46, FR-70
- **Kapsam dışı:**
  - Çalışma saatlerini girme ve saat değişikliğinin çakışması → 11
  - Takvim, saat kapatma ve telefon rezervasyonu → 12
  - İşletmeler ekranı → 13, Sahalar ve Saha düzenle ekranları → 14 ve 15
  - Oyuncunun gördüğü arama, saha sayfası ve yorum listesi → 17
  - Fiyatın rezervasyona yazılması → 18

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `01-database-schema.md`, `02-backend-foundation.md`, `03-deployment.md`, `06-account-api.md`, `08-notification-api.md`, `09-business-api.md`
- **Diğer modüllerden kullandıkları:**
  - 01 → `Pitch`, `PitchPhoto`, `PitchWorkingHour`, `Booking`, `Review`, `Employee` ve repository'leri; `pitch_photos` tablosunun ertelenebilen benzersiz kısıtı
  - 02 → `AccessRules`, `CurrentUser`, `ErrorCode` ve hata sınıfları, `FILE_TOO_LARGE`, `Clock`, `TestUsers`
  - 09 → `IBusinessService.approvedBusinessId(ownerId)`, `IBusinessAdminService.detail`
- **Diğer modüllere verdikleri:**
  - 11, 12, 18 → `IPitchScheduleService`: saha kilidi, süresi dolan ayırmaların kapatılması, gelecekteki kayıtlar
  - 11, 12 ve sonrası → `IBusinessAccessService`: kişinin işletmesi ve sahanın o işletmeye ait olması
  - 13 → yöneticinin işletme ayrıntısındaki `pitches`
  - 14 ve 15 → 5. bölümdeki API
  - 17 → fotoğraf adresleri, `ReviewRepository.ratings`

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/02](../02-functional-requirements.md) | FR-15, FR-17, FR-19, FR-21, FR-46, FR-70 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Backend), 5. API ve hata kuralları, 7. Takvim ve süreler, 9. Fotoğraflar, 13. Test |
| [docs/04](../04-database-design.md) | 4.6 `employees`, 5.1 `pitches`, 5.2 `pitch_photos`, 5.3 `pitch_working_hours`, 6.1 `bookings`, 7.1 `reviews` |
| [docs/05](../05-ui-ux-guidelines.md) | Çakışma penceresi, Ekran 18: Sahalar, Ekran 19: Saha düzenle, Ekran 22: İşletmeler |
| [docs/06](../06-authentication-authorization.md) | 3. İşletme ve saha tablosu, 4–6. bölümler |

## 4. Dosyalar

| Yol | Durum | İçerik |
|---|---|---|
| `backend/pom.xml` | değişecek | Thumbnailator |

Diğer yollar `backend/src/main/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `auth/AccessRules.java` | değişecek | 5. bölümdeki 12 adres |
| `exception/ErrorCode.java` | değişecek | 5. bölümdeki 4 kod |
| `exception/GlobalExceptionHandler.java` | değişecek | Fotoğraf formu olarak okunamayan istek (`MultipartException`) 400 `INVALID_REQUEST` alır |
| `util/PhotoEncoder.java` | yeni | Fotoğrafı doğrular, iki kopyasını üretir |
| `util/Texts.java` | değişecek | `stripToNull`: boşlukları atar, geriye bir şey kalmazsa null döndürür |
| `validation/Price.java` | yeni | Fiyat kuralı |
| `repository/`: `PitchRepository`, `PitchPhotoRepository`, `PitchWorkingHourRepository`, `BookingRepository`, `ReviewRepository`, `EmployeeRepository` | değişecek | 5. bölümdeki sorgular |
| `dto/pitch/` | yeni | İstek ve cevap `record`'ları, `PitchStatus` |
| `dto/business/BusinessDetailResponse.java` | değişecek | `pitches` alanı |
| `service/interfaces/` ve `service/impl/`: `IBusinessAccessService` + `BusinessAccessServiceImpl` | yeni | İşletme ve saha yetkisi |
| `…/IPitchScheduleService` + `PitchScheduleServiceImpl` | yeni | Saha kilidi ve gelecekteki kayıtlar |
| `…/IPitchService` + `PitchServiceImpl` | yeni | Liste, ayrıntı, bilgiler, fiyatlar, yayın |
| `…/IPitchPhotoService` + `PitchPhotoServiceImpl` | yeni | Fotoğraf ekleme, silme, kapak, okuma |
| `…/BusinessAdminServiceImpl` | değişecek | Ayrıntıya sahaları ekler |
| `controller/interfaces/` ve `controller/impl/`: `IPitchController` + `PitchControllerImpl` | yeni | `/api/business/pitches...` |
| `…/IPhotoController` + `PhotoControllerImpl` | yeni | `/api/photos...` |

Testler `backend/src/test/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `support/TestBusinesses.java` | yeni | İşletme, çalışanı, sahası ve sahanın rezervasyonları; sonraki modüller de kullanır |
| `support/TestPhotos.java` | yeni | JPEG ve PNG fotoğraf |
| `pitch/PhotoEncoderTest.java` | yeni | Fotoğraf doğrulama ve kopyalar |
| `validation/PriceTest.java` | yeni | Fiyat kuralı |
| `util/TextsTest.java` | değişecek | `stripToNull` |
| `pitch/PitchTest.java` | yeni | Bilgi, fiyat, durum, puan, yayın, çakışma |
| `pitch/PitchPhotoTest.java` | yeni | Ekleme, sıra, kapak, silme, dosya boyutu |
| `pitch/PitchAccessTest.java` | yeni | Rol, işletme ve askı |
| `business/BusinessAdminTest.java` | değişecek | Ayrıntıdaki `pitches` |

## 5. Teknik sözleşme

- **Paketler:** `net.coobird:thumbnailator:0.4.21`
- **Ortam değişkenleri:** Yok.
- **Migration:** Yok.

### API

| Metot ve adres | Roller | Başarılı cevap | Hata kodları |
|---|---|---|---|
| `GET /api/business/pitches` | sahip, çalışan | 200, `PitchSummaryResponse` listesi | — |
| `POST /api/business/pitches` | sahip | 201 `PitchDetailResponse` | 400 `VALIDATION_FAILED` |
| `GET /api/business/pitches/{id}` | sahip, çalışan | 200 `PitchDetailResponse` | 404 `NOT_FOUND` |
| `PUT /api/business/pitches/{id}` | sahip, çalışan | 200 `PitchDetailResponse` | 400 `VALIDATION_FAILED`; 404 `NOT_FOUND` |
| `PUT /api/business/pitches/{id}/prices` | sahip | 200 `PitchDetailResponse` | 400 `VALIDATION_FAILED`; 404 `NOT_FOUND` |
| `POST /api/business/pitches/{id}/publish` | sahip | 200 `PitchDetailResponse` | 404 `NOT_FOUND` |
| `POST /api/business/pitches/{id}/unpublish` | sahip | 200 `PitchDetailResponse` | 404 `NOT_FOUND`; 409 `PITCH_HAS_BOOKINGS` |
| `POST /api/business/pitches/{id}/photos` | sahip, çalışan | 201, fotoğraf kimlikleri | 400 `INVALID_REQUEST`; 404 `NOT_FOUND`; 413 `FILE_TOO_LARGE`; 422 `INVALID_PHOTO`, `PHOTO_LIMIT_REACHED` |
| `DELETE /api/business/pitches/{id}/photos/{photoId}` | sahip, çalışan | 200, fotoğraf kimlikleri | 404 `NOT_FOUND` |
| `POST /api/business/pitches/{id}/photos/{photoId}/cover` | sahip, çalışan | 200, fotoğraf kimlikleri | 404 `NOT_FOUND` |
| `GET /api/photos/{id}` | girişsiz ve bütün roller | 200 `image/jpeg` | 404 `NOT_FOUND` |
| `GET /api/photos/{id}/thumbnail` | girişsiz ve bütün roller | 200 `image/jpeg` | 404 `NOT_FOUND` |

`/api/business/pitches` ile başlayan adresler ayrıca şu 403 cevaplarını verir:

| Kod | Durum |
|---|---|
| `BUSINESS_NOT_APPROVED` | Sahibin onaylı işletmesi yok |
| `OWNER_SUSPENDED` | Çalışanın işletmesinin sahibi askıda |
| `ACCESS_DENIED` | Saha başka işletmenin |

İstekler:

```json
// POST /api/business/pitches ve PUT /api/business/pitches/{id}: bütün anahtarlar gönderilir
{"name": "A Sahası", "description": null, "covered": true, "playersPerSide": 7, "hasShower": true, "hasParking": false}
// PUT /api/business/pitches/{id}/prices
{"weekdayDay": 900, "weekdayEvening": 1500, "weekendDay": 1200, "weekendEvening": 1800, "eveningStartHour": 18}
```

Fotoğraf `multipart/form-data` ile, `file` adlı tek parça olarak gönderilir. `publish`, `unpublish` ve `cover` gövdesizdir.

Cevaplar:

```json
// PitchSummaryResponse: sayfasız, ekleniş sırasıyla ("id")
[{"id": 4, "name": "A Sahası", "covered": true, "playersPerSide": 7, "status": "PUBLISHED", "coverPhotoId": 31, "averageRating": 4.7, "reviewCount": 38}]
// PitchDetailResponse: fiyatlardan biri veya akşamın başlangıcı eksikse "prices" null
{"id": 4, "name": "A Sahası", "description": null, "covered": true, "playersPerSide": 7, "hasShower": true, "hasParking": false, "status": "PRICES_MISSING", "hoursMissing": false, "pricesMissing": true, "prices": null, "photoIds": [31, 28], "averageRating": null, "reviewCount": 0}
// Fotoğraf ekleme, silme ve kapak: yeni sırayla bütün kimlikler, ilki kapak
[31, 28, 35]
// PITCH_HAS_BOOKINGS: hata cevabına "conflicts" eklenir, saat sırasıyla
{"code": "PITCH_HAS_BOOKINGS", "conflicts": [
  {"bookingId": 90, "status": "HELD", "source": "APP", "startsAt": "2026-12-28T17:00:00Z", "customerName": null, "price": 1500, "holdExpiresAt": "2026-12-26T15:07:00Z"},
  {"bookingId": 84, "status": "CONFIRMED", "source": "PHONE", "startsAt": "2026-12-28T18:00:00Z", "customerName": "Örnek Müşteri", "price": 1500, "holdExpiresAt": null}]}
// GET /api/admin/businesses/{id} cevabına eklenen alan, ekleniş sırasıyla
"pitches": [{"id": 4, "name": "A Sahası", "status": "PUBLISHED"}]
```

- Fotoğrafı olmayan sahada `coverPhotoId` null, `photoIds` boş listedir. Yorumu olmayan sahada `averageRating` null, `reviewCount` 0'dır.
- `customerName`, uygulama rezervasyonunda oyuncunun, telefon rezervasyonunda müşterinin adıdır; `HELD` kayıtta null'dır. `holdExpiresAt` yalnız `HELD` kayıtta doludur.
- Fotoğraf cevabında `Cache-Control: public, max-age=31536000, immutable` bulunur.

### Saha durumu

`PitchStatus` veritabanında tutulmaz, her okumada hesaplanır. Koşullar ve öncelik sırası docs/05 Ekran 18'deki tablodur:

| Değer | Etiket |
|---|---|
| `UNPUBLISHED` | Yayında değil |
| `HOURS_MISSING` | Çalışma saati eksik: sahanın `pitch_working_hours` satırı hiç yok |
| `PRICES_MISSING` | Fiyat eksik |
| `PUBLISHED` | Yayında |

`hoursMissing` ve `pricesMissing`, `status`'tan bağımsız olarak iki eksiği ayrı ayrı bildirir.

### Hata kodları

| Kod | HTTP | `detail` |
|---|---|---|
| `OWNER_SUSPENDED` | 403 | İşletme sahibinin hesabı askıda. |
| `PITCH_HAS_BOOKINGS` | 409 | Sahada gelecek rezervasyon var. |
| `PHOTO_LIMIT_REACHED` | 422 | Bir sahaya en çok 5 fotoğraf eklenir. |
| `INVALID_PHOTO` | 422 | Fotoğraf okunamadı. |

### Doğrulama

| Alan | Kural | Mesaj |
|---|---|---|
| `name` | Boş olamaz, en çok 100 karakter | Ekran 19'daki yazılar |
| `description` | En çok 1000 karakter; boşsa null saklanır | "Açıklama en çok 1000 karakter olabilir." |
| `covered` | Boş olamaz | "Saha türünü seç." |
| `playersPerSide` | 5–11 | Ekran 19'daki yazı |
| Dört fiyat | `@Price`: boş olamaz, 0'dan büyük, en çok 8 hane ve 2 kuruş hanesi | Boşsa "Fiyatı yaz.", diğerleri Ekran 19'daki yazılar |
| `eveningStartHour` | 0–23 | Ekran 19'daki yazı |

Bir fiyatta birden çok hata varsa tabloda önce gelenin yazısı döner; -1,234 için "Fiyat 0'dan büyük olmalı." yazar.

`name` ve `description`'ın başındaki ve sonundaki boşluklar doğrulamadan önce atılır.

### Yetki ve takvim

| Metot | Davranış |
|---|---|
| `IBusinessAccessService.businessId(user)` | Sahipte onaylı işletmesi; çalışanda `ended_at`'i boş olan işinin işletmesi. Sahip askıdaysa `OWNER_SUSPENDED` |
| `IBusinessAccessService.requirePitch(user, pitchId)` | Saha yoksa `NOT_FOUND`, başka işletmeninse `ACCESS_DENIED` |
| `IPitchScheduleService.lock(pitchId)` | Saha satırını `PESSIMISTIC_WRITE` ile kilitler, süresi dolmuş `HELD` kayıtlarını `EXPIRED` yapar |
| `IPitchScheduleService.upcoming(pitchId)` | Başlamamış `HELD` ve `CONFIRMED` kayıtlar, saat sırasıyla |

`IPitchScheduleService` açık bir transaction ister (`Propagation.MANDATORY`); kilit böylece işin sonuna kadar kalır.

### Fotoğraf

`PhotoEncoder.encode(byte[])` docs/03'ün 9. bölümündeki kuralı uygular:

1. Türü ve ölçüyü, resmi açmadan dosyanın başından okur. JPEG değilse veya uzun kenarı 1280'i geçiyorsa hata verir.
2. Resmi açar; bozuk veya yarım dosyada hata verir. Java yarım JPEG'i hata vermeden açıp eksik yeri gri bırakır, yalnız uyarı verir. Bu yüzden okurken gelen her uyarı (`IIOReadWarningListener`) hata sayılır.
3. EXIF'teki yöne göre çevirir.
4. Aynı ölçüde bir kopya ve uzun kenarı en çok 400 olan bir kopya yazar; ikisi de JPEG, kalite 0,85.

### Sorgular

- `PitchRepository`: işletmenin sahaları `id` sırasıyla; sahanın işletme kimliği; `PESSIMISTIC_WRITE` kilidiyle bir saha
- `PitchWorkingHourRepository`: verilen sahalardan saati girilmiş olanların kimlikleri
- `PitchPhotoRepository`: sahanın fotoğraf kimlikleri sırayla; verilen sahaların kapakları; tek fotoğrafın yalnız `image` veya yalnız `thumbnail` alanı; sırayı kaydıran iki `update`. `image` ve `thumbnail` başka hiçbir sorguda okunmaz. Yoksa her listede bütün fotoğraflar belleğe yüklenir.
- `BookingRepository`: süresi dolan ayırmaları kapatan `update`; oyuncusuyla birlikte gelecekteki kayıtlar
- `ReviewRepository.ratings(pitchIds)`: kaldırılmamış yorumların ortalaması ve sayısı. Yuvarlamayı PostgreSQL yapar (`round(avg(rating), 1)`, `nativeQuery`).
- `EmployeeRepository`: kişinin süren işinin işletmesi ve sahibin askıda olup olmadığı

## 6. Adımlar

1. Thumbnailator'ı ekle, `PhotoEncoder`'ı yaz.
   - Kontrol: `backend/` içinde `./mvnw test -Dtest=PhotoEncoderTest` → geçer
2. `ErrorCode`'a kodları, `AccessRules`'a adresleri ekle; `@Price`'ı, DTO'ları, `IBusinessAccessService`'i ve `IPitchScheduleService`'i yaz.
   - Kontrol: `./mvnw -DskipTests package` → `BUILD SUCCESS`
3. `IPitchService`'i ve adreslerini yaz:
   1. Bilgi, fiyat ve yayına alma sahayı kilitleyerek okur.
   2. Yayından kaldırma `lock` ve `upcoming` ile çalışır; kayıt varsa `PITCH_HAS_BOOKINGS` hatasına `conflicts` ekler.
   3. Liste; saat, kapak ve puanı bütün sahalar için birer sorguyla okur.
   - Kontrol: `./mvnw test -Dtest=PitchTest` → geçer
4. `IPitchPhotoService`'i ve adreslerini yaz:
   1. Eklemede önce yetkiyi kontrol et, sonra fotoğrafı transaction dışında işle. Ardından transaction açıp sahayı kilitle, sayıyı kontrol et ve kaydet.
   2. Silme ve kapak yapma sahayı kilitler; sıra tek `update` ile kayar.
   - Kontrol: `./mvnw test -Dtest=PitchPhotoTest` → geçer
5. Yöneticinin işletme ayrıntısına `pitches` alanını ekle.
   - Kontrol: `./mvnw test` → bütün testler geçer

## 7. Uç durumlar

- **Aynı anda bilgi ve fiyat kaydı:** Saha kilitlenerek okunduğu için ikisi de kaydolur; biri diğerini eski değerle ezmez.
- **Aynı anda fotoğraf ekleme:** Fazla gelenler `PHOTO_LIMIT_REACHED` alır, sahada 5'ten çok fotoğraf olmaz.
- **Kapak fotoğrafının silinmesi:** Sıradaki ilk fotoğraf kapak olur.
- **Kapak olan fotoğrafı yeniden kapak yapma, yayındaki sahayı yeniden yayına alma, yayında olmayanı yayından kaldırma:** 200 döner, bir şey değişmez.
- **Eksiği olan sahayı yayına alma:** Kabul edilir; durum "Çalışma saati eksik" veya "Fiyat eksik" olur.
- **Başlamış maç ve süresi dolmuş ayırma:** Yayından kaldırmayı engellemez. Süresi dolan ayırma aynı işlemde `EXPIRED` olur; işlem çakışma yüzünden geri alınırsa bu da geri alınır.
- **Aynı anda iki fotoğraf silme:** Fotoğrafın sırası saha kilitlendikten sonra okunur; sırada boşluk kalmaz.
- **Fotoğraf adresine form yerine JSON gönderilmesi:** 400 `INVALID_REQUEST`.
- **`photoId` başka sahanınsa:** 404 `NOT_FOUND`.
- **Yayında olmayan sahanın fotoğrafı:** Adresini bilen açabilir; docs/06 fotoğrafları girişsiz açık tutar.
- **`hasShower` veya `hasParking` gönderilmezse:** Jackson, `boolean` alanı eksik bulur ve istek 400 `INVALID_REQUEST` alır.
- **İstek 2 MB'ı geçerse:** Sunucu gövdeyi sonuna kadar okumadan bağlantıyı kapatabilir ve uygulama 413 yerine bağlantı hatası görür. 14, fotoğrafı göndermeden önce küçülttüğü için bu sınıra gelmez.
- **Render'da işleme süresi:** 0,1 işlemciyle bir fotoğraf yaklaşık 3 saniye sürer; backend açıldıktan sonraki ilk fotoğraf 20 saniyeyi geçebilir. Bu yüzden işleme sırasında transaction ve saha kilidi açık tutulmaz.

## 8. Sınırlar

- Saha silme eklenmez.
- Fotoğraf sürükleyerek sıralama eklenmez; yalnız kapak seçilir.
- Fiyat değişikliği `bookings` tablosuna dokunmaz ve eski fiyatlar saklanmaz (FR-19).
- Durum veya ortalama puan tabloda saklanmaz.
- Çalışana fiyat ve yayın adresi açılmaz; çalışan fiyatı ayrıntıda görür.
- Sahalar listesi `image` ve `thumbnail` verisini okumaz; yalnız kimlik döndürür.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `./mvnw test` → önceki testler dahil hepsi geçer; `AccessRulesTest` 12 yeni adresi de denetler (FR-10)
- [ ] `PhotoEncoderTest` (FR-15):
  - 1280x960 fotoğrafın küçük kopyası 400x300 olur; 200x100 fotoğraf büyütülmez
  - EXIF yönü 6 olan 1280x960 fotoğraf 960x1280 saklanır; çıktıda EXIF ve konum bilgisi yoktur
  - PNG, metin, boş dosya, yarım JPEG ve 1281 piksel genişlik reddedilir
- [ ] `PriceTest` → 0, eksi, 3 kuruş haneli ve 9 haneli fiyat kendi yazısıyla reddedilir (FR-17)
- [ ] `PitchTest`:
  - Yeni saha `UNPUBLISHED` başlar; yayına alınınca sırayla `HOURS_MISSING`, `PRICES_MISSING` ve `PUBLISHED` olur (FR-15, 17)
  - Ad ve açıklamanın boşlukları atılır; hatalı istek bütün alanların hatasını birlikte döndürür ve hiçbir şey kaydedilmez
  - 0, eksi, 3 kuruş haneli ve 9 haneli fiyat 400 alır; fiyat değişince var olan rezervasyonun `price` değeri aynı kalır (FR-17, 19)
  - Ortalaması 4,65 olan saha `4.7` döndürür; kaldırılmış yorum ortalamaya ve sayıya girmez (FR-46)
  - Listenin sorgu sayısı 2 ve 7 sahada aynıdır
  - Gelecek rezervasyonu ve süren ayırması olan sahayı kaldırma 409 alır; `conflicts` ikisini saat sırasıyla verir, saha yayında kalır. Yalnız başlamış maç ve süresi dolmuş ayırma varsa saha yayından kalkar (FR-21)
  - Yayındaki sahayı yeniden yayına almak ve yayında olmayanı yeniden kaldırmak 200 döner, durum değişmez
  - Aynı anda gelen bilgi ve fiyat kayıtlarının ikisi de saklanır; yayından kaldırma, o sırada yapılan rezervasyonu görür ve 409 alır
- [ ] `PitchPhotoTest` (FR-15):
  - 5 fotoğraf eklenir, 6. 422 alır; aynı anda gelen 8 eklemenin 5'i 201 alır
  - 4. fotoğraf kapak yapılınca başa geçer, diğerlerinin sırası korunur; silinince sıralar yine 1'den başlayarak kesintisizdir; aynı anda gelen iki silmede de öyledir
  - Başka sahanın fotoğrafını silme ve kapak yapma isteği 404 alır, fotoğraflar değişmez
  - Saha başka bir işlemde kilitliyken gönderilen bozuk dosya, kilidi beklemeden 422 alır
  - Liste ve ayrıntı hiçbir `PitchPhoto` kaydını bütün olarak okumaz
  - İki fotoğraf adresi girişsiz JPEG ve 5. bölümdeki `Cache-Control` değerini döndürür
  - `RANDOM_PORT` ile açılan gerçek sunucuda 900 KB'lık fotoğraf kabul edilir, 1100 KB'lık 413 `FILE_TOO_LARGE` alır; MockMvc bu sınırı uygulamaz
- [ ] `PitchAccessTest`:
  - Çalışan listeyi görür, bilgi ve fotoğraf değiştirir; saha ekleme, fiyat, yayına alma ve kaldırma istekleri 403 alır (FR-10, 15)
  - Başka işletmenin sahasında sahip ve çalışan 403, olmayan sahada 404 alır
  - Onaysız sahip `BUSINESS_NOT_APPROVED`, sahibi askıdaki çalışan `OWNER_SUSPENDED` alır (FR-70)
  - Oyuncu ve yönetici 403, girişsiz istek 401 alır (FR-10)
- [ ] `GET /api/admin/businesses/{id}` → işletmenin sahaları ve durumları gelir; sahası yoksa `pitches` boş listedir

## 10. Çıktılar

- Saha ekleme, bilgi ve fiyat değiştirme, yayına alma ve yayından kaldırma
- Fotoğraf ekleme, silme, kapak seçme ve gösterme
- Saha durumu, ortalama puan ve yorum sayısı
- Takvimi değiştiren modüllerin kullanacağı saha kilidi ve işletme yetkisi kontrolü
