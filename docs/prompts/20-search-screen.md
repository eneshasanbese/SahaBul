# [20] Saha Arama Ekranı

## 1. Amaç ve kapsam

- **Hedef:** Girişsiz kişi ve oyuncu sahaları ada, yere, tarih ve saate, fiyata ve puana göre arar. Oyuncu favorilerini listeler ve favoriden çıkarır.
- **Karşılanan gereksinimler:** FR-09 (girişsiz arama), FR-17 (kartta en düşük ve en yüksek fiyat), FR-22, FR-24 (listeleme ve çıkarma)
- **Kapsam dışı:**
  - Saha sayfası, favoriye ekleme, gelen tarih ve saatin seçilmesi → 21; o zamana kadar geçici ekran açılır
  - İlanlar'daki filtre → 28

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/05-mobile-components.md`, `07-account-screens.md`, `13-business-screens.md`, `14-pitch-screens.md`, `15-pitch-hours-prices-screens.md`, `17-discovery-api.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `SessionProvider`, `AppRoutes`, `screenBuilders`, `RefreshOnReturn`
  - 05 → `MainHeader`, `AppTabs`, `SearchField`, `FilterChips`, `PitchCard`, `RatingLine`, `SelectField`, `FieldPair`, `SegmentedPicker`, `showAppSheet`, `SheetFrame`, `showSelectSheet`, `StatusView`, `SkeletonCard`, `AppStrip`, `PagedProvider`, `PagedList`, `Formats`
  - 07 → `Countdown.now`, `FakeApi`, `TestApp`
  - 13 → `ProvinceRepository`, `showProvinceSheet`, `Debouncer`, `FormErrors`, `FormAnchors`, sekme başına liste düzeni
  - 14 → `ApiClient.photoUrl`; 15 → `PriceField`, `PriceInput`, `Formats.hour`
  - 16 → `CalendarScreen`; kısa ekran düzeni `PinnedTop`'a taşınır
  - 17 → arama ve favori adresleri
- **Diğer modüllere verdikleri:**
  - `DiscoveryRepository`, `FavoriteRepository` → 21, 25
  - `HourOptions` (seçilebilir günler ve saatler), `PinnedTop`, `showDistrictFilterSheet` → 28
  - `screensWithoutHomes`: oyuncu, sahip ve çalışanla başka ekranı deneyen testler

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | Ortak bileşenler (Arama alanı, Filtre etiketi, Saha kartı, Favori saha kartı, Görünmeyen favori kartı, Pencere, Seçim penceresi), Yazım biçimleri, Ekran boyutları, 4. Ortak durumlar, Ekran 7 |
| [docs/02](../02-functional-requirements.md) | FR-09, FR-17, FR-22, FR-24 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Mobil), 5. API ve hata kuralları, 7. Takvim ve süreler |
| [17](17-discovery-api.md) | 5. Teknik sözleşme: API, `PitchCardResponse` |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `lib/core/hour_options.dart` | yeni | Seçilebilir günler ve saatler |
| `lib/core/paged_provider.dart` | değişecek | `hide(id)`, `unhide(id)`: silinmesi süren kayıt |
| `lib/core/routing/screen_builders.dart` | değişecek | `/pitches` |
| `lib/models/pitch_card_data.dart`, `pitch_filter.dart` | yeni | 17'nin `PitchCardResponse`'u; filtre, etiketleri ve istek parametreleri |
| `lib/repositories/discovery_repository.dart`, `favorite_repository.dart` | yeni | `search`; `list`, `remove` |
| `lib/providers/pitch_search_provider.dart`, `favorites_provider.dart` | yeni | İki sekmenin listesi |
| `lib/widgets/layout/pinned_top.dart` | yeni | Üstte duran parçalar ve altındaki liste; kısa ekranda liste en az verilen yüksekliktedir |
| `lib/screens/calendar/calendar_screen.dart` | değişecek | `PinnedTop` kullanır; görünüm değişmez |
| `lib/widgets/pitch/favorite_pitch_card.dart` | yeni | Favori saha kartı ve Görünmeyen favori kartı |
| `lib/screens/place_sheets.dart` | değişecek | `showDistrictFilterSheet`: filtrenin "İlçe seç" penceresi |
| `lib/screens/search/search_screen.dart`, `filter_sheet.dart` | yeni | Ekran 7 ve Filtrele penceresi |
| `test/support/gallery.dart`, `test/widgets/gallery_test.dart` | değişecek | İki kart |
| `test/support/pitch_card_json.dart`, `search_screen.dart` | yeni | `PitchCardResponse` örneği; `openSearch` ve ekrana dokunan yardımcılar |
| `test/support/test_app.dart` ve onu kullanan testler | değişecek | 16'nın `screensWithoutCalendar`'ı `screensWithoutHomes` olur ve Saha arama'yı da geçici ekran yapar; yoksa oyuncunun ilk ekranının istekleri başka testlere karışır |
| `test/models/pitch_filter_test.dart` | yeni | 9. bölümdeki testler |
| `test/screens/search/search_screen_test.dart`, `filter_sheet_test.dart`, `favorites_test.dart`, `search_layout_test.dart` | yeni | 9. bölümdeki liste, filtre, favori ve taşma testleri |

## 5. Teknik sözleşme

- **Paketler, ortam değişkenleri, migration:** Yok.
- **API:** Yeni adres yok; [17'deki](17-discovery-api.md#api) `GET /api/pitches`, `GET /api/favorites` ve `DELETE /api/favorites/{pitchId}` kullanılır.

### Filtre

`PitchFilter` değişmez bir nesnedir: il ve ilçe (kimlik ve ad), tarih, saat, en az ve en çok fiyat, en az puan.

| Üye | Sonuç |
|---|---|
| `query` | 17'deki parametreler; seçilmeyen gönderilmez. Tarih `2026-12-26` biçimindedir |
| `chips` | Etiketin yazısı ve o etiket kalkınca kalan filtre. İl ve ilçe tek etikettir, tarih ve saat de |

- İl ve ilçe etiketi kalkınca tarih ve saat de kalkar; backend tarihi il olmadan kabul etmez.
- Filtre düğmesindeki sayı, etiket sayısıdır.

`HourOptions` saatlere `Countdown.now`'un Türkiye saatiyle bakar. Bir saat, tam başladığı anda başlamış sayılır.

| Metot | Sonuç |
|---|---|
| `days()` | Bugün ve sonraki 14 gün; saat 23:00'ten sonra bugün yoktur |
| `hours(day)` | O günün başlamamış saatleri |
| `started(day, hour)` | Saat başladı mı |

### Provider'lar

- **`PitchSearchProvider`:** `PagedProvider<PitchCardData>`; arama metnini ve filtreyi tutar.

  | İşlem | Ne yapar |
  |---|---|
  | `searchChanged(metin)` | `Debouncer` bekleyince, metnin boşlukları atılmış hâli değiştiyse `load()`. Ekran kapanınca bekleyen arama iptal olur |
  | `apply(filtre, metin)` | Filtreyi ve o anki arama metnini birlikte uygular, tek `load()` çağırır |

- **`FavoritesProvider`:** `PagedProvider<PitchCardData>`. `removeFavorite(id)`:
  1. `hide(id)` kartı hemen gizler; istek gönderilir.
  2. Başarılıysa `unhide(id)` ve `remove(id)` çağrılır; yenileme beklenmez.
  3. Başarısızsa `unhide(id)` kartı eski yerinde yeniden gösterir, hata ekrana fırlatılır.

  Gizleme `PagedProvider.state`'tedir; `remove`, `refresh` ve `loadMore` gizlenenleri de içeren listeyle çalışır. Yoksa ilk kartın silinmesi, silinmesi süren ikinciyi listeden düşürür ve isteği başarısız olunca geri getiremez. Silinmesi süren kart, bu sırada gelen yenilemede listede olsa da gizli kalır. Görünen kart kalmazsa boş durum, devamı varsa iskelet çizilir.

### Ekran

- **Sekmeler:** Yalnız oyuncuda vardır. `FavoritesProvider`, sekme ilk seçilince oluşur; girişsizde `/api/favorites` istenmez. Sonraki seçilişlerde ve ekrana dönünce yalnız açık sekme `refresh()` ile yenilenir. Kaydırma yeri 05'teki `PagedList` kuralına uyar.
- **Sonuç sayısı:** `totalItems`; yalnız arama veya filtre ve sonuç varken görünür.
- **Kart fiyatı:** `slotPrice` doluysa saatli, değilse en düşük–en yüksek fiyat. Fotoğraf `photoUrl(coverPhotoId, thumbnail: true)`.
- **Saha sayfasına geçiş:** `AppRoutes.pitch(id, {date, hour})`; ikisi yalnız Tüm sahalar sekmesinde ve filtrede seçiliyse verilir.
- **Kalp:** Hata `AppStrip.error` ile gösterilir; "Yeniden dene" aynı sahayı yeniden çıkarır. Kalbin ekran okuyucu yazısı "Favorilerden çıkar" (`Semantics(container: true)`; yoksa dokunulmayan kartta kartın yazılarına karışır), filtre düğmesininki "Filtrele".
- **Klavye:** Sekme değişince, pencere veya saha açılınca kapanır; liste kaydırılınca `PagedList` kapatır.

### Filtrele penceresi

- `showAppSheet<PitchFilter>` ile açılır; ekrandaki filtrenin kopyasıyla başlar. "Sahaları göster" yeni filtreyi döndürür. Başka yolla kapanırsa ekrandaki filtre değişmez; "Temizle" de yalnız penceredeki alanları boşaltır.
- "Bütün ilçeler", `showSelectSheet`'in `first` seçeneğidir. `showDistrictFilterSheet` onu `null` ilçe olarak, pencerenin seçilmeden kapanmasından ayrı döndürür.
- Aynı il yeniden seçilirse ilçe kalır. İl değişince tarih ve saat kalır.
- Hata yazısı, o alan çiftinde bir şey değişince silinir. İki çiftin hatası birlikte görünebilir. Hatalı ilk çift `FormAnchors` ile görünür yere kayar.
- Fiyatlar `PriceInput.parse` ile okunur; `empty` ve `zero` filtre değildir, `invalid` hatadır.

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. `HourOptions`, `PitchFilter`, modeli ve iki repository'yi, ardından `pitch_filter_test`'i yaz.
   - Kontrol: `flutter test test/models/pitch_filter_test.dart` → geçer
2. İki favori kartını yaz, galeriye ekle.
   - Kontrol: `flutter test test/widgets/gallery_test.dart` → geçer
3. `PitchSearchProvider`'ı ve ekranın Tüm sahalar sekmesini yaz; adresi `screenBuilders`'a ekle.
   - Kontrol: `flutter analyze` → sorun yok
4. Filtrele penceresini ve filtre etiketlerini yaz.
   - Kontrol: `flutter test test/screens/search` → geçer
5. `FavoritesProvider`'ı ve Favorilerim sekmesini yaz.
   - Kontrol: `flutter test` → bütün testler geçer
6. Uygulamayı çalışan backend'le girişsiz ve oyuncu hesabıyla dene.
   - Kontrol: 9. bölümdeki telefon maddesi geçer

## 7. Uç durumlar

- **Beklerken filtre uygulanırsa:** Yazılan metin filtreyle birlikte gider; süre dolunca ikinci istek gitmez.
- **Seçilen saat ekran açıkken başlarsa:** Etiket kalır, yenilenen liste boş gelir (17). Filtrele yeniden açılınca saat boşalır.
- **Saat, Filtrele açıkken başlarsa:** "Sahaları göster" pencereyi kapatmaz. Günün son saatiyse tarih de boşalır ve hatalı alan tarih olur; yoksa filtre, saat hiç seçilmemiş gibi uygulanırdı.
- **İki kalbe art arda dokunulursa:** İki istek de gider; birinin yenilemesi diğer kartı geri getirmez.
- **Silmenin cevabı kaybolursa:** Kart geri gelir; yeniden denemek güvenlidir (17).
- **Görünmeyen saha:** Üç fiyatı `null`'dır; fiyat satırı çizilmez, karta dokunulmaz, kalbi çalışır.
- **Kısa ekran ve klavye:** 320 × 480'de klavye açıkken başlık, sekmeler, arama alanı ve etiketler ekrana sığmaz. `PinnedTop` üst parçaları kalan yükseklikten 120 eksiğine sınırlar; bunlar kendi içinde kayar; durum görünümü de kayabilir olmalıdır.
- **Uzun işletme adı:** Favori kartında ad, kalbin altına girmeden kesilir.
- **Çıkış yapılınca:** Giriş ekranı açılır ve menüdeki ekranlar kapanır; arama, filtre ve favoriler sonraki kişiye kalmaz. Ayrıca temizleme yazılmaz.

## 8. Sınırlar

- Sonuçlar telefonda süzülmez ve sıralanmaz; sıra backend'den gelir.
- Harita, konuma göre arama, sıralama seçeneği ve kayıtlı arama eklenmez.
- Tüm sahalar'daki kartlarda kalp yoktur; favoriye ekleme Saha sayfasındadır.
- Son arama ve filtre telefona kaydedilmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → önceki prompt'larınkiler dahil bütün testler geçer
- [ ] `pitch_filter_test` (FR-22):
  - Etiket yazıları Ekran 7'deki gibidir; yalnız en az, yalnız en çok, ikisi, ikisi aynı ve kuruşlu fiyat dahil
  - İl etiketi kalkınca `query`'de `provinceId`, `districtId`, `date` ve `hour` yoktur
  - Cumartesi 14:30'da ilk saat 15:00, 15 gün vardır; 23:10'da ilk gün pazardır; tam 21:00'de 21:00 başlamıştır
- [ ] `search_screen_test`:
  - Girişsizde sekme yoktur ve `/api/favorites` istenmez (FR-09)
  - Kartta fiyat aralığı, tek fiyat, puan ve "Henüz puan yok" doğru yazılır (FR-17)
  - 0,4 saniye dolmadan istek gitmez; yalnız boşluk yazılınca hiç gitmez; "1.234 saha bulundu" yazar, sonuç yoksa yazmaz
  - Ekran kapanınca bekleyen arama gönderilmez
  - Saha sayfasından dönünce aramanın klavyesi geri gelmez
  - İkinci sayfa kaydırınca gelir; gelmezse "Devamı yüklenemedi." çıkar ve kendiliğinden yeniden istenmez
  - Saha sayfasından dönünce iskelet çıkmaz, kaydırma yeri kalır; yenilenemezse eski liste kalır. Arama değişince liste en üstten başlar
  - Yükleme, bağlantı hatası ve boş durumda arama alanı yerinde kalır (FR-64)
- [ ] `filter_sheet_test` (FR-22):
  - İl seçilmeden ilçe, tarih ve saat açılmaz
  - Bütün alanlar doluyken istek parametreleri 17'deki gibidir, dört etiket ve düğmede "4" görünür, kartta "21:00 · 1.500 TL" yazar
  - Karta dokununca adres `/pitches/1?date=2026-12-26&hour=21`'dir; dönünce filtre durur
  - Tarih var saat yok, en çok fiyat en azdan küçük, 9 haneli fiyat → istek gitmez; doğru alan hatalıdır
  - Başlamış saat pencere açılırken, tarih değişince ve "Sahaları göster"e basınca boşalır; 22:50'de seçilen 23:00, 23:01'de uygulanırsa pencere açık kalır
  - Pencere karartılmış yerden kapatılınca filtre değişmez; "Temizle" sonrası istek parametresizdir
  - "Temizle" hata yazılarını da siler
  - 320 × 480 ekranda 2 kat yazıyla hatalı çift görünen yere kayar
  - Arama beklerken etikete dokununca metin ve filtre tek istekte gider
- [ ] `favorites_test` (FR-24):
  - Kart cevap beklenmeden kalkar; bağlantı hatasında eski yerine döner ve şerit çıkar; "Yeniden dene" kaldırır
  - Sekme değişince klavye kapanır
  - İki kart art arda çıkarılırken ilkinin yenilemesi ikinciyi geri getirmez; son kart çıkınca boş durum görünür
  - Görünmeyen sahada "Şu an yayında değil" yazar, fiyat yoktur, karta dokununca bir şey açılmaz
  - Tüm sahalar'da tarih ve saat seçiliyken favoriden açılan adres `/pitches/1`'dir
- [ ] `search_layout_test`: ekran ve pencereleri 320 × 480, 360 × 640 ve 1000 × 700 boyutlarda, 2 kat yazı boyutunda, 140 karakterlik adlarla, dört etiketle, klavye açıkken ve iki temada taşmaz; arama alanı klavyenin üstünde kalır (FR-65)
- [ ] Telefonda: girişsiz kişi İstanbul'da yarın 21:00'de boş saha arar ve kartı açar; oyuncu favorisini çıkarır, uçak modunda çıkarmayı dener ve kart geri gelir

## 10. Çıktılar

- Girişsiz kişinin ve oyuncunun kullandığı çalışan Saha arama ekranı
- Filtrele penceresi ve filtre etiketleri
- Favorilerim sekmesi
