# [16] Takvim Ekranı

## 1. Amaç ve kapsam

- **Hedef:** Sahip ve çalışan, sahanın bir gününü saat saat görür; saat kapatır, açar ve telefon rezervasyonu girer. Yönetici aynı takvimi görür, değiştiremez.
- **Karşılanan gereksinimler:** FR-18 (gece saatlerinin yeri), FR-20, FR-21 (saat kapatma), FR-25, FR-26 (takvimin günleri), FR-27, FR-30, FR-43, FR-69, FR-70
- **Kapsam dışı:**
  - Rezervasyon ayrıntısı ve iptal → 23; o zamana kadar geçici ekran açılır
  - Çalışma saatleri ve fiyatlar → 15
  - Oyuncunun gördüğü saatler → 21

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/05-mobile-components.md`, `07-account-screens.md`, `12-calendar-api.md`, `13-business-screens.md`, `14-pitch-screens.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `LoadProvider` (`replacesData`), `RefreshOnReturn`, `AppRoutes`, `screenBuilders`
  - 05 → `MainHeader`, `InnerHeader`, `AppTabs`, `DayPicker`, `InfoBox`, `StatusView`, `SkeletonBox`, `AppRow`, `AppField`, `PhoneField`, `FieldPair`, `SelectField`, `showAppSheet`, `SheetFrame`, `showSelectSheet`, `showConfirmSheet`, `AppStrip`, `ActionState`, `FormErrors`, `Formats`
  - 07 → `FormProvider`, `FieldRules.phone`, `SessionUser` (rol), `Countdown.now`, `FakeApi`, `TestApp`
  - 12 → takvim adresleri ve hata kodları
  - 13 → `Formats.today()`; "Takvimi aç" düğmesi yöneticinin takvimini açar
  - 14 → `BookingConflict`, `showBookingConflicts`
- **Diğer modüllere verdikleri:**
  - Takvim'den açılan rezervasyon adresi ve dönünce yenilenen saatler → 23
  - `SlotText` ("az önce doldu" ve "artık seçilemez" yazıları), `writeTime` → 21
  - `screensWithoutCalendar`: sahip ve çalışanla başka ekranı deneyen testler

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | Ortak bileşenler (Gün seçici, Gün özeti, Saat satırı, Saat arası notu, Alan çifti, Çakışma penceresi), Yazım biçimleri, 4. Ortak durumlar, Ekran 17 |
| [docs/02](../02-functional-requirements.md) | FR-18, FR-20, FR-21, FR-25, FR-26, FR-27, FR-30, FR-43, FR-69, FR-70 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Mobil), 5. API ve hata kuralları, 7. Takvim ve süreler |
| [docs/06](../06-authentication-authorization.md) | 3. İşletme ve saha tablosu, 5. Duruma bağlı yetkiler |
| [12](12-calendar-api.md) | 5. Teknik sözleşme: API, Hata kodları, Doğrulama |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `lib/core/routing/screen_builders.dart` | değişecek | `/calendar`, `/businesses/:businessId/calendar` |
| `lib/core/slot_text.dart` | yeni | Bir saatin pencerelerdeki adı, fiyatı ve seçilememe nedenleri |
| `lib/core/field_rules.dart` | değişecek | `customerName` |
| `lib/models/json_time.dart` | değişecek | `writeTime`: "2026-12-28T17:00:00Z" |
| `lib/models/calendar.dart` | yeni | 12'nin cevapları: `CalendarData`, `CalendarPitch`, `CalendarDay`, `CalendarSlot`, `SlotType` |
| `lib/repositories/calendar_repository.dart` | yeni | 12'nin altı adresi |
| `lib/providers/calendar_provider.dart`, `calendar_day_provider.dart` | yeni | İşletmenin sahaları; seçili saha ve günün saatleri |
| `lib/widgets/text/note_text.dart` | değişecek | `textAlign` |
| `lib/widgets/calendar/day_summary.dart`, `slot_row.dart`, `slot_gap_note.dart` | yeni | Gün özeti, Saat satırı, Saat arası notu |
| `lib/screens/calendar/calendar_screen.dart`, `slot_list.dart` | yeni | Ekran 17 ve kayan saat listesi |
| `lib/screens/calendar/slot_sheet.dart`, `phone_booking_sheet.dart`, `close_slots_sheet.dart`, `reopen_slot_sheet.dart` | yeni | Saat penceresi, Telefon rezervasyonu, Saati kapat, Saat açılsın mı? |
| `test/support/gallery.dart`, `test/widgets/gallery_test.dart` | değişecek | Üç bileşen; saat satırının beş türü, başlamış ve başlamamış hâli |
| `test/support/calendar_json.dart`, `calendar_screen.dart` | yeni | 12'nin cevaplarının örnekleri; `openCalendar` |
| `test/support/test_app.dart` | değişecek | `screensWithoutCalendar`: Takvim'in adresleri geçici ekran açar |
| `test/support/pitch_screen.dart`, `test/screens/business/*`, `test/screens/pitch/*` | değişecek | `screenBuilders` yerine `screensWithoutCalendar`; yoksa sahibin ve çalışanın ilk ekranı Takvim'in istekleri bu testlere karışır |
| `test/models/calendar_test.dart`, `test/screens/calendar/calendar_screen_test.dart`, `calendar_layout_test.dart` | yeni | 9. bölümdeki testler |

## 5. Teknik sözleşme

- **Paketler, ortam değişkenleri, migration:** Yok.
- **API:** Yeni adres yok; [12'deki](12-calendar-api.md#api) adresler kullanılır.

### Modeller

| `CalendarDay` üyesi | Sonuç |
|---|---|
| `counts` | Gün özetinin sağındaki yazı; saat yoksa `null` |
| `gapBefore(i)` | Saat, öncekinin bitişinden sonra başlıyorsa saat arası notu, yoksa `null` |
| `current` | Bugünse en son başlamış saatin sırası, yoksa −1 |
| `startOptions` | Günün başlamamış saatleri. Dolu ve kapalı olanlar da vardır; çakışmayı backend söyler |
| `span(saat)` | O saatten başlayarak art arda kaç saat açık |

Saatler `Formats.turkey` ile Türkiye saatine çevrilir. Saatin geçip geçmediğine telefonun saatiyle bakılmaz, `started` kullanılır.

### Provider'lar

- **`CalendarProvider(businessId)`:** `LoadProvider<CalendarData>`. `businessId` `null` ise `/api/business/calendar`, doluysa yöneticinin adresi istenir. Sahası olmayan işletme boş durumdur; işletme adı (`businessName`) o durumda da okunur.
- **`CalendarDayProvider`:** `LoadProvider<CalendarDay>`; seçili sahayı ve günü tutar. Sahalar gelince ilk sahayla başlar. Sahalar gelmeden seçilen gün saklanır, istek sahalar gelince gider.

  | İşlem | Ne yapar |
  |---|---|
  | `select({pitch, day})` | Sahayı veya günü değiştirip `load()` çağırır; saha değişince gün, gün değişince saha korunur |
  | `close`, `reopen`, `addPhoneBooking` | İsteği gönderir, ardından `afterChange()`'i bekler; hatayı fırlatır. `OWNER_SUSPENDED`'da `CalendarProvider`'ı da yeniler |
  | `afterChange()` | İşlemden sonra `refresh()` çağırır. Bu yenileme başarısız olursa eski saatler kalmaz: `replacesData`, başarılı bir cevap gelene kadar `true` döner; işlemden önce gönderilmiş isteğin cevabı sayılmaz. `afterChange()` sürerken gelen `refresh()` yeni istek göndermez, onun bitmesini bekler |
  | `afterSheet()` | Pencere kapanınca çağrılır; son işlem başarısız olduysa `afterChange()` çağırır |

- **"Bugün" `null`'dır:** `date` gönderilmez, günü backend belirler. İlk cevap gelene kadar gün seçici `Formats.today()` ile, sonra cevaptaki `today` ile çizilir.
- **`DATE_OUT_OF_RANGE`:** Seçili gün "Bugün"e döner ve istek bir kez yinelenir.

### Ekran

- **Yetki:** İşlem yapılabilmesi için kişi yönetici değildir ve `ownerSuspended` `false`'tur. Artı simgesi, boş ve kapalı saate dokunma ve bilgi kutusunun ikinci cümlesi buna bağlıdır.
- **Yenileme:** `RefreshOnReturn` ve `AppLifecycleListener.onResume` iki provider'ı birden `refresh()` ile yeniler. Zamanlı sorgu yoktur.
- **Hatanın yeri:** `CalendarProvider` hatasında başlığın altını, `CalendarDayProvider` hatasında gün seçicinin altını hata görünümü kaplar.
- **Kaydırma:** Saat listesi `load()` sonrası ilk çiziminde `current` satırını üste getirir. `refresh()` sonrası kaydırmaz.
- **Kısa ekran:** 320 × 480'de askı kutusu varken ve pencerede klavye açıkken üst parçalar ekrana sığmaz. Başlıktan gün seçiciye kadar olan parçalar `LayoutBuilder` ile kalan yükseklikten 160 eksiğine sınırlanır ve kendi içinde kayar; 160, gün özetine ve saatlere kalır.

### Pencereler

- Saat penceresi yalnız seçilen satırı döndürür; ikinci pencereyi ekran açar.
- Telefon rezervasyonu `FormProvider`, Saati kapat `ActionState`, Saat açılsın mı? `showConfirmSheet` ile çalışır. İstek ve ardından gelen `afterChange()` aynı işlemin içindedir. Saatler yenilenmeden pencere kapanmaz; bu sürede geri tuşu da kapatmaz.
- Pencere kapanınca `afterSheet()` çağrılır.
- Müşterinin adı baştaki ve sondaki boşluk atılarak, telefonu `+90…` biçiminde gönderilir. Ad uzunluğu ve telefon önce telefonda kontrol edilir.
- **Bitiş seç:** 1'den `span(başlangıç)`'a kadar her saat bir seçenektir; gönderilen `hourCount` budur.

### Hataların gösterilmesi

Yazılar docs/05 Ekran 17'dedir. Tabloda olmayan hatalarda 05'teki genel kural geçerlidir.

| İşlem | Hata | Görünüm |
|---|---|---|
| Telefon rezervasyonu | `SLOT_TAKEN`, `SLOT_NOT_BOOKABLE`, `PITCH_NOT_PUBLISHED`, `PRICES_MISSING` | Pencerede hata yazısı |
| | `fieldErrors` | Alanın altında |
| Saat kapatma | `PITCH_HAS_BOOKINGS` | Pencere kapanır, saatler yenilenir, çakışma penceresi açılır |
| | `SLOT_NOT_BOOKABLE` | Pencere kapanır, saatler yenilenir, bilgi şeridi |
| Saat açma | `NOT_FOUND` | Açılmış sayılır |
| | `SLOT_NOT_BOOKABLE` | Pencere kapanır, saatler yenilenir, bilgi şeridi |
| Hepsi | `OWNER_SUSPENDED` | Pencere kapanır, iki provider yenilenir; şerit çıkmaz |

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. Modelleri, repository'yi ve model testini yaz.
   - Kontrol: `flutter test test/models/calendar_test.dart` → geçer
2. Üç bileşeni yaz, galeriye ekle.
   - Kontrol: `flutter test test/widgets/gallery_test.dart` → geçer
3. İki provider'ı, ekranı ve saat listesini yaz; iki adresi `screenBuilders`'a ekle.
   - Kontrol: `flutter analyze` → sorun yok
4. Dört pencereyi ve ekran testlerini yaz.
   - Kontrol: `flutter test test/screens/calendar` → geçer
5. Uygulamayı çalışan backend'le sahip, çalışan ve yönetici hesabıyla dene.
   - Kontrol: `flutter test` → bütün testler geçer; 9. bölümdeki telefon maddeleri geçer

## 7. Uç durumlar

- **Günler hızlı değişirse:** Yalnız son seçilen günün cevabı yazılır; önceki istek geç gelse de yok sayılır.
- **Arkada yenileme sürerken işlem yapılırsa:** İşlemden sonraki yenileme beklemeden gönderilir, işlemden önce istenen cevap yok sayılır. Yoksa açılan saat yeniden kapalı görünür.
- **İşlemden sonraki yenileme sürerken uygulama öne gelirse:** Araya ikinci bir yenileme girerse ilki yok sayılır. Pencere eski saatlerle kapanır, kaydolmuş rezervasyon da "az önce doldu" sanılır. `afterChange()` satırındaki kural bunun içindir.
- **Kaydın cevabı kaybolursa:** Telefon rezervasyonu bağlantı veya sunucu hatası aldıktan sonra yeniden denenir ve `SLOT_TAKEN` gelirse ilk istek kaydolmuş olabilir. Gün yenilenir; o saatte aynı müşteri adıyla `PHONE` kaydı varsa işlem başarılı sayılır, yoksa "az önce doldu" yazısı çıkar.
- **Kapatmanın cevabı kaybolursa:** Yeniden denemek güvenlidir; zaten kapalı saat kabul edilir (12).
- **İşlem oldu, saatler yenilenemedi:** Pencere kapanır, saatlerin yerinde hata görünümü durur. Eski saatler gösterilseydi kullanıcı aynı işlemi yeniden yapardı.
- **Gece yarısı geçerse:** "Bugün" seçiliyken yenileme yeni günü getirir; gün seçici ve "Bugün" yazısı da kayar.
- **Ekran açıkken saat başlarsa:** Eski satıra dokunup işlem yapılabilir; backend `SLOT_NOT_BOOKABLE` ile reddeder.
- **Çalışma saatleri arasında boşluk:** Bitiş seçenekleri boşluğu atlamaz.
- **Yönetici işletme adını beklerken:** Başlık "Takvim"dir; `/api/business/…` adreslerine istek gitmez.
- **Büyük yazı:** Saat sütunu sabit 40 kalırsa "20:00" iki satıra bölünür; genişlik yazı ölçeğiyle büyür.

## 8. Sınırlar

- Takvimden rezervasyon iptal edilmez; iptal rezervasyon ayrıntısındadır.
- Müşterinin telefonu takvimde gösterilmez.
- Haftalık görünüm, sürükleyerek saat seçme ve birden çok kapalı saati birlikte açma eklenmez.
- Bir saatin açık olup olmadığı ve fiyatı telefonda hesaplanmaz.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → önceki prompt'larınkiler dahil bütün testler geçer
- [ ] `calendar_test` (FR-18):
  - 00–02 ve 10–24 açık günde tek not vardır: "02:00–10:00 arası kapalı"; bitişik saatlerin arasında not yoktur
  - Uygulama ve telefon rezervasyonları birlikte sayılır, başlamış boş saat sayılmaz; hepsi başlamışsa yalnız rezervasyon sayısı yazar
  - `span` boşlukta ve gece yarısında durur
- [ ] `calendar_screen_test`, görünüm:
  - Önce sahalar, sonra ilk sahanın günü istenir; bugünde `date` gönderilmez, başka günde gönderilir (FR-26)
  - Sahalar gelmeden seçilen gün seçili kalır ve sahalar gelince istenir
  - Beş tür saat docs/05'teki başlık ve açıklamayla çizilir; ödeme bekleyen, başlamış boş ve başlamış kapalı saate dokunulmaz (FR-25)
  - Bugün açılınca en son başlamış saat üsttedir; saha değişince gün korunur; geç gelen eski gün yazılmaz
  - Ekrana dönünce ve uygulama öne gelince saatler yenilenir, kaydırma yeri kalır; yenilenemezse eski saatler kalır; gece yarısı geçtiyse "Bugün" yeni gündür
  - Ekran 10 dakika açık kalınca istek gitmez
  - Kapalı gün, saati girilmemiş saha, sahasız işletme (üç rolde), takvim ve gün hataları docs/05'teki gibidir (FR-64)
- [ ] `calendar_screen_test`, telefon rezervasyonu (FR-27, FR-30):
  - Boş form istek göndermez, iki hata yazar; dolu formun gövdesi 12'deki biçimdedir
  - İstek ve yenileme sürerken pencere kapanmaz; sonunda satırda müşterinin adı ve özette yeni sayı vardır
  - İşlemden sonraki yenileme sürerken uygulama öne gelirse saatler ikinci kez istenmez, pencere yeni saatlerle kapanır
  - `SLOT_TAKEN` yazısı çıkar, pencere kapanınca saatler yenilenir
  - Bağlantı hatasından sonraki `SLOT_TAKEN`'da saat aynı müşterininse pencere kapanır, başkasınınsa "az önce doldu" yazar
  - Yayında olmayan ve fiyatı eksik sahada satırın yerinde bilgi kutusu durur, "Saati kapat" kalır
- [ ] `calendar_screen_test`, kapatma ve açma (FR-20, FR-21):
  - 20:00'de bitişler 21:00, 22:00, 23:00 ve 00:00'dır; başlangıç değişince bitiş bir saat sonrasına döner; gövdede `startsAt` ve `hourCount` doğrudur
  - Çakışmada pencerenin yerine çakışma penceresi açılır; rezervasyona gidip dönünce saatler yenilenir
  - Kapatırken bağlantı yoksa pencere seçilen bitişle açık kalır ve hata yazar; yeniden denenir
  - `SLOT_NOT_BOOKABLE` bilgi şeridi çıkarır; açmada `NOT_FOUND` sessizce başarılıdır
  - Saat açılıp yenileme başarısız olursa hata görünümü durur, eski satır kalmaz
  - Arkadaki yenileme sürerken açılan saat, eski cevap geç gelse de "Boş" kalır
- [ ] `calendar_screen_test`, yetki (FR-69, FR-70):
  - Yönetici rezervasyona gider; boş ve kapalı saate dokunamaz, artı simgesi yoktur
  - Çalışan saat kapatırken `OWNER_SUSPENDED` gelirse pencere kapanır, askı kutusu çıkar, şerit çıkmaz; rezervasyona yine gidilir
- [ ] Ekran ve pencereleri 320 × 480, 360 × 640 ve 1000 × 700 boyutlarda, 2 kat yazı boyutunda, klavye açıkken, uzun saha adıyla ve iki temada taşmaz (FR-65)
- [ ] Telefonda: sahip telefon rezervasyonu girer ve üç saati kapatır, birini açar; çalışan dolu saati kapatmayı dener ve çakışmayı görür; yönetici İşletmeler'den aynı takvimi açar, geri tuşuyla döner

## 10. Çıktılar

- Üç rolün kullandığı çalışan Takvim ekranı
- Saat kapatma, açma ve telefon rezervasyonu pencereleri
- Rezervasyon ayrıntısına giden saat satırları
