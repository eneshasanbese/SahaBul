# [38] Bildirimler Ekranı ve Telefon Bildirimi

## 1. Amaç ve kapsam

- **Hedef:** Oyuncu, sahip ve çalışan bildirimlerini telefonda görür, dokununca ilgili ekrana gider. Uygulama kapalıyken de telefon bildirimi alır. Okunmamış sayısı alt menüde görünür.
- **Karşılanan gereksinimler:** FR-56 (telefonda görünmesi), FR-57, FR-58 (telefonda görünmesi)
- **Kapsam dışı:**
  - Bildirimin oluşması, metni, FCM'ye gönderilmesi, role göre süzülmesi → 08, 30 ve olayı doğuran backend prompt'ları

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/05-mobile-components.md`, `07-account-screens.md`, `08-notification-api.md`, `13-business-screens.md`, `23-booking-screens.md`, `25-review-screens.md`, `29-ad-detail-screen.md`
- **Diğer modüllerden kullandıkları:**
  - 04 → `AppRouter.openFromHome`, `Visitor`, `AppRoutes`, `screenBuilders`, `SessionProvider`, `RefreshOnReturn`, alt menüdeki "Bildirimler"
  - 05 → `PagedProvider`, `PagedList`, `ActionState`, `AppStrip`, `MainHeader` (`action`), `AppCard`, `StatusView`, `SkeletonBox`, `Formats`
  - 07 → `SessionProvider.startState`, `FakeApi`, `TestApp`
  - 08 → bildirim adresleri, telefon bildiriminin `data` alanları
  - 13 → `Formats.today()`, `badgeSources`, `MenuBadgeProvider.refresh()`
  - 13, 23, 25, 29 → bildirimin açtığı ekranlar
- **Diğer modüllere verdikleri:** Yok

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/05](../05-ui-ux-guidelines.md) | 2. Alt menü, Sayfa düzeni, Ortak bileşenler (Ana başlık, Gün başlığı, Bildirim kartı, Okunmamış bildirim kartı, Rozet), Simgeler, 4. Ortak durumlar, Ekran 6 |
| [docs/02](../02-functional-requirements.md) | FR-56 – FR-58 |
| [docs/03](../03-technical-architecture.md) | 10. E-posta ve bildirim → Bildirim, 11. Ayarlar → Mobil |
| [08](08-notification-api.md) | 5. Teknik sözleşme: API, Telefon bildirimi |

## 4. Dosyalar

Yollar `mobile/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `android/settings.gradle.kts`, `android/app/build.gradle.kts` | değişecek | Google Services eklentisi |
| `android/app/google-services.json` | yeni, depoya girmez | Firebase konsolundan inen dosya |
| `android/app/src/main/AndroidManifest.xml` | değişecek | 5. bölümdeki dört `meta-data` |
| `android/app/src/main/res/values/strings.xml`, `res/raw/keep.xml` | yeni | Bildirim türünün adı ve onu koruyan kural |
| `android/app/src/main/res/values/colors.xml` | değişecek | `notification` rengi |
| `android/app/src/main/res/drawable/ic_notification.xml` | yeni | Zil simgesi |
| `lib/main.dart`, `lib/app.dart` | değişecek | `FirebasePushMessaging.start()`, `PushProvider` |
| `lib/core/formats.dart` | değişecek | `Formats.dayName` |
| `lib/core/routing/screen_builders.dart` | değişecek | `/notifications` |
| `lib/models/app_notification.dart` | yeni | `AppNotification`, `NotificationType`, `NotificationLink` |
| `lib/repositories/notification_repository.dart` | yeni | 08'in beş adresi |
| `lib/services/push_messaging.dart` | yeni | `PushMessaging` arayüzü ve `FirebasePushMessaging` |
| `lib/providers/push_provider.dart` | yeni | İzin, FCM anahtarı, gelen ve dokunulan bildirim |
| `lib/providers/notifications_provider.dart` | yeni | Liste ve okunmuş yapma |
| `lib/providers/menu_badge_provider.dart` | değişecek | `badgeSources`'a dört satır |
| `lib/widgets/cards/app_card.dart`, `icon_box.dart` | değişecek | `AppCard({color, borderColor})`, `IconBox({strong})`: okunmamış kartın renkleri |
| `lib/widgets/text/main_header.dart` | değişecek | Sığmayan bağlantı başlığın altına geçer |
| `lib/widgets/notification/day_header.dart`, `notification_card.dart` | yeni | [05'in dağılımındaki](05-mobile-components.md#diğer-promptların-yazacağı-bileşenler) üç bileşen; okunmamış kart aynı sınıftır |
| `lib/screens/notifications/notifications_screen.dart` | yeni | Ekran 6 |
| `test/support/fake_push.dart` | yeni | `PushMessaging`'in sahtesi: izin durumu, izin penceresinin cevabı, üç akış, çağrı listesi |
| `test/support/notification_screen.dart` | yeni | Bildirim cevapları, telefon bildiriminin `data`'sı, ekranı açan yardımcılar |
| `test/support/test_app.dart`, `gallery.dart` | değişecek | `TestApp({push})`, verilmezse telefon bildirimi yoktur; başka ekranı deneyen testlerde Bildirimler geçici ekrandır; gün başlığı, okunmuş ve okunmamış kart |
| `test/support/complaint_screens.dart` | değişecek | Yalnız yöneticinin rozetleri verilir |
| `test/main_test.dart` | değişecek | Firebase'in kanalı cevaplanır; yoksa `main()` testte sonsuza kadar bekler |
| `test/core/formats_test.dart`, `test/widgets/text_test.dart`, `gallery_test.dart` | değişecek | `Formats.dayName`, sığmayan bağlantı, üç yeni bileşen |
| `test/providers/menu_badge_test.dart` | değişecek | Oyuncu, sahip ve çalışanda `/api/notifications/unread-count` da istenir |
| `test/services/firebase_push_messaging_test.dart`, `test/providers/push_provider_test.dart`, `test/models/app_notification_test.dart`, `test/screens/notifications/notifications_screen_test.dart`, `notifications_layout_test.dart` | yeni | 9. bölümdeki testler |

## 5. Teknik sözleşme

- **Paketler:** Yeni Dart paketi yok; `firebase_core` ve `firebase_messaging` 00'da eklendi. Gradle'a `com.google.gms.google-services` 4.6.0 eklentisi eklenir.
- **Ortam değişkenleri, migration:** Yok.
- **API:** Yeni adres yok; [08'deki](08-notification-api.md#api) beş adres kullanılır.

### Android ayarı

- **Gradle:** Eklenti `settings.gradle.kts`'te sürümüyle ve `apply false` ile yazılır. `app/build.gradle.kts`'te `plugins` bloğundan sonra, yalnız dosya varsa uygulanır:

  ```kotlin
  if (file("google-services.json").exists()) {
      apply(plugin = "com.google.gms.google-services")
  }
  ```

- **`AndroidManifest.xml`,** `<application>` içinde:

  | `meta-data` | Değer | Neden |
  |---|---|---|
  | `firebase_messaging_installation_id_enabled` | `true` | Yoksa `register()` hata verir |
  | `firebase_messaging_auto_init_enabled` | `false` | Telefon, izin verilmeden FCM'ye kaydolmaz |
  | `com.google.firebase.messaging.default_notification_icon` | `@drawable/ic_notification` | Yoksa durum çubuğunda uygulama simgesi beyaz kare görünür |
  | `com.google.firebase.messaging.default_notification_color` | `@color/notification` | docs/05'teki renk |

- **Bildirim türünün adı:** `strings.xml`'deki `fcm_fallback_notification_channel_label` yazısıdır. `keep.xml` onu `tools:keep="@string/fcm_fallback_notification_channel_label"` ile korur; yoksa yayın derlemesi yazıyı siler ve telefonda "Misc" görünür. Kotlin'de bildirim kanalı oluşturulmaz.
- **`ic_notification.xml`:** Lucide `bell` simgesinin çizgileri, 24 × 24 `vector`, yalnız beyaz.
- `POST_NOTIFICATIONS` iznini paket ekler; ayrıca yazılmaz.

### `PushMessaging`

`firebase_core` ve `firebase_messaging` yalnız bu dosyada kullanılır. Metotlar hata fırlatmaz; `FirebaseException` ve `PlatformException` içeride yakalanır.

| Üye | `firebase_messaging` karşılığı | Hata olursa |
|---|---|---|
| `permission()` → `notAsked`, `granted`, `denied` | `getNotificationSettings()` | `denied` |
| `requestPermission()` | `requestPermission()` | `denied` |
| `register()` | `register()` | Sessiz |
| `ids` | `onRegistered` | — |
| `arrivals` | `onMessage` | — |
| `taps` | `onMessageOpenedApp`, mesajın `data`'sı | — |
| `launchTap()` | `getInitialMessage()`, mesajın `data`'sı | `null` |

- **İzin:** Yalnız `notDetermined` `notAsked`'dir. `denied` ve `deniedPermanently` `denied`'dır.
- **Kayıt:** `register()` anahtarı döndürmez; anahtar her çağrıdan sonra `ids`'ten gelir, değişmemişse de gelir. `getToken`, `deleteToken` ve `onTokenRefresh` kullanımdan kalkmıştır ve bu ayarla çalışmaz.
- **`FirebasePushMessaging.start()`:** `Firebase.initializeApp()` çağırır. `google-services.json` olmadan derlenmiş uygulamada bu hata verir; `null` döner ve uygulama telefon bildirimi olmadan çalışır.

### `PushProvider`

`PushProvider(session, repository, badges, router, messaging)`; uygulama boyunca tektir. `main.dart` `FirebasePushMessaging.start()`'ın sonucunu `SahaBulApp({push})`'a verir; `app.dart` `PushProvider`'ı `lazy: false` ile kurar, çünkü onu Bildirimler dışında okuyan ekran yoktur. `messaging` `null` ise hiçbir şey yapmaz. Ekranlara gelen bildirimi `ChangeNotifier` olarak haber verir.

**Bağlanma.** Oturum değişince ve uygulama öne gelince, bir sonraki kare çizildikten sonra çalışır:

1. `startState` `Started` değilse, oturum yoksa, kişi yöneticiyse veya bu oturumun anahtarı kaydedildiyse durur. Süren bağlanma varsa ikincisi başlamaz.
2. `permission()` `notAsked` ise `requestPermission()` çağrılır.
3. Sonuç `granted` ise `register()` çağrılır.
4. `ids`'ten gelen anahtar `PUT /api/notifications/device-token` ile gönderilir. Oturum yoksa veya kişi yöneticiyse gönderilmez. Hata sessizdir; uygulama öne gelince yeniden denenir.

- "Kaydedildi" bilgisi bellektedir ve oturum anahtarına bağlıdır. Uygulama her açıldığında ve başka hesapla girilince anahtar yeniden gönderilir.
- Anahtar, geldiği anda açık olan oturuma yazılır; izin penceresi açıkken hesap değişse de doğru hesaba gider. Pencere açıkken çıkılırsa `register()` çağrılmaz, sonraki girişte çağrılır.
- Çıkışta ek istek yoktur; anahtar oturumla birlikte silinir.

**Gelen ve dokunulan bildirim:**

| Olay | Ne yapılır |
|---|---|
| `arrivals` | `badges.refresh()` ve dinleyenlere haber |
| `taps`, `launchTap()` | `data` `NotificationLink`'e çevrilir ve bekletilir. `Started` olunca, kare çizildikten sonra açılır |

Açılırken oturum yoksa bekleyen bildirim unutulur. Varsa `openFromHome(adres)` çağrılır, `POST …/read` gönderilir ve cevap ne olursa olsun rozet yenilenir. Okunmuş isteğinin hatası sessizdir.

### `NotificationLink`

Bildirimin açtığı adres, listede de telefon bildiriminde de buradan bulunur:

| `targetType` | Adres |
|---|---|
| `BOOKING` | `AppRoutes.booking(targetId)` |
| `AD` | `AppRoutes.ad(targetId)` |
| `REVIEW` | `AppRoutes.pitchReviews(pitchId)` |
| `BUSINESS` | Onaylanmamış sahipte `AppRoutes.business`, onaylıda `AppRoutes.accountBusiness` |

- **Telefon bildiriminden:** `data` değerlerinin hepsi yazıdır. Eksik, sayıya çevrilemeyen veya tanınmayan değerde `null` döner; uygulama olduğu gibi kalır.
- **Listeden:** Tanınmayan `type` veya `targetType` ile `pitchId`'siz `REVIEW` `ServerError`'dur.

### Ekran

- **`NotificationsProvider`:** `PagedProvider<AppNotification>`, sayfa boyu 20. `RefreshOnReturn`'de, `AppLifecycleListener.onResume`'da ve `PushProvider` haber verince `refresh()`.
- **Bildirime dokununca:** `markRead(bildirim)`, ardından adres açılır. Adres rolün ilk ekranıysa `context.go`, değilse `context.push`.
- **`markRead`:** Okunmuş bildirimde istek göndermez. Kartı `replace` ile hemen okunmuş yapar, rozeti 1 azaltır, sonra isteği gönderir. İstek bitince rozet yenilenir, hata sessizdir. Liste istekleri süren okunmuş isteklerinin hepsini bekler, yalnız sonuncuyu değil; yoksa ekrana hızlı dönen kişi kartı yine okunmamış görürdü.
- **"Tümünü okundu say":** `ActionState`. Başarılı olunca yüklü kartların hepsi okunmuş, rozet 0 olur; sonra liste ve rozet yenilenir. Hata docs/05'teki işlem hatası şerididir.
- **Bağlantı ne zaman görünür:** Liste doluyken rozetin sayısı 0'dan büyükse veya yüklü kartlardan biri okunmamışsa. Okunmamış bildirim henüz yüklenmemiş sayfada olabilir; sayı da gelmemiş olabilir.
- **Gün başlığı:** `Formats.dayName(gün, today:)` "Bugün", "Dün" veya `Formats.date` döndürür. Başlık, günü önceki bildiriminkinden farklı olan kartın üstünde, onunla aynı liste öğesinde çizilir. Gün ve saat `Formats.turkey(createdAt)`'tan alınır.
- **Boşluklar:** Parçaların arası docs/05'teki gibi 8'dir. Kartların arası `PagedList`'e `gap: 8` ile verilir; gün başlığı ile kartının arası liste öğesinin içindedir.
- **`NotificationCard`:** Simgeyi `NotificationType`'tan seçer; başlık ve açıklama backend'den geldiği gibi yazılır. Okunmamış kartın ekran okuyucu yazısı "Okunmamış" ile başlar. Kart `Semantics(container: true)` içindedir; yoksa ekran okuyucu gün başlığını altındaki kartla tek düğme gibi okur.
- **Rozet:** `badgeSources`'ta `player`, `pendingOwner`, `owner` ve `employee`'ye `/notifications` → `unreadCount()` eklenir.

## 6. Adımlar

Komutlar `mobile/` içinde çalıştırılır.

1. Modelleri, repository'yi, `badgeSources` satırlarını, gün başlığını ve kartı yaz; ikisini galeriye ekle.
   - Kontrol: `flutter test test/widgets/gallery_test.dart test/providers/menu_badge_test.dart` → geçer
2. `PushMessaging`, `FirebasePushMessaging`, `FakePush` ve `PushProvider`'ı yaz; `main.dart` ve `app.dart`'a bağla.
   - Kontrol: `flutter test test/services/firebase_push_messaging_test.dart test/providers/push_provider_test.dart` → geçer
3. `NotificationsProvider`'ı ve ekranı yaz, `screenBuilders`'a ekle.
   - Kontrol: `flutter analyze` → sorun yok; `flutter test` → bütün testler geçer
4. Android ayarını yaz.
   - Kontrol: `google-services.json` yokken `flutter build apk --debug` → APK oluşur
5. Proje sahibi, 08'de açılan [Firebase projesine](https://console.firebase.google.com) `com.sahabul` paket adıyla bir Android uygulaması ekler. İnen `google-services.json` dosyasını `mobile/android/app/` altına koyar. SHA anahtarı ve konsolun gösterdiği kod adımları gerekmez.
   - Kontrol: `git status` dosyayı göstermez; `flutter build apk --release` → APK oluşur
6. Uygulamayı Google Play bulunan bir telefonda veya emülatörde, `FIREBASE_CREDENTIALS_BASE64` değeri dolu backend'le dene.
   - Kontrol: 9. bölümdeki telefon maddeleri geçer

## 7. Uç durumlar

- **Android 12 ve altı:** İzin penceresi yoktur; bildirimler telefonun ayarlarından kapatılmadıysa `permission()` doğrudan `granted` döner.
- **İzin telefonun ayarlarından verilirse:** Uygulamaya dönünce anahtar kaydedilir.
- **İzin ayarlardan kapatılırsa:** Anahtar oturumda kalır; bildirimi Android göstermez.
- **Google Play hizmetleri olmayan telefon veya bağlantı yokken kayıt:** `register()` sessizce düşer, uygulama öne gelince yeniden denenir.
- **Açılışta oturum sorulamazsa:** Dokunulan bildirim, "Yeniden dene" ile oturum gelene kadar bekler.
- **Rolü değişmiş kişinin eski telefon bildirimi:** Ekran role kapalıysa yalnız ilk ekran açılır; okunmuş isteği 404 alır, hata görünmez.
- **Başka hesaba ait telefon bildirimi:** Hedef ekran kendi "bulunamadı" durumunu gösterir.
- **Başvuru sonucu:** Sahip telefonda hâlâ onaysız görünüyorsa `/business` açılır; onay geldiyse 13'teki kuralla Takvim'e geçilir.
- **Son uygulamalardan dönüş:** Bildirimle açılıp Android'in sonradan kapattığı uygulama son uygulamalardan açılınca aynı bildirim yeniden verilebilir; aynı ekran bir kez daha açılır. Bunun için önlem yazılmaz.
- **Gece yarısı geçerse:** Gün başlıkları listenin sonraki yenilenmesinde değişir.
- **Testte öne gelme:** İşler kare çizildikten sonra başladığı için `pumpAndSettle`'dan sonra bir `pump` daha gerekir.

## 8. Sınırlar

- Uygulama açıkken gelen bildirim için şerit, pencere veya telefon bildirimi gösterilmez; `flutter_local_notifications` eklenmez.
- İzin verilmediğini hatırlatan yazı, düğme veya ayarlara giden bağlantı eklenmez.
- `onBackgroundMessage` ve zamanlı sorgu yazılmaz.
- FCM anahtarı loga ve telefonun deposuna yazılmaz. `google-services.json` içindeki değerler Dart koduna, depoya veya sohbete yazılmaz.
- Bildirim silme, tür bazında kapatma ve bildirim sesi ayarı eklenmez.
- iOS için ayar yazılmaz.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `flutter analyze` → sorun yok; `flutter test` → önceki prompt'larınkiler dahil bütün testler geçer
- [ ] `firebase_push_messaging_test`, `firebase_core_platform_interface/test.dart`'taki `setupFirebaseCoreMocks` ve sahte `plugins.flutter.io/firebase_messaging` kanalıyla (dosyanın başında `// ignore_for_file: depend_on_referenced_packages`):
  - Firebase ayarı yokken `start()` `null` döner
  - Android'in -1, 0, 1 ve 3 cevapları `notAsked`, `denied`, `granted` ve `denied` olur; `permission()` izin istemez
  - `register()` `Messaging#register` çağırır, `getToken` çağırmaz; `Messaging#onRegistered` `ids`'e düşer
  - `onMessage`, `onMessageOpenedApp` ve açan bildirim doğru üyeden gelir; kanal hata verince dört metot da hata fırlatmaz
- [ ] `app_notification_test` (FR-57): hedefin adresi listede ve telefon bildiriminde aynıdır; eksik veya tanınmayan değer telefon bildiriminde `null`, listede `ServerError`'dur
- [ ] `push_provider_test`, izin ve anahtar (FR-56):
  - Girişten önce ve açılışta oturum sorulamadıysa izin sorulmaz; girişten sonra ilk ekran çizilince bir kez sorulur ve anahtar oturumla gönderilir
  - Pencere açıkken uygulama öne gelirse ikinci kez sorulmaz; reddedilince sonraki girişte de sorulmaz, ayarlardan verilince anahtar gönderilir
  - Kayıtlı oturumla açılışta anahtar yeniden gönderilir; aynı oturumda ikinci kez gönderilmez; değişen anahtar gönderilir
  - 409'da şerit çıkmaz, öne gelince yeniden denenir
  - Başka hesapla girilince anahtar yeni oturumla gider; pencere açıkken hesap değişirse yeni oturumla gider, çıkılırsa kayıt yapılmaz; oturumsuz ve yöneticide gitmez, yöneticiden izin istenmez
- [ ] `push_provider_test`, dokunma (FR-57):
  - Arka plandayken ve kapalıyken dokununca dört hedefin ekranı açılır, bildirim okunmuş olur, okunmuş isteği bitince, hata alsa da rozet yenilenir ve şerit çıkmaz, geri tuşu rolün ilk ekranını açar
  - Onaylanmamış sahipte `BUSINESS` `/business`'ı açar ve geri dönülecek ekran kalmaz; ekran öne gelince yenilenir
  - Oturum sorulamadıysa hedef "Yeniden dene"den sonra açılır; oturum yoksa Giriş açılır ve sonraki girişte hedef açılmaz
  - Çalışana kapalı `AD` hedefi yalnız Takvim'i açar; eksik ve tanınmayan `data` uygulamayı değiştirmez
- [ ] `notifications_screen_test`, görünüm (FR-57):
  - `2026-12-26T21:00:00Z` 27 Aralık'ta "Bugün" altında "00:00", `20:59:00Z` "Dün" altında "23:59" yazar; başka yılın günü "31 Aralık 2025"tir
  - Aynı günün başlığı, sonraki sayfadan gelen kartta da yinelenmez; gece yarısından sonra öne gelince "Bugün" "Dün" olur
  - Ekran okuyucu gün başlığını karttan ayrı okur, okunmamış kartı "Okunmamış" ile başlatır
  - 14 türün simgesi docs/05'teki gibidir; okunmamış kartın zemini, yazı kalınlığı ve simge rengi okunmuşunkinden farklıdır
  - Boş yazısı oyuncuda ve diğer rollerde docs/05'teki gibidir; yükleniyor, hata ve tanınmayan tür durumları (FR-64)
- [ ] `notifications_screen_test`, okunma (FR-57):
  - Ekranı açmak okunmuş isteği göndermez; dokunmak cevabı beklemeden yalnız o bildirimi okunmuş yapar ve rozeti azaltır; okunmuş bildirim istek göndermez
  - İstek düşerse şerit çıkmaz, sonraki yenilemede kart okunmamış görünür
  - Okunmuş isteği sürerken geri dönülürse liste isteği onu bekler; iki istek sürüyorsa, ikincisi önce bitse de ikisini bekler
  - "Tümünü okundu say" 25 okunmamışı sıfırlar, sürerken ikinci istek göndermez, 500'de şerit çıkarır; okunmamış yalnız yüklenmemiş sayfadaysa da, sayı gelmediyse de, sayı listeden sonra gelirse de bağlantı görünür; şeritteki "Yeniden dene" isteği yineler
  - "Tümünü okundu say" başarılı olup yenileme düşerse kartlar okunmuş, rozet 0 kalır, şerit çıkmaz. Liste boşsa sayı 0'dan büyük olsa da bağlantı görünmez
  - Altı hedef doğru adresi açar; geri tuşu Bildirimler'e döner
- [ ] Uygulama açıkken gelen bildirim rozeti ve açık listeyi yeniler, açık ekranı değiştirmez, şerit çıkarmaz (FR-57)
- [ ] `menu_badge_test`: `unread-count` oyuncu, onaylı ve onaylanmamış sahip ve çalışanda istenir, yöneticide istenmez (FR-10)
- [ ] `notifications_layout_test`: ekran 320 × 568, 360 × 740, 740 × 360 ve 1000 × 800 boyutlarda, 2 kat yazı boyutunda, uzun saha adı ve dört haneli rozetle taşmaz (FR-65)
- [ ] Yayın APK'sında Android SDK'nın `aapt2 dump resources` çıktısı `fcm_fallback_notification_channel_label` için "Bildirimler" gösterir
- [ ] Telefonda (FR-56, FR-57, FR-58):
  - Oyuncu ilk girişte izin penceresini görür ve izin verir. Uygulama kapalıyken işletme rezervasyonunu iptal eder: zil simgeli bildirim gelir, dokununca Rezervasyon ayrıntısı açılır, bildirim listede okunmuş görünür
  - Aynı bildirim uygulama açıkken gelince yalnız rozet artar
  - Çıkıştan sonra telefona bildirim gelmez; aynı telefonda başka hesapla girilince yalnız onun bildirimleri gelir
  - İzin verilmeyen telefonda bildirimler listede görünür, uygulama yeniden sormaz

## 10. Çıktılar

- Üç rol için Bildirimler ekranı ve okunmamış rozeti
- Firebase ile gelen telefon bildirimi; dokununca açılan ekran
- `google-services.json` olmadan da derlenen ve çalışan uygulama
