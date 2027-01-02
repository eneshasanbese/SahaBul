# [39] Son Kontroller ve Yayın

## 1. Amaç ve kapsam

- **Hedef:** Yetki tablosunun her hücresi, 24 ekranın her durumu ve altı iş akışı baştan sona testle doğrulanmıştır. Uygulama kendi simgesiyle, imzalı tek APK olarak GitHub Releases'tan kurulur ve yayındaki backend'le çalışır.
- **Karşılanan gereksinimler:** FR-10, FR-64, FR-65 (üçünün de uygulamanın bütününde sınanması)
- **Kapsam dışı:**
  - Yeni ekran, adres, tablo veya kural → Yok; proje 00–38 ile tamamdır
  - Tek bir modülün kendi testleri → o modülün prompt'u
  - Backend'in yayınlanması → 03

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** 00–38 arasındaki bütün prompt'lar
- **Diğer modüllerden kullandıkları:**
  - 02 → `AccessRules`, `TestUsers`; 06 → `FakeMailService`, `MutableClock`; 08 → `FakePushSender`; 10, 17 → `TestBusinesses`
  - 03 → Yayın adresi
  - 04 → `AppScreen`, `Visitor`, `screenBuilders`, `PlaceholderScreen`; 05 → `SkeletonBox`, `SkeletonCard`; 07 → `TestApp`
  - 38 → `google-services.json`, `build.gradle.kts`, `colors.xml`
- **Diğer modüllere verdikleri:** Yok

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/06](../06-authentication-authorization.md) | 3. Yetki tablosu, 4. Kaydın sahibine bağlı yetkiler, 7. Kabul kriterleri |
| [docs/05](../05-ui-ux-guidelines.md) | Uygulama simgesi, Ekran boyutları, 4. Ortak durumlar, ekranların "Boş" maddeleri |
| [docs/03](../03-technical-architecture.md) | 8. bölümdeki test kartları, 11. Ayarlar → Mobil, 12. Yerelde çalıştırma ve yayınlama, 13. Test |
| [docs/01](../01-project-overview.md) | Bütünü; README için |

## 4. Dosyalar

| Yol | Durum | İçerik |
|---|---|---|
| `backend/src/test/java/com/sahabul/release/AuthorizationTableTest.java` | yeni | Yetki tablosu, her rolün parola sıfırlaması |
| `backend/src/test/java/com/sahabul/release/OwnershipTest.java` | yeni | Başkasının kaydına yapılan istekler |
| `backend/src/test/java/com/sahabul/release/ScenarioTest.java` | yeni | Altı uçtan uca senaryo |
| `backend/src/test/java/com/sahabul/support/FakeMailService.java` | değişecek | Kod, e-postadaki "kodun" sözcüğünden sonra aranır |
| `mobile/test/all_screens_test.dart` | yeni | Bütün ekranlar, roller, durumlar ve boyutlar |
| `mobile/test/support/all_api.dart` | yeni | Uygulamanın bütün `GET` adreslerine cevap veren sahte backend |
| `mobile/tool/app_icon.dart`, `mobile/test/app_icon_test.dart` | yeni | Android 7 simgelerini çizen betik ve testi |
| `mobile/android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml`, `res/drawable/ic_launcher_foreground.xml` | yeni | Android 8 ve üstünün simgesi |
| `mobile/android/app/src/main/res/mipmap-*/ic_launcher.png` | değişecek | Flutter'ın simgesinin yerine beş boyutta yeni simge |
| `mobile/android/app/src/main/res/values/colors.xml` | değişecek | `launcher_background` rengi |
| `mobile/android/app/build.gradle.kts` | değişecek | İmza ayarı |
| `mobile/android/key.properties` | yeni, depoya girmez | İmza anahtarının yeri ve parolaları |
| `mobile/pubspec.yaml` | değişecek | `version: 1.0.0+1` |
| `README.md` | yeni | 5. bölümdeki içerik |

## 5. Teknik sözleşme

- **Paketler, ortam değişkenleri, migration, API:** Yok.

### Yetki tablosu testi

- docs/06'nın 3. bölümündeki tablonun her satırı teste elle yazılır: işlem, adresleri, izinli roller. `AccessRules`'tan üretilmez; üretilirse yanlış izin hiçbir testte görünmez.
- `AccessRules` bu listeyle aynıdır. Tabloda satırı olmayan adresler ayrıca yazılır: sağlık kontrolü, iller ve fotoğraflar herkese, `GET /api/account` giriş yapan herkese açıktır.
- Sonra her hücre HTTP ile denenir. Adreslerdeki kimliklerin yerine olmayan bir kimlik (999999999) konur, gövde gönderilmez:

  | Kişi | Beklenen |
  |---|---|
  | Girişsiz, izin yok | 401 |
  | Rol, izin yok | 403 ve `ACCESS_DENIED` |
  | İzin var | 401, `ACCESS_DENIED` ve 5xx dışında herhangi bir cevap |

- "Oturum kapalıyken" yazan hücreler denenmez. Bunun yerine dört rolün her biri, oturumu kapalıyken parolasını sıfırlar ve yeni parolayla girer; eski oturumu 401 alır.
- Davet kabulünün girişsiz adresleri oturuma bakmaz (30). Bu satırda oyuncunun izni ve diğer rollerin yasağı `POST /api/invitations/accept-as-player` ile denenir.

### Başkasının kaydı testi

- `AccessRules`'ta yolunda kimlik olan, girişsiz açık olmayan ve yalnız yöneticiye ait olmayan her adres denenir. Test, denediği adresleri bu listeyle karşılaştırır; yeni eklenen adres denenmediyse düşer. Üç adres kişiye bağlı değildir ve ayrı tutulur: `GET /api/ads/{id}`, `PUT` ve `DELETE /api/favorites/{pitchId}`.
- Kayıtlar gerçektir ve A işletmesine veya ilk oyuncuya aittir. İstekleri atanlar:

  | Kim | Beklenen |
  |---|---|
  | B işletmesinin sahibi ve çalışanı; saha, takvim, rezervasyon, yorum ve şikâyet. Başlamış maçın iptalinde de cevap budur | 403 |
  | B işletmesinin sahibi; davet ve çalışan kaydı | 404 |
  | Başka oyuncu; rezervasyon, ayırma, ödeme, ilan, istek. Başkasının rezervasyonuna ilan açma da denenir; kimliği adreste değil gövdededir | 404 |
  | İlana istek göndermiş oyuncu; ilanı kapatma, isteği kabul veya ret | 404 |
  | İlan sahibi; oyuncunun isteğini geri çekme, onun yerine vazgeçme | 404 |
  | İlan sahibi; kendi ilanına istek | 403 |
  | İçeriği yazan; kendi yorumunu, cevabını veya ilanını şikâyet. İşletme adına yazılmış cevapta çalışan da | 403 |
  | Başkası; bildirimi okundu yapma | 404 |

- Her istekten önce ve sonra bütün tabloların özeti alınır (oturum tablosu hariç); reddedilen istek hiçbir kaydı değiştirmez.

### Senaryolar

`ScenarioTest` yalnız API'yi kullanır; veritabanına elle kayıt eklenmez. Yönetici `TestUsers` ile oluşur. Kodlar `FakeMailService`'teki e-postadan okunur, maçın bitmesi `MutableClock` ile sağlanır.

| No | Akış | Gereksinimler |
|---|---|---|
| S1 | Sahip kaydolur, başvurur, reddedilir, düzeltir, onaylanır; sahayı fotoğraf, saat ve fiyatlarıyla ekler, yayına alır; girişsiz kişi sahayı adıyla bulur | FR-01, 02, 04, 11, 12, 15–17, 22, 58, 75 |
| S2 | Oyuncu favoriye ekler, saat ayırır, ilk kartı reddedilir, ikincisiyle öder; aynı saati başkası alamaz; maç bitince yorum yazar, sahip cevaplar; puan sahada, saat ve gelir raporda görünür | FR-24–28, 32–37, 45–47, 58–60 |
| S3 | Oyuncu iptal edip iadesini görür; boşalan saati başkası alır ve ilan açar; sahip gerekçeyle iptal eder, ilan kapanır, istek gönderene haber gider | FR-41–44, 48, 51, 55, 58 |
| S4 | İlan açılır, istek gelir, kabul edilir; telefonlar yalnız katılım sürerken görünür; oyuncu vazgeçer; başka oyuncu kabul edilip çıkarılır | FR-48–54, 72, 73 |
| S5 | Bir oyuncu ve hesabı olmayan bir kişi daveti kabul eder; takvimi yönetirler, fiyata dokunamazlar; çıkarılınca oturumları kapanır, ilki oyuncuya döner, ikincisi giremez | FR-13, 14, 18, 20, 30, 66, 67 |
| S6 | Yorum şikâyet edilir ve kaldırılır, puan değişir; oyuncu askıya alınır, ilanı kapanır; sahip askıya alınınca sahası gizlenir, çalışanı takvimi görür ve iptal eder ama rezervasyon giremez; ikisi de yeniden açılır, oyuncunun eski oturumu yine geçmez | FR-61–63, 70, 71 |

### Bütün ekranlar testi

`AllApi`, testlerin sahte backend'i `FakeApi`'yi genişletir. `GET` adreslerine gerçek cevaplarla aynı biçimde ve bilerek uzun adlarla, seçmeli bilgilerin en uzunlarıyla cevap verir. Beş kipi vardır: veri, boş, bekleyen, 500 ve bağlantı yok. Oturum ve sayı adresleri (`/api/account`, `…-count`) her kipte veri döndürür; tanımadığı adres testi düşürür. Kip, test sürerken değiştirilebilir; bekleyen istekler bırakılınca veriyle cevaplanır.

27 adresin her biri, açık olduğu her `Visitor` ile ve gerçek `screenBuilders` ile açılır:

| Deneme | Beklenen |
|---|---|
| Veri | Doğru adres açılır; `PlaceholderScreen` ve "Yeniden dene" yoktur |
| Bekleyen | `SkeletonBox` veya `SkeletonCard` görünür; cevap gelince kalkar |
| 500, sonra "Yeniden dene" | "Bir sorun oluştu"; düğmeyle veri gelir |
| Bağlantı yok, sonra "Yeniden dene" | "Bağlantı kurulamadı"; düğmeyle veri gelir |
| Boş | Ekranın docs/05'teki boş yazısı |
| Altı boyut | Dikey kayan her alan yarım ekranlık adımlarla sonuna götürülür, taşma yoktur. 600'den geniş ekranda yazılar ve simgeler ortadaki 600'ün dışına çıkmaz; yana kayan içerik bu kontrolün dışındadır |

Altı boyut:

| Ekran | Yazı boyutu | Tema |
|---|---|---|
| 320 × 568 | 1 | Açık |
| 320 × 568 | 2 | Karanlık |
| 360 × 740 | 1 | Karanlık |
| 412 × 915 | 2 | Açık |
| 600 × 960 | 1 | Açık |
| 1280 × 800 | 2 | Karanlık |

Bekleyen, 500 ve bağlantı yok denemeleri, açılırken veri istemeyen adreslerde yapılmaz: 1–5, 10, 15 ve `/my-pitches/new`. Boş denemesi yalnız docs/05'te boş yazısı olan ekranlarda yapılır.

### Uygulama simgesi

Görünümü docs/05'tedir. Android 8 ve üstünde iki katman kullanılır; tek renkli katman öndekiyle aynı çizimdir:

```xml
<!-- mipmap-anydpi-v26/ic_launcher.xml -->
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/launcher_background" />
    <foreground android:drawable="@drawable/ic_launcher_foreground" />
    <monochrome android:drawable="@drawable/ic_launcher_foreground" />
</adaptive-icon>
```

- `ic_launcher_foreground.xml` 108 × 108 `vector`'dür. Telefon ortadaki 72 × 72'yi gösterir; docs/05'teki ölçüler bu alana göredir, merkez 54, 54'tür. Dikey çizgi 0'dan 108'e uzanır.
- `app_icon.dart`, `image` paketiyle aynı çizimi 48, 72, 96, 144 ve 192 piksellik PNG olarak `mdpi`–`xxxhdpi` klasörlerine yazar. Kenarları yumuşak çizilir, köşelerin dışı saydamdır. Çizim değişirse iki dosya birlikte değişir.

### İmza

`build.gradle.kts`:

```kotlin
import java.util.Properties

val keyProperties = Properties().apply {
    rootProject.file("key.properties").takeIf { it.exists() }?.inputStream()?.use { load(it) }
}
```

`android` bloğunda `keyProperties` boş değilse `release` adlı imza ayarı `storeFile`, `storePassword`, `keyAlias` ve `keyPassword` değerleriyle kurulur. Yayın derlemesi onu, `key.properties` yoksa `debug` ayarını kullanır.

Anahtar bir kez üretilir. `keytool`, JDK'nın `bin` klasöründedir ve parolayı kendisi sorar:

```bash
keytool -genkeypair -keystore <depo dışında bir klasör>/sahabul.jks -storetype PKCS12 \
  -alias sahabul -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=SahaBul"
```

```properties
# mobile/android/key.properties
storeFile=<sahabul.jks dosyasının tam yolu, / ile>
storePassword=<parola>
keyAlias=sahabul
keyPassword=<aynı parola>
```

### README

Kısa ve Türkçedir; bölümleri sırayla:

1. Uygulamanın ne olduğu, canlı backend'e bağlandığı, mobil ve backend kodunun hangi depoda olduğu ve dört rolün ne yaptığı; docs/01'den özet
2. Kurulum: `…/releases/latest` bağlantısı, Android 7.0 ve üstü, telefonun "bilinmeyen uygulama" izni, bir süre kullanılmayan backend'in ilk açılışta geç cevap verdiği
3. Ödemenin test ortamı olduğu ve gerçek kart girilmeyeceği; docs/03'teki test kartlarına bağlantı
4. Dokümanların ne anlattığı, tek satırlık açıklamalarla
5. Projeyi baştan kurmak için [RUNBOOK](RUNBOOK.md) bağlantısı

Hesap e-postası, parola ve yayındaki backend'in adresi README'ye yazılmaz.

### Telefon senaryoları

Yayındaki backend'le, GitHub'dan indirilen APK ile, gerçek telefonda sırayla yapılır. Hesaplar: `ADMIN_EMAIL` ile yönetici, bir sahip, iki oyuncu, iki çalışan. Kişi ve işletme adları uydurmadır. E-posta kodları gerçekten gelir; tek posta kutusu `ad+oyuncu1@…` gibi adreslerle hepsi için kullanılabilir. Tek telefonla çıkıp girerek de yapılır.

| No | Kim, ne yapar | Beklenen |
|---|---|---|
| T1 | Sahip kaydolur ve başvurur. Yönetici gerekçeyle reddeder, sahip düzeltir, yönetici onaylar | Yöneticinin İşletmeler rozeti artıp azalır; sahibe iki bildirim gelir ve Takvim açılır |
| T2 | Sahip iki sahayı fotoğraf, saat ve fiyatlarıyla ekler, yayına alır, çıkış yapar | Girişsiz Saha arama işletmeyi adıyla bulur |
| T3 | 1. oyuncu girişsizken saat seçer, kaydolur, önce bakiyesi yetersiz, sonra başarılı test kartıyla öder. Aynı yolla üç saat daha alır: biri o günün en yakın saati, ikisi en az bir gün sonrası | Kayıttan sonra aynı sahaya dönülür; reddin nedeni yazar; sahibin telefonuna bildirim gelir, takvimde oyuncunun adı görünür |
| T4 | 1. oyuncu bir rezervasyonunu, sahip bir başkasını gerekçeyle iptal eder | İade ayrıntıda yazar, saatler yeniden boştur, oyuncuya bildirim gelir ve dokununca ayrıntı açılır |
| T5 | 1. oyuncu kalan rezervasyonuna iki kişilik ilan açar. 2. oyuncu istek gönderir, kabul edilir | İki taraf birbirinin telefonunu görür; ilan bir kişilik yerle listede kalır |
| T6 | Sahip iki çalışan davet eder, ikisi de kabul eder. Biri telefon rezervasyonu girer ve saat kapatır. Sahip diğerini çıkarır | Çalışanda Raporlar ve fiyat değiştirme yoktur; çıkarılanın telefonu ilk işlemde Giriş'e döner |
| T7 | En yakın saatteki maç bitince 1. oyuncu puan ve yorum yazar, sahip ve 2. oyuncu cevaplar. Sahip 2. oyuncunun cevabını şikâyet eder, yönetici kaldırır | Yöneticinin Şikâyetler rozeti artıp azalır; yorum ve sahibin cevabı kalır, diğer cevap kalkar |
| T8 | Sahip Raporlar'ı bugün için açar | Biten maç dolulukta ve uygulama gelirinde görünür |
| T9 | Yönetici 2. oyuncuyu askıya alır, sonra yeniden açar | Oyuncu "Oturumun kapandı" yazısıyla Giriş'e döner ve giremez; açılınca girer |
| T10 | Bir oyuncu parolasını sıfırlar; uygulamayı kapatıp açar; çıkış yapar | Yeni parolayla girilir, oturum kapanıp açılınca sürer, çıkıştan sonra Giriş açılır |
| T11 | Uçak kipinde ve en az 20 dakika istek almamış backend'le uygulama açılır | "Bağlantı kurulamadı" ve "Yeniden dene"; uyuyan backend'de oturum açıksa açılış görünümü, girişsiz Saha arama'da iskelet, sonra veri |

Bitince kayıtlar silinmez; sunumda kullanılır. Yayında sahalar, gelecek bir rezervasyon, açık ilan, puanlı yorum ve bir çalışan kalmış olur. Sunum günü maç ve ilan geçmişte kaldıysa T3 ve T5 yeniden yapılır.

## 6. Adımlar

1–5. ve 9. adımları yapay zekâ, 6–8. adımları proje sahibi yapar. Anahtar üretme, push, depoyu herkese açma ve Releases'a yükleme yapay zekâya bırakılmaz; yapay zekâ bu adımlarda kişiyi yönlendirir.

1. Backend testlerini yaz. Bir test kural hatası bulursa düzeltme ilgili prompt'un dosyalarında yapılır, o prompt'un testine de eklenir.
   - Kontrol: `backend/` içinde `./mvnw test` → bütün testler geçer
2. `AllApi`'yi ve `all_screens_test`'i yaz.
   - Kontrol: `mobile/` içinde `flutter test test/all_screens_test.dart` → geçer
3. Simgeyi yaz, `dart run tool/app_icon.dart` çalıştır.
   - Kontrol: `flutter test test/app_icon_test.dart` → geçer
4. İmza ayarını ve sürümü yaz.
   - Kontrol: `key.properties` yokken `mobile/android/` içinde `./gradlew :app:signingReport` → `release` için `Config: debug`; `flutter analyze` → sorun yok
5. `README.md`'yi yaz.
   - Kontrol: Bağlantıların hepsi açılır
6. İmza anahtarını üret, depo dışında ikinci bir yere de yedekle, `key.properties`'i yaz. `google-services.json` yerindeyken derle. APK, [04'teki](04-mobile-foundation.md) varsayılan adrese bağlanır; `mobile/lib/core/api_base_url.dart`'taki adresin yayındaki backend'inki olduğuna önce bak:

   ```bash
   flutter build apk --release
   ```

   - Kontrol: `app-release.apk` 9. bölümdeki APK maddelerinden geçer
7. Kodu `main`'e gönder. GitHub'da `v1.0.0` etiketiyle sürüm aç, dosyayı `sahabul-1.0.0.apk` adıyla ekle, depoyu herkese aç.
   - Kontrol: Oturumsuz bir tarayıcıda README'deki bağlantı APK'yı indirir
8. Telefon senaryolarını yap. Hata çıkarsa düzelt, `version`'da `+` sonrasını artır, 6. adımdan yinele.
   - Kontrol: T1–T11 beklenen sonucu verir
9. 9. bölümdeki izlenebilirlik kontrolünü çalıştır.
   - Kontrol: Eksik gereksinim çıkmaz

## 7. Uç durumlar

- **Bağlı olmayan çalışan, onaysız sahip:** Yetki tablosu testinde çalışan bir işletmeye bağlı, sahip onaylı olmalıdır. Yoksa service kendisi `ACCESS_DENIED` veya `BUSINESS_NOT_APPROVED` döndürür ve izinli hücre yasak görünür.
- **Oturumu bitiren istekler:** Çıkış ve parola değiştirme de tablodadır; her hücre yeni oturumla denenir.
- **Reddin nedeni:** Kapanmış ilan yabancıya zaten 404 verir; sahiplik kontrolü olmasa da cevap aynı kalır. Bu yüzden başkasının ilanını kapatma, kapanan ilanı da görebilen kişiyle, istek göndermiş oyuncuyla denenir.
- **Askı ve oturum:** Askıdaki hesap, oturumu kapanmamış olsa da 401 alır. Oturumun gerçekten kapandığı, hesap yeniden açılınca eski oturumun geçmemesinden anlaşılır.
- **Sıfırlama e-postası:** Arka planda gönderilir (06); test, kodu okumadan önce e-postanın gelmesini bekler.
- **Koddaki sayı:** E-postadaki kod "kodun" sözcüğünden sonra aranır; test verisindeki altı haneli başka sayılar karışmaz.
- **Rolün ilk ekranı:** Oturum açılınca hemen istek gönderir. `AllApi`'nin kipi oturumdan önce seçilir; yoksa bu ekranın durumları hiç denenmemiş olur.
- **Ödeme ve İlan aç:** Verisini `extra` ile alır (22, 28); testte `SlotHold` ve `BookingDetail` verilerek açılır.
- **Bekleyen istekte `pumpAndSettle`:** Yükleniyor işareti döndükçe bitmez; iki `pump` kullanılır.
- **Başarısız derleme:** Önceki `app-release.apk` klasörde kalır. Derlemeden önce silinir; yoksa eski dosya yeni sanılır.
- **Kaybolan imza anahtarı:** Yeni anahtarla imzalanan APK, telefondaki eski uygulamanın üstüne kurulmaz; uygulama silinip yeniden kurulur.
- **APK'daki Firebase ayarı:** `google-services.json`'daki değerler APK'nın içine girer. Bu beklenen durumdur; gizli olan, backend'deki `FIREBASE_CREDENTIALS_BASE64`'tür.
- **Depoyu herkese açma:** Bütün geçmiş de görünür. Geçmişte gizli değer bulunursa depo açılmaz; değer yenilenir ve proje sahibine sorulur.

## 8. Sınırlar

- Testi geçirmek için yetki tablosu, ekran yazısı veya kural değiştirilmez; doküman doğruysa kod düzeltilir.
- Yeni test paketi (`integration_test` gibi) ve öğelere test kimliği eklenmez.
- Uygulama simgesi için `flutter_launcher_icons` eklenmez; simge ve uygulama adı başka yerde değiştirilmez.
- APK mağazaya konmaz; işlemci türüne göre ayrı APK üretilmez. iOS için derleme yapılmaz.
- Yayındaki veritabanına elle veya betikle örnek veri yüklenmez.
- İmza anahtarı, parolaları ve deneme hesaplarının bilgileri depoya, dokümana veya yapay zekâ sohbetine yazılmaz.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `./mvnw test` ve `flutter test` → önceki prompt'larınkiler dahil bütün testler geçer; `flutter analyze` → sorun yok
- [ ] `AuthorizationTableTest` (FR-10): 5. bölümdeki liste `AccessRules` ile aynıdır ve her hücresi HTTP ile beklenen cevabı alır; her rol oturumu kapalıyken parolasını sıfırlayıp girer (FR-05)
- [ ] `OwnershipTest` (FR-10): 5. bölümdeki tablodaki her istek reddedilir ve hiçbir kayıt değişmez; denenmemiş kimlikli adres kalmaz
- [ ] `ScenarioTest`: S1–S6 geçer
- [ ] docs/06'nın 7. bölümündeki her madde bir testle karşılanır:

  | Madde | Test | Madde | Test |
  |---|---|---|---|
  | 1 | `AuthorizationTableTest` | 8 | `CalendarAccessTest`, `BookingDetailTest`, `ScenarioTest` |
  | 2, 3 | `OwnershipTest` | 9 | `PitchAccessTest`, `StaffInvitationTest` |
  | 4 | `EmployeeRemovalTest`, `SuspensionTest` | 10 | `UserListTest`, `SuspensionTest` |
  | 5 | `InvitationAcceptTest` | 11, 12 | `RegistrationTest`, `EmployeeRemovalTest` |
  | 6 | `InvitationBlockerTest` | 13 | `ParticipationTest`, `ScenarioTest` |
  | 7 | `EmployeeRemovalTest`, `ScenarioTest` | 14 | `ApplicationTest` |

- [ ] `all_screens_test` (FR-64, FR-65): 5. bölümdeki tablodaki denemelerin hepsi geçer; 24 ekranın 27 adresinin hiçbiri geçici ekran açmaz
- [ ] `app_icon_test`: beş PNG `app_icon.dart`'ın çizdiğiyle aynıdır, köşeleri saydamdır; çizimin zemini, çizgisi, dairesi ve noktası docs/05'teki ölçü ve renktedir; uyarlanan simgenin üç katmanı ve zemin rengi doğrudur
- [ ] İzlenebilirlik: depo kökünde aşağıdaki komut `<` ile başlayan satır yazmaz; her gereksinimin numarası en az bir testte geçer:

  ```bash
  diff <(grep -oE '^- \*\*FR-[0-9]+' docs/02-functional-requirements.md | grep -oE 'FR-[0-9]+' | sort -u) \
       <(grep -rhoE 'FR-[0-9]+' backend/src/test mobile/test | sort -u)
  ```

- [ ] APK; araçlar Android SDK'nın `build-tools` klasöründedir:
  - `apksigner verify --print-certs app-release.apk` → `CN=SahaBul`; `Android Debug` yazmaz
  - `aapt2 dump badging app-release.apk` → `com.sahabul`, `versionName='1.0.0'`, `minSdkVersion:'24'`, `POST_NOTIFICATIONS`, üç işlemci türü
  - `aapt2 dump resources app-release.apk` → `mipmap/ic_launcher` için `anydpi-v26`; `google_app_id` vardır
- [ ] `git check-ignore mobile/android/key.properties mobile/android/app/google-services.json backend/.env` üçünü de yazar; `git log --all --oneline -- <aynı üç dosya> '*.jks'` boştur
- [ ] Telefonda T1–T11 beklenen sonucu verir
- [ ] Görünüm, T2'den sonra (FR-65, FR-74):
  - 320 genişlikte (`adb shell wm density <ekranın piksel genişliği ÷ 2>`; sonra `adb shell wm density reset`) ve telefonun en büyük yazı boyutunda dört rolün ana ekranlarında taşma yoktur
  - Tablet emülatöründe dikey ve yatayda içerik ortadadır; karanlık temada bütün yazılar okunur
- [ ] Android 7.0 emülatöründe APK kurulur, açılır ve yeni simgeyle görünür; Android 13 ve üstünde temalı simge açıkken saha çizgisi görünür

## 10. Çıktılar

- Yetki tablosunu, başkasının kaydını ve altı iş akışını sınayan backend testleri
- 24 ekranı bütün rol, durum ve boyutlarda açan mobil test
- SahaBul simgeli, imzalı `sahabul-1.0.0.apk` ve GitHub'daki `v1.0.0` sürümü
- Depoyu ilk kez görene uygulamayı ve dokümanları tanıtan `README.md`
- Sunuma hazır, örnek kayıtları duran yayın
