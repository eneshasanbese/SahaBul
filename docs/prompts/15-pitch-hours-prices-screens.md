# [15] Çalışma Saatleri ve Fiyatlar Sekmeleri

## 1. Amaç ve kapsam

- **Hedef:** Sahip ve çalışan, sahanın haftalık çalışma saatlerini telefondan girer, bugünden veya ileri bir tarihten başlayarak değiştirir. Sahip dört fiyatı ve akşamın başlangıcını girer.
- **Karşılanan gereksinimler:** FR-16, FR-17, FR-18 (akşam fiyatının açıklaması), FR-19 (bilgi kutusu), FR-21 (çalışma saati değişikliği)
- **Kapsam dışı:**
  - Bilgiler sekmesi, fotoğraflar ve yayın durumu → 14
  - Takvim, saat kapatma ve telefon rezervasyonu → 16
  - Oyuncunun gördüğü saatler ve fiyatlar → 21

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/05-mobile-components.md`, `10-pitch-api.md`, `11-working-hours-api.md`, `14-pitch-screens.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `LoadProvider`, `RefreshOnReturn`
  - 05 → `FormBody`, `AppField`, `SelectField`, `FieldPair`, `CheckRow`, `MonthCalendar`, `RowCard`, `InfoBox`, `NoteText`, `StateBuilder`, `SheetFrame`, `showSelectSheet`, `AppStrip`, `ActionState`, `FormErrors`, `Formats`
  - 07 → `FormProvider`, `FormSender`
  - 10 → `PUT …/prices`; 11 → çalışma saati adresleri ve hata kodları
  - 13 → `FormAnchors`, `EditGuard`, `Formats.today()`
  - 14 → `PitchEditScreen`, `PitchProvider`, `PitchRepository`, `OwnerSuspendedView`, `SwitchRow`, `showBookingConflicts`
- **Diğer modüllere verdikleri:**
  - `PriceField`, `PriceInput` → 20 (fiyat filtresi), 28 (kişi başı ücret)
  - `Formats.hour` → 20

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | Ortak bileşenler (Gün saati satırı, Ay takvimi, Alan çifti, Seçim alanı, Simgeli bilgi kutusu), Yazım biçimleri (Tutar yazılan alan dahil), 4. Ortak durumlar, Ekran 19 |
| [docs/02](../02-functional-requirements.md) | FR-16, FR-17, FR-18, FR-19, FR-21 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Mobil), 5. API ve hata kuralları, 7. Takvim ve süreler |
| [10](10-pitch-api.md) | 5. Teknik sözleşme: API (`prices`), Doğrulama |
| [11](11-working-hours-api.md) | 5. Teknik sözleşme: API, Hata kodları, Doğrulama |
| [14](14-pitch-screens.md) | 5. Teknik sözleşme: Provider'lar, Ekran 19'un çerçevesi |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `lib/core/week_text.dart` | yeni | Gün adları, saat aralığı, değişiklik, kapanış ve çakışma yazıları |
| `lib/core/price_input.dart` | yeni | Yazılan tutarı okuma ve alanda gösterme |
| `lib/core/formats.dart` | değişecek | `Formats.hour(9)` → "09:00" |
| `lib/models/working_hours.dart` | yeni | 11'in cevabı; `DayHours`, `Week` |
| `lib/models/json_time.dart` | değişecek | `readDate`, `writeDate`: "2027-01-01" biçimindeki tarih |
| `lib/models/pitch_detail.dart` | değişecek | `prices` (`PitchPrices` veya `null`) |
| `lib/repositories/pitch_repository.dart` | değişecek | `workingHours`, `updateWorkingHours`, `updatePrices` |
| `lib/providers/working_hours_provider.dart` | yeni | Çalışma saatlerini yükleme ve kaydetme |
| `lib/providers/pitch_provider.dart` | değişecek | `updatePrices`; askı kontrolü `checkingOwner` adıyla dışarı açılır |
| `lib/widgets/fields/price_field.dart` | yeni | Tutar alanı |
| `lib/widgets/pitch/day_hours_row.dart` | yeni | Gün saati satırı |
| `lib/widgets/sheets/hour_sheet.dart` | yeni | `showHourSheet`: 24 tam saatten birini seçtirir |
| `lib/widgets/sheets/sheet_frame.dart` | değişecek | `aboveFooter`: düğmenin üstündeki boşluk, varsayılan 16; gün penceresinde 8 |
| `lib/screens/pitch/pitch_edit_screen.dart` | değişecek | Geçici görünümlerin yerine iki sekme |
| `lib/screens/pitch/hours_tab.dart`, `hours_form.dart`, `day_hours_sheet.dart` | yeni | Çalışma saatleri sekmesi, formu, gün penceresi |
| `lib/screens/pitch/prices_tab.dart` | yeni | Fiyatlar sekmesi |
| `test/support/gallery.dart`, `test/widgets/gallery_test.dart` | değişecek | Gün saati satırı |
| `test/support/working_hours_json.dart` | yeni | 11'in cevabının örnekleri |
| `test/support/pitch_screen.dart` | değişecek | `openPitch`, çalışma saati isteğine de cevap verir |
| `test/core/week_text_test.dart`, `price_input_test.dart`, `test/screens/pitch/hours_tab_test.dart`, `prices_tab_test.dart` | yeni | 9. bölümdeki testler |
| `test/screens/pitch/new_pitch_screen_test.dart` | değişecek | Yeni sahadan sonra çalışma saatleri de istenir |
| `test/screens/pitch/pitch_layout_test.dart` | değişecek | İki sekme ve pencereleri |

## 5. Teknik sözleşme

- **Paketler, ortam değişkenleri, migration:** Yok.
- **API:** Yeni adres yok; [10](10-pitch-api.md#api) ve [11'deki](11-working-hours-api.md#api) adresler kullanılır.

### Çalışma saatleri

- **`WorkingHoursProvider`:** `LoadProvider<WorkingHours>`. Sekme ilk açıldığında (`tab=hours` ile açılan ekranda hemen) oluşur ve ekranla yaşar; sekmeye dönünce yeniden iskelet çıkmaz. `RefreshOnReturn` onu da yeniler.
- **`update(week, from)`:** Cevabı `setData` ile yazar, sonra beklemeden `PitchProvider.refresh()` çağırır; çünkü saha durumu değişmiş olabilir. Hatayı fırlatır; kaydetmenin durumu, diğer sekmelerdeki gibi formdadır.
- **`OWNER_SUSPENDED`:** Yükleme de kaydetme de `PitchProvider.checkingOwner` içinde çalışır; hata bütün ekrana yazılır. Yoksa Bilgiler sekmesi eski veriyle açık kalır.
- **`WorkingHours.at(tarih)`:** Seçilen tarihte geçerli saatler: başlangıcı o gün veya daha önce olan son `upcoming`, yoksa `current`. "Bugün"de `current`.
- **`HoursForm`:** `FormProvider`'dan (07) türer; `HOURS_OVERLAP`'i `fieldErrorsOf` ile günlerin hatasına çevirir. Yalnız değiştirilen günleri ve başlangıç tarihini tutar; diğer günler her zaman `at(tarih)`'ten okunur. Böylece tarih değişince ve saatler arkada yenilenince değiştirilmemiş günler kendiliğinden güncellenir. Gün, `at(tarih)`'teki değerinden farklıysa "Değişti"dir; form yalnız böyle bir gün varsa değişmiş sayılır. Gün penceresi hiçbir şey değiştirilmeden "Tamam" ile kapanırsa o gün değiştirilmiş sayılmaz; yoksa sonra seçilen tarihte eski saatiyle kalırdı.
- **Başlangıç tarihi:** "Bugün" `null`'dır ve `null` gönderilir; takvimde bugüne dokunmak da `null` yapar. Takvimin bugünü `Formats.today()`'dir.
- **"Kaydet":** Hiçbir gün değişmemişse istek gönderilmez, "Değişiklikler kaydedildi." yine çıkar. Gönderilseydi o tarihe gereksiz bir kayıt eklenirdi; sonra daha erken bir tarihten yapılan değişiklik o tarihte eski saatlere dönerdi.
- **Hatanın kalkması:** Günlerin hatası gün veya tarih değişince, tarihin hatası yalnız tarih değişince kalkar. Hatada sayfa 7 güne değil altındaki yazıya kayar; kısa ekranda ikisi birden sığmaz.
- **Gün penceresi:** Sonucu gün saati ve "bütün günlere uygula" bilgisidir; istek göndermez. Anahtar kapatılıp açılınca pencerede seçilmiş saatler durur.

`WeekText`:

| İşlev | Sonuç |
|---|---|
| `hours(day)` | "10:00–02:00", "Kapalı" |
| `closing(dayOfWeek, day)` | Gün penceresinin yardım yazısı veya `null` |
| `changes(workingHours)` | Kutusu olan her ileri tarihli değişikliğin tarihi ve yazısı. Her değişiklik zincirdeki bir öncekiyle, ilki `current` ile karşılaştırılır; `current` yoksa yedi gün de farklıdır |
| `overlap(dayOfWeek, week)` | `HOURS_OVERLAP` yazısı; saat ekleri `Formats.timeAt`'ten gelir |

### Fiyatlar

- **`PriceInput.parse(yazı)`:** Tutar veya sorun (`empty`, `zero`, `invalid`) döndürür.

  | Yazı | Sonuç |
  |---|---|
  | "1500", "1.500", "1500," | 1500 |
  | "1.500,50", "1500,5", "1500.50" | 1500,5 |
  | "0", "0,00" | `zero` |
  | "1.5000", "1,500", "0.500", ",5", "1500.", 9 haneli tutar | `invalid` |

  Nokta, arkasındaki gruplar tam üç haneyse binler ayırıcısı, sonda bir veya iki hane varsa kuruş ayırıcısıdır.
- **`PriceField(label, controller, {helper, error, onChanged})`:** İpucu "TL", ondalıklı sayı klavyesi, yalnız `0-9.,`. Yapıştırılan "1.500 TL" "1.500" olur.
- **Değişiklik:** Alanlar yazı olarak değil tutar olarak karşılaştırılır; "1.500,00" kayıtlı 1500'den farklı değildir.
- **Çiftin hatası:** Hatalar `FormErrors`'ta dört fiyatın kendi adıyla durur; ortak yazı her çizimde iki alanın hatasından bulunur ve çiftin altına yazılır, hatalı alanlar `error: ''` alır. Böylece iki alan boşken biri dolarsa yazı diğerinin yazısına döner.
- **`PitchProvider.updatePrices(prices)`:** Cevabı 14'teki `photoIds` kuralıyla yazar ve hatayı fırlatır; kaydetmenin durumu, Bilgiler'deki gibi sekmenin kendi `FormProvider`'ındadır (07). Bilgi kutusu `pricesMissing`'e bakar, alanlara değil.

### Hataların gösterilmesi

Yazılar docs/05 Ekran 19'dadır. Tabloda olmayan hatalarda 05'teki genel kural geçerlidir.

| Nerede | Hata | Görünüm |
|---|---|---|
| Telefonda | Saati olmayan gün, boş veya geçersiz fiyat, seçilmemiş akşam | Alanın altında; istek gitmez |
| Çalışma saatleri | `HOURS_OVERLAP` | 7 günün altında, `WeekText.overlap` |
| | `START_DATE_PAST` | Başlangıç tarihi alanında, `fieldErrors`'daki yazı |
| | `PITCH_HAS_BOOKINGS` | Çakışma penceresi; form değişmez, şerit çıkmaz |
| Fiyatlar | `fieldErrors` | Alanın çiftinde |

Günlerin çakışması telefonda hesaplanmaz; kural yalnız backend'dedir.

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. `WeekText`, `PriceInput` ve testlerini yaz.
   - Kontrol: `flutter test test/core` → geçer
2. Modeli, repository işlevlerini, `WorkingHoursProvider`'ı ve `updatePrices`'ı yaz.
   - Kontrol: `flutter analyze` → sorun yok
3. `DayHoursRow`'u galeriye ekle; `HoursForm`'u, gün penceresini ve Çalışma saatleri sekmesini yaz.
   - Kontrol: `flutter test test/widgets/gallery_test.dart test/screens/pitch/hours_tab_test.dart` → geçer
4. `PriceField`'ı ve Fiyatlar sekmesini yaz; 14'ün geçici görünümlerini kaldır.
   - Kontrol: `flutter test test/screens/pitch` → geçer
5. Uygulamayı çalışan backend'le bir sahip ve çalışan hesabıyla dene.
   - Kontrol: `flutter test` → bütün testler geçer; 9. bölümdeki telefon maddeleri geçer

## 7. Uç durumlar

- **İleri tarihli değişikliğe ek yapma:** O tarih seçilince liste önceki değişikliği gösterir; yeni gün onun üstüne eklenir, önceki değişiklik korunur.
- **Seçilen tarihten sonraki değişiklik:** Kayıt onu silmez, kendi tarihinde yine geçerli olur (11). Bilgi kutusu, yeni saatlere göre farkını yeniden yazar.
- **`current` yok, `upcoming` var:** "Bugün" seçiliyken yedi günde "Seç", üstte "pazartesi–pazar …" kutusu durur.
- **Değişmeyen gün araya girerse:** Kutuda günler birleştirilmez: "pazartesi 16:00–00:00, çarşamba–pazar 16:00–00:00".
- **Ekran açıkken gece yarısı geçerse:** "Bugün" `null` gönderildiği için yeni güne yazılır. Seçilmiş ve geçmişte kalmış tarih `START_DATE_PAST` alır.
- **Fotoğraf yüklenirken saat kaydetme:** `PitchProvider.refresh()` fotoğraf işlemi bitince çalışır (14); atlanırsa saha durumu eski kalır.
- **Çakışma penceresinden dönünce:** Saha ve saatler yenilenir, değiştirilen günler kalır.
- **Seçim pencereleri:** Saat 0 geçerli bir seçimdir; `null` ile karıştırılmaz.
- **Dar ekran ve büyük yazı:** Gün adı, "Değişti" ve saat 320 genişlikte yan yana sığmaz. Ad ve etiket `Wrap` içindedir; `Row` taşar.
- **Kayıttan sonra formu sıfırlama:** Cevap `setData` ile yazıldıktan sonra değiştirilen günler boşaltılır, tarih kalır; çıkış onayı çıkmaz.

## 8. Sınırlar

- İleri tarihli değişikliği silen düğme ve tek güne özel saat eklenmez.
- Çalışana Fiyatlar sekmesi açılmaz.
- Günün açık saatleri ve bir saatin fiyatı telefonda hesaplanmaz.
- Fiyat geçmişi ve ileri tarihli fiyat eklenmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → 14'ünkiler dahil bütün testler geçer
- [ ] `week_text_test` (FR-16):
  - Değişiklik yazısı: art arda dört gün, tek gün, kapalı gün, araya giren değişmeyen gün, `current` yokken yedi gün
  - 1 Ocak'ta değişip 1 Şubat'ta geri dönen saatler iki yazı verir; öncekiyle aynı olan değişiklik yazı vermez
  - "Kapanış ertesi gün, cumartesi 02:00.", pazarda "… pazartesi 00:00.", "24 saat açık.", aynı gün kapanışta `null`
  - Cuma ve pazar için çakışma yazıları, saat ekleriyle
- [ ] `price_input_test`: 5. bölümdeki tablonun her satırı; 1500 → "1500", 1250,5 → "1250,50"
- [ ] `hours_tab_test`:
  - Cuma değişir, 1 Ocak seçilir, kaydedilir: gövde 11'deki biçimdedir, kutu çıkar, tarih seçili kalır. Ardından cumartesi değiştirilip kaydedilince gövdede cumanın yeni saati de vardır (FR-16)
  - 1 ve 20 Ocak'ta değişen saatlerde 31 Aralık bugünküleri, 19 Ocak ilk değişikliği, 20 Ocak ikincisini gösterir; değiştirilmiş gün tarih değişince kalır
  - 1 Ocak seçilip eski saatler girilince değişiklik geri alınır ve kutusu kalkar; hiçbir gün değişmeden kaydetmek istek göndermez (FR-16)
  - Saati olmayan sahada tek gün girip kaydetmek istek göndermez; "Bütün günlere uygula" yedi günü doldurur; kapalı günde açılış ve kapanışa dokunulmaz; "Bugün" `null` gönderir
  - Dünkü güne dokunulmaz; `HOURS_OVERLAP` ve `START_DATE_PAST` yerinde yazar, ilgili değer değişince kalkar
  - Saatler yüklenemezse sekmede "Yeniden dene" çıkar ve yedi günü yükler
  - Çakışma penceresi FR-21'deki kaydı gösterir; rezervasyona gidip dönünce değiştirilen gün kalır, diğer günler yenilenir
  - Kaydetme sürerken geri tuşu, sekmeler ve günler çalışmaz; bağlantı hatasında "Yeniden dene" aynı isteği gönderir
  - Gün eski değerine dönünce "Değişti" kalkar; yalnız bakılıp "Tamam" denen gün, tarih değişince o tarihin saatini gösterir; yalnız tarih seçilmişken geri tuşu sormadan kapatır; değişen gün varken çıkış onayı "Çalışma saatlerinde…" ile açılır
  - Fotoğraf yüklenirken kaydedince saha durumu, yükleme bitince yenilenir
  - Çalışan yüklerken veya kaydederken `OWNER_SUSPENDED` gelirse iki sekmede de askı görünümü durur, şerit çıkmaz (FR-70)
- [ ] `prices_tab_test` (FR-17, 19):
  - Boş form istek göndermez, üç hata yazar; tek alan dolunca yazı diğerininkine döner; 0 ve 9 haneli fiyatın yazıları ayrıdır
  - Kaydedince gövde 10'daki biçimdedir, uyarı kutusu kalkar, Bilgiler sekmesindeki durum değişir
  - Kayıtlı fiyatlar "1500" ve "1250,50" biçiminde gelir; "1.500,00" yazmak çıkış onayı açtırmaz
  - Fiyat alanına yalnız rakam, nokta ve virgül yazılır: "1.500 TL" yazınca "1.500" kalır
  - 360 × 480 ekranda sayfa ilk hatalı çifte kayar
- [ ] Çalışan Fiyatlar sekmesini görmez (FR-10)
- [ ] İki sekme ve pencereleri 320 × 480, 360 × 640 ve 1000 × 700 boyutlarda, 2 kat yazı boyutunda ve iki temada taşmaz (FR-65)
- [ ] Telefonda: sahip yeni sahaya saat ve fiyat girer, saha "Yayında" olur; çalışan cumayı ileri bir tarihten değiştirir. Türkçe klavyede fiyat alanına kuruş yazılabilir

## 10. Çıktılar

- Saha düzenle'nin çalışan Çalışma saatleri ve Fiyatlar sekmeleri
- İleri tarihli değişikliklerin kutusu ve çakışan rezervasyonların listesi
- Diğer ekranların kullanacağı tutar alanı
