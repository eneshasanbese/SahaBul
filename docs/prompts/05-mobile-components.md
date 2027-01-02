# [05] Mobil Ortak Bileşenler

## 1. Amaç ve kapsam

- **Hedef:** Birden çok ekranda kullanılan 74 bileşen hazırdır; ekran prompt'ları onları yalnız dizer. Tarih, saat, para ve puan her yerde aynı biçimde yazılır. Yükleniyor, hata, boş ve liste devamı durumları tek yerden çizilir. Uygulama 320 genişlikteki telefondan tablete kadar taşmadan çalışır.
- **Karşılanan gereksinimler:** FR-64, FR-65
- **Kapsam dışı:**
  - Tek ekranda kullanılan 37 bileşen → 5. bölümdeki "Diğer prompt'ların yazacağı bileşenler" tablosu
  - Alt menü ve rozet → 04'te yazıldı
  - Ekranların kendisi, alanların doğrulama kuralları ve hata yazıları → ekranın kendi prompt'u
  - Boş durumun simgesi ve metni, iskeletin dizilişi → ekranın kendi prompt'u; burada parçaları yazılır

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/04-mobile-foundation.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `context.colors`, `FilledIcon`, `AppBadge`, `AppError`, `ViewState`, `LoadProvider`, `PageResult`, `TestApp`
- **Diğer modüllere verdikleri** (bütün ekran prompt'larına):
  - `lib/widgets/` altındaki bileşenler
  - `Formats`, `TurkishText` → yazım biçimleri, Türkçe arama metni ve baş harfler
  - `StateBuilder`, `PagedProvider`, `PagedList` → veri gösteren ekranlar
  - `ActionState`, `FormErrors`, `AppStrip`, pencereler → işlem yapan ekranlar

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | 3. Görsel kurallar: bütünü (Ortak bileşenler tabloları dahil); 4. Ortak durumlar |
| [docs/03](../03-technical-architecture.md) | 3. Klasörler (Mobil), 4. Katman kuralları (Mobil), 5. API ve hata kuralları, 13. Test |
| [docs/02](../02-functional-requirements.md) | FR-22 (ad araması), FR-46 (puan yuvarlama), FR-64, FR-65 |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `lib/app.dart` | değişecek | `MaterialApp.router`'ın `builder`'ı `AppFrame` ile sarılır |
| `lib/core/formats.dart` | yeni | Yazım biçimleri ve Türkiye saati |
| `lib/core/day_range.dart` | yeni | Takvimde seçilen gün veya aralık |
| `lib/core/turkish_text.dart` | yeni | Türkçe küçük ve büyük harf, arama metni, baş harfler |
| `lib/core/text_limit.dart` | yeni | Metin alanının karakter sınırı |
| `lib/core/action_state.dart` | yeni | Tek işlemin sürme ve hata durumu |
| `lib/core/form_errors.dart` | yeni | Alan adı → hata yazısı |
| `lib/core/load_provider.dart` | değişecek | 5. bölümdeki ek üyeler |
| `lib/core/paged_provider.dart` | yeni | Sayfa sayfa yüklenen liste |
| `lib/widgets/layout/` | yeni | `AppFrame`, `ContentWidth`, `FormBody` |
| `lib/widgets/text/`, `buttons/`, `fields/`, `cards/`, `bars/`, `sheets/`, `states/` | yeni | 5. bölümdeki bileşenler; her sınıf kendi dosyasında |
| `test/flutter_test_config.dart` | yeni | Testlere Roboto'yu yükler, `AppPhoto.source`'u değiştirir |
| `test/support/gallery.dart` | yeni | Her bileşenin örnek verili hâlleri |
| `test/core/`, `test/widgets/` | değişecek | 9. bölümdeki testler |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Ortam değişkenleri, migration, API:** Yok.
- Görünümün ölçüsü, rengi ve yazısı docs/05'teki aynı adlı satırdadır; burada yalnız sınıflar ve davranış yazar.
- Bileşenler model sınıfı değil düz değer alır (`String`, `num`, `DateTime`, işlev). `DateTime` veya tutarı sayı olarak alan bileşen onu içinde `Formats` ile yazar.

### Bileşenler

Virgülle ayrılan bileşenler aynı sınıfın hâlleridir. Süslü parantezdeki değerler adıyla verilir ve isteğe bağlıdır; `required` yazan zorunludur.

| Klasör | Bileşen | Sınıf |
|---|---|---|
| `text` | Ana başlık | `MainHeader(title, {action})` |
| | İç başlık | `InnerHeader(title, {step, trailing, onBack})`; `onBack` verilmezse geri simgesi telefonun geri tuşu gibi çalışır (`Navigator.maybePop`). Ödeme'nin pasif ve simgesiz başlığını (`back`) 22 ekler |
| | İlerleme çizgisi | `StepLine(total, done)` |
| | Sekme çubuğu | `AppTabs(labels, selected, onSelect)` |
| | Ayrıntı başlığı | `DetailTitle(title, subtitle)` |
| | Bölüm başlığı | `SectionTitle(text, {trailing})` |
| | Açıklama | `BodyText(text)`; kalın kısım `**` arasında yazılır |
| | Not | `NoteText(text)` |
| | Bağlantı, Pasif bağlantı | `AppLink(text, onTap)`; `onTap` `null` ise pasif |
| | Ortalı satır | `CenteredLine({text, link})` |
| `buttons` | Ana düğme, Tehlikeli düğme | `PrimaryButton(label, onPressed, {busy, danger})` |
| | İkincil düğme çifti, Pasif ikincil düğme | `SecondaryButtonPair(first, second)`; `SecondaryButton`'un `onPressed`'i `null` ise pasif |
| | Simgeli bağlantı | `IconLink(icon, text, onTap)`; yorum kartındaki "Cevap yaz" için küçüğü `IconLink.small(icon, text, onTap)` |
| `fields` | Alan, Hatalı alan, Pasif alan | `AppField(label, controller, {hint, helper, error, onChanged, keyboard, formatters, enabled, secret})`; `secret` kart alanları içindir |
| | Metin alanı | `AppTextArea(label, controller, maxLength, {hint, helper, error, onChanged})` |
| | Parola alanı | `PasswordField(…AppField değerleri)`; `enabled: false` iken göster simgesi de dokunulmaz |
| | Telefon alanı | `PhoneField(controller, {label, hint, prefix, error, onChanged})`; değeri `phone` ile `+90` ve 10 hane olarak okunur. `prefix: false` "+90" yazısını ve çizgisini kaldırır (Ekran 16) |
| | Kod alanı, Hatalı kod alanı | `CodeField(controller, {error, onChanged})` |
| | Alan çifti | `FieldPair(first, second, {helper, error})` |
| | Seçim alanı, Pasif seçim alanı | `SelectField(label, value, onTap, {helper, error})`; `onTap` `null` ise pasif |
| | Parçalı seçici | `SegmentedPicker(options, selected, onSelect, {label})` |
| | Arama alanı | `SearchField(controller, hint, {onFilter, filterCount})` |
| | Filtre satırı | `FilterRow(note, onFilter, filterCount)` |
| | Filtre etiketi | `FilterChips(items)`; her öğe yazı ve `onRemove` |
| | Onay kutusu | `CheckRow(text, value, onChanged, {error})` |
| | Satır formu | `RowForm(title, children, {onRemove})` |
| | Ay takvimi | `MonthCalendar(today, selection, isSelectable, onSelect, {range})`; `selection` ve `onSelect`'in değeri `DayRange`'dir. Seçimin son gününün ayıyla açılır |
| | Gün seçici | `DayPicker(days, today, selected, onSelect)` |
| `cards` | Kart | `AppCard(child)` |
| | Bilgi kutusu, Simgeli bilgi kutusu | `InfoBox(text, {icon, link, textAlign})`; `link`, yazının sonundaki bağlantı |
| | Bilgi kartı | `InfoCard(items)`; `items`, `InfoItem(label, value, {isNote})` listesidir. `isNote: true` not gibi serbest yazılar içindir |
| | Satır kartı | `RowCard(rows)` |
| | Satır, Değerli satır, Etiketli satır, Çıkış satırı, Tehlikeli satır, Dış bağlantı satırı | `AppRow(icon, text, {onTap, value, tag, kind, busy})`; `kind`: `normal`, `noArrow`, `link` (oksuz, bağlantı renginde), `danger`, `external`; `busy` sağda küçük yükleniyor işareti gösterir ve dokunmayı kapatır |
| | Rol etiketi | `RoleTag(text, {small})` |
| | Durum etiketi | `StatusTag(text, tone)`; `positive`, `neutral`, `negative` |
| | Kayıt satırı | `RecordRow(icon, title, description, {onTap})` |
| | Saha kartı | `PitchCard(photoUrl, lines, {bottom, corner, faded, onTap})`; `corner` ve `faded` 20'deki favori kartları içindir |
| | Puan satırı | `RatingLine(average, count)` |
| | Yıldızlar | `Stars(filled, size)` |
| | Puan özeti | `RatingSummary(average, count, {title})` |
| | Yorum kartı | `ReviewCard(name, date, stars, text, replies, {required today, flag, onReply})` |
| | Cevap listesi | `ReplyList(replies, {required today})`; `replies`, `ReplyData(name, date, text, {isBusiness, flag})` listesidir: `isBusiness` işletme etiketini çizer, `flag` bayrağın yeridir. Tek cevabı `ReplyTile(reply, {required today})` çizer; 35 onu çizgisiz kullanır |
| | Alıntı kutusu | `QuoteBox(name, text)` |
| | Rezervasyon kartı | `BookingCard(startsAt, businessName, pitchLine, {price, tag, trailing, onTap})` |
| | İlan kartı | `PlayerAdCard(startsAt, businessName, pitchLine, positions, {tag, trailing, onTap})`; rezervasyon kartının aksine tutar almaz. `positions`, `AdCardRow(position, level, openSpots, fee)` listesidir: mevki ve seviye yazısı, kalan yer, ücret. Kalan yeri 0 olan satır doludur |
| | Durum kartı | `StatusCard(tag, text, {row})`; `tag` bir widget'tır: `StatusTag` veya onu çizen bir etiket |
| | Kişi satırı | `PersonRow(name, {description, third, trailing})` |
| `bars` | Şerit | `AppStrip.error(context, error, {text, required onRetry})` |
| | Bilgi şeridi | `AppStrip.info(context, text, {above})` |
| | Seçim çubuğu | `SelectionBar(selection, price, button, {error})`; `selection` bir parçadır, 22'de geri sayım gösterir. `price` hazır yazıdır: "1.500 TL", "kişi başı 150 TL" |
| | Alt çubuk | `BottomBar(button)` |
| `sheets` | Pencere, Kayan form penceresi | `showAppSheet<T>(context, builder)`; içeriği `SheetFrame(title, children, {link, under, footer, fullHeight, busy, error, gap, aboveSection, aboveChildren})` çizer: `link` başlığın sağındaki bağlantı, `under` başlığın altındaki kaymayan not veya etiket, `footer` alttaki düğme. Kayan form penceresinde `fullHeight: true`. İstek sürerken `busy: true` pencereyi kapattırmaz; `error`, `footer`'ın üstündeki hata yazısıdır. Boşluklar: `gap` parçaların arası (verilmezse 12), `aboveSection` bölüm başlığının üstündeki fazladan boşluk (9), `aboveChildren` parçaların üstü (6, `under` varsa `gap` kadar); karar penceresi docs/05'teki kendi ölçülerini verir |
| | Seçenek satırı | `OptionRow(text, selected, onTap)`; halkası ayrı parçadır: `OptionRing(selected, {enabled})` |
| | Seçim penceresi | `showSelectSheet<T>(context, title, options, {selected, first, search, emptyText})` → seçilen değer veya `null`; `options`, `SelectOption(value, label)` listesini veren işlevdir: eldeki listeyi doğrudan, backend'den geleni `Future` olarak döndürür. `first` en üstte duran, arama alanına yazı yazılınca görünmeyen seçenektir |
| | Onay penceresi | `showConfirmSheet(context, title, text, confirmLabel, cancelLabel, onConfirm, {danger, extra, errorText})` → yapıldıysa `true`; `onConfirm` `Future<bool>` döndürür, `false` pencereyi açık bırakır. Açıklaması olmayan pencerede `text` boştur ve yeri de kalmaz. Düğme tehlikeli düğmedir; `danger: false` ana düğme yapar. `errorText(ApiError)` koda özel yazıyı verir, `null` ise genel yazı çıkar |
| | Karar penceresi | `showDecisionSheet(context, title, children, {tag, reject, approve})` → `SheetDecision.reject`, `SheetDecision.approve` veya seçilmeden kapatılırsa `null`. `reject` ve `approve` düğmelerin yazısıdır; ikisi birlikte verilmezse düğme yoktur. Düğme pencereyi kapatır; onayı ve isteği ekran yapar |
| | Çakışma penceresi | `showConflictSheet(context, title, text, conflicts)` → dokunulan rezervasyonun kimliği veya `null` |
| `states` | Durum görünümü | `StatusView(icon, title, text, {button, link})`; `StatusView.waiting(title, text)` simgenin yerinde küçük yükleniyor işareti gösterir. `link` ve `waiting` 22 ile gelir |
| | İskelet | `SkeletonBox(width, height, radius)`, `SkeletonCard(kind)` |
| | Küçük yükleniyor işareti | `SmallSpinner({onPrimary})` |

Tabloda olmayan yardımcılar: `AppPhoto(url)` (fotoğraf, yoksa resim simgesi), `StateBuilder<T>`, `PagedList<T>`.

Bileşenlerin içinde kullanılan, sonraki prompt'ların da adıyla kullandığı parçalar:

- `BottomPanel(child)` (`bars`): ekranın altında sabit duran zemin. Seçim çubuğu ve alt çubuk bunun içindedir.
- `IconTap(icon, label, onTap, {required size, required area, required color})` (`buttons`): dokunma alanı (`area`) simgeden büyük olan simge. `label` ekran okuyucu içindir; `onTap` `null` ise dokunulmaz.
- `ErrorText(text)` (`fields`): alanın, seçimin veya düğmenin yanındaki hata yazısı.
- `IconBox(icon, {required size})` (`cards`): kayıt satırının solundaki simge kutusu.
- `LinedColumn(children, {indent})` (`layout`): aralarında çizgi olan satırlar. `indent` çizginin iki yanındaki boşluktur, verilmezse 0'dır.

### Diğer prompt'ların yazacağı bileşenler

| Prompt | Bileşen |
|---|---|
| 07 | Giriş başlığı, Açılış görünümü, Yükleniyor işareti, Profil başı |
| 13 | İşletme kartı |
| 14 | Anahtar satırı, Fotoğraf ızgarası, İşletme saha kartı |
| 15 | Gün saati satırı |
| 16 | Gün özeti, Saat satırı, Saat arası notu |
| 20 | Favori saha kartı, Görünmeyen favori kartı |
| 21 | Fotoğraf alanı, Düz yazı, Puan bağlantısı, Özellik etiketi, Adres kartı, Fiyat kartı, Saat kutuları |
| 22 | Test kartı satırı |
| 25 | Yıldız seçici |
| 28 | İstek kartı |
| 29 | Aranan oyuncular kartı, Gelen istek kartı |
| 31 | Davet kartı |
| 34 | Kullanıcı kartı |
| 35 | Başlık bayrağı, Şikâyet bayrağı, Şikâyet kartı |
| 37 | Doluluk kartı, Gelir kartı, Doluluk tablosu |
| 38 | Gün başlığı, Bildirim kartı, Okunmamış bildirim kartı |

### Yazım biçimleri

- **`Formats.turkey(DateTime)`:** Backend'in UTC zamanını Türkiye saatine (UTC+3) çevirir. Telefonun saat dilimi kullanılmaz; `toLocal()` yazılmaz. Diğer işlevler Türkiye saatine çevrilmiş değer alır.

| İşlev | Örnek | İşlev | Örnek |
|---|---|---|---|
| `date(d, {required today})` | "20 Aralık", "20 Aralık 2025" | `time(d)` | "21:00" |
| `dayDate(d)` | "Cmt 26 Aralık" | `hourRange(23)` | "23:00–00:00" |
| `dateAt(d, {required today})` | "22 Aralık'ta", "20 Aralık 2025'te" | `money(1250.5)` | "1.250,50 TL" |
| `dateUntil(d, {required today})` | "29 Aralık'a kadar" | `dateSince(d, {required today})` | "10 Eylül'den beri" |
| `shortDate(d)` | "Cmt 26 Ara" | `moneyRange(1000, 1500)` | "1.000–1.500 TL" |
| `timeAt(d)` | "18:07'de", "10:00'da" | `fee(150)`, `fee(0)` | "150 TL", "Ücretsiz" |
| `shortDateTime(d)` | "Cmt 26 Ara, 21:00" | `rating(4)` | "4,0" |
| `monthYear(d)` | "Ocak 2027" | `count(1204)` | "1.204" |
| `phone("+905001112233")` | "+90 500 111 22 33" | `percent(57.5)` | "%58" |
| `dayRange(a, b, {required today})` | "1–24 Aralık" | `countOf(184)` | "184'ü" |

- **`today`:** Yılın yazılıp yazılmayacağı bugüne bağlıdır. Bugünün tarihi dışarıdan verilir, varsayılanı yoktur; unutulursa kod derlenmez. Bugünü veren `Formats.today()`'i 13 ekler.
- **Yılın eki:** Son hane 1, 2, 7, 8 → "de"; 3, 4, 5 → "te"; 6, 9 → "da". Son hane 0 ise onlar basamağına bakılır: 10, 30, 90 → "da"; 20, 50, 80, 00 → "de"; 40, 60 → "ta"; 70 → "te". `dateSince`, `dateAt`'in sonuna "n beri" ekler. `dateUntil`'de yılın eki: 1, 3, 4, 5, 8 → "e"; 2, 7 → "ye"; 6 → "ya"; 9 → "a"; onlarda 10, 30, 40, 60, 90 → "a"; 20, 50 → "ye"; 70, 80, 00 → "e". Ekli saatte aynı kural dakikaya, dakika 00 ise saate uygulanır; 00:00 → "da".
- **`DayRange(first, [last])`:** Ay takviminin seçimi. Tek gün seçiminde ve yalnız başlangıç seçiliyken `last` `null`'dır; `end` o zaman `first`'ü verir. `range` açıkken dokunma kuralı docs/05 Ekran 21'deki "Aralık seç" satırıdır; kural `DayRange.tap(gün)` içindedir, takvim durum tutmaz. İki `DayRange` aynı günlerle eşittir.
- **`TurkishText`:** `searchKey(s)` backend'deki `TurkishText.searchKey` ile aynı sonucu verir. `lower` ve `upper`, Dart'ın çevirisinden önce I/ı ve İ/i harflerini kendisi değiştirir. `initials(ad)` ilk ve son sözcüğün ilk harfini büyük yazar; tek sözcükte tek harf. `possessive(ad)` "-ın" ekini ekler: son ünlüyü `lower` ile bulur, şapkalı ünlüyü şapkasız sayar; ünlü yoksa "'in" yazar.

### Ekran boyutları

- **`AppFrame`:** Bütün uygulamayı sarar. Yazı büyütmeyi 1,3 ile sınırlar. Cihaz ekranının kısa kenarı 600'den küçükse yalnız dikey yönü açar, değilse bütün yönleri; ölçü `View.of(context).display`'den okunur.
- **`ContentWidth`:** İçeriği ortada en çok 600 genişlikte tutar. Zemin ve çizgi bunun dışında çizilir. `MainHeader`, `InnerHeader`, `StepLine`, `AppTabs`, `DayPicker`, `FormBody`, `PagedList`, `SelectionBar`, `BottomBar` ve `StateBuilder`'ın iskeleti, hata ve boş görünümü onu kendi içinde kullanır. Ekran, bunların dışında kalan parçasını kendisi `ContentWidth`'e koyar. Kayan içerikte sınır kaydırma alanının içindedir; kenardaki boşluktan da kaydırılır.
- **`FormBody(children, {header, bottom, bottomKey, gap})`:** Kenar boşlukları, parçalar arası boşluk ve altta duran düğme. `header` kenar boşluksuz, tam genişlikte çizilir ve içerikle birlikte kayar. İçerik kısaysa düğme ekranın altındadır, uzunsa içeriğin sonunda kayar. `SliverToBoxAdapter` ve düğme için `SliverFillRemaining(hasScrollBody: false)` ile yazılır.
- **`secret` alan:** Telefon değeri doldurmaz, kaydetmeyi önermez ve klavye öğrenmez: `autofillHints: null`, `autocorrect`, `enableSuggestions` ve `enableIMEPersonalizedLearning` `false`.
- **`FieldPair`:** Ekran genişliği 360'tan küçükse veya `MediaQuery.textScalerOf(context).scale(1) > 1` ise alt alta dizer.

### Durumlar

- **`StateBuilder<T>(provider, skeleton, empty, builder, {error})`:** `ViewState`'in dört hâlini çizer. Hata hâlinde bağlantı veya sunucu hatasının `StatusView`'ı çıkar, "Yeniden dene" `load()` çağırır. `error(hata)` kendi görünümü olan hata kodunda o görünümü, diğerlerinde `null` döndürür.
- **`LoadProvider`'a eklenenler:** `loadCount` herkese açıktır, diğerleri `@protected`'dır.

  | Üye | Ne işe yarar |
  |---|---|
  | `loadCount` | `load()`'un kaç kez çağrıldığı; `PagedList`'in kaydırma yeri buna bağlıdır |
  | `lastRequest` | Son isteğin numarası. Alt sınıf isteğinin başında saklar; cevap gelince numara değişmişse cevap eskimiştir |
  | `refreshing` | `refresh()` sürüyor |
  | `ignorePendingRequest()` | Süren isteğin cevabını geçersiz sayar |
  | `changeState(state)` | Durumu değiştirip dinleyicilere haber verir; provider kapandıysa bir şey yapmaz |

- **`PagedProvider<T>`:** `LoadProvider<PagedData<T>>`'dir. Alt sınıf `fetchPage(page)` ve `idOf(item)` yazar. `PagedData`: `items`, `totalItems`, `hasNext`, `more` (`idle`, `loading`, `failed`).

  | Metot | Ne yapar |
  |---|---|
  | `load()` | İlk sayfayı ister; filtre değişince de çağrılır |
  | `loadMore()` | Sonraki sayfayı ister. Süren istek varsa, liste bittiyse veya `refresh()` sürüyorsa bir şey yapmaz |
  | `refresh()` | O ana kadar yüklenen sayfaların hepsini sırayla yeniden ister, hepsi gelince birden değiştirir. `loadMore()` sürüyorsa bir şey yapmaz; bitince, başarısız olsa da dinleyicilere haber verir |
  | `remove(id)`, `removeAll(kimlikler)` | Kayıtları listeden, listede olanların sayısını da toplamdan hemen çıkarır; sonra bir kez `refresh()` çağırır. Hiçbiri listede değilse bir şey yapmaz. Kayıt kalmazsa boş durum, devamı varsa `load()` |
  | `replace(kayıt)` | Aynı `idOf`'lu kaydı yerinde değiştirir; sıra ve toplam aynı kalır, istek gitmez. Süren isteği geçersiz sayar, `more` `idle` olur. Kayıt listede yoksa bir şey yapmaz |

- **`PagedList<T>(provider, itemBuilder, {header, gap, top})`:** `ListView.builder`. `gap` kartların arasıdır, `header` ile ilk kartın arası da odur; verilmezse 10'dur. docs/05'in Sayfa düzeni'nde başka değeri olan ekran (Bildirimler) kendi değerini verir. `top` listenin üstündeki boşluktur, verilmezse 16'dır; listenin üstünde yerinde duran bir parça (arama alanı) varsa `gap` kadar verilir. Liste kaydırılınca klavye kapanır. Son kart çizilince `loadMore()` çağırır; `failed` hâlinde kendiliğinden çağırmaz, "Yeniden dene" bekler. Kaydırma yeri `PageStorageKey` ile sekmeye ve provider'ın son `load()`'una bağlıdır: `load()`'la gelen liste en üstten başlar; `refresh()`'te, sekme değişince ve ekrana dönünce yer kalır.

### Yorumdaki bayrağın yeri

`flag`, baş satırının sağ üst köşesine `Stack` ile konur; dokunma alanı sola ve aşağı uzanır. Baş satırını yükseltmez, yorumu ve cevabı daraltmaz. Adın sağında simge kadar yer bırakılır. Bayraklı cevap en az 40 yüksekliktedir; yoksa dokunma alanının altı kesilir.

### İşlemler ve hatalar

- **`ActionState`:** `busy`, `error`, `run(işlem)`. İşlem sürerken ikinci `run` yok sayılır. `AppError`'ı yakalayıp `error`'a yazar, başarılıysa `true` döndürür.
- **Hatanın yeri:**

  | Nerede | `ConnectionError` | `ServerError` | `ApiError` |
  |---|---|---|---|
  | Sayfa | Şerit, "Yeniden dene" aynı işlemi yapar | Aynı | `fieldErrors` `FormErrors`'a yazılır; diğer kodların yazısı ekranın prompt'undadır |
  | Pencere | Ana düğmenin 8 üstünde yazı | Aynı | Aynı |

  Yazılar docs/05'in 4. bölümündedir. Ekranın tanımadığı `ApiError` kodu sunucu hatası gibi gösterilir.
- **`FormErrors`:** `of(alan)`, `set(alan, yazı)`, `addAll(eşleme)`, `replaceAll(eşleme)`, `clear(alan)`. `replaceAll` eski yazıların hepsini siler; form yeniden gönderilirken kullanılır. Alanın değeri değişince o alanın hatası silinir; bunun için `onChanged` kullanılır. `controller` dinlenmez, çünkü imleç hareketinde de haber verir. `error` boş metinse alanın yalnız kenarı hata renginde olur; yazısı ortak olan alanlarda kullanılır.
- **`AppStrip`:** `ScaffoldMessenger` ve yüzen `SnackBar` ile yazılır. Durumu 401 olan `ApiError`'da `AppStrip.error` hiçbir ekranda şerit çıkarmaz: oturum kapanmıştır, Giriş açılır ve nedenini oturum düşmesi şeridi yazar. `ownerSuspended` hatada da hiçbir ekranda şerit çıkmaz; ekran askı görünümüne geçer (FR-70). `SnackBar.action` kullanılmaz; düğme içeriğin parçasıdır. Alt menü, `SelectionBar` ve `BottomBar`, `Scaffold.bottomNavigationBar`'da durduğu için şerit onların üstüne kendiliğinden çıkar. `above`, bilgi şeridinin üstünde duracağı düğmenin `GlobalKey`'idir.
- **Pencereler:** `showModalBottomSheet` ile açılır: `useRootNavigator: true`, `isScrollControlled: true`, `enableDrag: false`. Yükseklik, ekranın %85'ini ve klavyenin üstünde kalan yeri aşmaz. `ActionState` sürerken `SheetFrame`'in `busy`'si `true`'dur; `PopScope` pencereyi kapattırmaz. Hazır pencerelerin hepsi `SheetFrame` ile çizilir; içeriği sonradan gelen pencere de onu kullanır. Beklerken yükleniyor işaretini, hatada yazıyı `SheetMessage(child)` seçenek satırı yüksekliğinde ortalar; seçim penceresi de bunu kullanır. Başlık ile kayan parçalar iki ayrı kaydırma alanıdır; içeriği arayan test ikincisine bakar.

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. `Formats`, `TurkishText`, `TextLimit`, `ActionState`, `FormErrors`, `PagedProvider` ve testlerini yaz; `LoadProvider`'ı uyarla.
   - Kontrol: `flutter test test/core` → geçer
2. `flutter_test_config.dart`, `AppFrame`, `ContentWidth`, `FormBody` ve testlerini yaz; `AppFrame`'i `app.dart`'a ekle.
   - Kontrol: `flutter test test/widgets/layout_test.dart` → geçer
3. `text/`, `buttons/` ve `cards/` bileşenlerini yaz, `gallery.dart`'a ekle.
   - Kontrol: `flutter test test/widgets/gallery_test.dart` → geçer
4. `fields/` bileşenlerini ve testlerini yaz, galeriye ekle.
   - Kontrol: `flutter test test/widgets/fields_test.dart test/widgets/gallery_test.dart` → geçer
5. `states/`, `StateBuilder` ve `PagedList`'i yaz, galeriye ekle.
   - Kontrol: `flutter test test/widgets/states_test.dart` → geçer
6. `bars/` ve `sheets/` bileşenlerini yaz, galeriye ekle.
   - Kontrol: `flutter test test/widgets/strip_test.dart test/widgets/sheets_test.dart` → geçer
7. Bütün testleri çalıştır.
   - Kontrol: `flutter analyze` → sorun yok; `flutter test` → bütün testler geçer

## 7. Uç durumlar

- **Kök `Navigator`:** `useRootNavigator` verilmezse pencere alt menü ekranında menünün üstünden başlar ve menüyü karartmaz.
- **İstek sürerken kapanan pencere:** Kapanmasına izin verilirse istek bitince çalışan `pop`, pencere yerine alttaki ekranı kapatır.
- **Penceredeki yazı alanı:** `TextEditingController`, pencerenin içindeki durumlu bileşende oluşur ve kapanır. Pencereyi açan ekranda `await`'ten sonra kapatılırsa pencere kapanırken "used after being disposed" hatası çıkar.
- **Çıkarılan kayıttan sonra devam:** `remove` veya `removeAll`'un ardından yenileme düşerse backend'deki sayfalar çıkan kayıt kadar kaymıştır; sıradaki `loadMore`, `kalan kayıt ~/ 20` numaralı sayfayı ister, yoksa kayıt atlanır.
- **Kapanmış ekranın şeridi:** "Yeniden dene"ye ekran kapandıktan sonra basılabilir; kapanmış `ActionState`'in `run`'ı bir şey yapmaz.
- **Şeritte ölçü:** Ekran yüksekliği ve alt pay `ScaffoldMessenger`'ın `context`'inden okunur. Ekranın içindeki `SafeArea` alt payı sıfırlar ve şerit yanlış yere çıkar.
- **Yenileme ile liste devamı:** İkisi birlikte çalışırsa düşen yenileme, "yükleniyor" satırını kalıcı bırakır; bu yüzden biri sürerken diğeri başlamaz.
- **Kayan sayfalar:** İki istek arasında kayıt eklenirse aynı kayıt iki sayfada gelebilir; `idOf` ile tekrarı atılır.
- **`FormBody` içinde esneyen çocuk:** `SliverFillRemaining`'in içine `LayoutBuilder` veya liste konmaz, hata verir. İçerik ayrı sliver'dadır; `FieldPair` de `LayoutBuilder` değil `MediaQuery` kullanır.
- **`Container` ve `alignment`:** En az yükseklik verilen düğmede `alignment` kullanılırsa düğme bütün boşluğu kaplar; `Center(heightFactor: 1)` kullanılır.
- **Seçim penceresinde ortalama:** Seçili satır `Scrollable.ensureVisible(alignment: 0.5)` ile ortalanır. Satırlar bunun için `ListView.builder` ile değil `Column` ile yazılır; en çok 81 satır vardır.
- **Kod alanı:** Altı kutunun üstünde tek görünmez `TextField` durur; yapıştırma çalışır. Rakam olmayanlar atılır, altıncı rakamda istek kendiliğinden gitmez.
- **Metin alanının sınırı:** `TextLimit` ve sayaç `String.length` ile sayar; backend'in `@Size`'ı da böyle sayar. `TextField.maxLength` kullanılmaz: emojiyi 1 sayar ve backend'in reddettiği yazıya izin verir. Uzun yazı sınırdan kesilirken emoji ortadan bölünmez (`text.characters`).
- **Telefon alanı:** Yapıştırılan "0500…", "+90 500…" ve "90500…" aynı 10 haneye iner. Rakamlar yazıldıkça 3-3-2-2 gruplanır, imleç yerinde kalır.
- **Fotoğraf:** `CachedNetworkImage` testte eklenti hatası verir. `AppPhoto` kaynağını değiştirilebilen `AppPhoto.source` işlevinden alır; varsayılanı `CachedNetworkImageProvider`'dır. Yüklenemeyen fotoğraf, fotoğraf yokmuş gibi görünür.
- **Dış bağlantı:** `canLaunchUrl` çağrılmaz; Android'de ek izin ister ve yanlış "hayır" dönebilir. `launchUrl` doğrudan çağrılır.
- **Testte yazı tipi:** Flutter'ın test yazı tipi harfleri gerçekten geniş çizer ve olmayan taşmaları gösterir. Roboto, `FLUTTER_ROOT` altındaki `bin/cache/artifacts/material_fonts/` klasöründen yüklenir (`roboto-regular.ttf`, küçük harfle).
- **Testte ağ:** `flutter_test_config.dart`, `TestWidgetsFlutterBinding.ensureInitialized()` çağırmaz. Çağırırsa Flutter bütün testlerde HTTP'yi sahte 400 cevabına bağlar ve 04'ün `api_client_test`'i bozulur.
- **Yarım yıldız yok:** Yıldızlar yalnız dolu veya boş çizilir; sayı docs/05'teki kuralla bulunur.

## 8. Sınırlar

- 5. bölümde başka prompt'a verilen bileşen önceden yazılmaz; ekran yazılmaz.
- Bileşen API çağırmaz, provider okumaz ve ekran adresi bilmez; veriyi ve işlevi dışarıdan alır.
- Ekranlar kendi tarih, para veya telefon biçimini yazmaz; `Formats` kullanır.
- Hazır Material bileşeni (`AppBar`, `Card`, `Chip`, `AlertDialog`, `DatePicker`) kullanılmaz; görünüm docs/05'tendir.
- Bileşenin görünümü docs/05'teki satırıyla çelişirse kod düzeltilir; docs/05 değiştirilmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → bütün testler geçer
- [ ] `gallery_test` (FR-65): 74 bileşenin hepsi galeride vardır ve uzun yazılarla şu birleşimlerin hiçbirinde taşma vermez: 320, 360 ve 1000 genişlik × 1 ve 2 kat yazı boyutu × iki tema
- [ ] `layout_test` (FR-65):
  - Telefonun yazı boyutu 2 kat iken uygulamadaki yazı 1,3 kat büyür
  - Kısa kenarı 360 olan cihazda yalnız dikey, 800 olanda bütün yönler açılır
  - 1000 genişlikte `ContentWidth`'i kendi içinde kullanan her bileşenin yazıları ve düğmeleri ortadaki 600'dedir; başlığın zemini 1000 genişliktedir
  - Kısa formda düğme ekranın altından 18 yukarıdadır; kısa ekranda kaydırınca görünür
  - `FieldPair` 360'ta yan yana, 359'da ve büyük yazıda alt altadır
- [ ] `formats_test`:
  - "Yazım biçimleri" tablosundaki her örnek; 12 ayın ve 2024–2040 yıllarının üç eki ("-da", "-dan beri", "-a kadar"); bir günün 1440 dakikasının eki
  - `countOf`: 0'ı, 1'i, 2'si, 6'sı, 9'u, 10'u, 40'ı, 70'i, 100'ü, 1.000'i, 1.204'ü. `dayRange`: tek gün, aynı ay, iki ay, geçen yıl ve iki yıla yayılan aralık
  - `2026-12-31T21:00:00Z` → 1 Ocak 2027, 00:00; telefonun saat dilimi sonucu değiştirmez
- [ ] `turkish_text_test`: "  IŞIK İnönü " → "ışık inönü"; "ışıl inan" → "Iİ"; "Ayşe Nur İnce" → "Aİ"; "admin" → "A"; iyelik eki "Cem Koç'un", "Ece Kaya'nın", "Ali Örgü'nün", "IŞIK'ın", "Mehmet Ş.'in"
- [ ] `paged_provider_test` (FR-64):
  - Üst üste iki `loadMore` tek istek gönderir; tekrar gelen kayıt bir kez görünür
  - Düşen devam eldeki kartları korur, yeniden deneme aynı sayfayı ister; son sayfadan sonra istek gitmez
  - Yenileme yüklü sayfaların hepsini ister; düşerse eski liste kalır
  - Devam sürerken yenileme, yenileme sürerken devam başlamaz
  - 45 kayıtlık listede `remove`'dan sonra yenileme düşerse kaydırınca kalan 44 kaydın hepsi bir kez görünür; tek kayıt çıkınca boş durum
  - 65 kayıtlık listenin yüklü 40'ından `removeAll` ile 25'i çıkıp yenileme düşerse kaydırınca kalan 40 kaydın hepsi görünür. Listede olmayan kimlik toplamı düşürmez; tek yenileme gider
  - `loadMore` sürerken `replace` edilen kayıt, geç gelen cevaptan sonra da yenisidir; aynı sayfa yeniden istenebilir
- [ ] `form_errors_test`: hata yalnız kendi alanı değişince silinir; `replaceAll` eski yazıları siler ve bir kez haber verir
- [ ] `action_state_test`: çift dokunuş tek istek; hata yakalanır; kapandıktan sonra gelen cevap ve yeni `run` hata vermez
- [ ] `states_test` (FR-64):
  - `StateBuilder` dört hâli çizer; bağlantı ve sunucu hatasının yazıları docs/05'teki gibidir; "Yeniden dene" yeniden yükler
  - `PagedList` sona gelince devamı ister, düşünce kendiliğinden yeniden istemez, yenilemede kaydırma yeri değişmez; `load()`'la gelen liste en üstten başlar
- [ ] `strip_test`:
  - Şerit alt menünün 12 üstünde, yanlardan 12 içeridedir; 1000 genişlikte 576 genişliktedir
  - 4 saniyede kalkar; yenisi eskisinin yerini alır; "Yeniden dene" şeridi kaldırıp işlemi yapar
  - `above` verilen bilgi şeridi, alt hareket çubuğu olan telefonda da düğmenin 12 üstündedir
  - 401 ve `OWNER_SUSPENDED` hatasında şerit çıkmaz
- [ ] `sheets_test`:
  - Pencere alt menüyü örter; karartılmış yere dokununca kapanır, istek sürerken dokunma ve geri tuşu kapatmaz
  - Pencere aşağı sürüklenince kapanmaz
  - 320 × 640 ekranda 300 yükseklikte klavye açıkken taşma olmaz; 320 × 480 ekranda 80 kelimelik başlık kendi içinde kayar, içerik ve düğme görünür
  - Seçim penceresi seçili satır ortada açılır; "ığ" yazınca "Iğdır" bulunur, "ig" yazınca bulunmaz; pencere küçülmez
  - Oturum düşünce açık pencere kapanır
  - `onConfirm` `false` döndürünce onay penceresi açık kalır; listesi gelmeyen seçim penceresi "Yeniden dene" ile yükler
  - Yazı alanı olan pencere klavye açıkken kapatılınca hata oluşmaz
- [ ] `text_limit_test`: 500 sınırına 300 tane "😀" yapıştırınca 250'si kalır ve sayaç "500/500" olur; 499 harften sonraki emoji bölünmeden atılır; dolu alanda araya harf yazılmaz, silme çalışır
- [ ] `fields_test`: kod alanına "12a 34567" yapıştırınca "123456" kalır; 7. bölümdeki üç telefon yazımı aynı değeri verir; değer değişince hata kalkar; ay takviminde seçilemeyen gün dokunuşa cevap vermez, üçüncü dokunuş ve başlangıçtan önceki gün yeni aralık başlatır
- [ ] `fields_test`, `secret` alan: telefon doldurmaz, kaydetmeyi önermez, klavye öğrenmez
- [ ] `app_photo_test`: fotoğraf yoksa ve yüklenemezse ortada resim simgesi durur, hata oluşmaz

## 10. Çıktılar

- `lib/widgets/` altında 74 ortak bileşen
- Türkiye saatiyle çalışan tek yazım biçimi sınıfı
- Dört durumlu ve sayfalı ekranların hazır görünümü; tek kurallı şerit, pencere ve hata gösterimi
- Bütün bileşenleri farklı genişlik, yazı boyutu ve temada deneyen galeri testi
