# [28] İlan Listesi ve İlan Açma Ekranları

## 1. Amaç ve kapsam

- **Hedef:** Oyuncu açık ilanları filtreleyerek arar, kendi ilanlarını ve isteklerini durumlarıyla görür, kesinleşmiş rezervasyonu için ilan açar. Rezervasyon ekranları ilanın durumunu gösterir.
- **Karşılanan gereksinimler:** FR-48, FR-49, FR-50, FR-51 (gönderilen isteğin listede gösterilmesi), FR-53 (telefon paylaşımının ilan açarken yazılması), FR-54 ve FR-55 (listedeki durumları), FR-73
- **Kapsam dışı:**
  - İlan ayrıntısı, istek gönderme ve cevaplama, ilanı kapatma → 29; o zamana kadar geçici ekran açılır
  - Bildirimden açılma → 38

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/05-mobile-components.md`, `07-account-screens.md`, `13-business-screens.md`, `15-pitch-hours-prices-screens.md`, `20-search-screen.md`, `23-booking-screens.md`, `25-review-screens.md`, `26-player-ad-api.md`, `27-join-request-api.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `RefreshOnReturn`, `AppRoutes`, `screenBuilders`
  - 05 → `MainHeader`, `InnerHeader`, `AppTabs`, `FilterRow`, `FilterChips`, `PlayerAdCard`, `BookingCard`, `StatusTag`, `RowForm`, `FieldPair`, `SelectField`, `SegmentedPicker`, `AppField`, `AppTextArea`, `IconLink`, `InfoBox`, `RowCard`, `AppRow`, `FormBody`, `SheetFrame`, `showAppSheet`, `showSelectSheet`, `AppStrip`, `PagedProvider`, `PagedList`, `StatusView`, `SkeletonCard`, `FormErrors`, `Formats`
  - 07 → `FormProvider`, `FormSender`, `FakeApi`, `TestApp`
  - 13 → `showProvinceSheet`, `FormAnchors`, `EditGuard`, sekme başına liste düzeni; 15 → `PriceField`, `PriceInput`; 20 → `HourOptions.days()`, `PinnedTop`, `showDistrictFilterSheet`
  - 23 → `BookingSummary`, `BookingDetail`, `BookingRepository`, ekranların oyuncu bölümü, iptal penceresi
  - 26 → arama, ilanlarım ve ilan açma adresleri, rezervasyon cevaplarının yeni alanları; 27 → isteklerim adresi
- **Diğer modüllere verdikleri:**
  - `AdRepository`, `JoinRequestRepository`, `AdPosition`, ilan enum'ları, `adTag`, `requestTag` → 29
  - `/ads` → 29, 38

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | Ortak bileşenler (Filtre satırı, Filtre etiketi, İlan kartı, İstek kartı, Satır formu, Alan çifti, Parçalı seçici, Değerli satır, Durum etiketi), Yazım biçimleri (Tutar yazılan alan dahil), 4. Ortak durumlar, Ekran 11, Ekran 12, Ekran 13, Ekran 15; çıkış onayı için Ekran 19 |
| [docs/02](../02-functional-requirements.md) | FR-48 – FR-51, FR-53 – FR-55, FR-73 |
| [26](26-player-ad-api.md) | 5. Teknik sözleşme: API, rezervasyon cevaplarına eklenen alanlar, hata kodları |
| [27](27-join-request-api.md) | 5. Teknik sözleşme: `JoinRequestCardResponse` |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `lib/core/ad_rules.dart` | yeni | İlan formunun alan kontrolleri |
| `lib/core/routing/screen_builders.dart` | değişecek | `/ads`, `/bookings/:bookingId/new-ad` |
| `lib/models/ad.dart` | yeni | Enum'lar, `AdPosition`, `AdSummary`, `NewAdPosition` |
| `lib/models/join_request_summary.dart`, `ad_filter.dart` | yeni | İstek kartının verisi; filtre, etiketleri ve istek parametreleri |
| `lib/models/booking_summary.dart`, `booking_detail.dart` | değişecek | `adStatus`; `ad` (`BookingAd`), `adAllowed` |
| `lib/repositories/ad_repository.dart`, `join_request_repository.dart` | yeni | `search`, `mine`, `open`; `mine` |
| `lib/providers/ads_provider.dart` | yeni | Üç sekmenin listesi: `AdSearchProvider` (filtreyle), `MyAdsProvider`, `MyRequestsProvider` |
| `lib/widgets/cards/join_request_card.dart` | yeni | [05'in dağılımındaki](05-mobile-components.md#diğer-promptların-yazacağı-bileşenler) İstek kartı |
| `lib/widgets/cards/ad_card_frame.dart`, `position_text.dart` | yeni | İlan ve istek kartının ortak düzeni; "Forvet · İyi" yazısı |
| `lib/widgets/cards/player_ad_card.dart` | değişecek | İki ortak parçayı kullanır; görünüm değişmez |
| `lib/widgets/cards/ad_tags.dart` | yeni | `adTag`, `requestTag` |
| `lib/screens/ads/ads_screen.dart`, `ad_filter_sheet.dart` | yeni | Ekran 13 ve Filtrele penceresi |
| `lib/screens/ads/new_ad_screen.dart`, `ad_form.dart`, `ad_row.dart` | yeni | Ekran 15; formun satırları, notu ve gönderilmesi; bir satırın değerleri ve hataları |
| `lib/screens/bookings/bookings_screen.dart`, `player_section.dart`, `cancel_sheet.dart` | değişecek | İlan etiketi, ilan satırları, iptal penceresindeki cümle |
| `test/support/gallery.dart`, `test/widgets/gallery_test.dart` | değişecek | İstek kartı |
| `test/support/ad_json.dart`, `ad_screens.dart` | yeni | 26 ve 27'nin örnek cevapları; iki ekranı açan ve satırları dolduran yardımcılar |
| `test/support/booking_json.dart` | değişecek | İptal edilmiş ve işletmeye giden rezervasyonda `adAllowed` `false` gelir |
| `test/core/ad_rules_test.dart`, `test/models/ad_test.dart` | yeni | Alan kontrolleri; modeller ve filtre |
| `test/screens/ads/ads_screen_test.dart`, `new_ad_screen_test.dart`, `ads_layout_test.dart` | yeni | 9. bölümdeki liste, filtre, form ve taşma testleri |
| `test/screens/bookings/booking_ad_test.dart` | yeni | 9. bölümdeki ayrıntı ve iptal testleri |
| `test/screens/bookings/bookings_screen_test.dart`, `booking_detail_screen_test.dart` | değişecek | İlan etiketi; ayrıntının satırlarına ilan satırı eklenir |

## 5. Teknik sözleşme

- **Paketler, ortam değişkenleri, migration:** Yok.
- **API:** Yeni adres yok. [26'daki](26-player-ad-api.md#api) `GET /api/ads`, `GET /api/ads/mine`, `POST /api/ads` ile [27'deki](27-join-request-api.md#api) `GET /api/join-requests` kullanılır.
- **Enum'lar:** `PlayerPosition`, `PlayerLevel`, `AdStatus`, `JoinRequestStatus`; ilk ikisi ekrandaki yazılarını da taşır. Tanınmayan değer `ServerError`'dur.

### İlanlar

- **Sekmeler:** 13'teki işletme listesi gibi her sekme için ayrı `PagedProvider`; üçü de ekran açılırken oluşturulur. Yoksa hiç açılmayan sekme, ekran kapanırken hata verir. Sekme ilk seçildiğinde `load()`, sonraki seçilişlerinde `refresh()`; dönünce yalnız açık sekme yenilenir. Kaydırma yeri 05'teki `PagedList` kuralına uyar. Filtre `AdSearchProvider`'dadır; `apply(filtre)` tek `load()` çağırır.
- **Boş durum:** Yazısı filtreye bağlıdır; filtre değişince yeniden çizilir.
- **Filtre satırının notu:** `totalItems`; yalnız liste doluyken yazar. Filtre satırı ve etiketler yalnız "Tüm ilanlar"da vardır.
- **Durumlar:** İlanın ve isteğin durumu cevaptaki `status`'tur; telefonun saatiyle karşılaştırma yapılmaz. Etiketi `adTag(status)` ve `requestTag(status, matchCancelled)` verir; "Maç iptal edildi" yalnız `ACCEPTED` ve `matchCancelled` iken yazar.
- **"3 istek":** `pendingRequestCount` 0 veya `null` ise yazmaz.
- **Dokunma:** İlan kartı `id`, istek kartı `adId` ile `AppRoutes.ad` açar.
- **`JoinRequestCard(startsAt, businessName, pitchLine, position, level, tag, {onTap})`:** İlan kartıyla ortak düzeni `AdCardFrame`'dir. Durum etiketi yazının yanına sığmazsa altına geçer.

### Filtre

`AdFilter`, 20'deki `PitchFilter` kalıbıdır: il ve ilçe (kimlik ve ad), tarih, mevki, seviye; `query` ve `chips`.

- İl etiketi kalkınca yalnız il ve ilçe kalkar; tarih kalır.
- Filtrele penceresi ekrandaki filtrenin kopyasıyla başlar, "İlanları göster" yeni filtreyi döndürür. Başka yolla kapanırsa filtre değişmez; "Temizle" de yalnız penceredeki alanları boşaltır.
- İl ve ilçe pencereleri 20'dekilerdir. Aynı il yeniden seçilirse ilçe kalır. Mevki penceresinde `ANY` yoktur; İlan aç'takinde vardır.

### İlan aç

- **Açılış:** Rezervasyon ayrıntısı `context.push(AppRoutes.newAd(id), extra: BookingDetail)` çağırır; rezervasyon kartı bundan çizilir, istek gitmez. `extra` yoksa `context.go(AppRoutes.bookings)`.
- **`AdForm`:** `FormProvider`'dan türer; satırları, notu ve isteği tutar. Gönderme ve "Yeniden dene" `FormSender` iledir. `publish()` `true` dönerse form biter: ya `adId` ya da ilanın neden açılamadığını yazan `closedText` doludur.
- **`AdRow`:** Bir satırın değerleri, `controller`'ları, `FormErrors`'ı ve `FormAnchors`'ı. Hatalar sıra numarasına değil bu nesneye bağlıdır; satır silinince kalanların hatası kaymaz. İlk hatalı alan, satırlar sırayla, sonra not denetlenerek bulunur.
- **`AdRules`:** `position`, `count`, `fee`, `pair(mevki hatası, kişi hatası)`; docs/05'teki yazıyı veya `null` döndürür. `pair`, çiftin altındaki tek yazıdır: ikisi de boşsa docs/05'teki birleşik yazı, değilse var olan yazılar arada boşlukla. Biri düzelince diğerininki kalır.
- **Kişi sayısı:** Yalnız rakam yazılır, `int.tryParse` ile okunur; sığmayan sayı 1–10 dışındadır.
- **Ücret:** `PriceInput.parse`; `zero` burada geçerli 0'dır.
- **Gönderme:** Notun baştaki ve sondaki boşluğu atılır, boşsa `null` gider. Klavye kapanır; istek sürerken form `AbsorbPointer` ile dokunmaya kapalıdır.
- **Çıkış onayı:** `EditGuard`; form açıldığı hâlden farklıysa değişiklik vardır, seviye ve eklenen boş satır dahil.

| Cevap | Ne olur |
|---|---|
| 201 | `context.pushReplacement(AppRoutes.ad(id))` |
| `AD_ALREADY_OPEN` | Aynı istek içinde rezervasyonun `detail(id)`'si okunur, `ad.id` başarı gibi açılır. `ad` yoksa sunucu hatası şeridi çıkar |
| `AD_WINDOW_CLOSED`, `BOOKING_ALREADY_CANCELLED` | docs/05'teki bilgi şeridi çıkar, ekran onay sormadan kapanır; ayrıntı `RefreshOnReturn` ile yenilenir |
| `VALIDATION_FAILED` | `positions[1].feePerPerson` gönderilen sıradaki satırın, `note` notun alanına yazılır. Hiçbiri ekrandaki bir alana uymuyorsa sunucu hatası şeridi |
| Diğer | 05'teki genel kural; yazılanlar kalır |

### Rezervasyon ekranları

| Yer | Kural |
|---|---|
| Gelecek kartı | `adStatus`: `OPEN` "İlan açık", `FULL` "İlan doldu"; `null` etiketsiz |
| Ayrıntı, `ad` doluysa | Değerli satır "İlanım" → `AppRoutes.ad(ad.id)`. `FULL` iken "Doldu", değilse `openCount` ile "Açık · 2 yer" |
| Ayrıntı, `adAllowed` ise | Satır "İlan açıp oyuncu ara". İkisi de yoksa satır kartı çizilmez |
| İptal penceresi | `ad` doluysa bilgi kutusunun sonuna docs/05'teki ilan cümlesi eklenir |

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. Modelleri, `AdFilter`'ı, `AdRules`'u ve iki repository'yi yaz.
   - Kontrol: `flutter test test/core/ad_rules_test.dart` → geçer
2. İstek kartını yaz, galeriye ekle.
   - Kontrol: `flutter test test/widgets/gallery_test.dart` → geçer
3. İlanlar ekranını üç sekmesiyle ve Filtrele penceresiyle yaz, `screenBuilders`'a ekle.
   - Kontrol: `flutter test test/screens/ads` → liste ve filtre testleri geçer
4. İlan aç ekranını yaz, `screenBuilders`'a ekle.
   - Kontrol: `flutter test test/screens/ads` → form testleri de geçer
5. Rezervasyon ekranlarına ilan parçalarını ekle.
   - Kontrol: `flutter test` → bütün testler geçer
6. Uygulamayı çalışan backend'le iki oyuncu hesabıyla dene.
   - Kontrol: 9. bölümdeki telefon maddeleri geçer

## 7. Uç durumlar

- **İlan yayınlandı, cevap yolda kayboldu:** "Yeniden dene" `AD_ALREADY_OPEN` alır ve açılmış ilanı gösterir; ikinci ilan oluşmaz.
- **İstek sürerken satır silinirse:** Backend'in `positions[1]` hatası yanlış satıra giderdi; bu yüzden form dokunmaya kapalıdır.
- **Aynı mevki ve seviyede iki satır:** Geçerlidir, uyarı çıkmaz.
- **Günü geçen filtre:** Etiket kalır, liste boş gelir. Filtrele yeniden açılınca `HourOptions.days()`'te olmayan tarih boşalır.
- **Listedeyken kapanan ilan:** Kart yenilenene kadar durur; dokununca ne görüneceğini 29 yazar.
- **İlan ayrıntısından geri:** Rezervasyon ayrıntısı yenilenir, "İlan açıp oyuncu ara"nın yerine "İlanım" gelir.
- **Uzun form:** Beş satırda düğme ekranın çok altındadır. `FormBody` onu ayrı sliver'da çizer; testte sayfanın sonuna kaydırılmadan bulunmaz (`dragUntilVisible`).
- **Kısa ekran:** İlanlar'ın üst parçaları 20'deki `PinnedTop` ile sınırlanır ve kendi içinde kayar.

## 8. Sınırlar

- İlanlar telefonda süzülmez ve sıralanmaz; sıra ve sayı backend'den gelir.
- Başkasının ilanına kaç istek geldiği gösterilmez.
- İlan düzenleme, taslak, kopyalama ve ilanı paylaşma eklenmez.
- Uygulama ücret için ödeme veya hatırlatma yapmaz (FR-49).
- İlan ayrıntısının parçaları için boş yer veya geçici yazı konmaz.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → önceki prompt'larınkiler dahil bütün testler geçer
- [ ] `ad_rules_test` (FR-48, FR-49): Ekran 15'in tablosundaki her yazı; 0 ve 11 kişi hatalı, 1 ve 10 geçerli; 23 haneli sayı hata verir, uygulama kapanmaz; 0 TL geçerlidir
- [ ] `ad_test` (FR-48, FR-50): kart ve istek okunur; tanınmayan durum, mevki veya seviye ve eksik alan sunucu hatasıdır; etiket kalkınca yalnız o filtre kalkar
- [ ] `ads_screen_test`, listeler (FR-73):
  - Tüm ilanlar'da kart dolu, ücretsiz ve kuruşlu satırla çizilir; durum etiketi ve istek sayısı yoktur; "1.204 açık ilan" yazar (FR-49)
  - İlanlarım'da üç durum ve "3 istek" görünür, 0 yazmaz; filtre satırı yoktur
  - İsteklerim'de sekiz etiket doğru tonla çizilir, iptal edilen maç dahil; karta dokununca ilanın adresi açılır (FR-54, FR-55)
  - Sekmenin adresi ilk seçilince istenir; ayrıntıdan dönünce yalnız açık sekme yenilenir, kaydırma yeri kalır
  - 21. ilan ikinci sayfadan tekrarsız gelir; yükleme, iki hata ve boş durumlar docs/05'teki gibidir, filtre satırı yerinde kalır (FR-64)
- [ ] `ads_screen_test`, filtre (FR-50):
  - İl seçmeden tarihle aranır; dört filtre 26'daki parametrelerle gider, dört etiket ve düğmede "4" görünür
  - İl etiketi kalkınca tarih kalır; sonuç yoksa sayı yazmaz ve filtreli boş durum görünür
  - Filtre değişince liste en üstten başlar. Pencere kapatılınca filtre değişmez, "Temizle" yalnız penceredeki alanları boşaltır; il değişince ilçe, günü geçince tarih boşalır; mevki penceresinde "Fark etmez" yoktur
- [ ] `new_ad_screen_test`, form (FR-48, FR-53):
  - Tek satırla, "Orta" seçili ve tutarsız rezervasyon kartıyla açılır; istek satırların sırası, 0 ve kuruşlu ücret ve kırpılmış notla gider
  - Beşinci satırdan sonra "Satır ekle", tek satırda silme düğmesi yoktur; silinince kalanların değeri ve hatası kendi satırında kalır, numaralar yenilenir
  - Boşluktan ibaret not `null` gider; kişi sayısına rakamdan başkası yazılmaz
  - Eksik alanda istek gitmez; yazılar ve hatalı kenarlar Ekran 15'teki gibidir; sayfa ikinci satırdaki ilk hatalı alana, yalnız not hatalıysa nota kayar
- [ ] `new_ad_screen_test`, cevaplar:
  - Başarıda ilanın adresi açılır; geri basınca İlan aç değil, "İlanım" satırıyla Rezervasyon ayrıntısı görünür
  - Bağlantı koptuktan sonra "Yeniden dene", `AD_ALREADY_OPEN` alıp var olan ilanı açar
  - `AD_ALREADY_OPEN` gelir ama rezervasyonda ilan yoksa sunucu hatası şeridi çıkar, form açık kalır
  - `AD_WINDOW_CLOSED` ve `BOOKING_ALREADY_CANCELLED` ekranı kapatır, kendi şeridini çıkarır, ayrıntı güncellenir
  - Backend'in satır hatası kendi satırına, not hatası nota gider; tanınmayan alan şerit çıkarır, yazılanlar kalır; şeritten sonra eksik formda eski hata yeniden yazmaz. Backend'in hatası, form değişmeden yeniden göndermeyi engellemez
  - Boş form sormadan kapanır; tek alanı değişen veya boş satır eklenen form çıkış onayı açar. Rezervasyon bilgisi olmadan açılırsa Rezervasyonlarım gelir. İstek sürerken geri, satır silme ve ikinci basış çalışmaz
- [ ] `bookings_screen_test`, `booking_ad_test`: iki etiket, "Açık · 2 yer", "Doldu", "İlan açıp oyuncu ara" ve hiçbirinin olmadığı hâl; ilanlı ve ilansız iptal penceresi; iptalden sonra ilan satırı kalkar (FR-55)
- [ ] `ads_layout_test`: iki ekran ve pencereleri 320 × 480, 360 × 640 ve 1000 × 700 boyutlarda, 2 kat yazı boyutunda, 140 karakterlik adla, beş satırla, 8 haneli ücretle, klavye açıkken ve iki temada taşmaz; yazılan alan klavyenin üstünde kalır (FR-65)
- [ ] Telefonda: oyuncu ödediği rezervasyondan iki satırlı ilan açar; ilan ikinci oyuncunun listesinde, uyan mevki ve seviye filtresinde görünür, kendi "Tüm ilanlar"ında görünmez
- [ ] Telefonda: rezervasyon iptal edilince ilan İlanlarım'da "Kapandı" olur, Tüm ilanlar'dan kalkar

## 10. Çıktılar

- Üç sekmeli İlanlar ekranı ve Filtrele penceresi
- En çok beş satırlı ilan açma formu
- Rezervasyon listesinde, ayrıntısında ve iptal penceresinde ilanın durumu
