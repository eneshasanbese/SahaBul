# [09] İşletme API'si

## 1. Amaç ve kapsam

- **Hedef:** Sahip işletme başvurusunu gönderir, reddedilirse düzeltip yeniden gönderir, onaydan sonra işletme bilgilerini değiştirir. Yönetici başvuruları görür, onaylar veya reddeder, onaylı işletmeleri arar. İl ve ilçe listesi herkese açıktır.
- **Karşılanan gereksinimler:** FR-11, FR-12, FR-68, FR-75
- **Kapsam dışı:**
  - İşletmem ve İşletmeler ekranları, bekleyen başvuru rozeti → 13
  - Yöneticinin gördüğü işletme ayrıntısındaki sahalar ve durumları → 10
  - Çalışan daveti → 30, hesabın askıya alınması → 32
  - Bekleyen şikâyet sayısı → 33

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `01-database-schema.md`, `02-backend-foundation.md`, `03-deployment.md`, `06-account-api.md`, `08-notification-api.md`
- **Diğer modüllerden kullandıkları:**
  - 01 → `Province`, `District`, `Business`, `Pitch`, `User` ve repository'leri; `TurkishText.searchKey`; `uk_businesses_owner_id`, `uk_businesses_tax_number` indeksleri
  - 02 → `AccessRules`, `CurrentUser`, `ErrorCode` ve hata sınıfları, `PageQuery`, `PageResponse`, `Clock`, `TestUsers`
  - 06 → `AccountResponse.businessApproved`
  - 08 → `NotificationEvent`
- **Diğer modüllere verdikleri:**
  - 13 → 5. bölümdeki API
  - 20 ve 28 → `GET /api/provinces`
  - 10 → `IBusinessAdminService.detail`, sahalar bu cevaba eklenir
  - 10 ve sonrası → `IBusinessService.approvedBusinessId(ownerId)`, istekteki yazının boşluğunu atan `Texts.strip`

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/02](../02-functional-requirements.md) | FR-11, FR-12, FR-68, FR-75; ad araması için FR-22; bildirim için FR-58 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Backend), 5. API ve hata kuralları, 10. Bildirim, 13. Test |
| [docs/04](../04-database-design.md) | 4.1 `provinces`, 4.2 `districts`, 4.3 `businesses` |
| [docs/05](../05-ui-ux-guidelines.md) | Ekran 6'nın bildirim metinleri, Ekran 16: İşletmem, Ekran 22: İşletmeler |
| [docs/06](../06-authentication-authorization.md) | 3. İşletme ve saha tablosu, 4–6. bölümler |

## 4. Dosyalar

Yollar `backend/src/main/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `auth/AccessRules.java` | değişecek | 5. bölümdeki 9 adres |
| `exception/ErrorCode.java` | değişecek | 5. bölümdeki 4 kod |
| `validation/ValidBusinessPhone.java` | yeni | İşletme telefonu |
| `util/Texts.java` | yeni | `strip(String)`: baştaki ve sondaki boşluğu atar, `null` için `null` döner |
| `repository/DistrictRepository.java`, `BusinessRepository.java` | değişecek | 5. bölümdeki sorgular |
| `dto/business/` | yeni | İstek ve cevap `record`'ları |
| `service/event/ApplicationDecidedEvent.java` | yeni | Başvurunun sonuçlanması |
| `service/interfaces/` ve `service/impl/`: `IProvinceService` + `ProvinceServiceImpl` | yeni | İl ve ilçe listesi |
| `…/IBusinessService` + `BusinessServiceImpl` | yeni | Başvuru, işletme bilgileri, onay kontrolü |
| `…/IBusinessAdminService` + `BusinessAdminServiceImpl` | yeni | Liste, sayı, ayrıntı, onay ve ret |
| `controller/interfaces/` ve `controller/impl/`: `IProvinceController` + `ProvinceControllerImpl` | yeni | `/api/provinces` |
| `…/IBusinessController` + `BusinessControllerImpl` | yeni | `/api/business...` |
| `…/IBusinessAdminController` + `BusinessAdminControllerImpl` | yeni | `/api/admin/businesses...` |

Testler `backend/src/test/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `business/ProvinceTest.java` | yeni | İl ve ilçe listesi |
| `business/ApplicationTest.java` | yeni | Başvuru, ret, yeniden gönderme, bilgi değiştirme |
| `business/BusinessAdminTest.java` | yeni | Liste, arama, karar, yetki |
| `validation/BusinessPhoneTest.java`, `util/TextsTest.java`, `service/event/ApplicationDecidedEventTest.java` | yeni | Spring açmayan unit testler: telefonun biçimi ve yazıları, boşluk atma, bildirimin metni ve alıcısı |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Ortam değişkenleri:** Yok.
- **Migration:** Yok.

### API

| Metot ve adres | Roller | Başarılı cevap | Hata kodları |
|---|---|---|---|
| `GET /api/provinces` | girişsiz ve bütün roller | 200, il listesi | — |
| `GET /api/business` | sahip | 200 `BusinessResponse`; başvuru hiç gönderilmediyse 204 | — |
| `PUT /api/business/application` | sahip | 200 `BusinessResponse` | 400 `VALIDATION_FAILED`; 404 `NOT_FOUND`; 409 `TAX_NUMBER_IN_USE`, `APPLICATION_NOT_EDITABLE` |
| `PUT /api/business` | sahip | 200 `BusinessResponse` | 400 `VALIDATION_FAILED`; 403 `BUSINESS_NOT_APPROVED`; 404 `NOT_FOUND` |
| `GET /api/admin/businesses?status=PENDING&search=&page=0&size=20` | yönetici | 200 `PageResponse<BusinessSummaryResponse>` | 400 `INVALID_REQUEST`, `VALIDATION_FAILED` |
| `GET /api/admin/businesses/pending-count` | yönetici | 200 `PendingCountResponse` | — |
| `GET /api/admin/businesses/{id}` | yönetici | 200 `BusinessDetailResponse` | 404 `NOT_FOUND` |
| `POST /api/admin/businesses/{id}/approve` | yönetici | 204 | 404 `NOT_FOUND`; 409 `APPLICATION_ALREADY_DECIDED` |
| `POST /api/admin/businesses/{id}/reject` | yönetici | 204 | 400 `VALIDATION_FAILED`; 404 `NOT_FOUND`; 409 `APPLICATION_ALREADY_DECIDED` |

İlk başvuru ve yeniden gönderme aynı adrestir. 404, istekteki `districtId` veya adresteki `id` bulunamayınca döner; ilk durumda `fieldErrors` `districtId` satırını taşır.

İstekler:

```json
// PUT /api/business/application
{"name": "Merkez Halı Saha", "phone": "+902160000000", "districtId": 444, "address": "Örnek Mah. 1. Sok. No: 1", "taxNumber": "1234567890"}
// PUT /api/business: vergi numarası yoktur, gönderilirse dikkate alınmaz
{"name": "Merkez Halı Saha", "phone": "+908500000000", "districtId": 444, "address": "Örnek Mah. 1. Sok. No: 1"}
// POST /api/admin/businesses/{id}/reject
{"reason": "Açık adres eksik."}
```

Cevaplar:

```json
// GET /api/provinces: sayfasız; iller ve ilçeler Türk alfabesi sırasıyla
[{"id": 1, "name": "Adana", "districts": [{"id": 1, "name": "Aladağ"}, {"id": 2, "name": "Ceyhan"}]}]
// BusinessResponse
{"status": "REJECTED", "name": "Merkez Halı Saha", "phone": "+902160000000", "provinceId": 34, "provinceName": "İstanbul", "districtId": 444, "districtName": "Kadıköy", "address": "Örnek Mah. 1. Sok. No: 1", "taxNumber": "1234567890", "rejectionReason": "Açık adres eksik."}
// BusinessSummaryResponse, PageResponse'un "items" satırı
{"id": 18, "name": "Merkez Halı Saha", "districtName": "Kadıköy", "provinceName": "İstanbul", "ownerName": "Örnek Sahip", "ownerSuspended": false, "pitchCount": 4, "submittedAt": "2026-12-22T09:00:00Z", "decidedAt": null}
// PendingCountResponse
{"count": 3}
// BusinessDetailResponse
{"id": 18, "name": "Merkez Halı Saha", "status": "PENDING", "ownerName": "Örnek Sahip", "ownerEmail": "sahip@example.com", "phone": "+902160000000", "districtName": "Kadıköy", "provinceName": "İstanbul", "address": "Örnek Mah. 1. Sok. No: 1", "taxNumber": "1234567890", "rejectionReason": null, "submittedAt": "2026-12-22T09:00:00Z", "decidedAt": null}
```

### Liste

| `status` | Sıra |
|---|---|
| `PENDING` | `submittedAt`, en eski üstte |
| `APPROVED` | `name`, Türk alfabesi |
| `REJECTED` | `decidedAt`, en yeni üstte |

- Eşitlikte `id` aynı yönde sıralar. `status` zorunludur.
- `search`, `TurkishText.searchKey`'den geçer ve 01'deki sorgu biçimiyle işletme adında aranır. Boşsa arama yapılmaz.

### Hata kodları

| Kod | HTTP | `detail` | İndeks | Alan |
|---|---|---|---|---|
| `TAX_NUMBER_IN_USE` | 409 | Ekran 16'daki yazı | `uk_businesses_tax_number` | `taxNumber` |
| `APPLICATION_NOT_EDITABLE` | 409 | Başvuru şu an değiştirilemez. | `uk_businesses_owner_id` | — |
| `APPLICATION_ALREADY_DECIDED` | 409 | Ekran 22'deki yazı | — | — |
| `BUSINESS_NOT_APPROVED` | 403 | İşletmen henüz onaylanmadı. | — | — |

### Doğrulama

Mesajlar docs/05'te Ekran 16 ve 22'nin hata yazılarıdır. Uygulama sınırı aşan yazıyı yazdırmadığı için orada bulunmayan iki mesaj tabloda yazar.

| Alan | Kural |
|---|---|
| `name` | Boş olamaz, en çok 150 karakter |
| `phone` | `@ValidBusinessPhone`: `+90` ve ardından 2, 3, 4 veya 5 ile başlayan 10 hane ya da 850 ile başlayan 10 hane. Boşsa veya `+905` ile başlıyorsa cep telefonu mesajı, yoksa sabit hat mesajı döner |
| `districtId` | Boş olamaz: "İlçe seç." |
| `address` | Boş olamaz, en çok 500 karakter: "Açık adres en çok 500 karakter olabilir." |
| `taxNumber` | Boş olamaz, yalnız 0–9, en çok 30 hane |
| `reason` | Boş olamaz, en çok 500 karakter: "Gerekçe en çok 500 karakter olabilir." |

Yazılı alanların başındaki ve sonundaki boşluklar doğrulamadan önce, istek `record`'unun constructor'ında `Texts.strip` ile atılır.

### Olay

`ApplicationDecidedEvent(businessId, ownerId, businessName, approved)`: tür `APPLICATION_DECIDED`, alıcı işletmenin sahibi, hedef işletme. Başlık ve açıklama docs/05 Ekran 6'dadır.

### Sorgular

- `DistrictRepository`: bütün ilçeler, ilçenin iliyle birlikte ve tek sorguda; il adı, sonra ilçe adıyla sıralı
- `BusinessRepository`:
  - sahibin işletmesi, ilçe ve ille birlikte
  - bir işletme; sahip, ilçe ve ille birlikte
  - sahibin işletmesi ve bir işletme, `PESSIMISTIC_WRITE` kilidiyle
  - durum ve ada göre sayfalı liste; saha sayısı aynı sorguda alt sorguyla sayılır
  - durumdaki işletme sayısı

## 6. Adımlar

1. `ErrorCode`'a kodları ekle; `Texts`'i, `ValidBusinessPhone`'u ve DTO'ları yaz.
   - Kontrol: `backend/` içinde `./mvnw test -Dtest="TextsTest,BusinessPhoneTest"` → geçer
2. İl ve ilçe listesini yaz, adresini `AccessRules`'a ekle.
   - Kontrol: `./mvnw test -Dtest=ProvinceTest` → geçer
3. `IBusinessService`'i ve adreslerini yaz:
   1. Başvuruda sahibin işletmesini kilitleyerek oku. Varsa ve `REJECTED` değilse `APPLICATION_NOT_EDITABLE` fırlat.
   2. Yoksa yeni satır aç, varsa aynı satırı güncelle; `status`, `submittedAt`, `decidedAt` ve `rejectionReason` docs/04'ün 4.3 bölümündeki gibi değişir.
   3. Kaydı `saveAndFlush` ile yaz. Vergi numarasının kullanıldığını indeks bulur, ayrıca sorgu yazılmaz.
   4. `approvedBusinessId(ownerId)`, `APPROVED` işletmenin kimliğini döndürür; yoksa `BUSINESS_NOT_APPROVED` fırlatır. Bilgi değiştirme de bu kuralla çalışır; onay geri alınmadığı için satırı kilitlemez.
   - Kontrol: `./mvnw test -Dtest=ApplicationTest` → karar gerektirmeyen testler geçer
4. `ApplicationDecidedEvent`'i, `IBusinessAdminService`'i ve adreslerini yaz. Onay ve ret, satırı kilitleyerek okur; `PENDING` değilse `APPLICATION_ALREADY_DECIDED` fırlatır.
   - Kontrol: `./mvnw test` → bütün testler geçer

## 7. Uç durumlar

- **Aynı anda iki ilk başvuru:** Biri kaydolur, diğerini `uk_businesses_owner_id` durdurur; cevabı `APPLICATION_NOT_EDITABLE`'dır. İkisinde vergi numarası da aynıdır; veritabanı önce açılmış olan sahip indeksine önce baktığı için cevap değişmez.
- **Aynı anda iki yeniden gönderme:** İkincisi satır kilidini bekler, başvuruyu `PENDING` bulur ve `APPLICATION_NOT_EDITABLE` alır; ilkinin bilgileri kalır.
- **Aynı anda aynı vergi numarası:** Biri kaydolur, diğeri `TAX_NUMBER_IN_USE` alır.
- **Reddedilen başvurunun numarasını bu sırada başkası kullandıysa:** Yeniden gönderme `TAX_NUMBER_IN_USE` alır; başvuru `REJECTED` kalır, eski bilgileri ve gerekçesi değişmez.
- **Aynı anda onay ve ret:** İlk işlenen geçerlidir, diğeri 409 alır; sahibe tek bildirim gider.
- **Askıdaki sahibin bekleyen başvurusu:** Listede ve sayıda kalır, yönetici sonuçlandırabilir.
- **Vergi numarasının ortasında boşluk:** Atılmaz; "Yalnız rakam yaz." döner.
- **Telefon türü:** Saklanmaz. Ekran, `+905` ile başlayanı cep telefonu, diğerlerini sabit hat sayar.
- **`%`, `_` ve "I" ile arama:** Joker sayılmaz; "IRMAK" "Irmak Saha"yı bulur, "irmak" bulmaz.
- **`...Impl` parametre adı:** Arayüzdekinden farklı yazılırsa istek 400 `INVALID_REQUEST` alır ([docs/03, 4. bölüm](../03-technical-architecture.md#backend-1)).

## 8. Sınırlar

- Onay geri alınmaz; başvuruyu geri çekme, işletme silme ve sahip değiştirme eklenmez.
- Eski ret gerekçeleri saklanmaz; başvuru geçmişi tablosu açılmaz.
- Vergi numarasının gerçekliği dış bir servisten sorulmaz.
- Yöneticiye bildirim gönderilmez (FR-75).
- İl ve ilçe ekleme veya değiştirme adresi yazılmaz.
- İşletme ayrıntısına saha listesi eklenmez; 10'un işidir.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `./mvnw test` → önceki testler dahil hepsi geçer; `AccessRulesTest` 9 yeni adresi de denetler (FR-10)
- [ ] `ProvinceTest`: girişsiz istek 81 il ve 973 ilçe döndürür; Bursa'dan sonra Çanakkale, Isparta'dan sonra İstanbul gelir; ilçeler kendi ilinin altındadır ve liste tek sorguyla okunur (FR-11)
- [ ] `BusinessPhoneTest`, `TextsTest`, `ApplicationDecidedEventTest`: boş numara ve hanesi yanlış `+905…` cep telefonu mesajını, diğer yanlış numaralar sabit hat mesajını verir; gelmeyen alan `null` kalır; onay ve ret metinleri docs/05'teki gibidir (FR-11, 58)
- [ ] `ApplicationTest` (FR-11, 12, 68):
  - İlk başvurudan önce `GET /api/business` 204 döner; başvuru `PENDING` olur, boşluklar atılır
  - Bekleyen başvuruyu değiştirme 409 alır ve bilgiler aynı kalır; onaysız `PUT /api/business` 403 alır
  - Reddedilen başvuru gerekçeyi gösterir; yeni vergi numarasıyla yeniden gönderilince aynı kayıt `PENDING` olur, gerekçe boşalır
  - Onaydan sonra ad, telefon, ilçe ve adres değişir, durum `APPROVED` kalır; istekte gelen vergi numarası dikkate alınmaz
  - Kullanılan vergi numarası 409 ve `taxNumber` satırı alır; o başvuru reddedilince numara başka işletmede kullanılabilir
  - "12 34", "12a" ve 31 haneli numara 400 alır; 30 haneli kabul edilir
  - `+902…`, `+903…`, `+904…`, `+905…` ve `+90850…` kabul edilir; `+901…`, `+906…`, `+90851…`, eksik ve fazla hane 400 alır
  - Boş gövde beş alanın, bilgi değiştirmede dört alanın hatasını birlikte döndürür
  - 150 karakterlik ad ve 500 karakterlik adres kenarlarında boşluk olsa da kabul edilir, bir fazlası 400 alır
  - Olmayan ilçe 404 ve `districtId` satırı alır
  - `approvedBusinessId` onaylı işletmenin kimliğini verir, onaysızda `BUSINESS_NOT_APPROVED` fırlatır
  - Aynı anda gelen 4 ilk başvurunun yalnız biri 200 alır
  - Sahibin kendi başvurusu veya aynı vergi numaralı başka başvuru kaydedilirken (işlem henüz bitmemişken) gelen istek onu bekler; ilkinde `APPLICATION_NOT_EDITABLE`, ikincisinde `TAX_NUMBER_IN_USE` alır
  - Reddedilen başvuru yeniden gönderilirken gelen ikinci gönderme onu bekler, sonra 409 alır ve ilkinin bilgilerini değiştirmez
- [ ] `BusinessAdminTest` (FR-12, 75):
  - Her durum 5. bölümdeki sırayla gelir, eşitlikte `id` sıralar; saha sayısı ve askıdaki sahip doğrudur; işletme sayısı artınca sorgu sayısı artmaz
  - `status` yoksa veya yanlışsa `INVALID_REQUEST`, `size` 50'den büyükse `VALIDATION_FAILED` döner
  - "ırmak" ve "  İNCİ " bulur, "irmak" "Irmak"ı bulmaz, "%" yalnız adında % olanı bulur, boşluktan oluşan arama hepsini döndürür
  - Arama yalnız seçilen durumda yapılır; `pending-count` yalnız bekleyenleri sayar
  - Askıdaki sahibin başvurusu listede ve sayıda kalır, onaylanabilir
  - Boş gerekçe 400, sonuçlanmış başvuruya karar 409, olmayan işletme 404 alır
  - Onay ve ret, sahibe docs/05'teki başlık ve açıklamayla birer bildirim yazar (FR-58); onaydan sonra `GET /api/account` `businessApproved: true` döndürür
  - Onay bitmeden gelen ret onu bekler, sonra 409 alır; tek bildirim oluşur
- [ ] Oyuncu, sahip ve çalışan `/api/admin/businesses` adreslerinde; oyuncu, çalışan ve yönetici `/api/business` adreslerinde 403 alır; girişsiz istek 401 alır (FR-10)

## 10. Çıktılar

- İl ve ilçe listesi
- İşletme başvurusu, yeniden gönderme ve bilgi değiştirme
- Yöneticinin başvuru listesi, araması, bekleyen sayısı, onayı ve reddi
- Başvuru sonucunun bildirimi
