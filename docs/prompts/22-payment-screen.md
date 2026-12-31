# [22] Ödeme Ekranı

## 1. Amaç ve kapsam

- **Hedef:** Oyuncu ayırdığı saatin ücretini 5 dakika içinde test kartıyla öder. Bağlantı kopsa da ödemenin sonucunu öğrenir; iki kez ödeme alınmaz.
- **Karşılanan gereksinimler:** FR-28 (geri sayım, çıkış onayı, saatin bırakılması), FR-29, FR-32, FR-33, FR-35, FR-36, FR-37, FR-38, FR-40
- **Kapsam dışı:**
  - Rezervasyon ayrıntısı ekranı → 23; o zamana kadar geçici ekran açılır
  - Ödemenin backend kuralları → 18

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/05-mobile-components.md`, `07-account-screens.md`, `13-business-screens.md`, `18-booking-payment-api.md`, `20-search-screen.md`, `21-pitch-screen.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `ApiClient`, `AppError`, `AppRoutes.payment`, `AppRoutes.booking`, `screenBuilders`
  - 05 → `InnerHeader`, `InfoBox`, `BookingCard`, `SectionTitle`, `AppField`, `PasswordField`, `FieldPair`, `CheckRow`, `SelectionBar`, `StatusView`, `SheetFrame`, `showAppSheet`, `showConfirmSheet`, `AppStrip`, `FormErrors`, `Formats`
  - 07 → `Countdown`, `FakeApi`, `TestApp`
  - 13 → `FormAnchors`, `Formats.today()`
  - 20 → `PinnedTop`
  - 18 → ödeme, sonuç sorma ve saati bırakma adresleri
  - 21 → `SlotHold`, `BookingRepository`; saha sayfası bu ekranı `extra: SlotHold` ile açar ve dönünce saatleri yeniler
- **Diğer modüllere verdikleri:** Kesinleşen rezervasyonun ayrıntısını açan geçiş → 23

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | 2. Alt menü: Ekranlar arası geçişler, Ortak bileşenler (Simgeli bilgi kutusu, Rezervasyon kartı, Parola alanı, Alan çifti, Onay kutusu, Seçim çubuğu, Test kartı satırı, Durum görünümü), 4. Ortak durumlar, Ekran 10 |
| [docs/02](../02-functional-requirements.md) | FR-28, FR-29, FR-32 – FR-40 |
| [docs/03](../03-technical-architecture.md) | 5. API ve hata kuralları: Mobil istekler, 8. Ödeme |
| [18](18-booking-payment-api.md) | 5. Teknik sözleşme: API, 7. Uç durumlar |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `lib/core/request_id.dart` | yeni | Ödeme denemesinin UUID'si |
| `lib/core/card_input.dart` | yeni | `DigitFormatter`, `CardRules` |
| `lib/core/countdown.dart` | değişecek | `startUntil(bitiş)` |
| `lib/core/routing/screen_builders.dart` | değişecek | `/bookings/:bookingId/payment` |
| `lib/models/payment_card.dart`, `payment_result.dart` | yeni | İstek gövdesi ve cevap |
| `lib/repositories/booking_repository.dart` | değişecek | `release`, `pay`, `paymentResult` |
| `lib/providers/payment_provider.dart` | yeni | Ekranın adımı, geri sayım, ödeme ve sonucu sorma |
| `lib/widgets/text/inner_header.dart` | değişecek | Geri simgesinin pasif ve görünmeyen hâli |
| `lib/widgets/states/status_view.dart` | değişecek | Yükleniyor işaretli hâli ve düğmenin altındaki bağlantı |
| `lib/widgets/fields/password_field.dart` | değişecek | Alan pasifken göster simgesi de pasif |
| `lib/widgets/payment/test_card_row.dart` | yeni | [05'in dağılımındaki](05-mobile-components.md#diğer-promptların-yazacağı-bileşenler) test kartı satırı |
| `lib/screens/payment/payment_screen.dart`, `payment_form.dart`, `test_cards_sheet.dart` | yeni | Ekran 10, form, Test kartları penceresi |
| `test/support/gallery.dart`, `test/widgets/gallery_test.dart` | değişecek | Test kartı satırı; iç başlığın pasif simgeli ve simgesiz hâli; bekleyen durum görünümü |
| `test/support/payment_screen.dart` | yeni | Saati saha sayfasından ayırıp Ödeme'yi açan yardımcı |
| `test/core/request_id_test.dart`, `test/core/card_input_test.dart`, `test/models/payment_card_test.dart`, `test/screens/payment/` | yeni | 9. bölümdeki testler: `payment_form_test`, `payment_pay_test`, `payment_result_test`, `payment_exit_test`, `payment_layout_test` |

## 5. Teknik sözleşme

- **Paketler, ortam değişkenleri, migration:** Yok.
- **API:** Yeni adres yok. [18'deki](18-booking-payment-api.md#api) `DELETE /api/bookings/{id}/hold`, `POST /api/bookings/{id}/payments` ve `GET /api/bookings/{id}/payments/{requestId}` kullanılır.
- **`RequestId.create()`:** `Random.secure()` ile sürüm 4 UUID üretir: 16 baytın 7.'sinin üst dört biti `4`, 9.'sunun üst iki biti `10` olur.

### Kart alanları

- **`DigitFormatter`:** Rakam olmayanı atar, ayracı kendisi koyar: kart numarası 16 rakam, dörderli; son kullanma 4 rakam, `AA/YY`; CVV 3 rakam. Ayraç, sonraki rakam yazılınca gelir. İmleç, solundaki rakam sayısına göre yerinde kalır. Dolu alanda araya yazılan rakam yok sayılır, sondakini silmez.
- **`CardRules`:** `holder`, `number` (16 rakam ve Luhn), `expiry(değer, bugün)`, `cvv`; hata yazısını veya `null` döndürür. Bugün `Formats.today()`'dir; içinde bulunulan ay geçerlidir.
- **`DigitFormatter.cardNumber`, `.expiry`, `.cvv`** alanların hazır biçimleridir.
- Dört alan da `secret`'tır (05). İstek gövdesine isim baştaki ve sondaki boşluklar atılarak, kart numarası boşluksuz yazılır.

### `PaymentProvider(hold)`

Ekranla yaşar. Geri sayım `hold.expiresAt`'e kadar sürer (`Countdown.startUntil`); saniyeye yuvarlanırsa süre ekranda erken biter.

| Adım | Görünüm | Geri tuşu |
|---|---|---|
| `form` | Form ve seçim çubuğu | Çıkış onayı; ödeme isteği sürerken işlemez |
| `asking` | "Ödemenin sonucunu soruyoruz" | İşlemez |
| `unknown` | "Ödemenin sonucu öğrenilemedi" | İşlemez |
| `expired` | "Süre doldu" | Saha sayfasına döner |
| `paid` | "Rezervasyonun kesinleşti" | İşlemez |

`pay` ve `askAgain`, formda kalındıysa nedenini (`PaymentProblem`: `fields`, `acceptance`, `notTaken`), görünüm değiştiyse `null` döndürür. Ekran buna göre hatalı alana kaydırır veya şeridi gösterir.

- **`pay(kart)`:** Önce alanları ve gerekiyorsa onay kutusunu kontrol eder; hata varsa istek gitmez. Her istekte yeni `requestId` üretir. İstek sürerken ikinci çağrı yok sayılır.

  | Cevap | Ne olur |
  |---|---|
  | 200 `SUCCEEDED` | `paid` |
  | 200 `DECLINED` | `form`; nedenin yazısı kart numarasının altında. Tanınmayan neden `CARD_DECLINED` sayılır |
  | `ConnectionError`, `ServerError` | `asking`; sonuç sorulur |
  | `BOOKING_ALREADY_PAID` | `paid` |
  | `HOLD_EXPIRED` | `expired` |
  | `NON_REFUNDABLE_NOT_ACCEPTED` | `form`; bilgi ve onay kutusu çıkar, `FormAnchors.show` onay kutusuna kaydırır |
  | `fieldErrors`'ta formdaki bir alan var | `form`; alanlara yazılır |
  | 401 | Adım değişmez, şerit çıkmaz; Giriş açılır |
  | Diğer `ApiError` | `form`; "Ödeme alınmadı." şeridi |

- **Sonucu sorma:** Son denemenin `requestId`'siyle sorulur. "Yeniden sor" `askAgain()`'i çağırır; o da aynı kimliği kullanır.

  | Cevap | Ne olur |
  |---|---|
  | 200 | `pay` gibi |
  | 404 ve diğer `ApiError` | `pay` gibi; 404'te "Ödeme alınmadı." şeridi |
  | `ConnectionError`, `ServerError` | 3 saniye sonra yeniden sorulur; ilk sorudan 30 saniye geçtiyse `unknown` |

- **Süre dolmuşsa:** `form`'a dönmesi gereken her durumda `expired` olur ve şerit çıkmaz.
- **`release()`:** Saati bırakır. `BOOKING_ALREADY_PAID` alırsa adım `paid` olur; diğer hatayı pencereye fırlatır.
- **Süre biterse:** Yalnız `form` adımında, ödeme ve bırakma isteği sürmüyorsa `expired` olur. Süren isteğin cevabı gelince yeniden bakılır.

### Ekran

- **Açılış:** `state.extra` bir `SlotHold` değilse `context.go(AppRoutes.pitches)` ile Saha arama açılır. Ayırmayı sonradan okuyan adres yoktur (18).
- **Yerleşim:** İç başlık ve test uyarısı `Scaffold` gövdesinin üstünde sabittir, altındaki form kayar. Bunu `PinnedTop` (20) sağlar: kısa ekranda ve klavye açıkken forma en az 120 yükseklik kalır, sığmayan üst parçalar kendi içinde kayar. Seçim çubuğu `bottomNavigationBar`'dadır; klavye açılınca onun arkasında kalır. Form kaydırılınca klavye kapanır.
- **Geri simgesi:** Ödeme isteği sürerken pasiftir; hangi sonuç görünümünde olmadığı docs/05 Ekran 10'daki tablodadır. `InnerHeader`'a bunun için `back` değeri eklenir: `normal` (verilmezse), `passive` (alan içi ipucu renginde, dokunulmaz), `none` (simge yok). `onBack` verilmez; dokununca telefonun geri tuşuyla aynı `PopScope` çalışır.
- **Geri sayım:** `Countdown.label` ile yazılır; her saniye yalnız bu yazı yeniden çizilir.
- **Form alanlarının `controller`'ları ve onay kutusu** `PaymentInputs`'tadır, o da ekranın `State`'indedir. Böylece sonuç sorulurken form kalksa da girilenler kaybolmaz.
- **Alan çiftinin hataları** alt alta iki satır yazılır; sayfa iki alanın hatasında da çiftin tamamına kayar.
- **`PopScope`:** `canPop` yalnız `expired` adımında `true`'dur.
- **Açık pencere:** Adım `form`'dan çıkınca ekran, açtığı pencereyi kapatır. Bırakma isteği sürüyorsa kapatmaz; o pencere cevap gelince kendisi kapanır.
- **Geçişler:** "Saati bırak" ve "Saha sayfasına dön" `context.pop()`; "Rezervasyonu gör" `context.pushReplacement(AppRoutes.booking(id))`; "Sahalara dön" `context.go(AppRoutes.pitches)`.

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. `RequestId`, `DigitFormatter`, `CardRules` ve testlerini yaz.
   - Kontrol: `flutter test test/core/request_id_test.dart test/core/card_input_test.dart` → geçer
2. Modelleri, repository metotlarını ve `PaymentProvider`'ı yaz.
   - Kontrol: `flutter analyze` → sorun yok
3. Test kartı satırını ve `InnerHeader`'ın iki yeni hâlini yaz, galeriye ekle.
   - Kontrol: `flutter test test/widgets/gallery_test.dart` → geçer
4. Formu, seçim çubuğunu ve Test kartları penceresini yaz; adresi `screenBuilders`'a ekle.
   - Kontrol: `flutter test test/screens/payment` → form ve ret testleri geçer
5. Sonuç görünümlerini, sonucu sormayı ve çıkış onayını yaz.
   - Kontrol: `flutter test` → bütün testler geçer
6. Uygulamayı çalışan backend'le dene.
   - Kontrol: 9. bölümdeki telefon maddeleri geçer

## 7. Uç durumlar

- **404'ten sonra istek backend'e geç ulaşırsa:** Ödeme alınmış olur. Oyuncunun ikinci denemesi veya saati bırakması `BOOKING_ALREADY_PAID` alır ve ekran rezervasyonun kesinleştiğini gösterir; ikinci ödeme alınmaz.
- **Süre ekranda dolmadan backend'de dolarsa:** Cevabın yolda geçirdiği süre kadar fark olur. Ödeme `HOLD_EXPIRED` alır, "Süre doldu" görünür.
- **Maç bu ekrandayken başlarsa:** Ekranda bir şey değişmez, süre dolana kadar ödenir (FR-28).
- **Ödeme sürerken veya sonuç bilinmezken süre dolarsa:** "Süre doldu" gösterilmez, çünkü ödeme alınmış olabilir.
- **Uygulama bu ekrandayken kapanırsa:** Açılınca Saha arama gelir. Ödeme alındıysa rezervasyon Rezervasyonlarım'dadır, alınmadıysa saat süresi dolunca boşalır.
- **`extra`'nın kaybolması:** `router.refresh()` ve `refreshListenable`, `extra`'yı siler; ekran ödeme ortasında aramaya düşer. İkisi de kullanılmaz; `AppRouter` oturumu kendisi dinler (04).
- **Pencerenin iki kez kapatılması:** Bırakma cevabı gelirken pencereyi hem ekran hem pencere kapatırsa ikincisi Ödeme'yi kapatır. "Açık pencere" kuralındaki istisna bunun içindir.
- **Oturum düşerse:** Giriş açılır; sonuç sorma döngüsü ekran kapanınca durur.
- **Onay kutusu:** Uygulama 3 saate telefonun saatiyle bakmaz; `nonRefundable` ve backend'in cevabı kullanılır.

## 8. Sınırlar

- Kart bilgisi saklanmaz, loglanmaz ve hata yazısına konmaz (FR-39). `ApiClient`'a istek gövdesini yazan log eklenmez; `PaymentCard.toString()` alanları yazmaz.
- Test kartları dışında kart önerilmez; kart saklama, kart okutma ve T.C. kimlik numarası eklenmez (FR-40).
- Sonuç öğrenilmeden yeni ödeme isteği gönderilmez; ödeme isteği kendiliğinden yinelenmez (FR-38).
- Tutar gönderilmez ve telefonda hesaplanmaz.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → önceki prompt'larınkiler dahil bütün testler geçer
- [ ] `request_id_test`: 2000 kimlik sürüm 4 biçimindedir ve hepsi farklıdır
- [ ] `card_input_test` (FR-33): gruplama, yapıştırma, ayraç silme ve ortaya yazmada imleç; üç test kartı Luhn'a uyar, son hanesi değişen uymaz; bu ay geçerli, geçen ay ve `13/30` geçersizdir
- [ ] `payment_card_test`: `PaymentCard.toString()` isim, numara, son kullanma ve CVV yazmaz (FR-39)
- [ ] `payment_form_test`:
  - Bütün parçalar Ekran 10'daki sıra ve yazıyla çizilir; kartta "saha adı · ilçe" yazar; test uyarısı kayınca da görünür (FR-40)
  - Hatalı alanların yazıları birlikte çıkar, istek gitmez; değişen alanın hatası kalkar (FR-32, FR-33)
  - 360 × 480 ekranda ilk hatalı alan görünen yere kayar; form kaydırılınca klavye kapanır
  - Test kartına dokununca numara yazılır, hatası kalkar, pencere kapanır (FR-40)
- [ ] `payment_pay_test`, ödeme:
  - Gövde 18'deki biçimdedir; istek sürerken alanlar, düğme, "Test kartları" ve geri tuşu çalışmaz, geri simgesi pasif renktedir ve dokunulmaz (FR-35)
  - Geri simgesi sonuç sorulurken, sonuç öğrenilemeyince ve ödeme alınınca yoktur; süre dolunca vardır
  - Başarıda "Rezervasyonun kesinleşti"; geri tuşu işlemez, "Rezervasyonu gör" `/bookings/40`'ı açar ve ondan geri basınca saha sayfası gelir; "Sahalara dön" aramayı açar (FR-36)
  - Üç ret nedeni kendi yazısını gösterir, alanlar dolu kalır, her denemenin kimliği farklıdır (FR-37)
  - Ödeme sürerken veya süre dolduktan sonra önceki şeritteki "Yeniden dene" ödeme göndermez (FR-28, FR-35)
  - `HOLD_EXPIRED`, `BOOKING_ALREADY_PAID` ve `VALIDATION_FAILED` 5. bölümdeki gibi görünür
  - `NON_REFUNDABLE_NOT_ACCEPTED`: 320 × 480 ekranda onay kutusu görünen yere gelir; işaretlenmeden istek gitmez, işaretlenince `nonRefundableAccepted: true` gider (FR-29)
- [ ] `payment_pay_test`, süre (FR-28): 28 saniye sonra "4:32"; bitince "Süre doldu"; maç başlasa da süre dolana kadar form kalır ve ödenir; dönünce saatler yenilenir ve onay sorulmaz. Ödeme sürerken biterse sonuç beklenir: başarıda kesinleşir, rette "Süre doldu"
- [ ] `payment_result_test` (FR-38):
  - Bağlantı hatasında ve 500'de sonuç aynı kimlikle sorulur; geri tuşu işlemez, ikinci ödeme isteği gitmez
  - Bağlantı gelince başarı, ret ve 404 doğru görünümü açar; 404'ten sonra "Yeniden dene" yeni kimlikle öder
  - 30 saniye öğrenilemezse "Ödemenin sonucu öğrenilemedi"; süre dolsa da değişmez, "Yeniden sor" aynı kimliği kullanır
  - Sorarken 401 gelirse Giriş açılır, istek yinelenmez
  - Sonuç beklenirken oturum başka istekle düşerse sorma durur
  - Ekran kapandıktan sonra gelen ret, hata ve bağlantı kopması hata vermez
- [ ] `payment_exit_test` (FR-28): vazgeçince istek gitmez; bırakınca saha sayfası açılır ve saatler yenilenir; bağlantı hatasında pencere açık kalır; `BOOKING_ALREADY_PAID` "Rezervasyonun kesinleşti"yi açar; pencere açıkken veya bırakırken süre dolarsa yalnız pencere kapanır, Ödeme iki kez kapanmaz
- [ ] `payment_form_test`: `extra` yoksa Saha arama açılır; hesap ve tema değişince form ve süre kalır
- [ ] `payment_layout_test`: ekran, pencereleri ve sonuç görünümleri 320 × 480, 360 × 640 ve 1000 × 700 boyutlarda, 2 kat yazı boyutunda, 140 karakterlik adlarla, klavye açıkken ve iki temada taşmaz; yazılan alan klavyenin ve uyarının arkasında kalmaz (FR-65)
- [ ] Telefonda: üç test kartı doğru sonucu verir; "Öde"ye basar basmaz uçak modu açılıp kapatılınca sonuç öğrenilir ve Neon'da tek ödeme satırı vardır
- [ ] Telefonda: kart alanlarında kayıtlı kart veya parola önerilmez, CVV'yi kaydetme sorusu çıkmaz

## 10. Çıktılar

- Test kartıyla rezervasyonu kesinleştiren çalışan Ödeme ekranı
- Bağlantı kopunca sonucu öğrenen, iki kez ödeme almayan akış
- Süresi dolan veya bırakılan saatten saha sayfasına dönüş
