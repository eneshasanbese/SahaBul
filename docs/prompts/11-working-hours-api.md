# [11] Çalışma saatleri API'si

## 1. Amaç ve kapsam

- **Hedef:** Sahip ve çalışan, sahanın haftalık çalışma saatlerini bugünden veya ileri bir tarihten başlayarak kaydeder; eski saatler saklanır. Backend, bir sahanın herhangi bir günündeki açık saatleri ve her saatin fiyatını tek yerden hesaplar.
- **Karşılanan gereksinimler:** FR-16, FR-18, FR-21, FR-25
- **Kapsam dışı:**
  - Takvim, saat kapatma ve telefon rezervasyonu → 12
  - Çalışma saatleri ve Fiyatlar sekmeleri → 15
  - Boş ve dolu saatlerin oyuncuya gösterilmesi → 17, saat ayırma → 18
  - Doluluk raporu → 36

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `01-database-schema.md`, `02-backend-foundation.md`, `03-deployment.md`, `06-account-api.md`, `08-notification-api.md`, `09-business-api.md`, `10-pitch-api.md`
- **Diğer modüllerden kullandıkları:**
  - 01 → `PitchWorkingHour` ve repository'si
  - 02 → `AccessRules`, `CurrentUser`, `ErrorCode` ve hata sınıfları, `Clock`, `TurkeyTime`, `TestUsers`
  - 10 → `IBusinessAccessService`, `IPitchScheduleService`, `PITCH_HAS_BOOKINGS` ve `conflicts` biçimi, `TestBusinesses`
- **Diğer modüllere verdikleri:**
  - 12, 17, 18, 36 → `IPitchHoursService.load`, `PitchHours`, `SlotPrices`
  - 15 → 5. bölümdeki API

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/02](../02-functional-requirements.md) | FR-16, FR-17, FR-18, FR-21, FR-25 |
| [docs/03](../03-technical-architecture.md) | 3. Klasörler (Backend), 4. Katman kuralları (Backend), 5. API ve hata kuralları, 7. Takvim ve süreler, 13. Test |
| [docs/04](../04-database-design.md) | 5.1 `pitches`, 5.3 `pitch_working_hours` |
| [docs/05](../05-ui-ux-guidelines.md) | Ekran 19: Saha düzenle, Çalışma saatleri sekmesi ve hata tablosu |
| [docs/06](../06-authentication-authorization.md) | 3. İşletme ve saha tablosu, 4–6. bölümler |

## 4. Dosyalar

Yollar `backend/src/main/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `auth/AccessRules.java` | değişecek | 5. bölümdeki 2 adres |
| `exception/ErrorCode.java` | değişecek | 5. bölümdeki 2 kod |
| `validation/ValidWeek.java` | yeni | Yedi günün doğrulanması |
| `repository/PitchWorkingHourRepository.java` | değişecek | 5. bölümdeki sorgular |
| `dto/hours/` | yeni | İstek ve cevap `record`'ları |
| `service/schedule/OpenSlot.java` | yeni | Açık bir saat |
| `service/schedule/PitchHours.java` | yeni | Bir sahanın saatleri ve günlük hesabı |
| `service/schedule/SlotPrices.java` | yeni | Bir saatin fiyatı |
| `service/interfaces/IPitchHoursService.java`, `service/impl/PitchHoursServiceImpl.java` | yeni | Okuma, kaydetme, toplu yükleme |
| `service/impl/PitchServiceImpl.java` | değişecek | Eksik fiyat kontrolünü `SlotPrices.missing`'den alır |
| `controller/interfaces/IPitchHoursController.java`, `controller/impl/PitchHoursControllerImpl.java` | yeni | `/api/business/pitches/{id}/working-hours` |

Testler `backend/src/test/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `hours/PitchHoursTest.java` | yeni | Günlük saat hesabı; veritabanı kullanmaz |
| `hours/SlotPricesTest.java` | yeni | Fiyat hesabı; veritabanı kullanmaz |
| `validation/ValidWeekTest.java` | yeni | Yedi günün doğrulanması; veritabanı kullanmaz |
| `hours/WorkingHoursApiTest.java` | yeni | Kaydetme, geçmiş, çakışma, yetki |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Ortam değişkenleri:** Yok.
- **Migration:** Yok.

### API

| Metot ve adres | Roller | Başarılı cevap | Hata kodları |
|---|---|---|---|
| `GET /api/business/pitches/{id}/working-hours` | sahip, çalışan | 200 `WorkingHoursResponse` | 404 `NOT_FOUND` |
| `PUT /api/business/pitches/{id}/working-hours` | sahip, çalışan | 200 `WorkingHoursResponse` | 400 `VALIDATION_FAILED`; 404 `NOT_FOUND`; 409 `PITCH_HAS_BOOKINGS`; 422 `HOURS_OVERLAP`, `START_DATE_PAST` |

İki adres de [10'daki](10-pitch-api.md#api) 403 cevaplarını verir. 409 cevabının `conflicts` alanı da 10'dakiyle aynıdır.

```json
// PUT isteği: "validFrom" null ise değişiklik bugün başlar; "days" yedi günün tamamıdır, sırası önemsizdir
{"validFrom": "2027-01-01", "days": [
  {"dayOfWeek": 1, "openHour": 16, "closeHour": 0},
  {"dayOfWeek": 2, "openHour": null, "closeHour": null}
]}
// WorkingHoursResponse
{"current": [{"dayOfWeek": 1, "openHour": 10, "closeHour": 2}],
 "upcoming": [{"validFrom": "2027-01-01", "days": [{"dayOfWeek": 1, "openHour": 16, "closeHour": 0}]}]}
// 422 HOURS_OVERLAP: kapanışı ertesi günün açılışını geçen ilk gün
{"code": "HOURS_OVERLAP", "dayOfWeek": 5}
```

Örneklerde yer kazanmak için günlerin bir kısmı yazılmıştır; gerçekte her listede pazartesiden pazara 7 gün bulunur.

- `openHour` ve `closeHour` null ise saha o gün kapalıdır. Diğer değerlerin anlamı docs/04'ün 5.3 bölümündedir.
- `current` bugün geçerli saatlerdir; bugün geçerli saat yoksa null.
- `upcoming` bütün ileri tarihli değişikliklerdir, tarih sırasıyla; yoksa boş liste. Bugünkü saatlerle aynı olanlar da gelir, farkı ekran bulur.
- "Bugün", backend'in `Europe/Istanbul` tarihidir. Uygulama "Bugün" seçiliyken tarih göndermez, null gönderir.

### Hata kodları

| Kod | HTTP | `detail` | Ek |
|---|---|---|---|
| `HOURS_OVERLAP` | 422 | Bir günün kapanışı ertesi günün açılışını geçemez. | `dayOfWeek`; ekrandaki yazıyı uygulama kurar |
| `START_DATE_PAST` | 422 | Başlangıç tarihi geçmiş. | `fieldErrors`: `validFrom`, Ekran 19'daki yazı |

### Doğrulama

`@ValidWeek`, `days` alanına konur ve hatayı `days` satırında verir. Mesajlar Ekran 19'un hata tablosundadır; ilk sağlanmayan kuralın mesajı döner:

| Kural | Mesajın durumu |
|---|---|
| Liste 1–7 günlerinin her birini tam bir kez içerir | Çalışma saati girilmemiş gün var |
| Her günde açılış ve kapanış birlikte dolu veya birlikte null'dur, değerler 0–23 arasındadır | Açılış veya kapanış seçilmedi |

### Saat hesabı

`PitchHours`, bir sahanın bütün `pitch_working_hours` satırlarından kurulan, veritabanına erişmeyen bir sınıftır:

| Metot | Sonuç |
|---|---|
| `slots(LocalDate date)` | O takvim gününde başlayan açık saatler, sırayla: `List<OpenSlot>` |
| `slotAt(Instant startsAt)` | O anda başlayan açık saat; saha kapalıysa veya an tam saat değilse boş |
| `with(rows)` | Değişiklik eklenmiş yeni `PitchHours`; kaydetmeden önce denemek için |
| `overlap(week)` | Kapanışı ertesi günün açılışını geçen ilk gün. Pazarın ertesi günü pazartesidir |
| `week(LocalDate date)` | O tarihte geçerli hafta, pazartesiden pazara; geçerli saat yoksa boş liste. `current` buradan gelir |
| `isEmpty()` | Hiç saat girilmemiş |

`OpenSlot(startsAt, hour, date, workingDay)`: `date` takvim günü, `workingDay` saatin bağlı olduğu çalışma günüdür. Gece yarısından sonraki saatte ikisi farklıdır.

`slots(date)` iki parçadan oluşur:

1. **Önceki çalışma gününden taşan saatler:** Önceki günün kapanışı açılışından büyük değilse 00:00'dan o kapanışa kadar. `date` gününün kendi açılışı daha erkense orada biter (FR-16).
2. **Günün kendi saatleri:** Açılıştan kapanışa kadar; kapanış açılıştan büyük değilse gece yarısına kadar.

Her çalışma gününün saatleri, o çalışma gününde geçerli satırdan alınır. Bu yüzden değişikliğin başladığı günün ilk saatleri önceki satıra ait olabilir.

### Fiyat hesabı

- `SlotPrices.missing(pitch)`: dört fiyattan biri veya akşamın başlangıcı boş.
- `SlotPrices.of(pitch, slot)`: eksik varsa boş. Hafta sonu `workingDay`'e göre belirlenir. Saat gece yarısından sonraya taşmışsa (`date` ≠ `workingDay`) veya `eveningStartHour`'a ulaşmışsa akşam fiyatıdır, değilse gündüz.

### Servis ve sorgular

- `IPitchHoursService.load(pitchIds)`: verilen her saha için `PitchHours`; bütün sahalar tek sorguyla okunur, saati olmayan saha boş `PitchHours` alır. Yetki kontrol etmez.
- `PitchWorkingHourRepository`: bir sahanın bütün satırları (`validFrom`, `dayOfWeek` sırasıyla); bir sahanın verilen başlangıç tarihli satırları; verilen sahaların bütün satırları

## 6. Adımlar

1. `OpenSlot`, `PitchHours`, `SlotPrices` ve testlerini yaz; `PitchServiceImpl`'deki eksik fiyat kontrolünü `SlotPrices.missing` ile değiştir.
   - Kontrol: `backend/` içinde `./mvnw test -Dtest='PitchHoursTest,SlotPricesTest,PitchTest'` → geçer
2. `ErrorCode`'a kodları, `AccessRules`'a adresleri ekle; `@ValidWeek`'i, testini, DTO'ları ve sorguları yaz.
   - Kontrol: `./mvnw test -Dtest=ValidWeekTest` → geçer
3. `IPitchHoursService`'i ve adreslerini yaz. Kaydetme tek transaction'da şu sırayla çalışır:
   1. Sahaya yetkiyi, başlangıç tarihini ve `PitchHours.overlap`'i kontrol et.
   2. `IPitchScheduleService.lock` ile sahayı kilitle, saatleri kilitten sonra oku.
   3. `upcoming` kayıtlarından, başlangıç tarihinde veya sonrasında olup yeni saatlerde açık olmayanları bul. Varsa `PITCH_HAS_BOOKINGS` hatasına `conflicts` olarak ekle.
   4. Aynı başlangıç tarihli satırları güncelle, yoksa yedi yeni satır ekle.
   - Kontrol: `./mvnw test` → bütün testler geçer

## 7. Uç durumlar

- **24 saat açık (ör. 06:00–06:00):** Ertesi gün 06:00'ya kadar sürer. Ertesi günün açılışı 06:00'dan erkense `HOURS_OVERLAP`'tir. 00:00–00:00'da taşan saat yoktur.
- **Ertesi gün kapalıysa:** Gece yarısından sonraki saatler yine açıktır; kapalı gün çakışma sayılmaz.
- **Açılışı 00:00 olan gün:** 00:00 bu günün kendi saatidir; akşamın başlangıcına kadar gündüz fiyatıyla satılır.
- **Başlangıç gününün gece yarısından sonraki rezervasyonu:** Önceki çalışma gününe aittir, eski saatlerle değerlendirilir ve değişikliği engellemez. Yeni gün daha erken açılıyorsa eski saatler o açılışta biter; sonrası yeni saatlerle değerlendirilir ve dışarıda kalan rezervasyon engel olur.
- **Önceden girilmiş ileri tarihli değişiklik:** Bugünden başlayan yeni kayıt onu silmez; kendi tarihinde yine geçerli olur.
- **İlk saatler ileri tarihle girilirse:** `current` null kalır, saha o tarihe kadar her gün kapalıdır. Saat girilmiş sayıldığı için saha durumu "Çalışma saati eksik" değildir.
- **Yeni saatlerin dışında kalan kapatılmış saat (`slot_closures`):** Çakışma sayılmaz ve silinmez. Saha o saatte yeniden açılırsa saat kapalı kalır.
- **Aynı gün içinde değişiklik:** Bugün oynanmış bir maç yeni saatlerin dışında kalabilir. Takvimi ve raporu yazan modüller, günün rezervasyonlarını yalnız `slots` listesinden bulmaya çalışmaz.
- **Aynı anda iki kayıt:** Saha kilidi yüzünden sırayla işlenir; aynı başlangıç tarihinde yine 7 satır olur ve son işlenen geçerlidir.
- **`@FutureOrPresent`:** Kullanılmaz. Sunucunun saat dilimine bakar; Render UTC'de çalıştığı için 00:00–03:00 arasında dünü "bugün" sayar.
- **Saati okuyup sonra kilitlemek:** Arada değişen saatler görülmez. Saat ayıran veya rezervasyon giren modüller de önce kilitler, sonra `load` çağırır.

## 8. Sınırlar

- Eski ve ileri tarihli satırlar silinmez; ileri tarihli değişikliği silen adres eklenmez (FR-16).
- Tek günü kaydeden adres eklenmez; yedi gün birlikte kaydedilir.
- Tatil veya tek bir tarihe özel saat eklenmez.
- Günün saatlerini ve fiyatlarını döndüren adres yazılmaz; işletme için 12, oyuncu için 17 yazar.
- Hesap SQL'de tekrarlanmaz; bütün modüller `PitchHours` ve `SlotPrices`'ı kullanır.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `./mvnw test` → önceki testler dahil hepsi geçer; `AccessRulesTest` 2 yeni adresi de denetler (FR-10)
- [ ] `PitchHoursTest` (FR-16, 18, 25):

  | Saatler | Beklenen |
  |---|---|
  | Her gün 16:00–02:00 | Gün içinde 0, 1 ve 16–23; ilk geçerli günde yalnız 16–23, ondan önceki günde hiç |
  | Her gün 00:00–00:00 veya 06:00–06:00 | 24 saat |
  | Her gün 10:00–00:00 | 10–23 |
  | 16:00–02:00, pazartesi kapalı | Pazartesi yalnız 0 ve 1; salı 16'dan başlar |
  | 16:00–02:00'den 24 saate geçiş | İlk gün 24 saat, tekrar yok; 00:00 yeni güne aittir |
  | 16:00–02:00'den 01:00–20:00'ye geçiş | İlk gün 00:00 önceki güne, 01:00 yeni güne aittir |

  - Sabit tohumla üretilen rastgele haftalarda, çalışma günlerini saat saat sayan ayrı bir hesapla aynı saatler ve aynı `workingDay` çıkar; aynı saat iki güne düşen her haftayı `overlap` bulur, başka haftayı bulmaz
  - Birden çok gün çakışırsa `overlap` haftanın ilkini verir; `with`, eldeki `PitchHours`'u değiştirmez
- [ ] `SlotPricesTest`, 10:00–02:00 açık ve akşamı 18:00'de başlayan sahada (FR-17, 18):
  - Cuma 17:00 hafta içi gündüz, 18:00 hafta içi akşam; cumartesi 00:00 ve 01:00 hafta içi akşam
  - Cumartesi 10:00 hafta sonu gündüz; pazar 01:00 ve pazartesi 00:00 hafta sonu akşam; pazartesi 10:00 hafta içi gündüz
  - Bir fiyat veya akşamın başlangıcı boşsa sonuç boştur
- [ ] `ValidWeekTest` → yedi gün eksiksiz ve birer kezse, saatler de 0–23 arasında ve birlikte dolu veya birlikte boşsa hafta kabul edilir; değilse kendi yazısıyla reddedilir (FR-16)
- [ ] `WorkingHoursApiTest`:
  - Saati girilmemiş sahada `current` null, `upcoming` boştur; `validFrom` null ile kayıt bugünden geçerli olur (FR-16)
  - İleri tarihli kayıt `current`'ı değiştirmez; aynı tarihle yeniden kaydedilince satır sayısı artmaz, başka tarihle kaydedilince eski satırlar aynı kalır (FR-16)
  - Eksik, tekrarlanan ve sekizinci gün, yalnız açılışı dolu gün ve 24 değeri 400; geçmiş tarih ve çakışan günler 422 alır ve hiçbir satır yazılmaz. Pazarın kapanışı pazartesinin açılışıyla da karşılaştırılır
  - Yeni saatlerin dışında kalan kesinleşmiş rezervasyon ve süresi dolmamış ayırma 409 ile saat sırasıyla listelenir, saatler değişmez. Süresi dolmuş ayırma, başlangıç tarihinden önceki kayıt ve başlangıç gününün önceki güne ait gece saati engellemez (FR-21)
  - 10:00–02:00'den ileri bir tarihte 00:00–01:00'e geçişte, o tarihin 01:00'indeki rezervasyon 409 ile listelenir (FR-16, 21)
  - Bugünden başlayan yeni saatlerin dışında kalan, ama daha önce girilmiş ileri tarihli saatlerin açık tuttuğu rezervasyon engel olmaz (FR-16, 21)
  - Kayıt sahanın kilidini beklerken yapılan rezervasyonu ve kaydedilen başka saatleri görür (FR-21)
  - Türkiye'de 01:00'de, UTC'nin tarihi dün olsa da tarihsiz kayıt Türkiye'nin tarihinden başlar
  - `load`, bütün sahaların saatlerini tek sorguyla okur
  - Aynı anda gelen 8 kaydın hepsi 200 alır, sahada o tarihe ait 7 satır olur
  - Çalışan kaydeder; başka işletmenin sahası 403, olmayan saha 404, sahibi askıdaki çalışan `OWNER_SUSPENDED` alır; oyuncu ve yönetici 403, girişsiz istek 401 alır (FR-10, 70)

## 10. Çıktılar

- Geçmişi saklanan, ileri tarihli değiştirilebilen haftalık çalışma saatleri
- Bir günün açık saatlerini ve fiyatlarını hesaplayan ortak sınıflar
- Rezervasyonla çakışan saat değişikliğinin reddi ve çakışanların listesi
