# [14] Saha Ekranları

## 1. Amaç ve kapsam

- **Hedef:** Sahip telefondan saha ekler, sahayı yayına alır ve yayından kaldırır. Sahip ve çalışan sahaları listeler, saha bilgilerini ve fotoğraflarını yönetir.
- **Karşılanan gereksinimler:** FR-15, FR-17 (fiyat eksik uyarısı), FR-21 (yayından kaldırma), FR-70
- **Kapsam dışı:**
  - Çalışma saatleri ve Fiyatlar sekmelerinin içeriği → 15; bu prompt sekmeleri çizer, içlerinde geçici görünüm durur
  - Saha yorumları → 25, Rezervasyon ayrıntısı → 23; bu prompt yalnız onları açan satırları yazar
  - Oyuncunun gördüğü saha kartı ve saha sayfası → 20, 21

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/05-mobile-components.md`, `07-account-screens.md`, `10-pitch-api.md`, `13-business-screens.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `LoadProvider` (`setData`, `setError`, `replacesData`), `AppError` (`hasCode`, `ownerSuspended`), `ApiClient`, `AppRoutes`, `screenBuilders`, `PlaceholderScreen`, `RefreshOnReturn`
  - 05 → `FormBody`, `AppTabs`, `StatusCard`, `RowCard`, `AppRow`, `PitchCard`, `RatingLine`, `StatusTag`, `StateBuilder`, alanlar, pencereler, `showConflictSheet`, `AppPhoto`, `AppStrip`, `ActionState`, `FormErrors`, `Formats`
  - 07 → `SessionUser` (rol), `FormProvider`, `FormSender`, `FakeApi`, `TestApp`
  - 10 → saha ve fotoğraf adresleri, hata kodları
  - 13 → `PitchStatus`, `PitchStatusTag`, `FormAnchors`, `EditGuard`, `FormSkeleton`
- **Diğer modüllere verdikleri:**
  - `PitchProvider`, `PitchEditScreen`'in sekme yeri, `OwnerSuspendedView` → 15
  - `SwitchRow` → 15
  - `BookingConflict`, `showBookingConflicts` → 15, 16
  - `PitchText` (saha türü ve kaça kaç yazısı), `ApiClient.photoUrl` → 20, 21

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | Ortak bileşenler (İşletme saha kartı, Fotoğraf ızgarası, Anahtar satırı, Durum kartı, Çakışma penceresi), Yazım biçimleri, 4. Ortak durumlar, Ekran 18, Ekran 19 |
| [docs/02](../02-functional-requirements.md) | FR-15, FR-17, FR-21, FR-70 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Mobil), 5. API ve hata kuralları (Mobil istekler dahil), 9. Fotoğraflar |
| [docs/06](../06-authentication-authorization.md) | 3. İşletme ve saha tablosu |
| [10](10-pitch-api.md) | 5. Teknik sözleşme: API, Saha durumu, Hata kodları, Doğrulama |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `lib/core/pitch_text.dart` | yeni | "Kapalı saha", "7'ye 7" yazıları |
| `lib/core/routing/app_routes.dart` | değişecek | `editPitch(id, {tab})` |
| `lib/core/routing/screen_builders.dart` | değişecek | `/my-pitches`, `/my-pitches/new`, `/my-pitches/:pitchId` |
| `lib/models/pitch_summary.dart`, `pitch_detail.dart`, `booking_conflict.dart` | yeni | 10'un cevapları |
| `lib/services/api_client.dart` | değişecek | `photoUrl(id, {thumbnail})` |
| `lib/services/photo_picker.dart` | yeni | Fotoğraf seçme ve JPEG'e hazırlama |
| `lib/repositories/pitch_repository.dart` | yeni | 10'un `/api/business/pitches` adresleri |
| `lib/providers/pitches_provider.dart`, `pitch_provider.dart`, `new_pitch_provider.dart` | yeni | Liste, bir saha, saha ekleme |
| `lib/widgets/fields/switch_row.dart` | yeni | Anahtar satırı |
| `lib/widgets/pitch/photo_grid.dart`, `business_pitch_card.dart`, `owner_suspended_view.dart` | yeni | Fotoğraf ızgarası, İşletme saha kartı, askı görünümü |
| `lib/widgets/sheets/booking_conflicts.dart` | yeni | Çakışma penceresini `BookingConflict` listesiyle açar, dokunulan rezervasyona gider |
| `lib/screens/pitch/pitches_screen.dart` | yeni | Ekran 18 |
| `lib/screens/pitch/pitch_edit_screen.dart`, `pitch_info_tab.dart`, `pitch_photos.dart`, `new_pitch_screen.dart`, `pitch_form.dart` | yeni | Ekran 19: çerçeve, Bilgiler sekmesi, onun Fotoğraflar bölümü, yeni saha, ortak alanlar |
| `test/support/gallery.dart`, `test/widgets/gallery_test.dart` | değişecek | Üç bileşen |
| `test/support/pitch_json.dart`, `pitch_screen.dart` | yeni | 10'un örnek cevapları; Saha düzenle'yi açan test yardımcısı |
| `test/core/app_router_test.dart` | değişecek | `editPitch`'in `tab`'ı |
| `test/core/pitch_text_test.dart`, `test/models/pitch_test.dart`, `test/services/photo_picker_test.dart`, `test/screens/pitch/` | yeni | 9. bölümdeki testler |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok; `image_picker` ve `image` 00'da eklendi.
- **Ortam değişkenleri, migration, Android izni:** Yok.
- **API:** Yeni adres yok; [10'un 5. bölümündeki](10-pitch-api.md#api) adresler kullanılır.

### Repository ve adresler

- **`PitchRepository`:** `list()`, `detail(id)`, `add(form)`, `update(id, form)`, `publish(id)`, `unpublish(id)` → `PitchDetail`; `addPhoto(id, jpeg)`, `deletePhoto(id, photoId)`, `makeCover(id, photoId)` → fotoğraf kimlikleri.
- Boş açıklama `null` gönderilir. Fotoğraf `FormData` içinde `file` adıyla, `image/jpeg` türünde gider.
- `photoUrl`: ızgara ve kart küçük kopyayı, fotoğraf penceresi büyüğünü ister.
- `AppRoutes.editPitch(9, tab: 'hours')` → `/my-pitches/9?tab=hours`. `tab`: `info` (varsayılan), `hours`, `prices`; tanınmayan veya role kapalı değer `info` sayılır.

### Provider'lar

| Provider | Tuttuğu durum | İşlemler |
|---|---|---|
| `PitchesProvider` | `LoadProvider<List<PitchSummary>>` | — |
| `PitchProvider` | `LoadProvider<PitchDetail>`; yayın ve fotoğraf için ayrı `ActionState` (`publishing`, `photos`); `uploading` | `update`, `publish`, `unpublish`, `addPhoto`, `makeCover`, `deletePhoto` |
| `NewPitchProvider` | Önceden var olan sahaların kimlikleri | `add(form)` → yeni sahanın kimliği |

- `PitchProvider` üç sekmenin ortak verisidir ve ekranla yaşar; sekmeler onu paylaşır.
- **Kaydetmenin durumu:** Provider'larda değil, `PitchForm`'un `FormProvider`'ındadır (07); `update` ve `add` hatayı fırlatır. Yayından kaldırmanın durumu onay penceresindedir.
- **Fotoğraf sırası:** `photoIds` yalnız `load`, `refresh` ve fotoğraf işlemlerinin cevabından alınır. Kaydetme ve yayın cevabındaki `photoIds` yazılmaz; yoksa o sırada yüklenen fotoğraf kaybolur. Fotoğraf işlemi sürerken istenen `refresh()`, işlem bitince çalışır.
- **`OWNER_SUSPENDED`:** İki provider'da da `replacesData` bu kodda `true` döner. Bir işlem bu kodu alırsa provider `setError` çağırır ve hatayı yine fırlatır. Şeridi 05'teki `AppStrip` çıkarmaz; ekran başarı yazısı da göstermez ve açık pencereyi kapatır. Form ağaçtan kalkar; `EditGuard` sıfırlanır, çıkış onayı sorulmaz. Hata görünümü `OwnerSuspendedView`'dır; "Yeniden dene" düğmesi yoktur.

### Ekran 19'un çerçevesi

- Başlık, sekme çubuğu ve seçili sekme. Sahipte üç, çalışanda iki sekme vardır. Yalnız seçili sekme ağaçtadır; sekmeden çıkınca formu silinir.
- Ekranda tek `EditGuard` vardır; `text`'i seçili sekmeye göre değişir. Geri tuşu da sekme değiştirme de önce `canLeave`'e sorar.
- `hours` ve `prices` sekmelerinde 15'e kadar `PlaceholderScreen`'in içeriği durur.

### Form

- `PitchForm`, Bilgiler sekmesinin ve yeni sahanın ortak alanlarını ve durumunu tutar. Değişiklik, gönderilecek değerlerin kayıtlı değerlerden farkıdır; yeni sahada varsayılan değerlerden farktır.
- Yenileme ve kaydetme cevabı, 13'teki gibi yalnız değişiklik yoksa formu yeniden doldurur.
- Telefonda kontrol edilenler: ad boş veya 100 karakterden uzun, kaça kaç seçilmemiş. Backend'in `fieldErrors`'ı da alanlara yazılır.
- `PitchText.players(n)`: 5'e 5, 6'ya 6, 7'ye 7, 8'e 8, 9'a 9, 10'a 10, 11'e 11.

### Fotoğraf hazırlama

- **`PhotoPicker.pick()`:** `pickImage(source: gallery, maxWidth: 1280, maxHeight: 1280, imageQuality: 85)`; seçilmezse `null`.
- **`PhotoPicker.prepare(bytes)`:** `compute` ile ayrı isolate'te çalışır.
  1. JPEG ise (ilk iki bayt `FF D8`) ve 1.000.000 baytı aşmıyorsa aynen döner.
  2. Değilse `image` paketiyle açılır, yazılı yönüne çevrilir ve saydamsa beyaz zemine konur; uzun kenarı 1280'i geçiyorsa sonra küçültülür. Önce küçültülürse saydam yerlerin kenarı kararır.
  3. JPEG kalitesi 85, 70, 55 denenir. Yine büyükse kenarlar her seferinde dörtte üçüne iner.
- Açılamayan dosyada ve seçicinin `PlatformException`'ında `UnreadablePhoto` fırlatır. `PitchProvider.addPhoto`, hazırlarken gelen bu hatayı `INVALID_PHOTO` kodlu `ApiError`'a çevirir; ekran ikisine aynı yazıyı gösterir.
- İki işlev de testte değiştirilebilen statik alanlardır (`Countdown.now` gibi).

### Hataların gösterilmesi

Yazılar docs/05 Ekran 19'dadır. Tabloda olmayan hatalarda 05'teki genel kural geçerlidir.

| İşlem | Hata | Görünüm |
|---|---|---|
| Yayından kaldırma | `PITCH_HAS_BOOKINGS` | Onay penceresi kapanır, çakışma penceresi açılır |
| Fotoğraf yükleme | Bağlantı, sunucu | Şerit; "Yeniden dene" aynı fotoğrafı gönderir |
| | `UnreadablePhoto`, `INVALID_PHOTO` | Bilgi şeridi, "Bu fotoğraf açılamadı…" |
| | `PHOTO_LIMIT_REACHED` | Bilgi şeridi ve `refresh()` |
| Kapak yapma | Hepsi | Eski sıra geri gelir, şerit |
| | `NOT_FOUND` | Fotoğraf silinmiştir: ayrıca `refresh()` |
| Fotoğraf silme | `NOT_FOUND` | Silinmiş sayılır: pencere kapanır, `refresh()` |

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. Modelleri, `PitchRepository`'yi, `PitchText`'i ve `photoUrl`'i yaz.
   - Kontrol: `flutter test test/core/pitch_text_test.dart` → geçer
2. `PhotoPicker`'ı ve testini yaz.
   - Kontrol: `flutter test test/services/photo_picker_test.dart` → geçer
3. `SwitchRow`, `PhotoGrid` ve `BusinessPitchCard`'ı galeriye ekle; Sahalar ekranını yaz.
   - Kontrol: `flutter test test/widgets/gallery_test.dart test/screens/pitch/pitches_screen_test.dart` → geçer
4. `PitchForm`'u ve yeni saha ekranını yaz.
   - Kontrol: `flutter test test/screens/pitch/new_pitch_screen_test.dart` → geçer
5. `PitchProvider`'ı, Saha düzenle'nin çerçevesini ve Bilgiler sekmesinin formunu yaz; ardından yayın durumunu ve çakışma penceresini ekle.
   - Kontrol: `flutter test test/screens/pitch/pitch_edit_screen_test.dart` → geçer
6. Fotoğraf ızgarasını, pencerelerini ve yüklemeyi bağla.
   - Kontrol: `flutter test test/screens/pitch` → geçer
7. Uygulamayı çalışan backend'le bir sahip ve çalışan hesabıyla dene.
   - Kontrol: `flutter analyze` → sorun yok; `flutter test` → bütün testler geçer; 9. bölümdeki telefon maddeleri geçer

## 7. Uç durumlar

- **PNG gelen fotoğraf:** `image_picker` Android'de saydamlık taşıyan resmi, ölçü ve kalite verilse de PNG kaydeder. `prepare` atlanırsa backend `INVALID_PHOTO` döndürür.
- **Yeniden gönderilen `FormData`:** dio aynı `FormData`'yı ikinci kez göndermez. Her denemede yenisi oluşturulur; saklanan, fotoğrafın baytlarıdır.
- **Üst üste "Ekle":** Seçici açıkken veya yükleme sürerken ikinci dokunuş yok sayılır.
- **Yükleme sürerken ekrandan çıkma:** Onay sorulmaz; fotoğraf yüklenmeye devam eder, cevabı yok sayılır.
- **Seçici açıkken Android uygulamayı kapatırsa:** Uygulama baştan açılır, seçilen fotoğraf gelmez; kişi yeniden seçer.
- **Cevabı gelmeyen saha ekleme:** Bağlantı koptuysa saha eklenmiş olabilir ve saha silinemez. Yeni saha ekranı açılırken var olan sahaların kimlikleri istenir. Bağlantı veya sunucu hatasından sonraki denemede önce liste istenir: aynı adla, önceden olmayan bir saha varsa yeni istek gönderilmez, o saha açılır. İlk liste gelmediyse kontrol yapılmaz.
- **Yeni sahadan sonra geri:** Saha düzenle `pushReplacement` ile açılır; çıkış onayı sorulmaz, geri tuşu Sahalar'a döner.
- **Çakışma penceresinden rezervasyona gitme:** Pencere kapanır, sonra ekran açılır. Dönünce saha yenilenir; liste eskimiş olacağı için pencere yeniden açılmaz.
- **Yazarken yüklenen fotoğraf:** Formdaki kaydedilmemiş bilgiler değişmez.
- **Kapak yapma sürerken:** Fotoğraflara ve "Ekle"ye dokunulmaz; iki cevabın sırası karışmaz.
- **Kart yüksekliği:** İşletme saha kartında etiket alta yaslıdır; büyük yazıda kart uzar, etiket taşmaz.
- **Testte fotoğraf:** `AppPhoto.source` bellekten okuyan bir kaynağa bağlanır; `PhotoPicker.pick` ve `prepare` sahtesiyle değişir.

## 8. Sınırlar

- Saha silme, fotoğraf sürükleme, fotoğraf kırpma ve toplu fotoğraf seçme eklenmez.
- Fotoğraf seçicide kamera seçeneği açılmaz.
- Çalışana yayın kartı, "Saha ekle" ve Fiyatlar sekmesi gösterilmez; backend de 10'da reddeder.
- Saha durumu telefonda hesaplanmaz; `status`, `hoursMissing` ve `pricesMissing` backend'den gelir.
- Çalışma saatleri ve fiyat formu yazılmaz.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → bütün testler geçer
- [ ] `pitch_text_test`: 5–11 arasındaki yedi yazı
- [ ] `photo_picker_test` (FR-15):
  - Saydam PNG beyaz zeminli JPEG olur; küçük JPEG'in baytları değişmez
  - 1000 × 2400 PNG 533 × 1280 JPEG olur; 1280 × 1280 gürültü resmi 1.000.000 baytın altına iner
  - Saydam yerin kenarı küçülürken kararmaz; yönü yazan resim dik açılır
  - Boş ve bozuk dosya `UnreadablePhoto` fırlatır
- [ ] `pitch_test`: 10'un cevapları okunur, beklenmeyen veri `ServerError`'dur
- [ ] `pitches_screen_test` (FR-15, 17, 70):
  - Kartta ad, "Kapalı saha · 7'ye 7", puan ve durum etiketi görünür; dört durumun etiketi docs/05'teki gibidir
  - "Saha ekle" sahipte vardır, hata ve boş durumda da durur; çalışanda yoktur
  - Sahip ve çalışanın boş durum yazıları farklıdır
  - Çalışan listeyi gördükten sonra `OWNER_SUSPENDED` gelirse kartların yerinde askı görünümü çıkar; askı kalkınca liste döner
- [ ] `new_pitch_screen_test` (FR-15):
  - Boş form istek göndermez, iki hata yazar; gövde 10'daki biçimdedir
  - 320 × 480 ekranda gönderince sayfa ilk hatalı alana kayar
  - Başarıda `/my-pitches/9?tab=hours` açılır, geri tuşu Sahalar'a döner
  - Cevabı gelmeyen eklemeden sonra "Yeniden dene": saha eklenmişse ikinci `POST` gitmez, eklenmemişse gider
  - "Yeniden dene"de liste de alınamazsa `POST` gitmez, şerit yeniden çıkar
  - Yazılmış bilgi varken geri tuşu "Yazdığın bilgiler silinir." onayını açar; istek sürerken çalışmaz
- [ ] `pitch_edit_screen_test`:
  - Dört durumun ve eksiklerin açıklamaları docs/05'teki gibidir (FR-17)
  - "Yayına al" sürerken ikinci istek göndermez; bağlantı hatasında şerit çıkar
  - Yayından kaldırma çakışması iki satırlı çakışma penceresini açar; ödeme bekleyen satıra dokunulmaz, rezervasyon satırı `/bookings/84` açar ve dönünce saha yenilenir (FR-21)
  - Kaydetme sürerken geri tuşu ve sekmeler çalışmaz; başarıda bilgi şeridi çıkar, cevaptaki `photoIds` yazılmaz
  - Değişiklik varken sekme değiştirmek onay açar; "Düzenlemeye devam et" yazılanı korur, "Kaydetmeden çık" sekmeyi açar ve formu eski hâline döndürür
  - Çalışan yayın kartını ve Fiyatlar sekmesini görmez; `tab=prices` ona Bilgiler'i açar (FR-10)
  - Çalışan kaydederken, fotoğraf silerken veya kapak yaparken `OWNER_SUSPENDED` gelirse askı görünümü açılır; şerit, başarı yazısı ve açık pencere kalmaz (FR-70)
- [ ] `pitch_photos_test` (FR-15):
  - Seçim iptal edilince istek gitmez; yükleme sürerken "Ekle"nin yerinde yükleniyor kutusu vardır ve fotoğraflara dokunulmaz
  - Yükleme hatasında "Yeniden dene" yeni bir `FormData` ile gönderir; `PHOTO_LIMIT_REACHED` ızgarayı 5/5 yapar ve "Ekle"yi kaldırır
  - Kapak hemen başa geçer, hata gelirse sıra geri döner; ilk fotoğrafta "Kapak fotoğrafı yap" yoktur
  - Kapak silinince sıradaki fotoğraf "Kapak" olur; silinmiş fotoğraf için 404 gelince pencere kapanır, liste yenilenir
  - Fotoğraf yüklenince formdaki kaydedilmemiş ad kalır
  - Yükleme sürerken gelen eski yenileme cevabı fotoğrafları silmez; yükleme bitince saha yeniden istenir
- [ ] Çalışan `/my-pitches/new` adresini açamaz, ilk ekranı açılır (FR-10)
- [ ] İki ekran, yeni saha ve pencereleri 320 × 480, 360 × 640 ve 1000 × 700 boyutlarda, 2 kat yazı boyutunda, iki temada ve 100 karakterlik adla taşmaz (FR-65)
- [ ] Telefonda: galeriden bir kamera fotoğrafı ve bir ekran görüntüsü yüklenir, ikisi de dik ve net görünür; kapak değişince Sahalar kartındaki fotoğraf değişir (FR-15)
- [ ] Telefonda: sahip saha ekler ve yayına alır; çalışan aynı sahanın açıklamasını değiştirir

## 10. Çıktılar

- Çalışan Sahalar ekranı, saha ekleme ve Saha düzenle'nin Bilgiler sekmesi
- Fotoğraf yükleme, kapak seçme ve silme
- Yayına alma, yayından kaldırma ve çakışanların listesi
- 15'in çalışma saatlerini ve fiyatları ekleyeceği sekmeli ekran
