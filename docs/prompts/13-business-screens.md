# [13] İşletme Ekranları

## 1. Amaç ve kapsam

- **Hedef:** İşletme sahibi başvurusunu telefondan gönderir, durumunu izler, reddedilirse düzeltip yeniden gönderir, onaydan sonra işletme bilgilerini değiştirir. Yönetici başvuruları onaylar veya reddeder, işletmeleri listeler ve arar; bekleyen başvuru sayısını alt menüde görür.
- **Karşılanan gereksinimler:** FR-11, FR-12, FR-68, FR-69, FR-70, FR-75 (işletme bölümü)
- **Kapsam dışı:**
  - Takvim ekranı → 16; "Takvimi aç" o zamana kadar geçici ekran açar
  - Başvuru sonucunun bildirimi ve telefon bildirimi → 38
  - Şikâyetler rozeti → 35; okunmamış bildirim rozeti → 38
  - Saha arama'daki il ve ilçe filtresi → 20

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/07-account-screens.md`, `09-business-api.md`, `10-pitch-api.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `ApiClient`, `SessionProvider.updateUser`, `MenuBadgeProvider`, `AppShell`, `AppRoutes`, `screenBuilders`, `LoadProvider`, `RefreshOnReturn`
  - 05 → `FormBody`, alanlar, `StatusCard`, `InfoCard`, `AppTabs`, `SearchField`, `PagedProvider`, `PagedList`, pencereler, `SheetMessage`, `AppStrip`, `FormErrors`, `Formats`
  - 07 → `SessionUser`, `FormProvider`, `FormSender`, `FieldRules.phone`, `Countdown.now`, `FakeApi`; Hesabım'daki "İşletmem" satırı bu ekranı açar
  - 09 → il ve ilçe listesi, işletme ve yönetici adresleri, hata kodları
  - 10 → işletme ayrıntısındaki `pitches`
- **Diğer modüllere verdikleri:**
  - `ProvinceRepository`, `showProvinceSheet` → 20, 28
  - `Debouncer` → 20, 34
  - `Formats.today()` → bugünün tarihini kullanan ekranlar
  - `FormAnchors` → 14, 15, 22, 28
  - `EditGuard` → 14, 15, 28; `FormSkeleton` → 14
  - `PitchStatus`, `PitchStatusTag` → 14
  - `badgeSources`, `MenuBadgeProvider.refresh()` → 35, 38
  - `showReasonSheet` → 23
  - Karar akışı → 34, 35; bekleyip sonra dolan pencere → 35

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | 2. Alt menü (rozetler), Ortak bileşenler (alanlar, İşletme kartı, pencereler), 4. Ortak durumlar, Ekran 16, Ekran 22; Ekran 7'nin il ve ilçe pencereleri, Ekran 18'in durum etiketleri |
| [docs/02](../02-functional-requirements.md) | FR-11, FR-12, FR-68 – FR-70, FR-75 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Mobil), 5. API ve hata kuralları (Mobil istekler dahil) |
| [docs/06](../06-authentication-authorization.md) | 1. Roller, 2. Hesap durumları |
| [09](09-business-api.md) | 5. Teknik sözleşme |
| [10](10-pitch-api.md) | 5. Teknik sözleşme: işletme ayrıntısına eklenen sahalar, `PitchStatus` |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `lib/core/business_rules.dart` | yeni | İşletme formunun alan kontrolleri |
| `lib/core/formats.dart` | değişecek | `today()` |
| `lib/core/debouncer.dart` | yeni | Yazma bitince çalışan 0,4 saniyelik bekleme |
| `lib/core/routing/screen_builders.dart` | değişecek | `/business`, `/account/business`, `/businesses` |
| `lib/models/business.dart`, `business_summary.dart`, `business_detail.dart`, `province.dart`, `pitch_status.dart` | yeni | 09 ve 10'un cevapları |
| `lib/models/json_time.dart` | yeni | `readTime(metin)`: backend'in zamanını okur, okunamazsa `ServerError` fırlatır |
| `lib/models/session_user.dart` | değişecek | `approved()`: aynı kişinin işletmesi onaylanmış hâli |
| `lib/repositories/province_repository.dart` | yeni | İl ve ilçe listesi, bellekte |
| `lib/repositories/business_repository.dart`, `business_admin_repository.dart` | yeni | Sahibin ve yöneticinin adresleri |
| `lib/providers/business_provider.dart`, `businesses_provider.dart`, `business_detail_provider.dart` | yeni | Ekranların ve pencerenin durumu |
| `lib/providers/menu_badge_provider.dart` | değişecek | `badgeSources`, `refresh()` |
| `lib/widgets/app_shell.dart` | değişecek | Rozetleri yenileme |
| `lib/widgets/layout/form_anchors.dart` | yeni | İlk hatalı alana kaydırma |
| `lib/widgets/layout/edit_guard.dart` | yeni | Kaydedilmemiş değişiklikte çıkış onayı |
| `lib/widgets/states/form_skeleton.dart` | yeni | `FormSkeleton`: form sayfasının dört alanlık iskeleti |
| `lib/widgets/sheets/reason_sheet.dart` | yeni | `showReasonSheet`: gerekçe isteyen onay penceresi |
| `lib/widgets/business/business_card.dart`, `pitch_status_tag.dart` | yeni | İşletme kartı; sahanın durum etiketi |
| `lib/screens/place_sheets.dart` | yeni | `showProvinceSheet`: "İl seç" penceresi |
| `lib/screens/business/business_screen.dart`, `business_form.dart` | yeni | Ekran 16 |
| `lib/screens/business/businesses_screen.dart`, `business_sheets.dart` | yeni | Ekran 22, işletme ve karar pencereleri |
| `lib/app.dart`, `lib/main.dart` | değişecek | `ProvinceRepository`; `badgeSources`'un verilmesi |
| `test/support/fake_api.dart`, `test_app.dart` | değişecek | 5. bölümdeki test desteği |
| `test/support/business_json.dart` | yeni | 09'un örnek cevapları |
| `test/support/gallery.dart`, `test/widgets/gallery_test.dart` | değişecek | İşletme kartı |
| `test/core/formats_test.dart`, `test/models/session_user_test.dart` | değişecek | `today()`; `approved()` |
| `test/core/business_rules_test.dart`, `test/core/debouncer_test.dart`, `test/models/business_test.dart`, `test/providers/menu_badge_test.dart`, `test/screens/business/` | yeni | 9. bölümdeki testler |

## 5. Teknik sözleşme

- **Paketler, ortam değişkenleri, migration:** Yok.
- **API:** Yeni adres yok; [09'un 5. bölümündeki](09-business-api.md#api) adresler kullanılır. İşletme ayrıntısındaki `pitches` 10'dadır.

### Repository'ler

| Sınıf | Metotlar |
|---|---|
| `ProvinceRepository` | `all()` → iller, ilçeleriyle. İlk istekten sonra bellekten verir; istek düşerse sonraki çağrı yeniden ister |
| `BusinessRepository` | `get()` (204 → durumu `none` olan `Business`), `apply(form)`, `update(form)` |
| `BusinessAdminRepository` | `list(status, search, page)`, `pendingCount()`, `detail(id)`, `approve(id)`, `reject(id, reason)` |

- `ProvinceRepository` uygulama boyunca tektir ve `app.dart`'ta verilir; diğer ikisini ekranın provider'ı oluşturulurken `ApiClient`'tan üretilir.
- `update` vergi numarasını göndermez. `list` arama boşsa `search` parametresini eklemez.
- Modellerin `fromJson`'ı beklenmeyen veride `ServerError` fırlatır.

### Ekran 16: İşletmem

- **`BusinessProvider`:** `LoadProvider<Business>`; `apply(form)` ve `update(form)`. `Business.status`: `none`, `pending`, `rejected`, `approved`.
- **Gönderme:** İsteğin sürmesini ve alan hatalarını, `BusinessForm`'un durumundaki `FormProvider` tutar. İstek `FormSender.send` ile gönderilir; bilgi şeridi ve ilk hatalı alana kaydırma ona verilen işlevin içindedir, "Yeniden dene"den sonra da çalışır.
- **Form nerede açılır:** `/business` onaylanmamış, `/account/business` onaylı sahibindir. `/business`'ta `approved` gelirse form çizilmez, iskelet kalır ve `session.updateUser` onayı işler; 04'teki kuralla Takvim açılır. Ekran, `AppLifecycleListener.onResume`'da da `refresh()` çağırır; başvuru sonucunun telefon bildirimine dokunan kişi ekranın eski hâlini görürdü. İstek sürerken oturum değiştiyse onay yazılmaz.
- **`BusinessForm`:** Durumlu bileşen; `key`'i başvurunun durumudur, durum değişince baştan kurulur.

  | Konu | Kural |
  |---|---|
  | Değişiklik var mı | Gönderilecek değerler (baştaki ve sondaki boşluk atılmış) kayıtlı değerlerden farklıysa vardır |
  | Yenileme | Değişiklik yoksa form yeni değerlerle dolar, varsa yazılanlar kalır |
  | Telefonun türü | Saklanmaz. Kayıtlı numara `+905` ile başlıyorsa veya numara yoksa cep telefonu, değilse sabit hat seçili gelir |
  | İl değişince | İlçe boşalır; aynı il yeniden seçilirse kalır |
  | Geri tuşu | Yalnız `/account/business`'ta `EditGuard` |

- **`EditGuard(text)`:** Form, değişiklik ve istek durumunu `report({dirty, busy})` ile bildirir; `report`, `build` sırasında çağrılırsa `assert` ile durur. `canLeave(context)`: istek sürüyorsa `false`; değişiklik yoksa `true`; varsa docs/05'teki çıkış onayını `text` açıklamasıyla açar ve cevabı döndürür. `text` sonradan değiştirilebilir; sekmeli ekran onu seçili sekmeye göre verir. `EditGuardScope(guard, child)` bunu `PopScope`'a bağlar; iç başlığın geri simgesi `Navigator.maybePop` çağırır.
- **İşlem cevabı:** Gönderme ve kaydetme cevabı `setData` ile yazılır.
- **`BusinessRules`:** `name`, `phone(değer, {mobile})`, `place(il, ilçe)`, `address`, `taxNumber`; docs/05'teki hata yazısını veya `null` döndürür. Cep telefonunda `FieldRules.phone` kullanılır. Kurallar 09'un doğrulama tablosuyla aynıdır.
- **Hata alanları:** `name`, `phone`, `districtId`, `address`, `taxNumber`. İl ve ilçe `districtId` anahtarını paylaşır; yazı `FieldPair.error`'da, kenar ilgili `SelectField`'da (`error: ''`) durur.
- **`FormAnchors(alanlar)`:** `key(alan)` alanın `GlobalKey`'ini verir; `showFirst(errors)` sıradaki ilk hatalı alanı gösterir, `show(alan)` verilen alanı. İkisi de `Scrollable.ensureVisible`'ı önce `keepVisibleAtEnd`, sonra `keepVisibleAtStart` ile çağırır; ilki aşağıda, ikincisi yukarıda kalan alana kaydırır. Hata yazıları çizildikten sonra (`addPostFrameCallback`) çalışır. Telefondaki kontrolden sonra da backend'in `fieldErrors`'ından sonra da çağrılır.

| Kod | Görünüm |
|---|---|
| `VALIDATION_FAILED`, `TAX_NUMBER_IN_USE`, `districtId`'li `NOT_FOUND` | `fieldErrors` alanlara yazılır |
| `APPLICATION_NOT_EDITABLE` | Yazı çıkmaz; `load()` çağrılır, ekran başvurunun son hâlini gösterir |

### Ekran 22: İşletmeler

- **`BusinessesProvider(repository, status)`:** Bir sekmenin `PagedProvider`'ı; ekran üç tane oluşturur. `search(metin)`, `approve(id)`, `reject(id, gerekçe)`. Son ikisi kartı `remove(id)` ile kaldırır; `APPLICATION_ALREADY_DECIDED` gelirse hata fırlatmaz, `false` döndürür. Sekme ilk seçildiğinde `load()`, sonraki seçilişlerinde `refresh()`. Ekrana dönünce yalnız açık sekme yenilenir. Kaydırma yeri 05'teki `PagedList` kuralına uyar; Onaylı sekmesinde `top` 10'dur.
- **Arama:** `Debouncer` bekleyince Onaylı sekmesi `load()` ile yüklenir. Metnin boşlukları atılmış hâli değişmediyse istek gitmez. Sekme değişince arama metni kalır. "2 işletme bulundu" sayısı `totalItems`'tır; yalnız arama ve sonuç varken görünür.
- **`Formats.today()`:** `Countdown.now`'un Türkiye tarihi; saati 00:00'dır. `submittedAt` ve `decidedAt` önce `Formats.turkey` ile çevrilir, kartta `Formats.date`, pencerenin notunda `Formats.dateAt` ile yazılır; ikisinin `today`'i budur.
- **İşletme penceresi:** `showAppSheet` ve `SheetFrame`. `BusinessDetailProvider` pencereyle oluşur ve kapanır. İçeriği sekme değil, ayrıntıdaki `status` belirler; beklerken sekmenin pencere türü kullanılır. Açılmadan önce arama alanının odağı bırakılır; yoksa pencere kapanınca klavye geri gelir. Pencere, basılan düğmeyi ve durumun sekmeninkinden farklı olup olmadığını döndürür:

  | Sonuç | Ekran ne yapar |
  |---|---|
  | onayla, reddet | Pencere kapandıktan sonra karar penceresini açar |
  | takvim | `context.push(AppRoutes.businessCalendar(id))` |
  | düğmesiz kapandı | Hiçbir şey |
  | durum farklı ve karar verilmedi (karar penceresinde vazgeçmek dahil) | Listeyi ve rozeti ayrıca yeniler |

- **`showReasonSheet(context, başlık, metin, onay düğmesi, onConfirm(gerekçe), {hint, info, errorText})`:** `showConfirmSheet`'i, `extra`'sında 500 karakterlik "Gerekçe" alanı ve altında `info` bilgi kutusuyla açar; bağlantısı "Vazgeç"tir. Alanın `controller`'ı kendi durumlu bileşenindedir (05). Gerekçenin başındaki ve sonundaki boşluk atılır; boşsa istek gitmez, alanda "Gerekçeyi yaz." çıkar ve yazınca kalkar. Backend'in `reason` hatası da alanda görünür.
- **Karar penceresi:** Onay `showConfirmSheet`, ret `showReasonSheet` ile sorulur. Başarıda rozet yenilenir ve bilgi şeridi çıkar.
- `APPLICATION_ALREADY_DECIDED` başarı gibi işlenir, yalnız şeridin yazısı değişir (docs/05 Ekran 22). `VALIDATION_FAILED`'ın `reason` yazısı metin alanına yazılır.
- **`PitchStatus`:** 10'daki dört kod ve Türkçe adı. `PitchStatusTag(status)` onu docs/05 Ekran 18'deki tonla çizer.

### Menü rozeti

- `badgeSources`: `Visitor` → ekran adresi → sayıyı getiren işlev. Bu prompt tek satır yazar: `admin` → `/businesses` → `pendingCount()`. 35 ve 38 yalnız satır ekler.
- `MenuBadgeProvider(session, api, {required sources})`; `refresh()` o anki kişinin sayılarını ister. Hata sessizdir, eski sayı kalır. İstek sürerken oturum değiştiyse veya yeniden `refresh()` çağrıldıysa sonuç yazılmaz.
- `AppShell` durumlu bileşen olur ve docs/05'in 2. bölümünde yazan anlarda `refresh()` çağırır: ilk çizimden sonra, `Visitor` veya seçili menü değişince, `RefreshOnReturn` ile ve `AppLifecycleListener.onResume`'da. `Visitor` değişince yönlendirme `AppShell`'i baştan kurar; ayrıca karşılaştırılmaz. Zamanlı sorgu yoktur.

### Test desteği

- `FakeApi.when(metot, adres, durum, gövde)`: aynı isteğe her seferinde verilen cevap; sıradaki cevapları tüketmez. `requests` sorgu parametrelerini de tutar.
- `TestApp({badges})`: varsayılanı boştur; rozeti sınamayan testlerde fazladan istek gitmez. `reopen(tester)` uygulamayı arkaya gönderip öne getirir.

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. Modelleri, üç repository'yi, `Debouncer`'ı, `BusinessRules`'u, `Formats.today`'i ve testlerini yaz.
   - Kontrol: `flutter test test/core test/models` → geçer
2. Test desteğini genişlet; `badgeSources`, `refresh()` ve `AppShell` değişikliğini yaz.
   - Kontrol: `flutter test test/providers test/core` → geçer
3. `FormAnchors`, `EditGuard`, `BusinessProvider` ve İşletmem ekranını yaz, `screenBuilders`'a iki adresle ekle.
   - Kontrol: `flutter test test/screens/business/business_screen_test.dart` → geçer
4. `BusinessCard`'ı galeriye ekle; İşletmeler ekranını sekme, arama ve listeyle yaz.
   - Kontrol: `flutter test test/widgets/gallery_test.dart test/screens/business/businesses_screen_test.dart` → geçer
5. İşletme penceresini ve karar pencerelerini yaz.
   - Kontrol: `flutter test test/screens/business` → geçer
6. Uygulamayı çalışan backend'le bir sahip ve yönetici hesabıyla dene.
   - Kontrol: `flutter analyze` → sorun yok; `flutter test` → bütün testler geçer; 9. bölümdeki telefon maddeleri geçer

## 7. Uç durumlar

- **Onay, sahip ekrandayken gelirse:** Ekran yenilenince Takvim açılır; yarım kalan form sorulmadan kapanır.
- **Aynı başvuru iki telefonda:** İkinci gönderme `APPLICATION_NOT_EDITABLE` alır; ekran "İnceleniyor" hâline geçer, hata yazmaz.
- **Formda yalnız boşluk eklendi:** Değişiklik sayılmaz, geri tuşu sormadan kapatır.
- **Kaydettikten sonra geri:** Kayıtlı değerler cevaptan alınır; çıkış onayı çıkmaz.
- **`report`'un zamanı:** Alanı veya kayıtlı bilgiyi değiştiren kareden sonra çağrılır (`addPostFrameCallback`); kayıtlı bilgi `didUpdateWidget`'ta, yani `build` sırasında değişir.
- **Oturum düşerken yarım form:** Giriş açılır, çıkış onayı sorulmaz.
- **Sayı klavyesi:** Yapıştırılan harf vergi numarasında silinmez; "Yalnız rakam yaz." görünür. Telefon alanı rakam olmayanı atar.
- **Gerekçe alanı:** Denetleyicisi `extra`'ya verilen durumlu bileşendedir (05, Penceredeki yazı alanı).
- **Karar verilirken liste:** Kart, liste cevabı beklenmeden kalkar; yenileme düşse de geri gelmez.
- **Son kart kalkınca:** Boş durum görünür; devamı varsa ilk sayfa yüklenir.
- **Reddedilen sekmesinde yeniden gönderilmiş başvuru:** Pencere bekleyen başvuru gibi açılır ve karar verilebilir; kapanınca liste yenilenir.
- **Uzun işletme adı:** Kartta tek satırdır; pencere başlığında ve şeritte alt satıra geçer. Kısa ekranda pencere başlığı docs/05'teki sınırda kendi içinde kayar.
- **Testte düğme:** `FormBody` ekran dışındaki ana düğmeyi çizmez; test önce kaydırır. Alana yazdıktan sonra `pumpAndSettle` beklenmezse alan kendini gösterirken sayfayı geri kaydırır.

## 8. Sınırlar

- Yönetici işletme bilgisini değiştiremez, onayı geri alamaz; böyle düğme eklenmez.
- Başvuru taslağı telefona kaydedilmez.
- İl ve ilçe listesi uygulamaya gömülmez, backend'den gelir.
- Rozet için zamanlı sorgu ve ayrı bir bağlantı kurulmaz.
- Sahalar, Takvim ve Bildirimler ekranlarının içeriği yazılmaz.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → bütün testler geçer
- [ ] `business_rules_test` (FR-11): docs/05 Ekran 16'daki her hata yazısı; 850'li numara sabit hatta geçerli, cep telefonunda hatalıdır; 30 hane geçerli, 31 hane hatalıdır
- [ ] `formats_test`: saat `2026-12-31T21:30:00Z` iken `today()` 1 Ocak 2027'dir; telefonun saat dilimi sonucu değiştirmez
- [ ] `debouncer_test` (FR-75): art arda çağrıların yalnız sonuncusu, 0,4 saniye sonra çalışır; `cancel` bekleyeni atar
- [ ] `business_test`: beş cevap okunur; bekleyen işletmenin zamanı gönderilme, diğerlerininki karar zamanıdır; eksik alan, bilinmeyen durum ve okunamayan zaman → `ServerError`
- [ ] `business_screen_test` (FR-11, 12, 68):
  - 204 → boş form; boş gönderme istek göndermez, beş hata yazar ve ilk alan görünür
  - Tür değişince numara kalır, hatası ve ipucu değişir
  - İl seçilmeden ilçe açılmaz; il listesi gelmezse "Yeniden dene" yükler, ikinci açılışta istek gitmez; il değişince ilçe boşalır
  - Gövde 09'daki biçimdedir; `TAX_NUMBER_IN_USE` alana yazılır; bağlantı hatasında "Yeniden dene" aynı isteği gönderir, istek sürerken düğme ikinci istek göndermez
  - Backend'in reddettiği alan sayfanın yukarısında da aşağısında da kalsa sayfa ona kayar
  - Başarıda "İnceleniyor" ve bilgi kartı görünür, alan kalmaz
  - Reddedilende gerekçe ve dolu form görünür, vergi numarası değişir; `APPLICATION_NOT_EDITABLE` son hâli açar. Form doldurulurken başvuru başka telefondan gönderilip reddedildiyse form baştan kurulur
  - `/business`'ta `APPROVED` gelince form çizilmeden Takvim açılır
  - İstek sürerken oturum kapanıp başka hesap açılırsa gelen `APPROVED` yeni oturumu değiştirmez
  - Onaylıda vergi numarası pasiftir ve istekte gitmez; kaydedince bilgi şeridi ana düğmenin 12 üstündedir
  - Şeritteki "Yeniden dene" ile kaydedince de "Değişiklikler kaydedildi." çıkar
  - Değişiklik varken geri tuşu ve geri simgesi onay ister; kaydetme sürerken ikisi de çalışmaz; kaydettikten sonra sormadan kapatır
  - Yalnız boşluk eklemek onay açtırmaz; il değişikliği açtırır
  - Kaydederken 401 gelirse Giriş, çıkış onayı sorulmadan açılır
  - Başka menüye geçip dönünce yarım form kalır, yenileme düşerse hata görünmez; uygulama öne gelince de yenilenir
- [ ] `businesses_screen_test` (FR-69, 70, 75):
  - Üç sekme doğru `status` ile yüklenir; kartların üçüncü satırı ve etiketi docs/05'teki gibidir
  - İkinci sayfa kaydırınca gelir; sekme değişip dönünce kaydırma yeri kalır, arama değişince liste en üstten başlar
  - 0,3 saniye arayla yazılan iki metin tek istek gönderir; yalnız boşluk ve sondaki boşluk istek göndermez; sonuçsuz aramada arama alanı kalır
  - Pencere cevap gelmeden başlığıyla açılır; bağlantı hatasında "Yeniden dene" doldurur
  - Onay ve ret listeyi beklemeden kartı kaldırır, şeridi gösterir ve rozeti yeniler; boş gerekçe istek göndermez
  - `APPLICATION_ALREADY_DECIDED` → pencere kapanır, liste yenilenir, "Bu başvuru zaten sonuçlanmış."
  - Bekleyen sekmesinden açılan işletme onaylanmışsa sahaları görünür, kapanınca liste yenilenir. Reddedilen sekmesinden açılan başvuru yeniden gönderilmişse karar verilince liste bir kez, vazgeçilince de yenilenir
  - Arama alanı odaktayken liste kaydırılınca ve pencere açılınca klavye kapanır, pencere kapanınca geri gelmez
  - "Takvimi aç" → `/businesses/5/calendar`; geri tuşu aynı sekmeye döner
- [ ] `menu_badge_test` (FR-75): yönetici girişinde sayı görünür, 0 ise rozet yoktur; uygulama öne gelince yenilenir; 500 gelince eski sayı kalır; diğer rollerde `pending-count` istenmez; geç gelen cevap yenisinin yerini almaz; girişsiz kişi giriş yapıp aynı ekranda kalınca da istenir
- [ ] Oyuncu `/businesses` ve `/business` adreslerini açamaz, ilk ekranı açılır (FR-10)
- [ ] İki ekran ve bütün pencereleri 320 × 480, 360 × 640 ve 1000 × 700 boyutlarda, 2 kat yazı boyutunda, iki temada, 150 karakterlik adla ve klavye açıkken taşmaz; 1280 genişlikte Onaylı sekmesinin arama alanı ortadaki 600'de kalır (FR-65)
- [ ] Telefonda: yeni sahip başvurur; yönetici rozeti görür, gerekçeyle reddeder; sahip düzeltip yeniden gönderir; yönetici onaylar; sahip ekrana dönünce Takvim açılır (FR-11, 12, 69)

## 10. Çıktılar

- Çalışan İşletmem ve İşletmeler ekranları
- Yöneticinin alt menüsünde bekleyen başvuru sayısı
- Sonraki ekranların kullanacağı il ve ilçe listesi, bugünün tarihi, arama beklemesi, ilk hatalı alana kaydırma, çıkış onayı ve rozet kaynakları
