# [35] Şikâyet Ekranları

## 1. Amaç ve kapsam

- **Hedef:** Oyuncu, sahip ve çalışan telefondan yorumu, cevabı ve ilanı şikâyet eder. Yönetici bekleyen şikâyetleri menüdeki sayıdan görür, inceler, reddeder veya içeriği kaldırır.
- **Karşılanan gereksinimler:** FR-62, FR-63, FR-75 (bekleyen şikâyet sayısı)
- **Kapsam dışı:**
  - Kimin neyi şikâyet edebileceği ve kaldırmanın sonuçları → 33; ekranlar yalnız cevaptaki alanları okur
  - Saha sayfasındaki yorum kartları (21) ve "Değerlendirmen" kartı (25) bayraksız kalır

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/05-mobile-components.md`, `07-account-screens.md`, `13-business-screens.md`, `21-pitch-screen.md`, `25-review-screens.md`, `28-ad-list-screens.md`, `29-ad-detail-screen.md`, `33-complaint-api.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `LoadProvider` (`setData`, `refresh`), `RefreshOnReturn`, `AppRoutes`, `screenBuilders`, alt menüdeki "Şikâyetler"
  - 05 → `MainHeader`, `InnerHeader` (`trailing`), `AppTabs`, `FilterRow`, `FilterChips`, `OptionRow`, `ReviewCard`, `ReplyList`, `ReplyTile`, `QuoteBox`, `PlayerAdCard`, `InfoCard`, `InfoBox`, `NoteText`, `SectionTitle`, `StatusTag`, `AppCard`, `AppTextArea`, `PrimaryButton`, `SecondaryButtonPair`, `SheetFrame`, `showAppSheet`, `showSelectSheet`, `showConfirmSheet`, `AppStrip`, `PagedProvider` (`replace`, `removeAll`), `PagedList`, `StateBuilder`, `StatusView`, `SkeletonCard`, `SmallSpinner`, `SheetMessage`, `ActionState`, `Formats`
  - 07 → `FormProvider`, `FakeApi`, `TestApp`
  - 13 → `Formats.today()`, `badgeSources`, `MenuBadgeProvider.refresh()`, karar akışı, bekleyip sonra dolan pencere
  - 21 → `PitchReview`; 28 → `AdSummary`
  - 25 → `PitchReviewsScreen`, `PitchReviewsProvider`, `PitchReviewCard` (`onComplain` bu prompt'ta eklenir); 29 → `AdDetailScreen`, `AdDetailProvider`
  - 33 → sekiz adres, `complainable` ve `complained` alanları
- **Diğer modüllere verdikleri:** Yok

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | Ortak bileşenler (Başlık bayrağı, Şikâyet bayrağı, Şikâyet kartı, Filtre satırı, Filtre etiketi, Seçenek satırı, Seçim penceresi, Karar penceresi, Onay penceresi), Yazım biçimleri, 4. Ortak durumlar, Ekran 9, Ekran 14, Ekran 24; Ekran 22'deki işletme pencereleri |
| [docs/02](../02-functional-requirements.md) | FR-62, FR-63, FR-75 |
| [05](05-mobile-components.md) | 5. Teknik sözleşme: yorumdaki bayrağın yeri, `PagedProvider`, `PagedList` |
| [33](33-complaint-api.md) | 5. Teknik sözleşme: şikâyet etme, şikâyet alanları, yönetim, hata kodları |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `lib/core/routing/screen_builders.dart` | değişecek | `/complaints` |
| `lib/models/complaint.dart` | yeni | Enum'lar, `ComplaintSummary`, `ComplaintDetail`, şikâyet edilen içerik |
| `lib/models/pitch_review.dart`, `ad_detail.dart` | değişecek | `complainable`, `complained`; bayrağı dolduran kopya |
| `lib/repositories/complaint_repository.dart`, `complaint_admin_repository.dart` | yeni | Şikâyet etme; yöneticinin beş adresi |
| `lib/providers/pitch_reviews_provider.dart`, `ad_detail_provider.dart` | değişecek | `complain` |
| `lib/providers/complaints_provider.dart`, `complaint_detail_provider.dart` | yeni | Sekmeler ve filtre; açılan şikâyet |
| `lib/providers/menu_badge_provider.dart` | değişecek | `badgeSources`'a bir satır |
| `lib/widgets/buttons/complaint_flag.dart`, `header_flag.dart` | yeni | [05'in dağılımındaki](05-mobile-components.md#diğer-promptların-yazacağı-bileşenler) iki bayrak |
| `lib/widgets/buttons/flag_tap.dart` | yeni | `FlagTap`: iki bayrağın ortak çizimi, dokunma alanı ve ekran okuyucu yazısı |
| `lib/widgets/cards/complaint_card.dart`, `complaint_tag.dart` | yeni | Şikâyet kartı; kartın ve karar penceresinin sonuç etiketi |
| `lib/widgets/cards/ad_summary_card.dart` | yeni | `AdSummaryCard`: `AdSummary`'den `PlayerAdCard`. İlanlar ve karar penceresi kullanır |
| `lib/widgets/pitch/pitch_review_card.dart` | değişecek | `onComplain`: verilirse yorumun ve cevapların bayrağı çizilir |
| `lib/screens/complaints/complaint_sheet.dart` | yeni | Şikâyet et penceresi; Ekran 9 ve 14 aynısını açar |
| `lib/screens/complaints/complaints_screen.dart`, `complaint_detail_sheet.dart`, `complaint_texts.dart` | yeni | Ekran 24, karar penceresi, sayıya ve türe göre değişen metinler |
| `lib/screens/reviews/pitch_reviews_screen.dart`, `lib/screens/ads/ad_detail_screen.dart` | değişecek | Bayraklar ve pencere |
| `lib/screens/ads/ads_screen.dart` | değişecek | Kartlar `AdSummaryCard` ile |
| `test/support/gallery.dart` | değişecek | İki bayrağın boş ve dolu hâli; bayraklı yorum kartı; şikâyet kartı: etiketsiz ve iki etiketle |
| `test/screens/pitch_page/`, `test/screens/bookings/`, `test/screens/reviews/`, `test/screens/ads/` | değişecek | Örnek yorum, cevap ve ilan gövdelerine iki yeni alan |
| `test/screens/business/businesses_screen_test.dart`, `test/providers/menu_badge_test.dart` | değişecek | Yönetici girişinde `/api/admin/complaints/pending-count` da istenir |
| `test/providers/pitch_reviews_provider_test.dart` | değişecek | 9. bölümdeki şikâyet testleri |
| `test/models/complaint_test.dart` | yeni | Kod adları, içeriğin türe göre okunması, beklenmeyen veri, bayrağı dolduran kopya |
| `test/support/complaint_json.dart`, `complaint_screens.dart` | yeni | Örnek cevaplar; Şikâyetler'i açan ve pencerelerini okuyan yardımcılar |
| `test/screens/complaints/` | yeni | `complaint_flag_test`, `complaints_screen_test`, `complaint_decision_test`, `complaints_layout_test` |

## 5. Teknik sözleşme

- **Paketler, ortam değişkenleri, migration:** Yok.
- **API:** Yeni adres yok; [33'teki](33-complaint-api.md#5-teknik-sözleşme) sekiz adres kullanılır.
- **Modeller:** Sonuç ve tarihi tek değerde durur: `ComplaintOutcome({result, at})`, bekleyen şikâyette `null`. Ayrıntıdaki içerik türe göre `ReviewContent`, `ReplyContent` veya `AdContent`'tir. Şunlar `ServerError`'dur: tanınmayan tür, neden veya sonuç; `result` ile `resolvedAt`'ten yalnız birinin dolu olması; listede `text` ile `startsAt`'in ikisinin de boş olması; türün içeriğinin gelmemesi; yorumda, cevapta veya ilanda `complainable` ya da `complained` alanının gelmemesi (eksik alan "bayrak yok" sayılmaz).
- **`ComplaintRepository`:** `send(tür, id, neden, açıklama)`; adresi tür seçer.
- **`ComplaintAdminRepository`:** `list(status, type, page)`, `pendingCount()`, `detail(id)`, `reject(id)`, `removeContent(id)`. Tür seçilmediyse `type` parametresi eklenmez. `removeContent`, kapanan şikâyetlerin kimliklerini döndürür.

### Bayraklar

| `complained` | `complainable` | Bayrak |
|---|---|---|
| `true` | — | Dolu, dokunulmaz |
| `false` | `true` | Boş, pencereyi açar |
| `false` | `false` | Yok |

- **Yalnız bu iki alana bakılır.** Oturumdaki role, `own` alanına veya içeriği yazana göre karar verilmez.
- **`ComplaintFlag(complained, label, onTap)`** `ReviewCard`'ın ve cevabın `flag` yerine, **`HeaderFlag`** (aynı değerler) `InnerHeader`'ın `trailing`'ine verilir. `ComplaintFlag`'in simgesi baş satırının ortasındadır; üst boşluğu büyüyen yazıya göre hesaplanır.
- **`PitchReviewCard(…, {onComplain})`:** `onComplain(cevap)`; yorumun kendisi şikâyet ediliyorsa cevap `null`'dur. Verilmeyen kartta (Ekran 8, 12 ve karar penceresi) bayrak yoktur.
- **Ekran okuyucu yazısı:** "Yorumu şikâyet et", "Cevabı şikâyet et", "İlanı şikâyet et"; doluysa "Şikâyet ettin". `Semantics(container: true)` ile yazılır, yoksa dolu bayrağın yazısı kartın yazısına karışır.

### Şikâyet et penceresi

`showComplaintSheet(context, gönder)` pencerenin nasıl kapandığını `ComplaintSheetEnd` ile döndürür: `untouched` (istek gitmedi), `sent`, `contentGone` (`NOT_FOUND`) veya `failed` (son istek başka hata aldı). Kontrol ve istek 07'nin `FormProvider.send`'inden geçer. Ana düğme `footer`'dadır. Açıklamanın başındaki ve sonundaki boşluk atılır, boşsa `null` gönderilir. İstek sürerken pencere kapanmaz ve seçim değişmez.

| Cevap | Pencere | Ekran 9 | Ekran 14 |
|---|---|---|---|
| 204 | Kapanır | Yalnız o içeriğin bayrağı dolar, liste yeniden istenmez | Bayrak dolar, ilan yeniden istenmez; seçilen satır kalır |
| `VALIDATION_FAILED` | Açık kalır, yazı kendi alanında | — | — |
| `NOT_FOUND` | Kapanır | `refresh()` beklenir. Ekran hata durumuna geçmediyse Ekran 9'daki şerit | `refresh()` beklenir. İlan hâlâ görünüyorsa Ekran 14'teki şerit |
| `OWNER_SUSPENDED` | Kapanır | `refresh()`; `OwnerSuspendedView` görünür, şerit çıkmaz | — |
| Diğer hatalar | 05'teki genel kural; seçim ve açıklama kalır | — | — |

En az bir hata alındıysa ve pencere gönderilmeden kapandıysa `refresh()` çağrılır; hiç istek gitmediyse çağrılmaz.

- **`PitchReviewsProvider.complain(reviewId, replyId, neden, açıklama)`:** `replyId` doluysa cevap adresine gider. Kart, cevap geldiği andaki listeden kopyalanıp `replace` ile yazılır. Pencere açılırkenki yorum kullanılmaz; bu arada yenilenen listedeki yeni cevap silinirdi.
- **`AdDetailProvider.complain(neden, açıklama)`:** Eldeki ilanın kopyasını `setData` ile yazar.

### Ekran 24: Şikâyetler

- **`ComplaintsProvider`:** Her sekme için ayrı `PagedProvider`; tür filtresi ortaktır. Sekme ilk kez seçildiğinde veya listesi başka filtreyle yüklenmişse `load()`, diğer seçilişlerinde `refresh()`. Ekrana dönünce yalnız açık sekme yenilenir. Aynı filtre yeniden seçilirse istek gitmez.
- **Not:** `totalItems`, `Formats.count` ile; yalnız sonuç varken görünür.
- **Filtre penceresi:** `showSelectSheet`. "Bütün türler" kendi değeri olan bir seçenektir (`ComplaintFilter.all`); `null` dönmesi pencerenin seçmeden kapatıldığı anlamına gelir.
- **`ComplaintCard`:** Tarih Sonuçlanan'da `resolvedAt`, Bekleyen'de `createdAt`'tir; `Formats.date(Formats.turkey(…), today: Formats.today())`. `text` boşsa alıntıdaki metin işletme adı ve `Formats.shortDateTime(Formats.turkey(startsAt))`'tir.
- **Rozet:** `badgeSources`'ta `admin`'e `/complaints` → `pendingCount()` eklenir.

### Karar penceresi

Karta dokununca `showAppSheet` ve `SheetFrame` ile, karttaki türün başlığıyla hemen açılır. `ComplaintDetailProvider` pencereyle oluşur ve kapanır. İçeriği sekme değil, ayrıntıdaki `result` belirler. Bilgi kutusu ve düğme çifti yalnız `result` boşken vardır. Pencere bir `ComplaintAction` ile veya `null` ile kapanır: `RemoveCard(yazı)`, `AskRemoval(şikâyet, {rejectFailed})`, `RefreshList`.

| Sonuç | Ekran ne yapar |
|---|---|
| Reddedildi | Kartı kaldırır, "Şikâyet reddedildi." şeridi |
| `COMPLAINT_ALREADY_RESOLVED` | Kartı kaldırır, "Bu şikâyet zaten sonuçlanmış." şeridi |
| Kaldırma istendi | Pencere kapandıktan sonra onay penceresini açar |
| Bekleyen'den açıldı ama ayrıntısı sonuçlanmış | Kartı kaldırır, şerit yok |
| Ret hatası aldıktan sonra kapatıldı | Açık sekmeyi ve rozeti yeniler |
| Diğer | Hiçbir şey |

- **Kartı kaldırma:** Bekleyen listesinde `removeAll(kimlikler)` ve rozet yenileme. Kart, liste cevabı beklenmeden kalkar. Kaldırmada kimlikler cevaptaki `closedComplaintIds`'tir; `remove` tek tek çağrılmaz.
- **Ret:** İstek sürerken iki düğme de pasiftir ve pencere kapanmaz. Hata yazısı düğme çiftinin 8 üstündedir.
- **Kaldırma onayı:** `showConfirmSheet`; `onConfirm` `removeContent(id)` çağırır. `COMPLAINT_ALREADY_RESOLVED` ret'teki gibi işlenir. Onay penceresi hatadan sonra kapatılırsa açık sekme ve rozet yenilenir. Önce ret hata aldıysa, onay penceresi istek göndermeden kapatılınca da yenilenir.
- **`ComplaintTexts`:** docs/05 Ekran 24'teki metinleri seçer.

  | Metin | Neye bakar |
  |---|---|
  | Bilgi kutusu | `otherPendingCount`; 0 ise kutu yoktur |
  | Onaydaki "birlikte kapanır" cümlesi | 1 + `otherPendingCount` + `replyPendingCount`; 1 ise yazmaz |
  | "Yorumun" veya "Yorumun ve cevaplarının" | `replyPendingCount` 0'dan büyük mü |
  | "İlan zaten kapalı…" | `ad.card.status` `CLOSED` mi. "Birlikte kapanır" cümlesi burada da "Bu işlem geri alınamaz."dan önce durur |
  | Bilgi şeridindeki sayı | `closedComplaintIds`'in uzunluğu; onay açıkken yeni şikâyet gelmiş olabilir |

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. Modelleri ve iki repository'yi yaz; `PitchReview` ve `AdDetail`'e iki alanı ekle, eski testlerin örnek gövdelerini güncelle.
   - Kontrol: `flutter test` → önceki testler geçer
2. İki bayrağı ve şikâyet kartını yaz, galeriye ekle.
   - Kontrol: `flutter test test/widgets/gallery_test.dart` → geçer
3. Şikâyet et penceresini yaz; Ekran 9 ve 14'e bağla.
   - Kontrol: `flutter test test/providers/pitch_reviews_provider_test.dart test/screens/complaints/complaint_flag_test.dart` → geçer
4. Şikâyetler ekranını sekme, filtre ve listeyle yaz; `screenBuilders`'a ve `badgeSources`'a ekle.
   - Kontrol: `flutter test test/screens/complaints/complaints_screen_test.dart test/providers` → geçer
5. Karar penceresini, metinleri ve kaldırma onayını yaz.
   - Kontrol: `flutter analyze` → sorun yok; `flutter test` → bütün testler geçer
6. Uygulamayı çalışan backend'le iki oyuncu, bir sahip ve bir yönetici hesabıyla dene.
   - Kontrol: 9. bölümdeki telefon maddeleri geçer

## 7. Uç durumlar

- **Şikâyet kaydoldu, cevabı gelmedi:** Yeniden göndermek güvenlidir; backend ilk nedeni korur (33). Pencere kapatılırsa yenilenen listede bayrak dolu gelir.
- **Liste yenilenirken gönderilen şikâyet:** Yenilemenin eski cevabı dolan bayrağı geri boşaltmaz; `replace` süren isteği geçersiz sayar.
- **Şikâyet edilirken kaldırılan ilan:** Şikâyet eden oyuncunun ilana isteği varsa ekran ilanın güncel hâlini gösterir; yoksa "Bu ilan artık yok" görünür ve şerit çıkmaz.
- **Yorumla birlikte cevapların kartları:** Yorum kaldırılınca cevap şikâyetlerinin kartları da kalkar. Listede yüklenmemiş kimlikler sayıyı bir daha düşürmez; doğru sayı yenilemeyle gelir.
- **Filtre açıkken kaldırma:** Yalnız görünen kartlar kalkar; diğer türdeki kapanan şikâyetler rozetten düşer.
- **Kaldırılan içeriğin ayrıntısı:** Backend içeriği yine döndürür; Sonuçlanan'da olduğu gibi çizilir.
- **Uzun açıklama ve metin:** Alıntı kutusu 2 satırda kesilir; ayrıntıdaki "Açıklama" ve "Not" kesilmez, pencerenin parçaları kayar, düğmeler yerinde kalır.
- **Testte ekran dışındaki kart:** 320 × 480'de ikinci kart çizilmez; test önce kaydırır.

## 8. Sınırlar

- Şikâyeti geri çekme, düzeltme veya kullanıcının kendi şikâyetlerini listeleme eklenmez.
- Bayrağın görüneceği kişi telefonda hesaplanmaz.
- Şikâyet edene sonucu gösteren yazı veya bildirim eklenmez.
- Ayrıntıdan kullanıcıya, sahaya veya ilana geçiş, içeriği geri getirme ve toplu işlem eklenmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → önceki prompt'larınkiler dahil bütün testler geçer
- [ ] `complaint_test`: 5. bölümdeki beklenmeyen veriler ve yorumda veya cevapta gelmeyen bayrak alanı `ServerError`'dur; şikâyet edilen yorumun veya cevabın yalnız kendi bayrağı dolar
- [ ] `ad_detail_test`: ilanda `complainable` veya `complained` gelmezse `ServerError`'dur
- [ ] `pitch_reviews_provider_test`: şikâyet sürerken yenilenen listedeki yeni cevap kalır; şikâyetten önce başlayan yenilemenin geç cevabı bayrağı boşaltmaz
- [ ] `complaint_flag_test`, yorum ve cevap (FR-62):
  - Bayrak yalnız iki alana göre çizilir; doluya dokununca pencere açılmaz ve ekran okuyucu "Şikâyet ettin" okur
  - Dokunma alanı 40 × 40'tır, sol alt köşesi de çalışır; bayraklı kartta yorumun genişliği bayraksızdakiyle aynıdır, bayraklı cevap en az 40 yüksekliktedir
  - Neden seçmeden istek gitmez, "Bir neden seç." yazar, seçince kalkar; `{"reason": "INSULT", "description": "Kaba."}` kırpılmış gider, yalnız boşluk `null` gider
  - Başarıda yalnız o yorumun veya cevabın bayrağı dolar, liste yeniden istenmez
  - Bağlantı hatasında seçim ve açıklama kalır; `description` hatası alanında yazar. Hatadan sonra kapatınca liste yenilenir, denemeden kapatınca yenilenmez
  - `NOT_FOUND` → pencere kapanır, kart kalkar, şerit çıkar; saha da görünmüyorsa şerit çıkmaz (FR-63). Çalışanda `OWNER_SUSPENDED` → "İşletme sahibinin hesabı askıda"
  - İstek sürerken pencere kapanmaz, seçim değişmez, ikinci istek gitmez
- [ ] `complaint_flag_test`, ilan (FR-62, FR-63):
  - Kendi ilanında ve kaldırılmış ilanda alanlar `false` ise başlıkta bayrak yoktur
  - Başarıda bayrak dolar, ilan yeniden istenmez, seçilen satır kalır ve istek gönderilebilir
  - Bağlantı hatasından sonra pencere kapatılınca ilan yenilenir; şikâyet kaydolduysa bayrak dolu gelir, şerit çıkmaz
  - `NOT_FOUND`: isteği olan oyuncuda şerit çıkar; olmayanda "Bu ilan artık yok" görünür, şerit çıkmaz
- [ ] `complaints_screen_test`, liste (FR-63):
  - Sekmeler doğru `status` ile yüklenir, sıra backend'inkidir; tarih, etiket ve üç not docs/05'teki gibidir. `2026-12-22T21:30:00Z` → "23 Aralık"; `totalItems` 1204 → "1.204 bekleyen şikâyet"
  - Notsuz ilanın alıntısı "Rıhtım Spor Tesisi, Cmt 26 Ara, 22:00"dir
  - Filtre iki sekmede de geçerlidir; kapalı kalan sekme seçilince eski filtrenin kartları görünmeden yüklenir. "Bütün türler" ve etiket filtreyi kaldırır, seçmeden kapatmak değiştirmez; aynı türü yeniden seçmek istek göndermez
  - İkinci sayfa tekrarsız gelir; dönünce ve sekme değişince kaydırma yeri kalır, sekmelerin yeri karışmaz; filtre değişince liste en üstten başlar
  - Yükleme, üç boş durum, iki hata ve tanınmayan değer docs/05'teki gibidir; üst parçalar yerinde kalır (FR-64)
- [ ] `complaint_decision_test` (FR-63):
  - Pencere cevap gelmeden başlığıyla açılır; üç türün parçaları docs/05'teki gibidir, bayrak yoktur; bağlantı hatasında "Yeniden dene" doldurur
  - Sonuçlanan şikâyette etiket ve tarih vardır, düğme ve bilgi kutusu yoktur
  - Ret onaysızdır; kart liste cevabını beklemeden kalkar, şerit çıkar, rozet yenilenir, liste bir kez istenir. İstek sürerken iki düğme de pasiftir ve pencere kapanmaz
  - Onay metni ve şerit: tek şikâyet; 2 şikâyet; cevaplarla 3; yalnız cevaptan gelen; cevap; açık ilan; kapalı ilan tek ve 2 şikâyetle
  - `closedComplaintIds` `[1, 2, 3]` → üç kart birden kalkar, tek yenileme gider, "Yorum kaldırıldı, 3 şikâyet kapandı."
  - Ret veya kaldırma `COMPLAINT_ALREADY_RESOLVED` alırsa kart kalkar, "Bu şikâyet zaten sonuçlanmış." çıkar. Sonuçlanmış açılan şikâyet kapatılınca kart şeritsiz kalkar
  - Hatadan sonra kapatılan iki pencere listeyi ve rozeti yeniler; "Vazgeç" istek göndermez. Ret hata aldıktan sonra kaldırmadan vazgeçilince de yenilenir
- [ ] `menu_badge_test` (FR-75): yöneticide bekleyen şikâyet sayısı görünür, 0 olunca kalkar; diğer rollerde istenmez
- [ ] Oyuncu, sahip ve çalışan `/complaints` adresini açamaz, liste isteği gitmez (FR-10)
- [ ] Şikâyetler, bütün pencereleri ve bayraklı Ekran 9 ve 14, 320 × 480, 360 × 640 ve 1000 × 700 boyutlarda, 2 kat yazı boyutunda, iki temada, uzun ad ve metinlerle taşmaz; Şikâyet et penceresinde klavye açıkken düğme klavyenin üstündedir (FR-65)
- [ ] Telefonda: iki oyuncu aynı yorumu, biri ayrıca altındaki cevabı şikâyet eder; yönetici menüde 3 görür, yorumu kaldırır; üç kart birden kalkar, yorum saha sayfasından ve ortalamadan çıkar (FR-62, FR-63, FR-75)
- [ ] Telefonda: oyuncu bir ilanı şikâyet eder, yönetici ilanı kaldırır; ilan İlanlar'dan kalkar, sahibi yönetici tarafından kaldırıldığını görür. Reddedilen şikâyette içerik yerinde kalır (FR-63)

## 10. Çıktılar

- Yorum, cevap ve ilanda çalışan şikâyet bayrağı ve penceresi
- Sekmeli ve filtreli Şikâyetler ekranı, karar ve kaldırma pencereleri
- Yöneticinin alt menüsünde bekleyen şikâyet sayısı
