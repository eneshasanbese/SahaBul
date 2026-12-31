# SahaBul: Teknik Mimari

"FR-NN" [işlevsel gereksinimlere](02-functional-requirements.md) gönderir.

## 1. Genel yapı

```text
Flutter uygulaması ──HTTPS/JSON──▶ Spring Boot API ──▶ PostgreSQL
                                        ├──▶ Brevo (e-posta kodu)
                                        └──▶ Firebase FCM (telefon bildirimi)
```

Uygulama veritabanına ve Brevo'ya doğrudan bağlanmaz. Bütün iş kuralları ve yetki kontrolleri backend'dedir.

Backend MVC yapısındadır. HTML üretmez, JSON döndürür; görünüm katmanı Flutter ekranlarıdır.

## 2. Teknolojiler

| Parça | Seçim |
|---|---|
| Mobil | Flutter 3.47, Dart 3.13; hedef platform Android |
| Durum yönetimi | Provider + ChangeNotifier |
| Mobil paketler | dio, go_router, flutter_secure_storage, firebase_core, firebase_messaging, image_picker, image (JPEG'e çevirme), cached_network_image, url_launcher, intl, lucide_icons_flutter, flutter_svg; Flutter SDK'sından flutter_localizations |
| Backend | Java 21, Spring Boot 4.2 |
| Backend derleme | Maven; Spring Initializr'ın projeyle birlikte ürettiği Maven Wrapper (`mvnw`) |
| Backend modülleri | Web, Security, Validation, Data JPA, PostgreSQL Driver, Flyway, Lombok, Firebase Admin SDK, Thumbnailator (fotoğraf küçültme) |
| Veritabanı | PostgreSQL 18 |
| Yayın | Render (backend, Docker), Neon (veritabanı), GitHub Actions (testler ve yayın); hepsi ücretsiz plan |

Tablodakiler ile Brevo ve FCM dışında dış servis kullanılmaz.

## 3. Klasörler

### Mobil

```text
mobile/lib/
  core/           tema, yönlendirme, hata türleri, ortak durum sınıfı, API adresi
  models/         API veri sınıfları
  services/       API istemcisi, güvenli depo, bildirim
  repositories/   backend çağrıları
  providers/      ChangeNotifier durum sınıfları
  screens/        ekranlar, modüle göre alt klasörlü
  widgets/        ortak bileşenler
mobile/assets/icons/  dolu yıldız, kalp ve bayrak SVG'leri (docs/05, Simgeler)
mobile/tool/          Android 7'nin uygulama simgesi dosyalarını çizen betik
```

### Backend

```text
backend/src/main/java/com/sahabul/
  entity/           JPA entity'leri
  enums/            entity alanlarının enum'ları (UserRole, BookingStatus …)
  controller/
    interfaces/     IBookingController …
    impl/           BookingControllerImpl …
  service/
    interfaces/     IBookingService …
    impl/           BookingServiceImpl …
    event/          uygulama olayları (BookingConfirmedEvent …)
    listener/       olayları dinleyen bildirim sınıfları
    schedule/       bir günün açık saatlerinin ve fiyatlarının hesabı
  repository/       Spring Data JPA arayüzleri
  dto/              istek ve cevap sınıfları
  exception/        GlobalExceptionHandler, hata sınıfları, ErrorCode
  auth/             oturum filtresi, anahtar üretimi, giriş yapan kullanıcı bilgisi
  config/           Security, async ve app.* ayarları; ilk yöneticinin oluşturulması
  scheduler/        temizlik görevleri
  validation/       ortak doğrulama anotasyonları (e-posta, telefon, parola)
  util/             ortak küçük yardımcılar (Türkçe arama metni)
backend/src/main/resources/
  application.properties
  db/migration/     Flyway dosyaları
```

Kod adları İngilizce, kullanıcıya görünen metinler Türkçedir.

## 4. Katman kuralları

### Mobil

- Çağrı sırası: ekran → provider → repository → API istemcisi. Ekran backend'i doğrudan çağırmaz.
- Veri gösteren her provider dört durumdan birindedir: yükleniyor, hata, boş, veri (FR-64).
- Ekranlar go_router adresleriyle açılır. Adreslerin ve hangi role açık olduklarının listesi `core/` altında tek yerdedir; kişiye kapalı adres, rolünün ilk ekranını açar.
- Ekranın provider'ı ekranla birlikte oluşur ve kapanır. Uygulama boyunca yalnız oturum, tema ve menü rozeti durumları yaşar; değişmeyen il ve ilçe listesi de bir kez istenip bellekte tutulur.
- Listeler `ListView.builder` ile yazılır.
- Backend'den gelen zaman ekranda Türkiye saatiyle (UTC+3) yazılır; telefonun saat dilimi kullanılmaz.

### Backend

Çağrı sırası: controller → service → repository. Katman atlanmaz.

| Katman | Yapar | Yapmaz |
|---|---|---|
| Controller | İsteği alır, biçimini doğrular, service'i çağırır, DTO döndürür | İş kuralı içermez, repository çağırmaz, hata yakalamaz |
| Service | İş kuralını, yetkiyi ve transaction'ı yönetir; entity'yi DTO'ya çevirir | HTTP sınıflarını kullanmaz, entity döndürmez |
| Repository | Veritabanına erişir | İş kuralı içermez |

- Her controller ve service'in `interfaces/` altında bir arayüzü, `impl/` altında onu `implements` eden `...Impl` sınıfı vardır.
- Sınıflar birbirini arayüz üzerinden kullanır; `...Impl` türü başka sınıfta geçmez. Bağımlılıklar constructor ile alınır; constructor'ı Lombok'un `@RequiredArgsConstructor` anotasyonu üretir.
- Entity'lerde yalnız `@Getter`, `@Setter` ve `@NoArgsConstructor` kullanılır. `@Data` kullanılmaz; ürettiği `equals`, `hashCode` ve `toString` ilişkili kayıtları gereksiz yere yükleyebilir.
- Entity alanlarının enum'ları entity sınıfının içine veya `entity/` klasörüne yazılmaz; her biri `enums/` altında kendi dosyasındadır. `enum` Java'da ayrılmış sözcük olduğu için paket adı `enums`'tur.
- Controller arayüzü adres (`@GetMapping` vb.) ve doğrulama (`@Valid` vb.) anotasyonlarını, `...Impl` sınıfı `@RestController` anotasyonunu taşır. Doğrulama anotasyonu `...Impl` içinde tekrarlanmaz. `...Impl` metotlarının parametre adları arayüzdekiyle aynıdır; Spring, istek parametresinin adını `...Impl`'den okur.
- Giriş yapan kullanıcı, controller arayüzünde `@AuthenticationPrincipal CurrentUser` parametresiyle alınır ve service'e verilir. Girişsiz istekte `null`'dur.
- `@Service` ve `@Transactional` service'in `...Impl` sınıfındadır.
- Repository'ler Spring Data arayüzüdür; `impl/` klasörleri yoktur.
- Uygulama açılırken varsayılan dil `Locale.ROOT` yapılır; Türkçe yazı üreten kod dili açıkça verir. Böylece backend, dili Türkçe olan bilgisayarda da Render'daki gibi davranır.
- Şemayı yalnız Flyway değiştirir, Hibernate yalnız doğrular. Uygulanmış migration düzenlenmez, yenisi eklenir.

## 5. API ve hata kuralları

- Adresler `/api` ile başlar, gövde JSON'dır. Fotoğraf yükleme `multipart/form-data` kullanır.
- Ekranda [liste devamı](05-ui-ux-guidelines.md#4-ortak-durumlar) yüklenen listeler sayfalıdır, diğerleri (ör. iller) tek cevapta gelir. Sayfa varsayılan 20, en çok 50 kayıttır. İstekte `page` (0'dan başlar) ve `size`; cevapta `items`, `page`, `size`, `totalItems` ve `hasNext` bulunur.
- Zaman veritabanında `timestamptz`, API'de ISO 8601'dir; kurallar `Europe/Istanbul` ile hesaplanır. Geçerli saat backend'in saatidir; kod onu `Clock` bean'inden okur.
- Para `NUMERIC(10,2)` ve `BigDecimal` ile tutulur; birimi TL'dir.

### Hata yönetimi

Bütün hata cevaplarını `exception/GlobalExceptionHandler` (`@RestControllerAdvice`) üretir. Service, kural bozulunca aşağıdaki hatalardan birini `ErrorCode` ile fırlatır; controller'da `try/catch` yazılmaz.

| HTTP | Kaynağı | Anlamı |
|---|---|---|
| 400 | Doğrulama hataları, okunamayan istek | Geçersiz veri; alan hataları da döner |
| 401 | `UnauthorizedException`, `AuthenticationException` | Oturum yok veya kapanmış |
| 403 | `ForbiddenException`, `AccessDeniedException` | Yetki yok |
| 404 | `NotFoundException` | Kayıt yok |
| 409 | `ConflictException`, benzersiz indeks ihlali | Çakışma, ör. saat doldu |
| 405, 406, 415 | Spring'in kendi istek hataları | Yanlış metot veya içerik türü |
| 413 | `MaxUploadSizeExceededException` | Dosya çok büyük |
| 422 | `BusinessRuleException` | İş kuralı engeli, ör. iptal süresi geçti |
| 500 | Diğer bütün hatalar | Beklenmeyen hata; ayrıntı loga yazılır, cevaba konmaz |

- Projenin hata sınıfları ortak `AppException` sınıfından türer. `AppException`, `ErrorCode` ve HTTP kodunu taşır.
- Spring Security filtrelerinde oluşan 401 ve 403 controller'a ulaşmaz. `AuthenticationEntryPoint` ve `AccessDeniedHandler`, hatayı `HandlerExceptionResolver` ile aynı `GlobalExceptionHandler`'a iletir.
- Benzersiz indeks ihlali, indeksin adına bağlı `ErrorCode` ile döner; bağlı kod yoksa genel çakışma kodu kullanılır.
- `fieldErrors` satırı `field` ve `message` taşır; alan başına tek satır vardır. Doğrulama anotasyonlarında `message` yazılır; metni [arayüz dokümanındaki](05-ui-ux-guidelines.md) alan hatasıdır.
- Hata, gerekirse kendi verisini de taşır (ör. çakışan rezervasyonlar); cevaba ayrı alan olarak eklenir.
- Cevap Problem Details (RFC 9457) biçimindedir. Uygulama göstereceği mesajı `code` alanına göre seçer:

```json
{
  "status": 409,
  "title": "Conflict",
  "detail": "Bu saat az önce doldu. Başka bir saat seç.",
  "code": "SLOT_TAKEN",
  "fieldErrors": []
}
```

### Mobil istekler

- Bir isteğin cevabı en çok 3 dakika beklenir (dio `receiveTimeout`). Süre uzundur, çünkü Render'ın ücretsiz planında uyuyan backend'in açılması yaklaşık bir dakika sürer.
- Bağlantı 15 saniyede kurulamazsa veya yarıda koparsa bağlantı hatası gösterilir. Backend 500 veya üstü bir kod döndürürse, süre dolarsa ya da cevap JSON değilse sunucu hatası gösterilir.
- Anahtar gönderilen bir istek 401 alırsa uygulama anahtarı telefondan siler ve Giriş ekranını açar.
- Bu durumların görünümü ve yazıları [arayüz dokümanının](05-ui-ux-guidelines.md#4-ortak-durumlar) 4. bölümündedir.

## 6. Oturum

- Oturum; girişte, kayıt kodu doğrulanınca (FR-04) ve oturumu olmayan kişi çalışan davetini kabul edince (FR-67) açılır. Her oturumda rastgele 256 bitlik bir anahtar üretilir. Veritabanında yalnız SHA-256 özeti durur; telefonda güvenli depoda saklanır.
- Uygulama anahtarı `Authorization: Bearer` başlığıyla gönderir. `auth/` altındaki filtre her istekte oturumu, hesabın durumunu ve rolü veritabanından okur. Geçersiz anahtarla gelen istek, girişsiz açık adreste de 401 alır; böylece oturumun düştüğü her ekranda anlaşılır.
- Oturumun son kullanım zamanı en çok saatte bir yazılır.
- Rol değişince hesabın oturum kayıtları silinir. Oturum kaydı silinince erişim hemen kesilir (FR-05, FR-06, FR-14, FR-61, FR-67). 30 gün kullanılmayan oturum geçersizdir.
- Parolalar ve e-postayla gönderilen kodlar BCrypt ile saklanır.
- Kayıt kodu doğrulanırken uygulama kodla birlikte kayıttaki parolayı da gönderir; hesap yalnız ikisi de doğruysa açılır. Böylece kod beklenirken aynı e-postayla kaydolan başka birinin parolası hesapta kalmaz. Uygulama parolayı o zamana kadar yalnız bellekte tutar.
- Hesabım'dan parola değiştirmek açık oturumları kapatmaz; parola sıfırlamak kapatır (FR-05).
- İlk sistem yöneticisi, backend açılırken sistemde yönetici yoksa ortam değişkenlerindeki e-posta ve parolayla, "admin" adıyla oluşturulur. İki değişken de boşsa oluşturulmaz ve loga uyarı yazılır. Değerler FR-01 ve FR-03'e uymuyorsa veya e-posta başka bir hesaptaysa backend açılmaz.

## 7. Takvim ve süreler

- Takvimi değiştiren her işlem (ayırma, telefon rezervasyonu, saat kapatma, çalışma saati değişikliği, yayından kaldırma) aynı transaction'da önce saha satırını kilitler, sonra çakışmayı kontrol eder.
- Son güvence olarak bir sahanın aynı saatinde tek etkin rezervasyona, bir oyuncunun da tek etkin ayırmasına izin veren koşullu benzersiz indeksler bulunur (FR-27, FR-28).
- Saat ayırma, katılma isteği gönderme ve ilan açma, transaction'ın başında oyuncunun satırını paylaşımlı kilitler ve hâlâ aktif oyuncu olduğunu doğrular. Rolü veya askı durumunu değiştiren işlem aynı satırı tek başına kilitler. Böylece kişi çalışan olurken veya askıya alınırken yeni ayırma, istek ya da ilan doğmaz (FR-61, FR-67, FR-71).
- `users` satırını değiştiren her işlem (ad, telefon ve parola dahil) önce satırı tek başına kilitler ve kilitten önce entity olarak okumaz. Hibernate bütün alanları yazar; eski hâliyle okunan kullanıcı, o sırada verilen askıyı veya rolü geri alırdı.
- Ödemesi bekleyen saati olan oyuncu başka saat seçince eski ayırma önce, ayrı bir transaction'da `EXPIRED` yapılır. Yeni saat alınamazsa bu işlem geri alınmaz (FR-28).
- Süreye bağlı kurallar zamanlanmış göreve dayanmaz, çünkü backend uykudayken görev çalışmaz. Süresi dolan ayırma, ilan ve istek, kayıttaki saate göre okunurken geçersiz sayılır. Süresi dolmuş ayırma, takvimi değiştiren her işlemden önce aynı transaction'da `EXPIRED` yapılır.
- `scheduler/` yalnız temizlik yapar: süresi geçmiş oturum ve kod kayıtlarını backend açıldıktan sonra bir kez ve ardından 24 saatte bir siler. Süresi dolan ayırmalar ve reddedilmiş ödeme denemeleri silinmez. Temizlik çalışmasa da kurallar doğru işler. Daha sık çalışan görev eklenmez; Neon'un aylık kotasını tüketir.
- Backend, ayırmada kalan saniyeyi döndürür; geri sayım telefonun saatine bağlı değildir. Telefonun saati yanlış olabilir.

## 8. Ödeme

1. Uygulama her ödeme denemesi için bir UUID üretir; kart bilgisiyle birlikte gönderir.
2. Backend kartı, ayırmanın süresini ve sahibini, gerekiyorsa iptal edilemez onayını (FR-29) kontrol eder, tutarı kendisi hesaplar (FR-34).
3. Ödeme sonucu ve rezervasyonun durumu tek transaction'da yazılır.
4. Aynı UUID yeniden gelirse yeni ödeme alınmaz, ilk sonuç döner (FR-35). Bağlantı koparsa uygulama sonucu bu UUID ile sorar (FR-38).

| Test kartı | Sonuç |
|---|---|
| 4111 1111 1111 1111 | Başarılı |
| 4000 0000 0000 9995 | Bakiye yetersiz |
| 4000 0000 0000 0002 | Kart reddedildi |
| Diğer kartlar | Yalnız test kartı kabul edilir |

İptal ve iade tek transaction'da yazılır (FR-44). Kart numarası, son kullanma tarihi ve CVV hiçbir tabloya veya loga yazılmaz; ödeme isteğinin gövdesi loglanmaz (FR-39).

## 9. Fotoğraflar

- Uygulama fotoğrafı en çok 1280 piksele küçültüp JPEG olarak, her istekte bir tane gönderir. Telefonun fotoğraf seçicisi saydam resimleri (ör. ekran görüntüsü) PNG verir; uygulama bunları beyaz zeminle JPEG'e çevirir. Dosya yine 1 MB'ı aşarsa önce kalitesi, yetmezse ölçüsü düşürülür.
- Backend yetkiyi, türü (JPEG), dosya boyutunu (en çok 1 MB) ve ölçüyü (uzun kenar en çok 1280 piksel) kontrol eder; uzun kenarı 400 piksel olan bir kopya üretir. Küçük fotoğraf büyütülmez. İkisi de PostgreSQL'de ayrı bir tabloda durur.
- Backend fotoğrafı dik duracak yöne çevirip yeniden JPEG yapar; böylece dosyadaki çekim yeri ve telefon bilgisi saklanmaz.
- Listeler küçük kopyayı, saha sayfası büyüğünü kullanır.
- Fotoğraflar yalnız ekranda görünecekleri zaman indirilir. Bunu `ListView.builder` ve `cached_network_image` birlikte sağlar.
- Fotoğraf değişince adresi de değişir; bu sayede telefon dosyayı süresiz önbelleğe alır.

## 10. E-posta ve bildirim

### E-posta

E-posta, Brevo'nun HTTPS API'siyle ve tek bir service'ten gönderilir; Render'ın ücretsiz planı SMTP'ye izin vermez. Gönderilemezse kullanıcıya hata döner. Parola sıfırlamada ise hata yalnız loga yazılır ve FR-05'teki yazı gösterilir; yoksa e-postanın kayıtlı olduğu anlaşılırdı. Kod ekranında spam klasörü hatırlatılır.

- E-posta, veritabanı işlemi bittikten sonra gönderilir. Bağlantı için 5, cevap için 10 saniye beklenir.
- Gönderilemeyen kayıt kodu, yeni kod için 60 saniyelik beklemeyi (FR-04) başlatmaz.
- Parola sıfırlama kodu arka planda hazırlanıp gönderilir. Cevap bunu beklemez; yoksa cevabın süresi e-postanın kayıtlı olduğunu belli ederdi.
- Gönderen adı "SahaBul", adresi `MAIL_FROM`'dur; bu adres Brevo'da doğrulanmış olmalıdır.
- E-postalar düz metindir:

| E-posta | Konu | Metin |
|---|---|---|
| Kayıt kodu | SahaBul doğrulama kodun | Merhaba,<br><br>SahaBul kaydını tamamlamak için kodun: **<kod>**<br><br>Kod 10 dakika geçerlidir. Bu kaydı sen yapmadıysan bu e-postayı dikkate alma. |
| Parola sıfırlama kodu | SahaBul parola sıfırlama kodun | Merhaba,<br><br>Parolanı sıfırlamak için kodun: **<kod>**<br><br>Kod 10 dakika geçerlidir. Bunu sen istemediysen bu e-postayı dikkate alma; parolan değişmez. |
| Çalışan daveti | SahaBul çalışan davetin | Merhaba <ad>,<br><br><işletme> seni SahaBul'da çalışan olarak davet etti. Davet kodun: **<kod>**<br><br>Kod <3 Ocak 2027, 14:31> tarihine kadar geçerlidir. Oyuncu hesabın varsa giriş yap ve Hesabım'da "Çalışan davetini kabul et"e dokun. Yoksa giriş ekranında "Davet kodum var"a dokun.<br><br>Bu daveti beklemiyorsan bu e-postayı dikkate alma. |

### Bildirim

Bildirimler observer kalıbıyla, Spring uygulama olaylarıyla yazılır:

```text
BookingServiceImpl ──olay yayınlar──▶ ApplicationEventPublisher
                                        ├──▶ NotificationRecordListener  (kayıt)
                                        └──▶ PushNotificationListener    (FCM)
```

- Bildirim doğuran service yalnız olay yayınlar; bildirim kaydını veya FCM'yi bilmez. FR-58'deki her durumun `service/event/` altında bir olayı vardır.
- `service/listener/` altındaki iki dinleyici aynı olayları dinler:

| Dinleyici | Ne zaman çalışır | Hata olursa |
|---|---|---|
| `NotificationRecordListener` | Commit'ten hemen önce, aynı transaction'da (`BEFORE_COMMIT`) | İşlem geri alınır; kayıtsız bildirim oluşmaz |
| `PushNotificationListener` | Commit'ten sonra, ayrı iş parçacığında (`AFTER_COMMIT`, `@Async`) | Loga yazılır; işlem ve kayıt korunur (FR-56) |

- İkisi de `@TransactionalEventListener` kullanır; bu yüzden olay her zaman transaction içinde yayınlanır. Dışında yayınlanan olay hata verir; yoksa bildirim sessizce kaybolurdu.
- Başlık ve açıklama olay anında backend'de oluşturulur; kayıt ve telefon bildirimi aynı metni taşır. Metinler [arayüz dokümanındaki](05-ui-ux-guidelines.md) Ekran 6'dadır.
- Telefon bildirimi, kişinin geçerli oturumu olan bütün telefonlarına gider.
- **FCM anahtarı** telefonun Firebase kurulum kimliğidir (Firebase Installation ID, FID). Firebase'in eski kayıt anahtarı (registration token) kullanımdan kalktığı için kullanılmaz.
- Anahtar, kişi bildirime izin verdiyse oturum açılınca ve uygulamanın her açılışında oturuma yazılır; çıkışta oturumla birlikte silinir. FCM'nin artık geçersiz dediği anahtar da silinir.

## 11. Ayarlar

### application.properties

`backend/src/main/resources/application.properties` depoya girer. Gizli değer içermez, onları yalnız adıyla çağırır:

```properties
spring.application.name=sahabul
spring.config.import=optional:file:.env[.properties]
server.port=${PORT:8080}

spring.datasource.url=${DATABASE_URL}
spring.datasource.username=${DATABASE_USERNAME}
spring.datasource.password=${DATABASE_PASSWORD}
spring.datasource.hikari.maximum-pool-size=5
spring.datasource.hikari.minimum-idle=0
spring.jpa.hibernate.ddl-auto=validate
spring.jpa.open-in-view=false

spring.servlet.multipart.max-file-size=1MB
spring.servlet.multipart.max-request-size=2MB

app.mail.api-key=${BREVO_API_KEY}
app.mail.from=${MAIL_FROM}
app.firebase.credentials=${FIREBASE_CREDENTIALS_BASE64}
app.admin.email=${ADMIN_EMAIL}
app.admin.password=${ADMIN_PASSWORD}
app.session.idle-days=30
app.booking.hold-minutes=5
```

`app.*` değerleri `config/` altındaki `@ConfigurationProperties` sınıflarıyla okunur.

### .env

`backend/.env` gerçek değerleri tutar, `.gitignore` içindedir ve depoya girmez:

```properties
DATABASE_URL=
DATABASE_USERNAME=
DATABASE_PASSWORD=
BREVO_API_KEY=
MAIL_FROM=
FIREBASE_CREDENTIALS_BASE64=
ADMIN_EMAIL=
ADMIN_PASSWORD=
```

- Aynı adları boş değerlerle içeren `backend/.env.example` depoya girer.
- Değerler tırnaksız yazılır. Dosya bulunsun diye backend, `backend/` klasöründen çalıştırılır.
- `DATABASE_URL` JDBC biçimindedir: `jdbc:postgresql://<sunucu>/<veritabanı>`. Neon için sonuna `?sslmode=require` eklenir ve havuzsuz (direct) adres kullanılır.
- `FIREBASE_CREDENTIALS_BASE64`, Firebase hizmet hesabı JSON dosyasının tek satırlık Base64 hâlidir. Boşsa backend çalışır, telefon bildirimi göndermez; bozuksa açılmaz.
- Render'da `.env` kullanılmaz; aynı adlar Render panelinde ortam değişkeni olarak girilir.

### Mobil

Android uygulama kimliği `com.sahabul`'dur. API adresinin varsayılanı yayındaki backend'dir ve `mobile/lib/core/api_base_url.dart`'ta yazar; uygulama bu yüzden ek ayar olmadan derlenir ve açılır. Başka bir backend için adres, derlemede `--dart-define=API_BASE_URL=...` ile verilir. Tema seçimi (FR-74) de güvenli depoda tutulur ve çıkışta silinmez. Android'in uygulama verisini yedeklemesi kapalıdır; yedekten dönen güvenli depo kayıtları çözülemez. `google-services.json` depoya girmez, `mobile/android/app/` altına konur; yoksa uygulama yine derlenir ve çalışır, yalnız telefon bildirimi almaz.

Yayın derlemesi projenin kendi imza anahtarıyla imzalanır. Anahtar dosyası depo klasörünün dışında durur; yeri, takma adı ve parolaları depoya girmeyen `mobile/android/key.properties` dosyasındadır. Bu dosya yoksa derleme, Android'in hata ayıklama anahtarıyla imzalanır; öyle bir APK yayınlanmaz.

## 12. Yerelde çalıştırma ve yayınlama

- Yerelde PostgreSQL 18, `backend/compose.yaml` ile Docker Compose'da ve 5433 portunda; backend, `backend/` içinde `./mvnw spring-boot:run` ile çalışır.
- `main` dalına gönderilen backend değişikliği GitHub Actions'ta sırayla birim ve integration testlerinden geçer; hepsi geçerse pipeline Render'da yayını başlatır. Bir aşama düşerse yayın yapılmaz. Render'ın kendi otomatik yayını kapalıdır.
- Render, `backend/Dockerfile` dosyasını derleyip yayınlar. Render ve Neon aynı bölgede (Frankfurt) kurulur.
- Render'ın ücretsiz sunucusu 0,1 işlemci ve 512 MB bellek verir. JVM belleği sınırlanır; açılışı kısaltmak için sınıf arşivi (CDS) Docker imajı derlenirken üretilir.
- Backend 15 dakika istek almazsa uyur. Uyanırken uygulamada yükleniyor görünümü kalır; bekleme süresi [5. bölümdedir](#mobil-istekler).
- `/api/health` girişsiz açıktır ve veritabanına gitmez; böylece sağlık kontrolü Neon'un aylık kotasını tüketmez.
- Uygulama tek APK olarak GitHub Releases'ta yayınlanır; mağazaya konmaz. Dosya bütün işlemci türlerini içerir, adı `sahabul-<sürüm>.apk`, etiketi `v<sürüm>` biçimindedir. İlk sürüm 1.0.0'dır.
- Sürüm `pubspec.yaml`'dadır. Her yeni APK'da `+` işaretinden sonraki sayı artar ve aynı imza anahtarı kullanılır; yoksa telefon yeni APK'yı eskisinin üstüne kurmaz.
- Depo kökündeki `README.md` uygulamayı tanıtır; APK'nın ve dokümanların bağlantılarını verir.

## 13. Test

- **Backend:** İş kuralları birim testiyle; API, yetki ve aynı saati aynı anda alma durumu Testcontainers üzerinde gerçek PostgreSQL ile sınanır. Testler Brevo'ya ve FCM'ye bağlanmaz ve `.env` dosyasındaki gizli değerleri kullanmaz.
- Spring veya veritabanı açan test sınıfı `@Tag("integration")` taşır; pipeline birim ve integration testlerini bu etiketle ayırır.
- **Yetki ve senaryo:** Yetki tablosunun her hücresi HTTP ile denenir. Uçtan uca senaryolar yalnız API üzerinden, gerçek PostgreSQL ile koşar.
- **Mobil:** Provider'lar birim, ekranlar widget testiyle sınanır. 24 ekranın hepsi, açık olduğu her rolde, FR-64'ün dört durumunda ve FR-65'in ekran boyutlarında ayrıca denenir.
- Her test, karşıladığı gereksinimin numarasını adında veya açıklamasında taşır. Birden çoksa her numara ayrı ve tam yazılır: "FR-41, FR-44".
