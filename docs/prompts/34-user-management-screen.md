# [34] Kullanıcılar Ekranı

## 1. Amaç ve kapsam

- **Hedef:** Yönetici telefondan kullanıcıları listeler, ad veya e-postayla arar, hesabı askıya alır ve yeniden açar.
- **Karşılanan gereksinimler:** FR-61, FR-70, FR-71
- **Kapsam dışı:**
  - Askıya almanın oturuma, işletmeye, ilanlara ve isteklere etkisi → 32; bu ekran yalnız yazıyla anlatır
  - İşletmeler'deki "Sahibi askıda" etiketi → 13

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/05-mobile-components.md`, `07-account-screens.md`, `13-business-screens.md`, `32-user-management-api.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `RefreshOnReturn`, `AppRoutes`, `screenBuilders`, alt menüdeki "Kullanıcılar"
  - 05 → `MainHeader`, `SearchField`, `NoteText`, `AppCard`, `PersonRow`, `RoleTag`, `StatusTag`, `AppRow`, `InfoBox`, `SheetFrame`, `showAppSheet`, `showConfirmSheet`, `AppStrip`, `StateBuilder`, `StatusView`, `SkeletonCard`, `PagedProvider` (`replace`), `PagedList`, `ActionState`, `Formats`
  - 07 → `UserRole`, `FakeApi`, `TestApp`
  - 13 → `Debouncer`, karar akışı, `Formats.today()`
  - 32 → kullanıcı listesi, askıya alma ve yeniden açma adresleri
- **Diğer modüllere verdikleri:** Yok

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | Ortak bileşenler (Ana başlık, Arama alanı, Kullanıcı kartı, Kişi satırı, Rol etiketi, Durum etiketi, Tehlikeli satır, Pencere, Onay penceresi), Yazım biçimleri (Ekli tarih, Sayı), 4. Ortak durumlar, Ekran 23 |
| [docs/02](../02-functional-requirements.md) | FR-61, FR-70, FR-71 |
| [docs/06](../06-authentication-authorization.md) | 1. Roller, 2. Hesap durumları |
| [32](32-user-management-api.md) | 5. Teknik sözleşme: API, arama |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `lib/core/routing/screen_builders.dart` | değişecek | `/users` |
| `lib/models/user_summary.dart` | yeni | `UserSummary`, `AccountStatus` |
| `lib/repositories/user_admin_repository.dart` | yeni | 32'nin üç adresi |
| `lib/providers/users_provider.dart` | yeni | Liste, arama ve iki işlem |
| `lib/widgets/cards/user_card.dart` | yeni | [05'in dağılımındaki](05-mobile-components.md#diğer-promptların-yazacağı-bileşenler) Kullanıcı kartı; `UserTags` |
| `lib/screens/users/users_screen.dart` | yeni | Ekran 23 |
| `lib/screens/users/user_sheet.dart`, `user_texts.dart` | yeni | `showUserSheet`; rol ve onaya göre değişen metinler |
| `test/support/gallery.dart` | değişecek | Kullanıcı kartı: durum etiketsiz, "Askıda", "Doğrulanmamış" |
| `test/screens/business/businesses_screen_test.dart` | değişecek | Yalnız İşletmeler gerçek ekrandır; komşusu Kullanıcılar artık istek gönderir |
| `test/support/users_screen.dart` | yeni | Örnek kullanıcı cevapları; ekranı açma, arama ve pencere yardımcıları |
| `test/providers/users_provider_test.dart` | yeni | Liste yüklenirken veya yenilenirken biten işlem |
| `test/screens/users/users_screen_test.dart`, `user_sheet_test.dart`, `users_layout_test.dart` | yeni | Liste, durumlar ve arama; pencereler; taşma |

## 5. Teknik sözleşme

- **Paketler, ortam değişkenleri, migration:** Yok.
- **API:** Yeni adres yok; [32'deki](32-user-management-api.md#api) üç adres kullanılır.

### Model ve repository

- **`UserSummary`:** `UserSummaryResponse`'un alanları ve `suspended` (`suspendedAt` dolu). `AccountStatus`: `unverified`, `active`, `passive`. Tanınmayan rol veya durum `ServerError`'dur.
- **`UserAdminRepository`:** `list(search, page)`, `suspend(id)`, `reactivate(id)`. Arama boşsa `search` parametresi eklenmez. İki işlem de `UserSummary` döndürür.

### `UsersProvider`

`PagedProvider<UserSummary>`; uygulanmış arama metnini `search`'te tutar.

| İşlem | Ne yapar |
|---|---|
| `searchChanged(metin)` | `Debouncer` bekleyince, metnin boşlukları atılmış hâli değiştiyse `load()` |
| `suspend(id)`, `reactivate(id)` | İsteği gönderir, cevaptaki satırı `replace` ile listeye yazar ve döndürür. Liste o anda yükleniyorsa `replace` yerine `refresh()` çağırır |

Başarılı işlemden sonra liste yeniden istenmez.

### Kart ve etiketler

- **`UserCard(user, onTap)`:** `PersonRow` ve `UserTags`.
- **`UserTags(user, {inSheet})`:** Rol etiketi ve docs/05'teki tablodan seçilen tek durum etiketi. "Aktif" yalnız `inSheet` iken yazar. Sığmayan etiket alta iner.

### Ekran

- **Not:** `totalItems`, `Formats.count` ile; yalnız arama ve sonuç varken görünür.
- **Boş durum:** Arama olup olmadığına göre iki görünümden biri; yazıları docs/05'tedir. Boş görünüm `UsersProvider`'ı kendisi dinler; yoksa boş listeden sonuçsuz aramaya geçerken eski yazı kalabilir.
- **Klavye:** Pencere açılınca kapanır; liste kaydırılınca `PagedList` kapatır. Pencere açılmadan odak bırakılmazsa pencere kapanınca klavye geri gelir.
- **Ekrana dönme:** `refresh()`; arama kalır. Kaydırma yeri 05'teki `PagedList` kuralına uyar.

### Pencereler

`showUserSheet(context, user, onReactivate)` karttaki `UserSummary` ile hemen açılır, ayrı bir istek gitmez; "Hesabı askıya al" seçilirse `true` döndürür.

| Pencere | Nasıl çalışır |
|---|---|
| Kullanıcı, askıda değil | "Hesabı askıya al" pencereyi kapatır, ekran ardından onay penceresini açar |
| Askıya alma onayı | `showConfirmSheet`; `onConfirm` `suspend(id)` çağırır |
| Kullanıcı, askıda | "Hesabı yeniden aç", pencerenin kendi `ActionState`'iyle `reactivate(id)` çağırır; başarılıysa pencere kapanır |

- **Metinler:** `UserTexts.suspend(user)` ve `UserTexts.reactivate(user)`, docs/05'teki üç satırlık tablodan seçer. Sahipte ayrımı `businessApproved` yapar.
- **Tarih:** `Formats.dateAt(Formats.turkey(suspendedAt), today: Formats.today())`.
- **Yerleşim:** Not, etiketler ve bilgi kutusu `SheetFrame.children`'dadır, `under` kullanılmaz; `under` kaymaz ve uzun e-posta kısa ekranda taşar.
- **Başarı şeridi:** Pencere kapandıktan sonra çıkar; ad cevaptan alınır.
- **Hata:** Yazı pencerenin içindedir (05, Hatanın yeri); 404 de sunucu hatası gibi görünür. İşlem kaydolmuş olabileceği için pencere başarı olmadan kapatılırsa `refresh()` çağrılır; hiç hata alınmadıysa çağrılmaz.

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. Modeli, repository'yi ve `UsersProvider`'ı yaz.
   - Kontrol: `flutter test test/providers/users_provider_test.dart` → geçer
2. Kullanıcı kartını yaz, galeriye ekle.
   - Kontrol: `flutter test test/widgets/gallery_test.dart` → geçer
3. Ekranı liste, arama ve boş durumlarla yaz, `screenBuilders`'a ekle.
   - Kontrol: `flutter test test/screens/users` → liste ve arama testleri geçer
4. Kullanıcı penceresini, metinleri ve askıya alma onayını yaz.
   - Kontrol: `flutter analyze` → sorun yok; `flutter test` → bütün testler geçer
5. Uygulamayı çalışan backend'le bir yönetici, bir oyuncu ve onaylı bir sahip hesabıyla dene.
   - Kontrol: 9. bölümdeki telefon maddeleri geçer

## 7. Uç durumlar

- **İşlem kaydoldu, cevabı gelmedi:** Yeniden denemek güvenlidir; backend ilk askı tarihini korur (32).
- **Başka yönetici önce davrandıysa:** İşlem yine başarılıdır. Karttaki bütün bilgiler cevaptaki satırdan yazılır; ad, rol veya askı tarihi de değişmiş olabilir.
- **Arama beklerken karta dokunulursa:** Pencere açıkken liste yenilenir. İşlem, liste yüklenirken biterse yolda olan cevap eski satırı taşıyabilir; bu yüzden liste yeniden istenir.
- **Eski aramanın geç gelen cevabı** yazılmaz; bunu `LoadProvider` sağlar.
- **Arama beklerken ekran kapanırsa:** Bekleyen arama iptal olur, istek gitmez.
- **Pasif ve doğrulanmamış hesap:** Askıya alınabilir. Askıdayken yalnız "Askıda" yazar, yeniden açılınca önceki etiketi döner.
- **Uzun ad ve e-posta:** Kartta ve pencerede alt satıra geçer.
- **Kısa ekran:** Durum görünümü kayabilir olmalıdır; klavye açıkken karta kalan yer azdır.
- **Testte ikinci kart:** 320 × 480'de ekranın dışındaki kart çizilmez; test önce kaydırır.

## 8. Sınırlar

- Kullanıcının telefonu, rezervasyonları, ilanları veya işletmesi gösterilmez; kullanıcı ayrıntısı ekranı eklenmez.
- Rol değiştirme, hesap silme, parola sıfırlama ve askı nedeni eklenmez.
- Role veya duruma göre filtre ve toplu askıya alma eklenmez.
- Yönetici hesabı için ayrı kontrol yazılmaz; backend onu listelemez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → önceki prompt'larınkiler dahil bütün testler geçer
- [ ] `users_provider_test`: liste yüklenirken biten askıya almadan sonra ilk isteğin eski cevabı gelse de satır askıda kalır; liste yenilenirken biten yeniden açma da eski cevapla geri dönmez. Ekran kapanınca bekleyen arama gitmez
- [ ] `users_screen_test`, liste (FR-61):
  - Üç rol doğru etiketi alır; `ACTIVE` kartta durum etiketi yoktur, `UNVERIFIED` ve `PASSIVE` nötr etiketlidir. Askıdaki pasif ve doğrulanmamış hesapta yalnız "Askıda" yazar, tonu olumsuzdur
  - İkinci sayfa kaydırınca gelir, başlık ve arama alanı yerinde kalır; devamı yüklenemezse "Yeniden dene" yükler
  - Başka menüden dönünce kaydırma yeri ve arama kalır, iskelet çıkmaz, yeni bilgiler gelir; yenileme düşerse eski liste kalır
  - Bağlantı hatası, sunucu hatası ve tanınmayan rol veya durum docs/05'teki görünümü açar; arama alanı kalır (FR-64)
- [ ] `users_screen_test`, arama (FR-61):
  - 0,3 saniye arayla yazılan iki metin tek istek gönderir; yalnız boşluk ve baştaki, sondaki boşluk istek göndermez
  - `totalItems` 1204 → "1.204 kullanıcı bulundu"; aramasızken, yüklenirken ve sonuçsuzken not yoktur
  - Sonuçsuz arama "Kullanıcı bulunamadı", aramasız boş liste "Henüz kullanıcı yok" yazar; arama silinince `search` gönderilmez
  - Arama değişince liste en üstten başlar
  - Önceki aramanın sonradan gelen cevabı listeye yazılmaz
  - Arama alanı odaktayken karta dokununca klavye kapanır, pencere kapanınca geri gelmez; listeyi kaydırınca da kapanır
- [ ] `user_sheet_test`, askıya alma ve yeniden açma (FR-61, FR-70, FR-71):
  - Oyuncu, onaylı sahip, onaysız sahip ve çalışanda onay açıklaması ve bilgi kutusu docs/05'teki tablodaki gibidir
  - Onaylanmadan istek gitmez; "Vazgeç", karartılmış yer ve geri tuşu isteksiz ve şeritsiz kapatır
  - Başarıda pencere kapanır, kart yerinde kalır, etiketi değişir, şerit çıkar; liste yeniden istenmez
  - `2026-12-24T21:30:00Z` → "25 Aralık'ta askıya alındı"; geçen yılın tarihi "20 Aralık 2025'te askıya alındı"
  - Cevaptaki ad, rol ve askı tarihi karttakinden farklıysa kart, şerit ve pencere cevaptakini gösterir
  - İki pencerede de bağlantı hatası ve 404 ana düğmenin üstünde yazar, şerit çıkmaz; pencere sonra kapatılırsa liste yenilenir, işlem başarılı olursa yenilenmez
  - İstek sürerken iki pencere de kapanmaz; düğmede yükleniyor işareti döner, ikinci istek gitmez
  - İşlem 401 alırsa pencere kapanır, Giriş açılır
- [ ] `users_screen_test`: oyuncu, sahip ve çalışan `/users` adresini açamaz, liste isteği gitmez (FR-10)
- [ ] `users_layout_test`: ekran ve üç penceresi 320 × 480, 360 × 640 ve 1000 × 700 boyutlarda, 2 kat yazı boyutunda, 97 karakterlik ad ve 75 karakterlik e-postayla, klavye açıkken ve iki temada taşmaz (FR-65)
- [ ] Telefonda: yönetici, açık ilanı olan oyuncuyu e-postasıyla bulup askıya alır; oyuncunun telefonunda sıradaki işlem Giriş'i açar ve giriş yapamaz, ilanı İlanlar'dan kalkar. Yeniden açılınca giriş yapar, ilanı kapalı kalır (FR-61, FR-71)
- [ ] Telefonda: onaylı sahip askıya alınınca sahası Saha arama'da görünmez, İşletmeler'de "Sahibi askıda" yazar; yeniden açılınca saha geri gelir (FR-70)

## 10. Çıktılar

- Aranabilen, sayfalı Kullanıcılar ekranı
- Etkisini role göre anlatan askıya alma onayı ve yeniden açma penceresi
