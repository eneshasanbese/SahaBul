# [37] Raporlar Ekranı

## 1. Amaç ve kapsam

- **Hedef:** Sahip telefondan saha ve tarih seçer; doluluğu, geliri ve hangi gün hangi saatin dolduğunu görür.
- **Karşılanan gereksinimler:** FR-59, FR-60
- **Kapsam dışı:**
  - Doluluk ve gelirin hesabı, hangi saatin sayıldığı → 36; ekran cevaptaki sayıları olduğu gibi yazar

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/05-mobile-components.md`, `07-account-screens.md`, `13-business-screens.md`, `36-report-api.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `LoadProvider`, `RefreshOnReturn`, `AppRoutes`, `screenBuilders`, alt menüdeki "Raporlar"
  - 05 → `MainHeader`, `FieldPair`, `SelectField`, `SectionTitle` (`trailing`), `NoteText`, `AppCard`, `MonthCalendar`, `DayRange`, `SheetFrame`, `showAppSheet`, `showSelectSheet`, `PrimaryButton`, `StateBuilder`, `StatusView`, `SkeletonBox`, `ContentWidth`, `Formats`
  - 07 → `FakeApi`, `TestApp`; 13 → `Formats.today()`
  - 36 → rapor adresi
- **Diğer modüllere verdikleri:** Yok

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | Ortak bileşenler (Doluluk kartı, Gelir kartı, Doluluk tablosu, Alan çifti, Seçim alanı, Pasif seçim alanı, Ay takvimi, Seçim penceresi), Temalar (Doluluk 1–5), Yazım biçimleri (Tarih aralığı, Sayının "-ı" eki, Para, Yüzde), 4. Ortak durumlar, Ekran 21 |
| [docs/02](../02-functional-requirements.md) | FR-59, FR-60 |
| [05](05-mobile-components.md) | 5. Teknik sözleşme: `DayRange`, `StateBuilder` |
| [36](36-report-api.md) | 5. Teknik sözleşme: API |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `lib/core/routing/screen_builders.dart` | değişecek | `/reports` |
| `lib/models/report.dart` | yeni | 36'nın cevabı: `Report`, `ReportPitch`, `OccupancyRow(hour, percents)` |
| `lib/models/report_period.dart` | yeni | `PeriodOption`: beş seçenek ve yazıları; `ReportPeriod`: seçim ve günleri |
| `lib/repositories/report_repository.dart` | yeni | 36'nın adresi |
| `lib/providers/report_provider.dart` | yeni | Seçili saha, tarih ve rapor |
| `lib/widgets/report/occupancy_card.dart`, `income_card.dart`, `occupancy_table.dart` | yeni | [05'in dağılımındaki](05-mobile-components.md#diğer-promptların-yazacağı-bileşenler) üç bileşen |
| `lib/screens/reports/reports_screen.dart`, `range_sheet.dart` | yeni | Ekran 21, Aralık seç penceresi |
| `test/support/gallery.dart`, `test/widgets/gallery_test.dart` | değişecek | Üç bileşen; tabloda beş renk ve açık saati olmayan hücre |
| `test/support/report_screen.dart` | yeni | Örnek cevap; Raporlar'ı ve Aralık seç'i açan, tabloyu ve takvimi okuyan yardımcılar |
| `test/models/report_period_test.dart`, `report_test.dart` | yeni | Seçeneklerin günleri; cevabın okunması |
| `test/screens/reports/` | yeni | `reports_screen_test`, `range_sheet_test`, `reports_layout_test` |

## 5. Teknik sözleşme

- **Paketler, ortam değişkenleri, migration:** Yok.
- **API:** Yeni adres yok; [36'daki](36-report-api.md#api) adres kullanılır.
- **`ReportRepository.get(DayRange, {pitchId})`:** `from` ve `to` `2026-12-01` biçimindedir. "Bütün sahalar"da `pitchId` parametresi eklenmez. Eksik veya yanlış türde alan ve yedi günden kısa satır `ServerError`'dur.

### `ReportPeriod`

| Seçenek | `days(bugün)` |
|---|---|
| Bu hafta | Haftanın pazartesisi – bugün |
| Bu ay | Ayın 1'i – bugün |
| Geçen ay | Önceki ayın ilk günü – son günü |
| Son 30 gün | 29 gün öncesi – bugün |
| Aralık seç | Seçilen `DayRange` |

Hazır dört seçenek günlerini saklamaz; her istekte `Formats.today()` ile yeniden bulur. Aynı seçenek, aralıkta da aynı günler, eşit sayılır.

### `ReportProvider`

`LoadProvider<Report>`:

| Üye | Kural |
|---|---|
| `pitchId`, `period` | Seçimler; başta `null` (bütün sahalar) ve "Bu ay" |
| `pitches` | Son cevaptaki sahalar; ilk cevaba kadar `null`. Yükleme ve hata sırasında silinmez |
| `selectPitch(id)`, `selectPeriod(period)` | Seçim değiştiyse `load()`, aynıysa hiçbir şey. Birini değiştirmek diğerini değiştirmez |
| Boş | `occupancyPercent` `null` |

### Ekran

- **Alanlar:** `pitches`'e göre çizilir:

  | `pitches` | Alanlar |
  |---|---|
  | `null` | Pasif saha alanı ve tarih alanı |
  | Boş liste | Yok |
  | Tek saha | Yalnız tarih alanı, tam genişlikte |
  | Birden çok | İkisi |

- **Kaydırma:** Başlığın altı tek bir `CustomScrollView`'dur; alanlar da kayar. Durum görünümü `SliverFillRemaining(hasScrollBody: false)` içindedir.
- **Boş durum:** `pitches` boşsa "Henüz sahan yok", değilse "Bu aralıkta veri yok".
- **Ekrana dönme:** `refresh()`; seçimler ve kaydırma yeri kalır.

### Bileşenler

- **`OccupancyCard(percent, note)`**, **`IncomeCard(rows, total)`** düz değer alır; gelir satırı `IncomeItem(name, description, amount)`'tur. **`OccupancyTable(rows)`** `OccupancyRow` listesi alır, hücresi `OccupancyCell(percent)`'tir.
- **Doluluk notu:** Sayılar `Formats.count`, dolu saat `Formats.countOf` ile yazılır. Dolu veya kapatılmış saat yokken yazılacak cümle Ekran 21'dedir.
- **Tablo:** Saat sütununun genişliği yazı ölçeğiyle büyür; sabit 36'ya büyük yazıda "10:00" Roboto'yla ancak sığar, daha geniş bir yazı tipiyle sığmaz. Gün adları `FittedBox(fit: BoxFit.scaleDown)` içindedir; 320 genişlikte büyük yazıyla "Cum" sütununa sığmaz, kesilmek yerine küçülür. Satırlar ve sıraları cevaptan gelir.

### Pencereler

- **Saha seç:** `showSelectSheet` pencere kapatılınca `null` döndürür. "Bütün sahalar"ın değeri bu yüzden `null` olamaz; 0 kullanılır ve `selectPitch`'e `null` verilir.
- **Tarih seç:** "Aralık seç" dönünce ekran, kapanan pencerenin ardından Aralık seç penceresini açar. Aralık uygulanana kadar `period` değişmez.
- **Aralık seç:** `period.days(bugün)` ile açılır. "Uygula", bitişi seçilmemiş aralığı `DayRange(first, first)` olarak döndürür; yoksa pencere yeniden açılınca ilk dokunuş yeni başlangıç olmaz.

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. Modelleri, repository'yi ve `ReportPeriod` testini yaz.
   - Kontrol: `flutter test test/models/report_period_test.dart` → geçer
2. Üç bileşeni yaz, galeriye ekle.
   - Kontrol: `flutter test test/widgets/gallery_test.dart` → geçer
3. Provider'ı ve ekranı yaz, `screenBuilders`'a ekle.
   - Kontrol: `flutter test test/screens/reports/reports_screen_test.dart` → geçer
4. Aralık seç penceresini ve testlerini yaz.
   - Kontrol: `flutter analyze` → sorun yok; `flutter test` → bütün testler geçer
5. Uygulamayı çalışan backend'le, iki sahası ve geçmiş rezervasyonları olan sahip hesabıyla dene.
   - Kontrol: 9. bölümdeki telefon maddesi geçer

## 7. Uç durumlar

- **Seçim hızlı değişirse:** Yalnız son seçimin cevabı yazılır; bunu `LoadProvider` sağlar.
- **Hata görünürken seçim değişirse:** Yeni seçimle istek gider.
- **Gece yarısı veya ay sonu geçerse:** Ekrana dönünce hazır seçenek yeni günlerle istenir; seçilmiş aralık değişmez.
- **Haftanın veya ayın ilk günü:** "Bu hafta" ve "Bu ay" tek gündür.
- **Telefonun saati ileriyse:** `to` bugünden sonra olabilir; backend yalnız başlamış saatleri sayar (36).
- **İlk sahasını yeni ekleyen sahip:** Raporlar'a dönünce alanlar kendiliğinden gelir.
- **Uzun saha adı ve iki yıla yayılan aralık:** Alanda alt satıra geçer, alan yükselir.
- **Testte kaydırılan alan:** Ekrandan çıkan alanlar ağaçtan da çıkar; test alanı okumadan önce başa kaydırır.

## 8. Sınırlar

- Yüzde, toplam ve boş hücre telefonda hesaplanmaz.
- Grafik paketi eklenmez; çubuk ve tablo Flutter'ın kendi parçalarıyla çizilir.
- Dışa aktarma, paylaşma, önceki dönemle karşılaştırma ve hücreye dokunma eklenmez.
- Seçilen saha ve tarih telefona kaydedilmez; uygulama yeniden açılınca "Bütün sahalar" ve "Bu ay" gelir.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → önceki prompt'larınkiler dahil bütün testler geçer
- [ ] `report_period_test` (FR-59): 27 Aralık 2026 Pazar'da "Bu hafta" 21–27 Aralık, "Geçen ay" 1–30 Kasım, "Son 30 gün" 28 Kasım – 27 Aralık'tır; pazartesi "Bu hafta" tek gündür; 1 Ocak'ta "Bu hafta" 28 Aralık'ta başlar; 1 Ocak'ta "Bu ay" tek gündür; "Geçen ay" 15 Ocak'ta 1–31 Aralık, 31 Mart 2027'de 1–28 Şubat'tır; seçilmiş aralık bugün değişince değişmez
- [ ] `report_test`: her alan okunur; bir alan eksikse veya türü yanlışsa, satır yedi günden kısaysa sunucu hatasıdır
- [ ] `reports_screen_test`, görünüm (FR-59, FR-60):
  - İlk istek ayın 1'inden bugüne, `pitchId`'siz gider; `2026-12-31T21:30:00Z`'de iki tarih de 1 Ocak 2027'dir
  - Kartlardaki sayı ve tutarlar docs/05'teki biçimdedir: "339 açık saatin 184'ü doldu. 4 kapatılmış saat sayılmadı.", "1.204 açık saatin 1.000'i doldu.", "5 açık saatin hiçbiri dolmadı."
  - 0, 20, 21, 60, 61, 81 ve 100 sırayla doluluk 1, 1, 2, 3, 4, 5 ve 5 renginde; 61 ve üstünün yazısı açık renktedir; 40, 41 ve 80 2, 3 ve 4'tür. `null` hücre zeminsiz "–"dir
- [ ] `reports_screen_test`, seçim (FR-59):
  - Sahalar cevaptaki sırayla, "Bütün sahalar" üstte listelenir; saha seçilince `pitchId` gider, tarih kalır; tarih değişince `pitchId` yine gider; "Bütün sahalar"a dönünce `pitchId` gitmez
  - Seçim değişince eski rapor kalkar, iskelet gelir, alanlar yerinde kalır; saha alanı yüklenirken ve hatada pasifleşmez; aynı seçim ve pencereyi kapatmak istek göndermez
  - Tek sahada saha alanı yoktur; ilk cevaba kadar saha alanı pasiftir
  - Geç gelen eski cevap yazılmaz
- [ ] `reports_screen_test`, durumlar (FR-64):
  - Bağlantı hatası, sunucu hatası ve eksik alanlı cevap docs/05'teki görünümü açar; alanlar kalır, tarih değiştirilebilir
  - Açık saat yokken "Bu aralıkta veri yok" yazar, alanlar kalır; sahasız işletmede "Henüz sahan yok" yazar, alanlar yoktur; saha eklenip dönülünce gelir
  - Kaydırınca alanlar kayar, başlık kalır. Başka menüden dönünce iskelet çıkmaz, saha, tarih ve kaydırma yeri kalır; gün değiştiyse "Bu hafta" yeni günlerle istenir; yenileme düşerse eski rapor kalır
- [ ] `range_sheet_test` (FR-59):
  - Pencere geçerli aralık seçili ve son günün ayıyla açılır; iki uç ve aradaki günler docs/05'teki renklerdedir
  - 10, 5, 24, 8 ve 27 Aralık'a sırayla dokununca not "10 Aralık", "5 Aralık", "5 Aralık – 24 Aralık", "8 Aralık", "8 Aralık – 27 Aralık" olur; yarına ve ileri aya dokunulmaz
  - "Uygula"dan sonra alanda "8–27 Aralık", iki aya yayılınca "28 Kas – 24 Ara", iki yıla yayılınca "28 Ara 2026 – 5 Oca 2027" yazar
  - Yalnız başlangıçla "Uygula" tek günü ister; pencere yeniden açılınca ilk dokunuş yeni başlangıçtır
  - Pencereyi kapatmak ve aynı aralığı uygulamak istek göndermez; kapatınca tarih alanı değişmez
  - Tarih seç ve Saha seç pencerelerinde geçerli seçenek seçili görünür
- [ ] Oyuncu, çalışan, yönetici ve onaylanmamış sahip `/reports` adresini açamaz, rapor isteği gitmez (FR-10)
- [ ] Ekran ve üç penceresi 320 × 480, 360 × 640 ve 1000 × 700 boyutlarda, 2 kat yazı boyutunda, 24 satırlık tablo, uzun saha adı ve 10 haneli tutarla iki temada taşmaz; tabloda saat, gün adı ve "100" kesilmez, büyük yazıda saat sütunu 36'dan geniştir (FR-65)
- [ ] Telefonda: sahip geçen ayı seçer, sonra tek sahasını seçer; Takvim'de saydığı bir günün dolu saatleri, o günü tek başına seçince karttaki sayıyla aynıdır (FR-59, FR-60)

## 10. Çıktılar

- Saha ve tarihe göre doluluk, gelir ve gün-saat tablosu gösteren Raporlar ekranı
- Aralık seçme penceresi
