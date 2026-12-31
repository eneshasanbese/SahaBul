# [25] Yorum ve Değerlendirme Ekranları

## 1. Amaç ve kapsam

- **Hedef:** Girişsiz kişi, oyuncu, sahip ve çalışan sahanın bütün yorumlarını okur; oyuncu ve sahip cevap yazar. Oyuncu oynadığı maçı rezervasyonundan değerlendirir, verdiği puanı listede ve ayrıntıda görür.
- **Karşılanan gereksinimler:** FR-09 (yorumları girişsiz okuma), FR-45, FR-46, FR-47, FR-63 (kaldırılan yorumun görünmemesi)
- **Kapsam dışı:**
  - Şikâyet bayrağı ve Şikâyet et penceresi → 35
  - Saha sayfasındaki puan özeti ve son iki yorum → 21
  - Rezervasyon ekranlarındaki ilan parçaları → 28; bildirimden açılma → 38

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/05-mobile-components.md`, `07-account-screens.md`, `13-business-screens.md`, `14-pitch-screens.md`, `17-discovery-api.md`, `21-pitch-screen.md`, `23-booking-screens.md`, `24-review-api.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `LoadProvider` (`replacesData`, `setData`, `refresh`), `SessionProvider`, `AppRoutes`, `screenBuilders`, `UserRole`
  - 05 → `InnerHeader`, `RatingSummary`, `ReviewCard`, `ReplyList`, `QuoteBox`, `Stars`, `InfoBox`, `NoteText`, `SectionTitle`, `AppTextArea`, `PrimaryButton`, `FormBody`, `SheetFrame`, `showAppSheet`, `AppStrip`, `PagedProvider` (`replace`), `PagedList`, `StateBuilder`, `StatusView`, `SkeletonCard`, `FilledIcon`, `ReplyData`, `Formats`
  - 07 → `FormProvider`, `FakeApi`, `TestApp`; 13 → `Formats.today()`; 14 → `OwnerSuspendedView`
  - 17 → yorum listesi; 24 → değerlendirme ve cevap adresleri, rezervasyon cevaplarının yeni alanları
  - 21 → `PitchReview`, Saha sayfasının yorum kartları ve "Saha şu an yayında değil" görünümü
  - 23 → `BookingSummary`, `BookingDetail`, `BookingRepository`, `BookingDetailProvider`, `BookingText`, ekranların oyuncu bölümü
- **Bu ekranı açanlar:** 14 ("Yorumlar" satırı) ve 21 (puan bağlantısı, "Bütün yorumları gör"); geçici ekranın yerine artık bu ekran açılır
- **Diğer modüllere verdikleri:**
  - `PitchReviewsScreen`, `PitchReviewsProvider`, `PitchReviewCard` → 35
  - `/pitches/:pitchId/reviews` → 38

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | Ortak bileşenler (Puan özeti, Yorum kartı, Cevap listesi, Alıntı kutusu, Yıldız seçici, Metin alanı, Rezervasyon kartı, Pencere), Yazım biçimleri, 4. Ortak durumlar, Ekran 9, Ekran 11, Ekran 12 |
| [docs/02](../02-functional-requirements.md) | FR-09, FR-45, FR-46, FR-47, FR-63 |
| [docs/06](../06-authentication-authorization.md) | 3. bölümdeki yorum tablosu, 5. Duruma bağlı yetkiler |
| [17](17-discovery-api.md) | 5. Teknik sözleşme: `PitchReviewsResponse`, `ReviewResponse` |
| [24](24-review-api.md) | 5. Teknik sözleşme: API, rezervasyon cevaplarına eklenen alanlar, hata kodları |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `lib/core/routing/screen_builders.dart` | değişecek | `/pitches/:pitchId/reviews` |
| `lib/models/pitch_reviews.dart` | yeni | Özet ve yorum sayfası |
| `lib/models/booking_summary.dart`, `booking_detail.dart` | değişecek | 24'ün alanları |
| `lib/repositories/review_repository.dart` | yeni | `ofPitch`, `reply` |
| `lib/repositories/booking_repository.dart` | değişecek | `review` |
| `lib/providers/pitch_reviews_provider.dart` | yeni | Yorum listesi ve cevap |
| `lib/providers/booking_detail_provider.dart` | değişecek | `review` |
| `lib/widgets/fields/star_picker.dart` | yeni | [05'in dağılımındaki](05-mobile-components.md#diğer-promptların-yazacağı-bileşenler) Yıldız seçici |
| `lib/widgets/pitch/pitch_review_card.dart` | yeni | `PitchReviewCard`: `PitchReview`'dan `ReviewCard` |
| `lib/widgets/pitch/pitch_hidden_view.dart` | yeni | `PitchHiddenView`: "Saha şu an yayında değil" |
| `lib/screens/pitch_page/pitch_page_screen.dart` | değişecek | Yukarıdaki iki ortak parçayı kullanır; görünümü değişmez |
| `lib/screens/reviews/pitch_reviews_screen.dart`, `reply_sheet.dart` | yeni | Ekran 9, Cevap yaz penceresi |
| `lib/screens/bookings/bookings_screen.dart`, `booking_detail_screen.dart`, `player_section.dart` | değişecek | Geçmiş kartının sağı, "Değerlendir" ve "Değerlendirmen" |
| `lib/screens/bookings/review_sheet.dart` | yeni | Değerlendir penceresi |
| `test/support/gallery.dart` | değişecek | Yıldız seçici: boş, seçili, hatalı |
| `test/support/review_json.dart`, `review_screens.dart` | yeni | Backend'in yorum cevapları; Saha yorumları'nı açan yardımcılar |
| `test/support/booking_json.dart`, `booking_screens.dart` | değişecek | Oynanmış rezervasyon; yıldıza dokunma |
| `test/support/test_app.dart` | değişecek | Saha yorumları, başka ekranların testlerinde geçici ekrandır |
| `test/models/pitch_reviews_test.dart` | yeni | Özet, yorumsuz saha, beklenmeyen veri |
| `test/models/booking_test.dart` | değişecek | 24'ün alanları |
| `test/providers/pitch_reviews_provider_test.dart` | yeni | Arkada yenilenirken gelen hatalar |
| `test/screens/reviews/pitch_reviews_screen_test.dart`, `reviews_layout_test.dart` | yeni | 9. bölümdeki testler |
| `test/screens/bookings/booking_review_test.dart` | yeni | 9. bölümdeki değerlendirme testleri |
| `test/screens/bookings/bookings_screen_test.dart` | değişecek | Geçmiş kartının sağı |

## 5. Teknik sözleşme

- **Paketler, ortam değişkenleri, migration:** Yok.
- **API:** Yeni adres yok. [17'deki](17-discovery-api.md#api) `GET /api/pitches/{id}/reviews` ile [24'teki](24-review-api.md#api) iki adres kullanılır.

### Saha yorumları

- **`PitchReviewsProvider(pitchId)`:** `PagedProvider<PitchReview>`; özeti (`businessName`, `pitchName`, `averageRating`, `reviewCount`) her sayfanın cevabından alır.
- **`reply(reviewId, metin)`:** Dönen `ReviewResponse`'u `replace` ile kartın yerine koyar. Liste yeniden istenmez.
- **"Cevap yaz":** Oturumdaki rol `player` veya `owner` ise `onReply` verilir. Sahibin yorumu kendi sahasında olup olmadığına telefonda bakılmaz; ekranı yalnız kendi sahasından açar.
- **`PitchReviewCard(review, {today, onReply})`:** `PitchReview`'u `ReviewCard`'a çevirir; tarihleri Türkiye saatine çevirir. Saha sayfası, Saha yorumları ve Rezervasyon ayrıntısı bunu kullanır.
- **Kendi görünümü olan hatalar:** `replacesData` ikisinde de `true` döner.

  | Kod | Görünüm |
  |---|---|
  | `NOT_FOUND` | `PitchHiddenView`; Saha sayfası da bunu kullanır |
  | `OWNER_SUSPENDED` | `OwnerSuspendedView` |

### Değerlendirme

- **Geçmiş kartı:** `rating` doluysa `trailing` `Stars(rating, 12)`, `reviewable` ise yıldız ve "Değerlendir" yazısıdır. İkisi de yoksa boştur. Yazının ayrı dokunma alanı yoktur; kart ayrıntıyı açar.
- **Ayrıntı:** `reviewable` ise bilgi kutusu ve `FormBody.bottom`'da "Değerlendir"; `review` doluysa "Değerlendirmen" ve `onReply`'siz `PitchReviewCard`. Hakkı uygulama hesaplamaz.
- **`BookingDetailProvider.review(puan, yorum)`:** `cancelBooking` ile aynı kalıptır: cevap `setData` ile yazılır, "zaten yapılmış" kodunda `detail(id)` okunup başarı sayılır. Ortak kısım, isteği ve "zaten yapılmış" kodunu alan tek özel metottur (`_change`).
- **`StarPicker(label, value, onSelect, {error})`:** `value` `null` ise bütün yıldızlar boştur. Her yıldızın ekran okuyucu yazısı "1 puan" … "5 puan"dır.

### İki pencere

`showAppSheet` ve `SheetFrame` ile yazılır; ana düğme `footer`'dadır. Kontroller ve istek 07'nin `FormProvider.send`'inden geçer; metin alanının `controller`'ı ve seçilen puan pencerenin durumundadır. Baştaki ve sondaki boşluk atılır; eksik varsa istek gitmez ve eksiklerin hepsi birden yazar.

| Pencere | Cevap | Ne olur |
|---|---|---|
| İkisi | 201 | Ekran güncellenir, pencere kapanır |
| | `VALIDATION_FAILED` | Yazı kendi alanında |
| | Diğer hatalar | 05'teki genel kural; yazılanlar ve seçilen puan kalır |
| Cevap yaz | `NOT_FOUND` | Pencere kapanır, `refresh()` beklenir. Ekran hata durumuna geçmediyse docs/05 Ekran 9'daki şerit çıkar |
| Değerlendir | `ALREADY_REVIEWED` | `detail(id)` okunur, başarı gibi işlenir. Okunamazsa pencere açık kalır ve o hata yazar |

İstek en az bir kez hata aldıysa ve pencere gönderilmeden kapandıysa `refresh()` çağrılır; hiç istek gitmediyse çağrılmaz.

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. Modelleri ve repository metotlarını yaz; Yıldız seçici'yi yaz, galeriye ekle.
   - Kontrol: `flutter test test/widgets/gallery_test.dart` → geçer
2. Saha yorumları ekranını yaz, `screenBuilders`'a ekle.
   - Kontrol: `flutter test test/screens/reviews` → liste testleri geçer
3. Cevap yaz penceresini yaz.
   - Kontrol: `flutter test test/screens/reviews` → cevap testleri de geçer
4. Geçmiş kartını, ayrıntının iki parçasını ve Değerlendir penceresini yaz.
   - Kontrol: `flutter test` → bütün testler geçer
5. Uygulamayı çalışan backend'le oyuncu, sahip ve çalışan hesabıyla dene.
   - Kontrol: 9. bölümdeki telefon maddeleri geçer

## 7. Uç durumlar

- **Cevap yolda kaybolursa:** Cevap yazılmış olabilir. "Gönder"e yeniden basınca backend ikinci cevabı oluşturmaz (FR-47); pencere kapatılırsa yenilenen listede cevap görünür.
- **Değerlendirme yolda kaybolursa:** Yeniden basınca `ALREADY_REVIEWED` gelir ve "Değerlendirmen" çıkar; pencere kapatılırsa ekran yenilenir.
- **Liste devamı yüklenirken gönderilen cevap:** `replace` süren isteği geçersiz sayar, yoksa geç gelen sayfa eski kartı geri getirir. Devam, son kart yeniden çizilince bir daha istenir.
- **Araya başka cevap girdiyse:** Kart, backend'in döndürdüğü bütün cevaplarla çizilir; kişinin cevabı en sonda durur.
- **Son yorum kaldırıldıysa:** Şerit çıkar, liste boş duruma geçer.
- **Yorum kaldırıldı ve saha da yayından kalktıysa:** Yalnız "Saha şu an yayında değil" görünür, şerit çıkmaz.
- **Pencerede uzun ad:** Değerlendir penceresinin ilk notu `SheetFrame.under`'a değil `children`'a konur. `under` kaymaz; 320 × 480 ekranda klavye açıkken uzun işletme adı taşar.
- **Kaldırılmış yorum:** Kartta ve ayrıntıda hiçbir parça yoktur; boş yer veya açıklama konmaz.
- **Ayrıntı açıkken maç biterse:** "Değerlendir", ekran yenilenince çıkar.

## 8. Sınırlar

- Şikâyet bayrağı için boş yer, pasif simge veya geçici yazı konmaz.
- Yorum veya cevap düzenleme, silme, sıralama ve puana göre filtre eklenmez.
- Girişsiz kişiye "Cevap yaz" veya giriş penceresi gösterilmez.
- Çalışana ve yöneticiye cevap yazma gösterilmez.
- Değerlendirme hatırlatması ve kendiliğinden açılan pencere eklenmez (FR-45).
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → önceki prompt'larınkiler dahil bütün testler geçer
- [ ] `pitch_reviews_screen_test`, liste (FR-09, FR-46):
  - Özet "işletme · saha", ortalama ve yorum sayısıyla; kartlar yıldız, tarih ve cevaplarla çizilir. İşletme cevabında "İşletme" etiketi vardır
  - "Cevap yaz" oyuncu ve sahipte her yorumda vardır; girişsizde ve çalışanda yoktur
  - Saha sayfasındaki "Bütün yorumları gör" bu ekranı açar; ikinci sayfa tekrarsız gelir
  - Yükleme, boş, bağlantı hatası, görünmeyen saha ve sahibi askıdaki çalışan docs/05'teki gibidir (FR-64, FR-70)
- [ ] `pitch_reviews_screen_test`, cevap (FR-47):
  - Kırpılmış metin gider; kart yeni cevaplarla değişir, liste yeniden istenmez. Bilgi kutusu yalnız sahiptedir
  - Boş veya yalnız boşluk cevapta istek gitmez; yazınca hata kalkar
  - Backend'in `text` hatası alanın altında yazar
  - Bağlantı koptuktan sonra metin kalır, yeniden gönderilir; pencere kapatılırsa liste yenilenir. Hiç göndermeden kapatınca yenilenmez
  - Yorum kaldırıldıysa pencere kapanır, kart kalkar ve şerit çıkar; son yorumsa boş durum görünür; saha da görünmüyorsa şerit çıkmaz (FR-63)
  - Liste devamı yüklenirken gönderilen cevap kaybolmaz ve kalan sayfa yine gelir
  - İstek sürerken pencere geri tuşuyla ve dışına dokununca kapanmaz
- [ ] `bookings_screen_test`: Geçmiş'te puan yıldızlarla, hak "Değerlendir" ile görünür; ikisi de olmayan kartın sağı boştur. Değerlendirip dönünce kartta puan çıkar (FR-45)
- [ ] `booking_review_test` (FR-45, FR-63):
  - Hak varsa bilgi kutusu ve altta düğme; değerlendirildiyse yorum kartı cevaplarıyla, "Cevap yaz" olmadan; kaldırıldıysa hiçbiri
  - Puan seçili gelmez, seçilen puan değiştirilebilir; istek puan ve kırpılmış yorumla gider, ayrıntı yeniden istenmez
  - İkisi de eksikse iki hata birden çıkar; tamamlananın hatası kalkar
  - `ALREADY_REVIEWED` yazısız kapanır ve "Değerlendirmen" görünür; sunucu hatasında puan ve metin kalır
  - Backend'in puan ve yorum hataları kendi yerinde yazar
  - `ALREADY_REVIEWED`'dan sonra ayrıntı okunamazsa pencere açık kalır ve o hata yazar
  - Hata alan pencere kapatılınca ekran yenilenir
  - İşletme ve yöneticide değerlendirme parçaları yoktur
- [ ] `pitch_reviews_test` ve `booking_test`: özet, puan, hak ve yorum okunur; eksik veya bozuk alan sunucu hatasıdır
- [ ] `pitch_reviews_provider_test`: yenilemede `NOT_FOUND` ve `OWNER_SUSPENDED` eski yorumların yerine geçer; sunucu hatasında eski yorumlar kalır (FR-64, FR-70)
- [ ] `reviews_layout_test`: ekran, iki pencere ve değişen iki ekran 320 × 480, 360 × 640 ve 1000 × 700 boyutlarda, 2 kat yazı boyutunda, 140 karakterlik adla, 500 karakterlik yorum ve cevapla, klavye açıkken ve iki temada taşmaz; yazılan satır klavyenin üstünde kalır (FR-65)
- [ ] Telefonda: oyuncu bitmiş maçını emojili bir yorumla değerlendirir; puan saha sayfasındaki ortalamaya yansır
- [ ] Telefonda: sahip Sahalar'dan yoruma cevap yazar; başka oyuncunun telefonunda cevap işletme adı ve etiketiyle görünür. Çalışan yorumları okur, cevap yazamaz

## 10. Çıktılar

- Dört role açık Saha yorumları ekranı ve cevap yazma
- Rezervasyondan puan ve yorum yazma
- Geçmiş rezervasyonlarda verilen puan veya "Değerlendir"
