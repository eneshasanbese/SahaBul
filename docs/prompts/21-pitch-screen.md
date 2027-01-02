# [21] Saha Sayfası

## 1. Amaç ve kapsam

- **Hedef:** Girişsiz kişi ve oyuncu sahayı fotoğrafı, fiyatı, adresi, yorumları ve saatleriyle inceler. Oyuncu sahayı favorilerine ekler, boş bir saati ayırıp ödemeye geçer; girişsiz kişi giriş yapıp seçtiği saate döner.
- **Karşılanan gereksinimler:** FR-09, FR-15 ve FR-17 (sahanın gösterilmesi), FR-18 (saatlerin yeri ve fiyatı), FR-23, FR-24 (ekleme ve çıkarma), FR-25, FR-26, FR-27, FR-46 (ortalama ve son yorumlar)
- **Kapsam dışı:**
  - Ödeme ekranı ve geri sayım → 22; o zamana kadar geçici ekran açılır
  - Saha yorumları ekranı → 25; o zamana kadar geçici ekran açılır
  - Arama ve Favorilerim → 20

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/05-mobile-components.md`, `07-account-screens.md`, `13-business-screens.md`, `14-pitch-screens.md`, `17-discovery-api.md`, `18-booking-payment-api.md`, `20-search-screen.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `LoadProvider` (`replacesData`, `setData`, `setError`), `RefreshOnReturn`, `AppRoutes`, `screenBuilders`
  - 05 → `LoadProvider`'ın korumalı üyeleri (`ignorePendingRequest`, `lastRequest`, `changeState`), `InnerHeader`, `DetailTitle`, `DayPicker`, `InfoBox`, `SelectionBar`, `RatingSummary`, `ReviewCard`, `CenteredLine`, `AppRow`, `AppPhoto`, `SkeletonBox`, `SkeletonCard`, `StatusView`, `SmallSpinner`, `SheetFrame`, `showAppSheet`, `AppStrip`, `Formats`
  - 07 → `AppRoutes.loginThen`, `registerThen`, `Countdown.now`, `FakeApi`, `TestApp`
  - 13 → `Formats.today()`; 14 → `PitchText`, `ApiClient.photoUrl`; 15 → `PitchPrices`; 16 → `SlotText` (dolan ve seçilemeyen saatin yazısı)
  - 17 → saha, saat ve favori adresleri; 18 → `POST /api/bookings`
  - 20 → `DiscoveryRepository`, `FavoriteRepository`, `AppRoutes.pitch(id, {date, hour})`
- **Diğer modüllere verdikleri:**
  - `SlotHold` ve onunla açılan ödeme adresi, `BookingRepository` → 22, 23
  - `MapLink` → 23
  - `PitchReview` modeli → 25

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | 2. Alt menü: Ekranlar arası geçişler, Ortak bileşenler (Fotoğraf alanı, Puan bağlantısı, Özellik etiketi, Adres kartı, Fiyat kartı, Gün seçici, Saat kutuları, Seçim çubuğu, Yorum kartı, Cevap listesi), Yazım biçimleri, 4. Ortak durumlar, Ekran 8 |
| [docs/02](../02-functional-requirements.md) | FR-09, FR-18, FR-23 – FR-28, FR-46 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Mobil), 5. API ve hata kuralları, 7. Takvim ve süreler |
| [17](17-discovery-api.md) | 5. Teknik sözleşme: API |
| [18](18-booking-payment-api.md) | 5. Teknik sözleşme: API, `HoldResponse` |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `lib/core/map_link.dart` | yeni | Adresi harita uygulamasında açma |
| `lib/core/routing/screen_builders.dart` | değişecek | `/pitches/:pitchId`; `date` ve `hour` okunur |
| `lib/core/errors/app_error.dart` | değişecek | `AppError.notFound`: hata kodu `NOT_FOUND` mu |
| `lib/models/pitch_page.dart`, `pitch_review.dart`, `day_slots.dart`, `slot_hold.dart` | yeni | 17 ve 18'in cevapları |
| `lib/repositories/discovery_repository.dart`, `favorite_repository.dart` | değişecek | `pitch`, `slots`; `add` |
| `lib/repositories/booking_repository.dart` | yeni | `hold` |
| `lib/providers/pitch_page_provider.dart`, `day_slots_provider.dart` | yeni | Saha ve favori; seçili gün, saatler ve ayırma |
| `lib/widgets/pitch/photo_header.dart`, `rating_link.dart`, `feature_tag.dart`, `address_card.dart`, `price_card.dart`, `slot_grid.dart`, `lib/widgets/text/plain_text.dart` | yeni | [05'in dağılımındaki](05-mobile-components.md#diğer-promptların-yazacağı-bileşenler) yedi bileşen; "Düz yazı" `PlainText`'tir, `BodyText` 05'in "Açıklama"sıdır |
| `lib/widgets/pitch/favorite_button.dart` | yeni | Fotoğraf alanındaki ve iç başlıktaki kalp |
| `lib/screens/pitch_page/pitch_page_screen.dart`, `slot_section.dart`, `login_sheet.dart` | yeni | Ekran 8, "Saat seç" bölümü, Giriş yap penceresi |
| `test/support/gallery.dart` | değişecek | Yedi bileşen; fotoğrafsız ve beş fotoğraflı alan, üç tür saat kutusu |
| `test/support/pitch_page_screen.dart` | yeni | Örnek cevaplar, sayfayı açma, saate ve güne dokunma |
| `test/support/fake_api.dart` | değişecek | `answerInOrder`: `when` ile verilen cevabı kaldırır |
| `test/core/map_link_test.dart`; `test/screens/pitch_page/` altında `pitch_page_screen_test.dart`, `pitch_slots_test.dart`, `pitch_hold_test.dart`, `pitch_page_layout_test.dart` | yeni | 9. bölümdeki testler |

## 5. Teknik sözleşme

- **Paketler, ortam değişkenleri, migration:** Yok.
- **API:** Yeni adres yok. [17'deki](17-discovery-api.md#api) `GET /api/pitches/{id}`, `GET /api/pitches/{id}/slots`, `PUT` ve `DELETE /api/favorites/{pitchId}` ile [18'deki](18-booking-payment-api.md#api) `POST /api/bookings` kullanılır.

### Ayırma bilgisi

Oyuncunun ayırmasını sonradan okuyan adres yoktur (18). Bu yüzden cevap Ödeme ekranına taşınır:

- `SlotHold`, `HoldResponse`'un alanlarını ve `remainingSeconds` yerine `expiresAt`'i tutar. `expiresAt`, cevap geldiği anda `Countdown.now()` ile hesaplanır; ekran geçişinde süre kaymaz.
- Ödeme `context.push(AppRoutes.payment(id), extra: hold)` ile açılır.

### Provider'lar

İkisi de ekranla yaşar ve ilk istekleri birlikte gider. `RefreshOnReturn` ve `AppLifecycleListener.onResume` ikisini de `refresh()` ile yeniler; ayırma isteği sürerken öne gelinirse yenilenmez. Zamanlı sorgu yoktur.

- **`PitchPageProvider(id)`:** `LoadProvider<PitchPage>`. `toggleFavorite()`:
  - Kalp hemen değişir. İstek sürerken yeniden dokunulursa istekler sırayla gider ve son dokunuş kazanır; durum zaten isteneni gösteriyorsa istek gitmez.
  - Hata olursa kalp, backend'in bildiği son hâle döner ve hata fırlatılır. O sırada yeniden dokunulup vazgeçildiyse hata gösterilmez; yapılamayan iş kalmamıştır.
  - İstekten önce başlamış veya istek sürerken gelen yenilemenin cevabı kalbi değiştirmez.
- **`DaySlotsProvider(pitchId, {date, hour})`:** `LoadProvider<DaySlots>`; günü, seçili saati, ayırmanın sürdüğünü ve seçim çubuğunun hata yazısını tutar.

  | Üye | Ne yapar |
  |---|---|
  | `selected` | Seçili saat; yalnız o saat listede ve boşsa vardır. Boş değilse seçim unutulur, saat sonradan boşalınca kendiliğinden seçilmez |
  | `selectDay(gün)` | Seçimi ve hata yazısını siler, `load()` çağırır |
  | `toggle(saat)` | Seçer, seçiliyse kaldırır; hata yazısını siler |
  | `hold(saat)` | Verilen saati ayırır ve `SlotHold` döndürür. Saat dolduysa veya seçilemiyorsa `holdError`'ı yazıp `null` döner, diğer hataları fırlatır. O sırada süren yenilemenin cevabını yok sayar |

- **"Bugün" `null`'dır:** `date` gönderilmez. Adresten gelen gün ilk istekte gönderilir; cevaptaki `today` ile aynıysa o da `null` olur. Gün seçici ilk cevaba kadar `Formats.today()`, sonra cevaptaki `today` ile çizilir.
- **`DATE_OUT_OF_RANGE`:** Gün "Bugün"e döner, gelen saat unutulur, istek bir kez yinelenir.

### Hataların gösterilmesi

Yazılar docs/05 Ekran 8'dedir. Tabloda olmayan hatalarda 05'teki genel kural geçerlidir.

| İstek | Hata | Görünüm |
|---|---|---|
| Hepsi | 404 `NOT_FOUND` | Sayfanın yerinde "Saha şu an yayında değil"; arkadaki yenilemede de |
| Saatler | Diğer hatalar | Yalnız saat kutularının yerinde |
| Ayırma | `SLOT_TAKEN`, `SLOT_NOT_BOOKABLE` | Saat ekranda hemen dolu yapılır, saatler yenilenir, seçim çubuğunda hata yazısı |
| | Diğer hatalar | Şerit; seçim kalır. "Yeniden dene" seçili saati, seçim bu arada kalktıysa son denenen saati ayırır |
| Favori | Diğer hatalar | Şerit |

### Ekran

- **Seçim çubuğu** `Scaffold.bottomNavigationBar`'dadır; saat seçiliyse veya hata yazısı varsa çizilir. Saatler sahadan önce gelirse sahayı bekler. Şerit onun üstünde çıkar.
- **Fotoğraf alanı** durum çubuğunun arkasına uzar; yüksekliği ve düğmelerin yeri durum çubuğunun altından ölçülür.
- **İç başlık:** `ScrollController` 230'u geçince sayfanın üstüne çizilir; içerik kaymaz.
- **Saat bölümünün yüksekliği:** Son çizilen saat kutularının yüksekliği tutulur; yükleniyor işareti ve hata satırı en az bu yüksekliktedir.
- **Giriş yap penceresi:** Seçilen gün ve saatle `AppRoutes.loginThen(AppRoutes.pitch(id, date:, hour:))` veya `registerThen` adresini `push` ile açar. Gün, saatin Türkiye tarihidir. Girişten vazgeçilirse sayfa ve seçim yerinde durur.
- **Fotoğraflar** `photoUrl(id)` ile büyük hâliyle yüklenir. Kalbin ekran okuyucu yazısı "Favorilere ekle" veya "Favorilerden çıkar", geri düğmesininki "Geri".

### Harita

`MapLink.open(adres)`, `launchUrl`'ü `LaunchMode.externalApplication` ile çağırır; açılamazsa `false` döner. Adres "açık adres, ilçe, il" biçimindedir.

| Telefon | Açılan adres |
|---|---|
| Android | `https://www.google.com/maps/search/?api=1&query=<adres>` |
| iOS | `https://maps.apple.com/?q=<adres>` |

`launchUrl`, testte değiştirilebilen `MapLink.launch` işlevinden çağrılır.

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. Modelleri, repository metotlarını, `MapLink`'i ve testini yaz.
   - Kontrol: `flutter test test/core/map_link_test.dart` → geçer
2. Yedi bileşeni yaz, galeriye ekle.
   - Kontrol: `flutter test test/widgets/gallery_test.dart` → geçer
3. `PitchPageProvider`'ı ve sayfayı saatler olmadan yaz; adresi `screenBuilders`'a ekle.
   - Kontrol: `flutter analyze` → sorun yok
4. `DaySlotsProvider`'ı, "Saat seç" bölümünü, seçim çubuğunu ve ayırmayı yaz.
   - Kontrol: `flutter test test/screens/pitch_page` → geçer
5. Giriş yap penceresini yaz.
   - Kontrol: `flutter test` → bütün testler geçer
6. Uygulamayı çalışan backend'le girişsiz ve oyuncu hesabıyla dene.
   - Kontrol: 9. bölümdeki telefon maddeleri geçer

## 7. Uç durumlar

- **Provider'ın dinleyicisi:** `late final` alanın kurulduğu satırda `addListener` ve `load()` çağrılırsa dinleyici henüz kurulmamış alana erişir ve uygulama donar. Dinleyici `initState`'te eklenir.
- **Aramadan gelen saat dolmuşsa:** Gün seçili gelir, saat seçilmez, hata yazısı çıkmaz.
- **Adresteki `date` bozuksa veya yoksa:** `hour` da yok sayılır; "Bugün" açılır, saat seçilmez. Yalnız `hour` bozuksa gün seçili gelir.
- **Günler hızlı değişirse:** Yalnız son seçilen günün cevabı yazılır.
- **Ayırma sürerken uygulama öne gelirse:** Yenileme, oyuncunun kendi ayırdığı saati dolu getirir ve seçimi düşürürdü; bu yüzden yapılmaz.
- **Ayırmanın cevabı kaybolursa:** Saat ayrılmış olabilir. Oyuncu internetini açıp uygulamaya dönünce saatler yenilenir, saat ona da dolu görünür ve seçimi kalkar. "Yeniden dene" yine o saati gönderir ve güvenlidir; backend eski ayırmayı bırakıp saati yeniden ayırır (18).
- **Ayırma sürerken önceki hatanın şeridi hâlâ duruyorsa:** "Yeniden dene" ikinci istek göndermez.
- **Dolan saatin yenilemesi başarısız olursa:** Saat yine dolu görünür, çünkü ekranda elle işaretlenmiştir.
- **İki telefondan aynı anda ayırma:** `CONFLICT` genel sunucu hatası gibi gösterilir.
- **Gece yarısı geçerse:** "Bugün" seçiliyken yenileme yeni günü getirir; gün seçici de kayar.
- **Gece yarısından sonraki saat:** 00:00, seçilen günün ilk kutusudur; seçim çubuğunda "Paz 27 Aralık · 00:00–01:00" yazar.
- **Sahip veya çalışan hesabıyla giriş yapılırsa:** Saha sayfası bu rollere kapalıdır; kendi ilk ekranı açılır (04).
- **Rezervasyon ayrıntısından açılınca:** Saha yayından kalkmış olabilir; aynı görünüm çıkar.

## 8. Sınırlar

- Saatin boş olup olmadığı ve fiyatı telefonda hesaplanmaz; `available` ve `price` kullanılır.
- Dolu saatin nedeni ve işletmenin telefonu gösterilmez.
- Bir seferde tek saat seçilir. Başka saati ayırmak eskisini boşaltır; bunun için onay sorulmaz (FR-28).
- Fotoğraf büyütme, saha paylaşma ve uygulama içinde harita eklenmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → önceki prompt'larınkiler dahil bütün testler geçer
- [ ] `map_link_test`: Android ve iOS adresi doğrudur; Türkçe harf ve boşluk bozulmaz; `launchUrl` hata fırlatırsa `false` döner (FR-23)
- [ ] `pitch_page_screen_test`, sayfa:
  - Bütün parçalar Ekran 8'deki sıra ve yazıyla çizilir; olmayan özellik, açıklama ve fotoğraf için boş yer kalmaz (FR-15, FR-17)
  - Fotoğraf sayısı kadar nokta vardır, görünen fotoğrafınki beyazdır; tek fotoğrafta da bir nokta görünür (FR-15)
  - Puan bağlantısı ve "Bütün yorumları gör (38)" → `/pitches/4/reviews`; yorum yoksa "Henüz yorum yok." (FR-46)
  - Girişsizde kalp yoktur (FR-09); kayınca iç başlık çıkar, oyuncuda kalbi de vardır
  - Yükleme, bağlantı ve sunucu hatası docs/05'teki gibidir (FR-64)
  - 404: açılışta, dönüşte, öne gelince, favoriye eklerken ve ayırırken "Saha şu an yayında değil"; geri simgesi önceki ekrana döner
  - Dönüşte bağlantı yoksa eski bilgi kalır
  - "Yol tarifi" haritayı sahanın adresiyle açar; açılamazsa "Harita açılamadı." yazar, "Yeniden dene" yoktur (FR-23)
- [ ] `pitch_page_screen_test`, favori (FR-24): kalp hemen değişir; hatada geri döner ve şerit çıkar; üç hızlı dokunuşta istekler üst üste binmez ve son durum doğrudur
- [ ] `pitch_page_screen_test`, favori (FR-24): ekleme sürerken yeniden dokunulup vazgeçilirse, ekleme başarısız olunca şerit çıkmaz ve başka istek gitmez; eklemeden önce veya ekleme sürerken istenen saha cevabı kalbi değiştirmez
- [ ] `pitch_slots_test`, saatler:
  - Bugünde `date` gönderilmez, başka günde gönderilir; 15 gün vardır (FR-26)
  - Dolu saate dokunulmaz; seçili saate yeniden dokununca ve gün değişince seçim kalkar (FR-25)
  - 23:00 seçilince "23:00–00:00", 00:00 seçilince o günün tarihi ve backend'in verdiği fiyat yazar (FR-18)
  - Uygulama öne gelince saha ve saatler yenilenir; seçim ve kaydırma yeri kalır, dolan saatin seçimi kalkar, yenilenemezse eski bilgi kalır. Sayfa 10 dakika açık kalınca istek gitmez
  - Kapalı gün ve saati kalmamış bugün doğru yazıyı gösterir
  - Adresteki gün ve saat seçili gelir; saat doluysa yalnız gün seçilir ve saat sonradan boşalınca seçilmez; geçmiş gün "Bugün"e döner
  - Gece yarısı geçtiyse yenileyince "Bugün" yeni gündür; adresteki gün bugünken de böyledir
  - Gün değişirken "Yorumlar" başlığı yerinden oynamaz; geç gelen eski gün yazılmaz; saatler gelmezse sayfanın kalanı durur
- [ ] `pitch_hold_test`, ayırma:
  - Gövde 18'deki biçimdedir; istek sürerken saat, gün, düğme ve geri tuşu çalışmaz
  - Başarıda `/bookings/40/payment` açılır, `extra`'daki `expiresAt` 300 saniye sonrasıdır; dönünce saatler yenilenir, gün kalır, saat seçili değildir (FR-28)
  - `SLOT_TAKEN` ve `SLOT_NOT_BOOKABLE` yazıları çıkar; saatler yenilenemese de saat dolu görünür; başka saate dokununca yazı kalkar (FR-27)
  - Bağlantı hatasında seçim kalır, şerit seçim çubuğunun üstündedir
  - Ayırma sürerken önceki şeritteki "Yeniden dene" ikinci istek göndermez
  - Ayırma sürerken öne gelinirse saatler istenmez ve seçim kalır. Bağlantı hatasından sonra öne gelinip saat dolu görünse de "Yeniden dene" aynı saati ayırır
- [ ] `pitch_hold_test`, girişsiz (FR-09): pencere açılır, `/api/bookings` istenmez; giriş ve kayıt adresi günü ve saati taşır; oyuncu girişinden sonra aynı saat seçilidir, geri tuşu Saha arama'yı açar; vazgeçince seçim kalır
- [ ] `pitch_page_layout_test`: ekran ve pencere 320 × 480, 360 × 640 ve 1000 × 700 boyutlarda, 2 kat yazı boyutunda, 140 karakterlik adlarla, 24 saatle ve iki temada taşmaz; son satır seçim çubuğunun altında kalmaz (FR-65)
- [ ] Telefonda: girişsiz kişi saat seçer, kaydolur ve seçtiği saate döner; "Yol tarifi" harita uygulamasını sahanın adresiyle açar
- [ ] İki telefonda aynı saat açıkken ikisi de "Saati ayır"a basar; biri geçici ödeme ekranını, diğeri "Bu saat az önce doldu. Başka bir saat seç." yazısını görür (FR-27)

## 10. Çıktılar

- Girişsiz kişinin ve oyuncunun kullandığı çalışan Saha sayfası
- Ödeme ekranını ayırma bilgisiyle açan saat seçimi
- Seçilen saate dönen giriş ve kayıt akışı
