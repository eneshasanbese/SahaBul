# [04] Mobil Altyapı

## 1. Amaç ve kapsam

- **Hedef:** Uygulama açık ve karanlık temada açılır, 24 ekranın hepsinin adresi vardır ve kişi yalnız rolüne açık ekranlara gidebilir. Alt menü role göre değişir. Ekranların kullanacağı API istemcisi, güvenli depo, oturum durumu ve dört durumlu veri sınıfı hazırdır.
- **Karşılanan gereksinimler:** FR-64 (durum sınıfı), FR-74 (temalar ve seçimin saklanması)
- **Kapsam dışı:**
  - Ortak bileşenler, şerit, yükleniyor, hata ve boş görünümleri, sayfalı liste, yazım biçimleri → 05
  - Yazı büyütme sınırı, 600 genişlik sınırı, dikey kilit → 05; alt menünün kendi sınırları bu prompt'tadır
  - Açılış görünümü, uygulama açılınca saklanan oturumun sorulması, giriş ve çıkış, "Oturumun kapandı" şeridi, Tema penceresi → 07
  - Ekranların içeriği → ekranın kendi prompt'u
  - Firebase ve telefon bildirimi → 38

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `docs/prompts/02-backend-foundation.md`
- **Diğer modüllerden kullandıkları:**
  - 00 → Flutter projesi, paketler, Türkçe dil ayarı
  - 02 → hata cevabının biçimi ve sayfalı cevabın alanları
- **Diğer modüllere verdikleri** (bütün ekran prompt'larına):
  - `context.colors`, `FilledIcon`, `AppBadge` → renkler, dolu simgeler ve rozet
  - `AppRoutes`, `screenBuilders` → ekran adresleri; her ekran prompt'u kendi ekranını `screenBuilders`'a ekler
  - `ApiClient`, `AppError` → backend çağrıları ve hata türleri
  - `LoadProvider`, `ViewState`, `RefreshOnReturn` → veri gösteren ekranlar
  - `SessionProvider` → 07 giriş, çıkış ve açılışta kullanır; 13 onaydan sonra `updateUser` çağırır
  - `MenuBadgeProvider` → 13, 35 ve 38 sayıyı verir
  - `TestApp` → ekran testleri

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | 1. Genel, 2. Alt menü (geçiş şemaları dahil), 3. Temalar, Ölçü yazı ve simge, Simgeler, Ekran boyutları; Ortak bileşenler → Alt menü ve Rozet; 4. Ortak durumlar |
| [docs/03](../03-technical-architecture.md) | 3. Klasörler (Mobil), 4. Katman kuralları (Mobil), 5. API ve hata kuralları (Mobil istekler dahil), 6. Oturum, 11. Ayarlar (Mobil), 13. Test |
| [docs/06](../06-authentication-authorization.md) | 1. Roller, 3. Yetki tablosu, 5. Duruma bağlı yetkiler |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `assets/icons/star-filled.svg`, `heart-filled.svg`, `flag-filled.svg` | yeni | docs/05, Simgeler bölümündeki üç dosya |
| `android/app/src/main/AndroidManifest.xml` | değişecek | `android:allowBackup="false"` |
| `lib/main.dart` | değişecek | Nesneleri oluşturur, temayı okur, uygulamayı başlatır |
| `lib/core/api_base_url.dart` | yeni | `apiBaseUrl`: backend adresi ve varsayılanı |
| `lib/app.dart` | yeni | `SahaBulApp`: ortak provider'lar ve `MaterialApp.router` |
| `lib/core/theme/app_colors.dart` | yeni | 33 renk, iki tema; `context.colors` |
| `lib/core/theme/app_theme.dart` | yeni | Açık ve karanlık `ThemeData`, durum çubuğunun simge rengi |
| `lib/core/errors/app_error.dart` | yeni | `AppError`, `ConnectionError`, `ServerError`, `ApiError` |
| `lib/core/routing/app_routes.dart` | yeni | `AppRoutes`, `Visitor`, `AppScreen` |
| `lib/core/routing/screen_builders.dart` | yeni | Adres → ekran eşlemesi; bu prompt'ta boş |
| `lib/core/routing/app_router.dart` | yeni | go_router ayarı, izin kontrolü, oturum değişince geçiş |
| `lib/core/routing/role_menus.dart` | yeni | Rollerin alt menüleri |
| `lib/core/view_state.dart`, `lib/core/load_provider.dart` | yeni | Dört durum ve onları yöneten provider atası |
| `lib/models/session_user.dart`, `lib/models/page_result.dart` | yeni | Oturumdaki kişi; sayfalı cevap |
| `lib/services/api_client.dart`, `lib/services/secure_store.dart` | yeni | API istemcisi, güvenli depo |
| `lib/providers/session_provider.dart`, `theme_provider.dart`, `menu_badge_provider.dart` | yeni | Oturum, tema, menü rozetleri |
| `lib/widgets/app_shell.dart`, `app_menu.dart`, `app_badge.dart`, `filled_icon.dart`, `refresh_on_return.dart` | yeni | Alt menülü çerçeve, alt menü, rozet (`AppBadge`), dolu simge, dönünce yenileme |
| `lib/screens/placeholder_screen.dart` | yeni | Ortada ekranın adı yazan geçici ekran |
| `test/support/test_app.dart` | yeni | `TestApp({screens})`: sahte güvenli depoyla bütün uygulama. `screens` verilmezse eşleme boştur ve bütün adresler geçici ekran açar; bu prompt'un testleri sonraki ekranlardan etkilenmez |
| `test/app_test.dart` | değişecek | Açılış testi artık "Giriş" yazısını arar |
| `test/main_test.dart` | yeni | `main()`'in ek ayar olmadan açılması; başka testin saatinden etkilenmesin diye kendi dosyasındadır |
| `test/core/`, `test/models/`, `test/services/`, `test/providers/`, `test/widgets/` | yeni | 9. bölümdeki testler |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Migration:** Yok.
- **API:** Yeni adres yok.
- **Derleme değişkeni:** `API_BASE_URL`; sonunda `/` ve `/api` olmadan yazılır. `apiBaseUrl` onu `String.fromEnvironment` ile okur.
  - **Varsayılan:** Yayındaki backend'in adresidir; `defaultValue` olarak yalnız `api_base_url.dart`'ta yazar. Uzak backend seçildiyse [RUNBOOK'taki](RUNBOOK.md#önce-sor-hangi-backend) canlı adres, kendi backend'imizse 03'te oluşan Render adresidir. Uygulama böylece düz `flutter run` ile ve her editörün Run düğmesiyle açılır.
  - **Başka backend:** `--dart-define=API_BASE_URL=<adres>` verilirse o geçerlidir:

  | Nerede | Değer |
  |---|---|
  | Android emülatörü, yerel backend | `http://10.0.2.2:8080` |
  | USB ile bağlı telefon, yerel backend | `http://localhost:8080`; önce `adb reverse tcp:8080 tcp:8080` |

### Renk adları

Değerler docs/05'in [Temalar](../05-ui-ux-guidelines.md#temalar) tablosundadır; saydamlığı yazan renkte yüzde, alfa değeridir.

| Renk | `AppColors` alanı | Renk | `AppColors` alanı |
|---|---|---|---|
| Ana düğme ve seçili adım | `primary` | Rozet yazısı | `onBadge` |
| Ana düğmenin yazısı | `onPrimary` | Puan yıldızı | `ratingStar` |
| Bağlantı, seçili menü ve simge | `link` | Doluluk 1–5 | `occupancy1` … `occupancy5` |
| Kart ve form zemini | `surface` | Doluluk 4 ve 5'in yazısı | `onOccupancyHigh` |
| Liste ekranlarının zemini | `listBackground` | Şerit zemini | `snackBackground` |
| İkincil zemin | `surfaceSecondary` | Şerit yazısı | `snackText` |
| Çizgi ve kart kenarı | `border` | Şerit düğmesi | `snackAction` |
| Alan kenarı | `fieldBorder` | Açılış ve Giriş başlığının zemini | `brandBackground` |
| Ana yazı | `text` | Açılış ve Giriş başlığının yazısı | `onBrand` |
| Alan başlığı ve ikinci yazı | `textSecondary` | Seçili parçanın zemini | `segment` |
| Soluk yazı | `textMuted` | Seçili parçanın yazısı | `onSegment` |
| Alan içi ipucu | `hint` | Giriş başlığındaki saha çizgisi | `brandLine` |
| Bilgi kutusu ve rol etiketi | `infoBox` | Hata ve çıkış | `danger` |
| Okunmamış bildirim zemini | `unreadBackground` | Rozet | `badge` |
| Okunmamış bildirim kenarı | `unreadBorder` | | |

- `AppColors`, `ThemeExtension` olarak iki `ThemeData`'ya eklenir. Flutter'ın kendi bileşenleri için `ColorScheme`'in `primary`, `onPrimary`, `surface`, `onSurface` ve `error` renkleri de bu tablodan verilir.
- Varsayılan yazı (`bodyMedium`): 14 boyut, 1,45 satır yüksekliği, 0 harf aralığı, `text` rengi. Varsayılan simge 20 boyuttadır. `Scaffold` zemini `surface`'tir; liste ekranı kendi zeminini verir.
- `FilledIcon(FilledIconType.star | heart | flag, size, color)` dolu simgeyi çizer.

### Ekran adresleri

`Visitor`, uygulamayı kullanan kişinin türüdür: `guest`, `player`, `pendingOwner` (onaylanmamış sahip), `owner`, `employee`, `admin`. Türün ilk ekranı docs/05'in 2. bölümündedir; `guest` için Giriş'tir.

| Ekran | Adres | Kime açık | Alt menüde |
|---|---|---|---|
| 1 Giriş | `/login` | `guest` | |
| 2 Kayıt | `/register` | `guest` | |
| 3 Parola sıfırlama | `/password-reset` | `guest` | |
| 4 Daveti kabul et | `/invitation` | `guest`, `player` | |
| 5 Hesabım | `/account` | `guest` dışında hepsi | ✓ |
| 6 Bildirimler | `/notifications` | `player`, `pendingOwner`, `owner`, `employee` | ✓ |
| 7 Saha arama | `/pitches` | `guest`, `player` | ✓ |
| 8 Saha sayfası | `/pitches/:pitchId` | `guest`, `player` | |
| 9 Saha yorumları | `/pitches/:pitchId/reviews` | `guest`, `player`, `owner`, `employee` | |
| 10 Ödeme | `/bookings/:bookingId/payment` | `player` | |
| 11 Rezervasyonlarım | `/bookings` | `player` | ✓ |
| 12 Rezervasyon ayrıntısı | `/bookings/:bookingId` | `player`, `owner`, `employee`, `admin` | |
| 13 İlanlar | `/ads` | `player` | ✓ |
| 14 İlan ayrıntısı | `/ads/:adId` | `player` | |
| 15 İlan aç | `/bookings/:bookingId/new-ad` | `player` | |
| 16 İşletmem | `/business` | `pendingOwner` | ✓ |
| 16 İşletmem | `/account/business` | `owner` | |
| 17 Takvim | `/calendar` | `owner`, `employee` | ✓ |
| 17 Takvim | `/businesses/:businessId/calendar` | `admin` | |
| 18 Sahalar | `/my-pitches` | `owner`, `employee` | ✓ |
| 19 Saha düzenle, yeni saha | `/my-pitches/new` | `owner` | |
| 19 Saha düzenle | `/my-pitches/:pitchId` | `owner`, `employee` | |
| 20 Çalışanlar | `/account/employees` | `owner` | |
| 21 Raporlar | `/reports` | `owner` | ✓ |
| 22 İşletmeler | `/businesses` | `admin` | ✓ |
| 23 Kullanıcılar | `/users` | `admin` | ✓ |
| 24 Şikâyetler | `/complaints` | `admin` | ✓ |

- `AppScreen.values` bu 27 satırın listesidir: numara, ad, adres, `Set<Visitor>`, menüde mi. Yönlendirme ve testler bu listeden üretilir; yalnız kime açık olduğunun testi elle yazılır (9. bölüm).
- `AppRoutes` adresleri verir: sabitler (`AppRoutes.bookings`) ve kimlik alan işlevler (`AppRoutes.pitch(5)` → `/pitches/5`; gün ve saat verilirse `/pitches/5?date=2026-12-26&hour=21`). Ekranlarda adres metni yazılmaz.
- Kimlikler yalnız rakamdır (`:pitchId(\d+)`).
- `screenBuilders`: `Map<String, GoRouterWidgetBuilder>`, anahtarı `AppScreen` adresidir. Eşlemede olmayan adres `PlaceholderScreen` açar. `AppRouter(session, {screens})` testte başka bir eşleme alabilir.

### Geçişler

| docs/05'teki geçiş | Çağrı |
|---|---|
| Alt menü ekranına geçiş | `context.go(adres)` |
| Düz ok | `context.push(adres)` |
| Kesik ok, yeni ekran açılıyorsa | `context.pushReplacement(adres)` |
| Kesik ok, açan ekrana dönülüyorsa | `context.pop()` |
| Alt menü dışından gelip ayrıntı açma (girişten sonra saha sayfası, telefon bildirimi) | `AppRouter.openFromHome(adres)`: önce ilk ekran, üstüne istenen ekran; geri basınca ilk ekran görünür. Adres kişiye kapalıysa veya ilk ekranın kendisiyse yalnız ilk ekran açılır |

- **İzin:** Kişiye kapalı veya tanınmayan adres, ilk ekranını açar. Kontrol hem `go` hem `push` için geçerlidir.
- **Alt menü:** Menüdeki 12 ekran tek `StatefulShellRoute.indexedStack` içindedir; ekranlar arasında geçince ekranın durumu korunur. Diğer ekranlar kök `Navigator`'da, menüsüz açılır.
- **Oturum değişince:** `AppRouter`, `SessionProvider`'ı dinler. `Visitor` değişirse açık ekran ve pencerelerin hepsi kapanır, yeni türün ilk ekranı açılır. `returnTo` verildiyse `openFromHome(returnTo)` çağrılır.

### Oturum, tema ve depo

- **`SessionUser`:** `role` (`UserRole`: docs/06'daki dört kod), `businessApproved`. Onay bilgisi yalnız sahipte anlamlıdır.
- **`SessionProvider`:** `token`, `user`, `expired` okunur.

  | Metot | Ne yapar |
  |---|---|
  | `open(token, user, {returnTo})` | Anahtarı saklar, oturumu açar, `expired`'ı sıfırlar |
  | `updateUser(user)` | Açık oturumda rolü veya onayı günceller |
  | `close()` | Çıkış: oturumu bellekten ve depodan siler |
  | `expire(token)` | Oturum düştü: `close()` gibi, ayrıca `expired` `true` olur. Verilen anahtar şu anki anahtar değilse bir şey yapmaz |

- **`ThemeProvider`:** `mode` (`ThemeMode`), `load()`, `select(mode)`. `load()` ilk çizimden önce biter.
- **`SecureStore`:** İki kayıt tutar: `session_token` ve `theme_mode` (`system`, `light`, `dark`). `flutter_secure_storage` yalnız burada kullanılır.
- **`MenuBadgeProvider`:** `countOf(adres)`, `setCount(adres, sayı)`. Oturum kapanınca bütün sayılar silinir.

### API istemcisi

- `ApiClient(baseUrl, token, onExpired, {adapter})`; `token` o anki anahtarı döndüren, `onExpired` `SessionProvider.expire`'a bağlanan işlevdir. `adapter`, dio'nun `HttpClientAdapter`'ıdır; yalnız testlerde verilir, uygulamada dio'nun kendi bağlantısı kullanılır.
- Metotlar: `get(adres, {query})`, `post`, `put`, `patch`, `delete` (`{body}`). JSON'ı `Map` veya `List`, gövdesiz cevabı `null` döndürür. Fotoğraf için gövde `FormData` olabilir.
- Süreler docs/03'ün [Mobil istekler](../03-technical-architecture.md#mobil-istekler) bölümündedir; istek gövdesinin gönderilmesi için de 3 dakika verilir.
- Dışarıya `DioException` değil yalnız `AppError` çıkar:

  | Hata | Ne zaman |
  |---|---|
  | `ConnectionError` | dio `connectionError`, `connectionTimeout`, `sendTimeout`, `badCertificate`; `unknown` türünde `IOException` (bağlantı yarıda koptu) |
  | `ApiError(status, code, fieldErrors, body)` | 500'den küçük hata kodu ve gövdede `code` var. `fieldErrors` alan → mesaj eşlemesidir; hatanın ek alanları `body`'den okunur |
  | `ServerError` | 500 ve üstü, `receiveTimeout`, JSON olmayan veya bozuk cevap (200 olsa da), `code` taşımayan hata cevabı |

- `AppError.hasCode(kod)` yalnız kodu aynı olan `ApiError`'da `true`'dur. `AppError.ownerSuspended`, `hasCode('OWNER_SUSPENDED')`'dir (FR-70).
- Anahtarla gönderilen istek 401 alırsa `onExpired(gönderilen anahtar)` çağrılır, `ApiError` yine fırlatılır.

### Veri durumları

- **`ViewState<T>`:** `sealed`; `LoadingState`, `ErrorState(error)`, `EmptyState`, `DataState(data)`. Ekran `switch` ile dördünü de çizer.
- **`LoadProvider<T>`:** Alt sınıf `fetch()`'i yazar; boşluk ölçütü liste değilse `isEmpty(data)`'yı da yazar.

  | Metot | Ne yapar |
  |---|---|
  | `load()` | Yükleniyor durumuna geçip veriyi ister |
  | `refresh()` | Ekranda veri veya boş durumu varsa durumu değiştirmeden ister, başarısız olursa eskisi kalır. Yoksa `load()` gibidir. Sürerken yeniden çağrılırsa yeniden ister, öncekinin cevabı yok sayılır |
  | `setData(data)` | İşlem cevabıyla gelen veriyi yazar; o sırada süren isteğin cevabı yok sayılır |
  | `setError(error)` | Verinin yerine hata durumunu koyar; süren isteğin cevabı yok sayılır |
  | `replacesData(error)` | Alt sınıf değiştirebilir, varsayılanı `false`. `true` dönen hatada `refresh()` de eski veriyi bırakıp hata durumuna geçer |

- **`RefreshOnReturn(onReturn, child)`:** Ekran alt menüyle veya geri tuşuyla yeniden görününce `onReturn`'ü çağırır. İlk açılışta ve üstündeki pencere kapanınca çağırmaz. Görünürlüğü `TickerMode.valuesOf(context).enabled` değerinden anlar.
- **`PageResult<T>`:** `items`, `page`, `size`, `totalItems`, `hasNext`; `PageResult.fromJson(json, itemFromJson)`. Beklenmeyen veride `ServerError` fırlatır.

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. Üç SVG dosyasını ekle, `AppColors`, `AppTheme`, `FilledIcon` ve testlerini yaz.
   - Kontrol: `flutter test test/core/app_theme_test.dart test/widgets/filled_icon_test.dart` → geçer
2. `AppError`, `ApiClient`, `PageResult` ve testlerini yaz.
   - Kontrol: `flutter test test/services test/models` → geçer
3. `SecureStore`, `SessionUser`, üç provider ve testlerini yaz. `AndroidManifest.xml`'e `android:allowBackup="false"` ekle.
   - Kontrol: `flutter test test/providers` → geçer
4. `ViewState`, `LoadProvider` ve testini yaz.
   - Kontrol: `flutter test test/core/load_provider_test.dart` → geçer
5. `AppRoutes`, `AppScreen`, `RoleMenus`, `PlaceholderScreen`, `AppMenu`, `AppShell` ve `AppRouter`'ı yaz.
   - Kontrol: `flutter analyze` → sorun yok
6. `app.dart` ve `main.dart`'ı yaz, `TestApp` ile kalan testleri ekle.
   - Kontrol: `flutter analyze` → sorun yok; `flutter test` → bütün testler geçer
7. Uygulamayı telefonda veya emülatörde çalıştır.
   - Kontrol: `flutter run` → "Giriş" yazan geçici ekran açılır

## 7. Uç durumlar

- **Geç gelen 401:** Eski oturumun isteği, yeni oturum açıldıktan sonra 401 alabilir. `expire` anahtarı karşılaştırdığı için yeni oturum kapanmaz.
- **Aynı anda birden çok 401:** İlki oturumu kapatır, diğerleri etkisizdir.
- **Oturum düşerken açık pencere:** Pencere de kapanır; ekrandaki `PopScope` çıkış onayı sormaz.
- **Sonraki kullanıcı:** Yeni oturumda menü ekranları baştan açılır; önceki kişinin filtresi, kaydırma yeri veya verisi kalmaz.
- **Kapanan ekranın cevabı:** Ekran kapandıktan sonra gelen cevap yok sayılır; `LoadProvider` kapandıktan sonra dinleyicilere haber vermez.
- **Üst üste istek:** Yalnız son isteğin cevabı kullanılır; geç gelen eski cevap yenisini ezmez.
- **Uyanan backend:** Render uyanırken JSON yerine bekleme sayfası dönebilir. 200 olsa da `ServerError` sayılır.
- **`problem+json`:** dio bu türü kendiliğinden çözer; ayrıca `jsonDecode` çağrılmaz.
- **Güvenli depo hatası:** Okuma, yazma veya silme `PlatformException` verirse uygulama durmaz. Tema telefon ayarına döner; oturum, uygulama kapanana kadar bellekte sürer.
- **Çıkış ve tema:** Çıkışta yalnız anahtar silinir; `deleteAll` çağrılmaz, tema seçimi kalır.
- **Android yedeği:** `allowBackup` açık kalırsa yeniden kurulumda çözülemeyen eski kayıtlar geri gelir.
- **Tema değişimi:** `themeAnimationDuration` sıfırdır; yoksa Flutter'ın renkleri ile `AppColors` farklı anlarda değişir.
- **Durum çubuğu:** Uygulamada `AppBar` olmadığı için saat ve pil simgelerinin rengi kendiliğinden değişmez. `MaterialApp.router`'ın `builder`'ında `AnnotatedRegion<SystemUiOverlayStyle>` ile temaya göre verilir.
- **Alt menü ve büyük yazı:** Menü `MediaQuery.withNoTextScaling` içindedir. Telefonun alt hareket çubuğunun payı 62 yüksekliğin altına eklenir.

## 8. Sınırlar

- `GoRouter` bir kez oluşturulur; `build` içinde veya oturum değişince yeniden oluşturulmaz.
- Rol kontrolü ekranların içine dağıtılmaz; ekranın kime açık olduğu yalnız `AppScreen` listesindedir. Bu kontrol backend'deki yetki kontrolünün yerine geçmez.
- Uygulama genelinde yalnız `ApiClient`, `SecureStore`, `AppRouter` ve üç provider durur (oturum, tema, menü rozetleri); 13 bunlara yalnız il ve ilçe listesini, 38 telefon bildirimini ekler. Ekranın provider'ı ekranla birlikte oluşur ve kapanır.
- Renk değeri ekranda veya bileşende yazılmaz; `context.colors` kullanılır.
- Ekran ve provider `DioException` veya HTTP kodu bilmez; `AppError` kullanır.
- Anahtar, istek ve cevap gövdesi loga yazılmaz; dio `LogInterceptor` eklenmez.
- İstekler kendiliğinden yeniden denenmez; yeniden denemeyi kullanıcı başlatır.
- Ekranların içeriği önceden yazılmaz.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → bütün testler geçer
- [ ] `main_test`: `API_BASE_URL` verilmeden `main()` hata vermez, ilk ekran açılır
- [ ] `app_theme_test` (FR-74):
  - İki temada 33 rengin değeri docs/05'teki tabloyla aynıdır
  - Varsayılan yazının boyutu, satır yüksekliği, harf aralığı ve rengi 5. bölümdeki gibidir
- [ ] `theme_provider_test` (FR-74):
  - Kayıt yoksa `system`; telefonun teması değişince uygulamanınki de değişir
  - Seçilen tema hemen uygulanır, yeniden açılışta ve çıkıştan sonra geçerlidir
  - Karanlık temada durum çubuğunun simgeleri açık, açık temada koyu renktir
  - Depo hata verirse uygulama telefon ayarıyla açılır
- [ ] `app_router_test`:
  - `AppScreen` 24 ekranın hepsini içerir; 27 adresin her birinin kime açık olduğu, 5. bölümden teste elle yazılan tabloyla aynıdır
  - Altı `Visitor` için 27 adresin her biri `go` ile, menüde olmayanlar `push` ile de denenir: açık adres açılır, kapalı adres ilk ekranı açar
  - `/unknown` ve `/pitches/abc` ilk ekranı açar
  - Ayrıntı ekranı açıkken `push` ile kapalı adres açılınca hata çıkmaz, ilk ekran açılır
  - Alt menü yalnız menü ekranlarında görünür; her menü düğmesi kendi ekranını açar
  - `/pitches` → `push` saha → `push` ödeme → `pushReplacement` rezervasyon: geri tuşu önce sahayı, sonra Saha arama'yı açar
  - Oturum düşünce açık pencere kapanır, Giriş açılır, geri dönülecek ekran kalmaz, anahtar depodan silinir, `expired` `true` olur
  - Çıkış onayı isteyen ekran, oturum düşünce sormadan kapanır
  - Yeniden girişte menü ekranı baştan açılır
  - Girişsiz kişi Saha arama'da gezdikten sonra oyuncu olarak girince ekran baştan açılır
  - `returnTo` saha sayfasıysa oyuncuda o sayfa sorgu bilgisiyle açılır, geri tuşu Saha arama'yı açar; sahipte Takvim açılır ve geri dönülecek ekran kalmaz
  - `businessApproved` değişince menü ve ilk ekran değişir
- [ ] `api_client_test`; yerel bir `HttpServer` ile:
  - `Authorization` yalnız oturum varken gider; gövde ve Türkçe harfler doğru gider; 204 `null` döner
  - 409 cevabındaki `code`, `fieldErrors` ve ek alan okunur
  - Anahtarlı 401 `onExpired`'ı o anahtarla çağırır, anahtarsız 401 çağırmaz
  - 500, 502 HTML, 200 HTML, bozuk JSON, `code`'suz 404 ve süre aşımı → `ServerError`
  - Kapalı sunucu, çözülemeyen adres ve yarıda kopan bağlantı → `ConnectionError`
- [ ] `page_result_test`: 02'deki sayfalı cevap okunur; boş `items` boş liste olur; eksik alan ve liste olmayan `items` → `ServerError`
- [ ] `session_provider_test`: eski anahtarla `expire` oturumu kapatmaz; depo hata verse de `open` ve `close` çalışır; oturum kapanınca menü rozetleri sıfırlanır
- [ ] `load_provider_test` (FR-64): dört duruma geçiş; başarısız `refresh` eski veriyi korur, `replacesData` `true` ise hataya geçer; `setData`'dan sonra gelen eski `refresh` cevabı yok sayılır; `refresh` sürerken çağrılan ikinci `refresh` yeni istek gönderir ve onun cevabı kalır; hata durumunda `load` yeniden dener; eski isteğin geç cevabı ve kapandıktan sonra gelen cevap yok sayılır
- [ ] `refresh_on_return_test`: alt menüyle ve geri tuşuyla dönünce birer kez çağrılır; ilk açılışta, pencere kapanınca ve tema değişince çağrılmaz
- [ ] `app_menu_test`:
  - Altı `Visitor`'ın düğmeleri, sırası ve simgeleri docs/05'in 2. bölümündeki gibidir
  - 320 genişlikte ve 2 kat yazı boyutunda taşma yoktur, yükseklik 62'dir
  - 1000 genişlikte düğmeler ortadaki 600'de kalır
  - Rozet sayı 0 iken görünmez
- [ ] `filled_icon_test`: üç simge verilen renkte çizilir
- [ ] Uygulama telefonda veya emülatörde düz `flutter run` ile açılır; telefonun teması değişince renkler ve durum çubuğunun simgeleri değişir (FR-74)

## 10. Çıktılar

- 24 ekranın adresi, role göre izinleri ve alt menüsü; ekranı yazılmamış adreste geçici ekran
- Açık ve karanlık tema, telefonda saklanan tema seçimi
- Tek biçimli hata türleri döndüren API istemcisi ve oturum durumu
- Veri gösteren ekranların kullanacağı dört durumlu provider atası
- Her role göre bütün adresleri deneyen `app_router_test`
