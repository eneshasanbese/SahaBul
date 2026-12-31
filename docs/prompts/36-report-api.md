# [36] Rapor API'si

## 1. Amaç ve kapsam

- **Hedef:** Sahip, seçtiği tarih aralığında tek sahasının veya bütün sahalarının doluluğunu, gün ve saate göre dağılımını ve gelirini tek istekle alır.
- **Karşılanan gereksinimler:** FR-59, FR-60
- **Kapsam dışı:**
  - Raporlar ekranı, hazır tarih seçenekleri ve boş durum yazıları → 37

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `01-database-schema.md`, `02-backend-foundation.md`, `03-deployment.md`, `06-account-api.md`, `08-notification-api.md`, `09-business-api.md`, `10-pitch-api.md`, `11-working-hours-api.md`, `12-calendar-api.md`, `17-discovery-api.md`, `18-booking-payment-api.md`, `19-booking-management-api.md`
- **Diğer modüllerden kullandıkları:**
  - 01 → `Booking`, `SlotClosure`, `Payment`, `Refund` ve enum'ları
  - 02 → `AccessRules`, `CurrentUser`, `ErrorCode`, `Clock`, `TurkeyTime`, `TestUsers`
  - 10 → `IBusinessAccessService`, `TestBusinesses`
  - 11 → `IPitchHoursService.load`, `PitchHours`, `OpenSlot`
  - 12 → `CalendarResponse`'taki saha satırı; takvim adresi, yalnız testte
- **Diğer modüllere verdikleri:**
  - 37 → 5. bölümdeki API

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/02](../02-functional-requirements.md) | FR-59, FR-60; saatler için FR-16, FR-18, FR-20 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Backend), 5. API ve hata kuralları, 13. Test |
| [docs/04](../04-database-design.md) | 5.3 `pitch_working_hours`, 5.4 `slot_closures`, 6. Rezervasyon ve ödeme |
| [docs/05](../05-ui-ux-guidelines.md) | Ekran 21: Raporlar |
| [docs/06](../06-authentication-authorization.md) | 3. bölümdeki "Raporlar" satırı, 4. Kaydın sahibine bağlı yetkiler |

## 4. Dosyalar

Yollar `backend/src/main/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `auth/AccessRules.java` | değişecek | 5. bölümdeki adres |
| `repository/`: `BookingRepository`, `SlotClosureRepository`, `PaymentRepository` | değişecek | 5. bölümdeki sorgular |
| `dto/report/` | yeni | `ReportQuery`, `ReportResponse`, `OccupancyRow` |
| `service/schedule/PitchHours.java` | değişecek | `firstDay()` |
| `service/schedule/Occupancy.java` | yeni | Saatleri sayan ve yüzdeye çeviren sınıf |
| `service/interfaces/IReportService.java`, `service/impl/ReportServiceImpl.java` | yeni | Raporun hesabı |
| `controller/interfaces/IReportController.java`, `controller/impl/ReportControllerImpl.java` | yeni | 5. bölümdeki adres |

Testler `backend/src/test/java/com/sahabul/report/` altındadır; yolu `../` ile başlayan onun yanındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `OccupancyTest.java` | yeni | Yuvarlama ve satırlar; veritabanı kullanmaz |
| `ReportTest.java` | yeni | Doluluk, dağılım, gelir, takvimle karşılaştırma |
| `ReportAccessTest.java` | yeni | Rol, işletme, istek alanları |
| `../hours/PitchHoursTest.java` | değişecek | `firstDay()` |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Ortam değişkenleri:** Yok.
- **Migration:** Yok.

### API

| Metot ve adres | Roller | Başarılı cevap | Hata kodları |
|---|---|---|---|
| `GET /api/business/report?from=2026-12-01&to=2026-12-24&pitchId=4` | sahip | 200 `ReportResponse` | 400 `VALIDATION_FAILED`, `INVALID_REQUEST`; 403 `ACCESS_DENIED`, `BUSINESS_NOT_APPROVED`; 404 `NOT_FOUND` |

| Alan | Kural | Mesaj |
|---|---|---|
| `from` | Zorunlu; aralığın ilk günü | "Başlangıç tarihini seç." |
| `to` | Zorunlu; aralığın son günü, aralığa dahildir | "Bitiş tarihini seç." |
| | `from`'dan önce olamaz | "Bitiş tarihi başlangıçtan önce olamaz." |
| `pitchId` | İsteğe bağlı; gönderilmezse işletmenin bütün sahaları | — |

- Aralığın uzunluğunda sınır yoktur. `to` bugünden sonra olabilir; başlamamış saatler yine sayılmaz.
- Sahip [10'daki](10-pitch-api.md#api) 403 cevaplarını alır: başka işletmenin sahasında `ACCESS_DENIED`, onaylı işletmesi yokken `BUSINESS_NOT_APPROVED`.

```json
// ReportResponse; "occupancy" satırları kısaltılmıştır
{
  "pitches": [{"id": 4, "name": "A Sahası"}, {"id": 5, "name": "B Sahası"}],
  "openHours": 339, "bookedHours": 184, "closedHours": 4, "occupancyPercent": 54,
  "appBookings": 107, "appIncome": 101650, "phoneBookings": 77, "phoneIncome": 69300, "totalIncome": 170950,
  "occupancy": [
    {"hour": 0, "percents": [null, null, null, null, 25, 50, null]},
    {"hour": 20, "percents": [67, 33, 67, 100, 100, 100, 75]}
  ]
}
```

| Alan | Kural |
|---|---|
| `pitches` | İşletmenin bütün sahaları, ekleniş sırasıyla. `pitchId` seçilse de, saha yayında olmasa da hepsi gelir; saha alanı ve penceresi bununla çizilir |
| `openHours`, `bookedHours` | FR-59'daki açık ve dolu saat sayısı |
| `closedHours` | Kapatılmış olduğu için `openHours`'a girmeyen saatler |
| `occupancyPercent` | `bookedHours` / `openHours`, en yakın tam sayı; yarım yukarı yuvarlanır. `openHours` 0 ise null'dur ve ekran boş durumu gösterir |
| `appBookings`, `phoneBookings` | Dolu saatlerin uygulamadan ve telefonla alınanları; toplamı `bookedHours`'tur |
| `appIncome` | Başarılı ödemelerin toplamından iadeler düşülür |
| `phoneIncome` | Rezervasyonlarda kayıtlı fiyatların toplamı |
| `occupancy` | Saat sırasıyla, en az bir hücresi dolu satırlar. `percents` pazartesiden pazara 7 değerdir; o gün ve saatte hiç açık saat yoksa null |

### Hesap

`ReportServiceImpl`, `@Transactional(readOnly = true)` içinde sırayla:

1. İşletme `IBusinessAccessService.businessId` ile bulunur; `pitchId` varsa saha `requirePitch` ile denetlenir.
2. Sahaların saatleri `IPitchHoursService.load` ile tek seferde okunur.
3. Aralık kısaltılır: başı, sahaların `firstDay()` değerlerinin en erkeninden önceyse o güne; sonu bugünden sonraysa bugüne çekilir. Hiç saat yoksa veya aralık boş kaldıysa bütün sayılar 0'dır.
4. Aralığın anları `TurkeyTime.at(ilk gün, 0)` dahil, `TurkeyTime.at(son günün ertesi, 0)` hariçtir. Rezervasyonlar, kapatmalar ve ödemeler bu anlarla birer sorguda okunur.
5. Her saha ve gün için `PitchHours.slots(gün)` dolaşılır. Başlangıcı şu andan sonra olan saat atlanır; diğerleri:

   | Saat | Sayılır |
   |---|---|
   | `CONFIRMED` rezervasyonu var | açık ve dolu |
   | Kapatılmış | yalnız `closedHours` |
   | İkisi de değil | açık |

6. `slots` içinde karşılığı kalmayan `CONFIRMED` rezervasyonlar da açık ve dolu sayılır: rezervasyondan sonra o güne ait çalışma saatleri değişmiştir.

- Dağılımda saat, başladığı takvim gününün sütunundadır (`OpenSlot.date`, `workingDay` değil): cumayı cumartesiye bağlayan gece 01:00 cumartesidir.
- Şu an oynanan saat başlamış sayılır.
- `Occupancy`, veritabanına erişmez: `add(gün, saat, dolu)` ile sayar; toplamları, yüzdeyi ve satırları verir. Yüzde tam sayılarla hesaplanır: `(200 × dolu + açık) / (2 × açık)`.
- `PitchHours.firstDay()`: sahanın en eski `valid_from` günü; hiç saat girilmemişse boş `Optional`.

### Sorgular

Üçü de saha kimliklerinin listesini ve aralığın iki anını alır; "başlamış" diyenler şu anı da alır:

- `BookingRepository`: başlamış `CONFIRMED` rezervasyonların sahası, başlangıcı, kaynağı ve fiyatı. Yalnız bu dört alan okunur, entity yüklenmez.
- `SlotClosureRepository`: kapatılmış saatlerin sahası ve başlangıcı
- `PaymentRepository`: başlamış maçların `SUCCEEDED` ödemelerinin toplamından iadelerinin toplamı çıkarılmış tutar; kayıt yoksa 0. İadesi olmayan ödeme de toplama girer.

## 6. Adımlar

1. `PitchHours.firstDay()`'i, `Occupancy`'yi ve testini yaz.
   - Kontrol: `backend/` içinde `./mvnw test -Dtest='OccupancyTest,PitchHoursTest'` → geçer
2. DTO'ları, sorguları, servisi ve adresi yaz; adresi `AccessRules`'a ekle.
   - Kontrol: `./mvnw test -Dtest='ReportTest,ReportAccessTest'` → geçer
3. Bütün testleri çalıştır.
   - Kontrol: `./mvnw test` → bütün testler geçer

## 7. Uç durumlar

- **Süren veya süresi dolmuş ayırma, iptal edilmiş rezervasyon:** Dolu sayılmaz; saat açıksa boş açık saattir.
- **İptal edilip iadesi yapılmış ödeme:** Ödeme ve iade birbirini götürür; gelir ve `appBookings` değişmez.
- **Çalışma saatlerinin dışında kalmış kapatma:** Hiçbir sayıya girmez.
- **Çalışma saatleri aralığın içinde değiştiyse:** Her gün, o gün geçerli kayıtla sayılır; değişikliğin ilk günündeki gece saatleri önceki kayda ait olabilir (11).
- **Saha aralığın ortasında eklendiyse:** İlk kaydından önceki günlerde açık saati yoktur; diğer sahaları etkilemez.
- **Hiç sahası olmayan işletme:** 200, `pitches` ve `occupancy` boş, sayılar 0, `occupancyPercent` null.
- **Bütün açık saatler kapatılmışsa:** `openHours` 0, `occupancyPercent` null; `closedHours` yine doludur.
- **Çok geniş aralık** (`0001-01-01` – `9999-12-31`): Kısaltıldığı için normal bir istek kadar hızlıdır.

## 8. Sınırlar

- Açık saatler SQL'de hesaplanmaz; yalnız `PitchHours` kullanılır.
- Rapor saklanmaz ve önbelleğe alınmaz; her istekte yeniden hesaplanır.
- Çalışana ve yöneticiye rapor adresi açılmaz.
- Dışa aktarma, önceki dönemle karşılaştırma ve grafik verisi eklenmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `./mvnw test` → önceki testler dahil hepsi geçer; `AccessRulesTest` yeni adresi de denetler (FR-10)
- [ ] `OccupancyTest` (FR-59): 23/40 → 58, 1/3 → 33, 2/3 → 67, 1/200 → 1, 1/201 → 0; açık saat yoksa null; yalnız pazar 23:00 sayıldıysa tek satır gelir ve ilk 6 değeri null'dur
- [ ] `ReportTest`, doluluk (FR-59):
  - 16:00–02:00 çalışan sahanın geçmiş 7 gününde uygulama, telefon, iptal, süresi dolmuş, ayrılmış ve kapatılmış saatler varken açık, dolu ve kapatılmış sayıları doğrudur; çalışma saati dışındaki kapatma sayılmaz
  - Satırlar 0, 1, 16–23'tür; gece 01:00 kendi takvim gününün sütunundadır; yalnız kapatılmış hücre null, boş geçmiş hücre 0'dır
  - Aralığın ilk günü 00:00 ve son günü 23:00 sayılır; önceki gün 23:00 ve sonraki gün 00:00 sayılmaz
  - Bugün için içinde bulunulan saat dolu, boş ve kapatılmış hâllerinin üçünde de sayılır, sonraki saat sayılmaz; `to` ileri bir tarih olunca sonuç aynıdır
  - Aralık içinde iki kez değişen çalışma saatlerinde her gün kendi kaydıyla sayılır
  - Çalışma saatlerinin dışında kalmış rezervasyon açık ve dolu sayılır; saha o gün kapalıysa sonuç 1 açık, 1 dolu, %100'dür. Hem rezervasyonu hem kapatması olan saat dolu sayılır
  - `pitchId` yokken sahalar toplanır, başka işletme karışmaz, yayında olmayan saha da sayılır; aralığın ortasında açılan sahanın önceki günleri açık sayılmaz; `pitches` her durumda bütün sahaları ekleniş sırasıyla taşır
  - Sahası olmayan işletmede bütün sayılar 0, yüzde null, `pitches` ve `occupancy` boştur
  - Açık iki saatin ikisi de kapatılmışsa `openHours` 0, `closedHours` 2, yüzde null, `occupancy` boştur
  - Rastgele rezervasyon, kapatma ve çalışma saatiyle doldurulmuş iki sahanın 21 günlük raporu, takvim adresinin aynı günlerdeki başlamış saatleriyle hücre hücre aynıdır
  - Tek saha için 3 günlük ve beş saha için 1 yıllık raporun sorgu sayısı saha ve gün sayısıyla artmaz
- [ ] `ReportTest`, gelir (FR-60):
  - Uygulama geliri ödemelerden, telefon geliri kayıtlı fiyattan gelir; toplam ikisinin toplamıdır
  - İadesi yapılmış ödeme, reddedilmiş ödeme, iptal edilmiş telefon rezervasyonu ve başlamamış maç gelire girmez; ödemesinden küçük iadede fark gelirde kalır
  - Aralık sınırları gelirde de doluluktakiyle aynıdır
- [ ] `ReportAccessTest`:
  - Çalışan, oyuncu ve yönetici 403, girişsiz istek 401 alır (FR-10)
  - Başvurusu bekleyen veya hiç olmayan sahip `BUSINESS_NOT_APPROVED`; başka işletmenin sahası 403 `ACCESS_DENIED`, olmayan saha 404 alır
  - `from` ve `to` yokken iki alan hatası, yalnız biri yokken o alanın hatası, `to` `from`'dan önceyken `VALIDATION_FAILED`, `from=abc` iken `INVALID_REQUEST` gelir
  - `from=-999999999-01-01`, `to=+999999999-12-31` (adreste `+` yerine `%2B`) 200 döner ve birkaç saniyeyi geçmez; iki tarihi de en eski veya en ileri gün olan aralığın raporu boştur

## 10. Çıktılar

- Tek saha veya bütün sahalar için doluluk yüzdesi ve gün-saat dağılımı
- Uygulama, telefon ve toplam gelir
