# [29] İlan Ayrıntısı Ekranı

## 1. Amaç ve kapsam

- **Hedef:** Oyuncu ilanda boş bir satır seçip istek gönderir, isteğini geri çeker veya katılımından vazgeçer. İlan sahibi istekleri kabul veya reddeder, oyuncu çıkarır, ilanı kapatır. Kabulden sonra ikisi birbirinin telefonunu görür.
- **Karşılanan gereksinimler:** FR-49, FR-51, FR-52, FR-53, FR-54, FR-55, FR-71 (kapanan ilanın ve düşen isteğin gösterilmesi), FR-72
- **Kapsam dışı:**
  - İlan ve istek listeleri, ilan açma → 28
  - Başlık bayrağı ve Şikâyet et penceresi → 35
  - Bildirimden açılma → 38

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/05-mobile-components.md`, `07-account-screens.md`, `13-business-screens.md`, `23-booking-screens.md`, `26-player-ad-api.md`, `27-join-request-api.md`, `28-ad-list-screens.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `LoadProvider` (`replacesData`, `setData`, `setError`, `refresh`), `RefreshOnReturn`, `AppRoutes`, `screenBuilders`
  - 05 → `InnerHeader`, `DetailTitle`, `SectionTitle`, `InfoCard`, `InfoBox`, `NoteText`, `AppLink`, `IconTap`, `OptionRing`, `BottomPanel`, `ErrorText`, `StatusCard`, `PersonRow`, `RowCard`, `AppRow`, `AppCard`, `SecondaryButtonPair`, `SelectionBar`, `PrimaryButton`, `showConfirmSheet`, `AppStrip`, `StateBuilder`, `StatusView`, `SkeletonBox`, `ActionState`, `Formats`
  - 07 → `FakeApi`, `TestApp`; 13 → `Formats.today()`; 23 → `PhoneLink`
  - 26, 27 → ilan ayrıntısı, kapatma ve istek adresleri
  - 28 → `AdRepository`, `JoinRequestRepository`, `AdPosition`, ilan enum'ları, `adTag`, `requestTag`
- **Bu ekranı açanlar:** 28'deki ilan ve istek kartları, İlan aç, Rezervasyon ayrıntısındaki "İlanım"; geçici ekranın yerine artık bu ekran açılır
- **Diğer modüllere verdikleri:**
  - `AdDetailScreen`, `AdDetailProvider` → 35
  - `/ads/:adId` → 38

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | Ortak bileşenler (Aranan oyuncular kartı, Durum kartı, Kişi satırı, Gelen istek kartı, Seçim çubuğu, Simgeli bilgi kutusu, Onay penceresi), Yazım biçimleri, 4. Ortak durumlar, Ekran 13 (durum etiketleri), Ekran 14 |
| [docs/02](../02-functional-requirements.md) | FR-49, FR-51 – FR-55, FR-71, FR-72 |
| [docs/06](../06-authentication-authorization.md) | 3. bölümdeki ilan satırları |
| [26](26-player-ad-api.md) | 5. Teknik sözleşme: `AdDetailResponse`, ilanı kapatma |
| [27](27-join-request-api.md) | 5. Teknik sözleşme: API, eklenen alanlar, hata kodları |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `lib/core/routing/screen_builders.dart` | değişecek | `/ads/:adId` |
| `lib/core/formats.dart` | değişecek | `feePerPerson`: "kişi başı 150 TL", "Ücretsiz" |
| `lib/models/ad.dart` | değişecek | `AdPosition`: `full`, `label` ("Forvet · İyi"), dolmuş kopya |
| `lib/models/ad_detail.dart` | yeni | `AdDetail`, `MyRequest`, `AdRequest` (cevap bekleyen istek), `AdParticipant` (katılan, telefonuyla), `AdCloseReason` |
| `lib/repositories/ad_repository.dart` | değişecek | `detail`, `close` |
| `lib/repositories/join_request_repository.dart` | değişecek | `send`, `withdraw`, `leave`, `accept`, `reject`, `remove` |
| `lib/providers/ad_detail_provider.dart` | yeni | İlan, seçilen satır, bütün işlemler |
| `lib/widgets/cards/wanted_players_card.dart`, `incoming_request_card.dart` | yeni | [05'in dağılımındaki](05-mobile-components.md#diğer-promptların-yazacağı-bileşenler) iki bileşen |
| `lib/screens/ads/ad_detail_screen.dart` | yeni | Başlık, ortak parçalar, "Bu ilan artık yok" |
| `lib/screens/ads/joiner_section.dart`, `owner_section.dart` | yeni | Katılmak isteyenin ve ilan sahibinin bölümleri |
| `lib/screens/ads/ad_confirm_sheet.dart` | yeni | Dört onay penceresinin ortak işleyişi: koda özel yazı, hatadan sonra yenileme |
| `lib/screens/call.dart` | yeni | `call`: numarayı `PhoneLink` ile açar, açılamazsa şerit çıkarır; 23'teki `staff_section.dart` da bunu kullanır |
| `test/support/gallery.dart` | değişecek | İki yeni bileşen: halkalı, halkasız, dolu satırlı; düğmeleri açık, pasif, notlu |
| `test/support/ad_json.dart`, `ad_screens.dart`, `test_app.dart` | değişecek | Örnek ilan ayrıntıları, ekranı açan ve parçalarını okuyan yardımcılar |
| `test/widgets/cards_test.dart`, `gallery_test.dart` | değişecek | İki bileşenin ölçüleri, galerideki sayı |
| `test/models/ad_detail_test.dart` | yeni | Beklenmeyen cevaplar |
| `test/screens/ads/ad_detail_screen_test.dart`, `ad_request_test.dart`, `own_ad_test.dart`, `ad_detail_layout_test.dart` | yeni | İstek gönderme ve durumlar; gönderilmiş istek; ilan sahibi; taşma |

## 5. Teknik sözleşme

- **Paketler, ortam değişkenleri, migration:** Yok.
- **API:** Yeni adres yok. [26'daki](26-player-ad-api.md#api) `GET /api/ads/{id}` ve `POST /api/ads/{id}/close` ile [27'deki](27-join-request-api.md#api) altı işlem adresi kullanılır. Hepsi güncel `AdDetail` döndürür; tanınmayan enum değeri `ServerError`'dur. İlan sahibine `requests`, `participants` veya `totalRequestCount` gelmediyse ya da bir isteğin satırı `positions`'ta yoksa da öyledir.

### Hangi görünüm

- **Kim:** `own` `true` ise ilan sahibinin, değilse katılmak isteyenin görünümü. Oturumdaki kullanıcıyla karşılaştırma yapılmaz.
- **Süreler:** `lastHour`, `started` ve `ended` kullanılır; telefonun saatiyle karşılaştırma yapılmaz. Yalnız "Bugün, " öneki `Formats.today()` ile bulunur.
- **Kabul edilmiş istek**, ilk uyan satıra göre çizilir:

  | Cevap | Durum kartı | Tehlikeli satır ve not |
  |---|---|---|
  | `matchCancelled` | İptal yazısı | Yok |
  | `ended` | "… olarak maça katıldın." | Yok |
  | `started` | "… olarak maça katılıyorsun." | Yalnız süren maç notu |
  | `lastHour` | Aynı | Yalnız "1 saatten az" notu |
  | Diğer | Aynı | "Katılımdan vazgeç" ve notu |

  "İlan sahibi" bölümü bu satırlardan bağımsızdır; `ownerPhone` doluysa vardır.
- **İlan sahibinin bilgi kutusu:** `CLOSED` ilanda `closeReason` ile seçilir; `null`, maça 30 dakikadan az kalmasıdır.

  | `closeReason` | docs/05'teki satır |
  |---|---|
  | `OWNER` | Sahibi kapattı |
  | `BOOKING_CANCELLED` | Rezervasyon iptal edildi |
  | `REMOVED` | Yönetici kaldırdı |
  | `SUSPENDED` | Sahibi askıya alındı |

- **"İstekler (3)":** `requests`'in uzunluğudur. Boşsa iki nottan hangisinin yazacağını `totalRequestCount`'un 0 olup olmadığı belirler.
- **"Kabul et":** İsteğin satırında `openCount` 0 ise pasiftir.
- **Kişi eksi simgesi:** İlan `CLOSED` değilken ve `lastHour` `false` iken vardır. Ekran okuyucu yazısı "<oyuncunun adı> çıkar", telefon simgesininki "Ara"dır.
- **Katılanın telefonu:** `PersonRow`'un üçüncü satırında `AppLink`; dokununca arama uygulaması açılır. Sağdaki tek simge çıkarma simgesidir.
- **Bileşenler:** `WantedPlayersCard(rows, {selected, onSelect})`; `onSelect` `null` ise halkasızdır. `IncomingRequestCard(name, description, {onReject, onAccept, note})`; işlevi `null` olan düğme pasiftir.

### `AdDetailProvider(adId)`

`LoadProvider<AdDetail>`. `NOT_FOUND` için `replacesData` `true` döner ve ekran "Bu ilan artık yok" görünümüne geçer.

- **Seçim:** Satırın kimliği tutulur. Yenilenen ilanda o satır dolduysa veya istek gönderildiyse seçim kalkar. İstek sürerken seçim değişmez.
- **Başarılı işlem:** Cevap `setData` ile yazılır; ilan yeniden istenmez.
- **Kabul ve ret:** İlan başına aynı anda tek işlem gider. Sürerken bütün "Reddet" ve "Kabul et" düğmeleri pasiftir; yoksa geç gelen cevap yeni durumu ezerdi.

### Hatalar

| İşlem | Kod | Ne olur |
|---|---|---|
| Gönderme | `ALREADY_REQUESTED` | `detail(id)` okunur, başarı gibi işlenir |
| | `POSITION_FULL` | Satırın `openCount`'u hemen 0 yapılır, seçim kalkar, seçim çubuğunda docs/05'teki iki yazıdan uyanı durur; arkada `refresh()` çağrılır. Yazı, satır seçilince silinir |
| | `NOT_FOUND` | "Bu ilan artık yok" |
| Kabul, ret | `JOIN_REQUEST_CHANGED` | `detail(id)` okunur, docs/05'teki bilgi şeridi çıkar |
| | `POSITION_FULL` | `detail(id)` okunur; şerit çıkmaz, kartın notu yeter |
| Vazgeçme | `LAST_HOUR` | Pencere açık kalır, yazı `errorText` ile |
| Çıkarma | `LAST_HOUR`, `AD_CLOSED` | Aynı |
| Geri çekme, vazgeçme, çıkarma | `JOIN_REQUEST_CHANGED`, `BOOKING_ALREADY_CANCELLED` | Aynı istek içinde `detail(id)` okunur, pencere yazısız kapanır |
| Hepsi | Diğer | 05'teki genel kural |

`detail(id)` okunamazsa o hata gösterilir. Penceredeki istek en az bir kez hata aldıysa ve pencere işlem yapılmadan kapandıysa `refresh()` çağrılır; hiç istek gitmediyse çağrılmaz.

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. Modeli, repository metotlarını ve provider'ı yaz.
   - Kontrol: `flutter analyze` → sorun yok
2. İki bileşeni yaz, galeriye ekle.
   - Kontrol: `flutter test test/widgets/gallery_test.dart` → geçer
3. Ekranı katılmak isteyenin bölümüyle yaz, `screenBuilders`'a ekle.
   - Kontrol: `flutter test test/screens/ads` → katılan testleri geçer
4. İlan sahibinin bölümünü yaz.
   - Kontrol: `flutter test` → bütün testler geçer
5. Uygulamayı çalışan backend'le iki oyuncu hesabıyla dene.
   - Kontrol: 9. bölümdeki telefon maddeleri geçer

## 7. Uç durumlar

- **İstek gitti, cevap yolda kayboldu:** "Yeniden dene" `ALREADY_REQUESTED` alır ve "İsteğin" bölümü görünür. Diğer işlemler backend'de yinelenebilir (27); yeniden basmak güvenlidir.
- **Dolan satırdan sonra yenileme başarısız:** Satır yine dolu görünür, çünkü yer telefonda 0 yapılmıştır.
- **Seçim kaldırılınca:** Seçim çubuğu bütünüyle kalkar; önceki "az önce doldu" yazısı geri gelmez.
- **Listedeyken kapanan ilan:** Dokununca "Bu ilan artık yok" görünür; geri dönünce liste yenilenir ve kart kalkar. İsteği olan oyuncu kapanmış ilanı görmeyi sürdürür.
- **Ekran açıkken 1 saatin altına inilirse:** Tehlikeli satır veya kişi eksi simgesi ekranda kalır; basınca backend reddeder. Pencere kapanınca ekran yenilenir ve yerine not gelir.
- **İşlem sürerken geri dönülürse:** İşlem tamamlanır, kapanmış ekranda şerit çıkmaz.
- **Dolmuş ilan:** İlan sahibi bekleyen istekleri görür ve reddedebilir. Oyuncu çıkarılınca cevapla birlikte "Kabul et" açılır.
- **Aynı mevki ve seviyede iki satır:** Satır kimliğiyle ayrılır; istek dokunulan satıra gider.
- **1 Ocak'a düşen istek:** `createdAt` önce `Formats.turkey` ile çevrilir; 31 Aralık 22:00 UTC "1 Ocak'ta" yazar.

## 8. Sınırlar

- İsteğin veya oyuncunun durumu cevap gelmeden ekranda değiştirilmez; yalnız dolan satır bunun dışındadır.
- Kabul, ret ve gönderme için onay penceresi eklenmez.
- Oyuncuya diğer katılanlar ve istek sayısı; ilan sahibine sonuçlanmış istekler ve bekleyen oyuncunun telefonu gösterilmez.
- İlan düzenleme, mesajlaşma ve oyuncu profili eklenmez.
- Ekran açık dururken kendiliğinden yenilenmez.
- 35'in bayrağı için boş yer, pasif simge veya geçici yazı konmaz.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → önceki prompt'larınkiler dahil bütün testler geçer
- [ ] `ad_detail_test`: tanınmayan enum, ilan sahibinde eksik liste ve ilanda olmayan satırın isteği `ServerError` verir
- [ ] `cards_test`: halkalı satır seçilir, dolu satır soluktur ve seçilmez; satır en az 58 yüksekliktedir
- [ ] `ad_detail_screen_test`, istek gönderme (FR-49, FR-51):
  - İlan, notu ve ücretsiz, dolu satırlarıyla çizilir; maç bugünse "Bugün, " yazar
  - 26 Aralık 21:00 UTC'deki maç "Paz 27 Aralık · 00:00–01:00" yazar
  - Dolu satır seçilmez; seçim değişir, yeniden dokununca kalkar. İstek sürerken seçim değişmez, ikinci basış istek göndermez
  - Gönderince satırın kimliği gider, "İsteğin" bölümü gelir, halkalar ve seçim çubuğu kalkar, ilan yeniden istenmez
  - `lastHour` iken uyarı satır seçilmeden görünür (FR-54)
  - Bağlantı hatasında seçim kalır; "Yeniden dene" `ALREADY_REQUESTED` alınca istek görünür
  - `POSITION_FULL`'da yenileme başarısız olsa da satır dolu görünür; boş satır varken ve yokken doğru yazı çıkar, başka satır seçip bırakınca yazı geri gelmez
  - Yenilenen ilanda dolmuş satırın seçimi kalkar
  - Açarken, gönderirken ve ekrana dönünce gelen `NOT_FOUND` "Bu ilan artık yok" gösterir, "Yeniden dene" yoktur (FR-55)
  - Ekrana dönünce bağlantı yoksa eski ilan kalır
- [ ] `ad_request_test`, gönderilmiş istek (FR-51, FR-53, FR-54):
  - Bekleyen, kabul edilmiş, son 1 saat, süren, biten, rezervasyonu iptal edilmiş ve sonuçlanmış beş durum docs/05'teki etiket, yazı ve satırla çizilir; "1 Ocak'ta" doğru yazar
  - Telefon yalnız kabul edilmiş istekte görünür, arama uygulamasını açar, açılamazsa şerit çıkar
  - Geri çekme ve vazgeçme doğru adrese gider; `LAST_HOUR` yazısı pencerede kalır, kapatınca ekran yenilenir
  - İstek bu sırada kabul edildiyse veya rezervasyon iptal edildiyse pencere yazısız kapanır, yeni durum görünür
  - Geri çekmede yeni durum okunamazsa pencere hatayla açık kalır
  - Hata alan geri çekme penceresi kapatılınca ilan yenilenir
  - İstek gitmeden "Vazgeç" denince ilan yeniden istenmez
- [ ] `own_ad_test`, ilan sahibi (FR-52, FR-53, FR-55, FR-71, FR-72):
  - "1/2", istek kartları geliş sırasıyla, katılanlar telefonlarıyla görünür; "İlanı açan" yoktur. Dolu satırın isteğinde yalnız "Kabul et" pasiftir ve not çıkar
  - Kabul edilen "Katılanlar"a geçer; işlem sürerken diğer kartın düğmesi istek göndermez. Son yer dolunca bilgi kutusu ve "Doldu" gelir
  - Reddedilen istek listeden kalkar, düğmeler yeniden açılır
  - Ret bağlantı hatası alırsa kart kalır, "Yeniden dene" aynı cevabı gönderir
  - İki "istek yok" yazısı ayrılır
  - Katılanın numarası arama uygulamasını açar, açılamazsa şerit çıkar
  - `JOIN_REQUEST_CHANGED` ekranı günceller ve şerit çıkarır; `POSITION_FULL` şeritsiz günceller
  - Çıkarma penceresi oyuncunun adını ve satırını yazar; `LAST_HOUR` ve `AD_CLOSED` yazıları pencerede kalır; oyuncu kendisi ayrıldıysa pencere yazısız kapanır
  - `lastHour` iken ve kapanmış ilanda kişi eksi simgesi yoktur
  - Kapatma penceresinin uzun ve kısa yazısı; kapanınca satırlar, istekler ve "İlanı kapat" kalkar, katılanlar ve telefonları kalır. Beş kapanma nedeni doğru yazıyı gösterir
- [ ] İşlem sürerken geri dönülürse hata oluşmaz, şerit çıkmaz; yükleme, bağlantı ve sunucu hatası docs/05'teki gibidir (FR-64)
- [ ] `ad_detail_layout_test`: ekran ve pencereleri 320 × 480, 360 × 640 ve 1000 × 700 boyutlarda, 2 kat yazı boyutunda, 140 karakterlik işletme adıyla, 100 karakterlik kişi adıyla, 500 karakterlik notla, beş satırla, 8 haneli ücretle ve iki temada taşmaz; seçim çubuğu açıkken satırlar kaydırılabilir (FR-65)
- [ ] Telefonda: ikinci oyuncu istek gönderir, ilan sahibi kabul eder; ikisi de diğerinin numarasını görür ve arama uygulamasında açar. Oyuncu vazgeçince numara iki tarafta da kalkar, yer boşalır
- [ ] Telefonda: ilan sahibi ilanı kapatır; isteği olmayan üçüncü hesap listesindeki karta dokununca "Bu ilan artık yok" görür

## 10. Çıktılar

- Satır seçerek istek gönderilen, geri çekilen ve vazgeçilen ilan ayrıntısı
- İlan sahibinin istekleri cevapladığı, oyuncu çıkardığı ve ilanı kapattığı görünüm
- Kabulden sonra iki tarafta da arama uygulamasını açan telefon satırı
