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
| Mobil paketler | dio, go_router, flutter_secure_storage, firebase_messaging, image_picker, cached_network_image, url_launcher, intl, lucide_icons_flutter, flutter_svg |
| Backend | Java 21, Spring Boot 4.2 |
| Backend derleme | Maven; Spring Initializr'ın projeyle birlikte ürettiği Maven Wrapper (`mvnw`) |
| Backend modülleri | Web, Security, Validation, Data JPA, PostgreSQL Driver, Flyway, Lombok, Firebase Admin SDK |
| Veritabanı | PostgreSQL 18 |
| Yayın | Render (backend, Docker), Neon (veritabanı); ikisi de ücretsiz plan |

Tablodakiler ile Brevo ve FCM dışında dış servis kullanılmaz.

## 3. Klasörler

### Mobil

```text
mobile/lib/
  core/           tema, yönlendirme, hata türleri, ortak durum sınıfı
  models/         API veri sınıfları
  services/       API istemcisi, güvenli depo, bildirim
  repositories/   backend çağrıları
  providers/      ChangeNotifier durum sınıfları
  screens/        ekranlar, modüle göre alt klasörlü
  widgets/        ortak bileşenler
mobile/assets/icons/  dolu yıldız, kalp ve bayrak SVG'leri (docs/05, Simgeler)
```

### Backend

```text
backend/src/main/java/com/sahabul/
  entity/           JPA entity'leri ve enum'lar
  controller/
    interfaces/     IBookingController …
    impl/           BookingControllerImpl …
  service/
    interfaces/     IBookingService …
    impl/           BookingServiceImpl …
    event/          uygulama olayları (BookingConfirmedEvent …)
    listener/       olayları dinleyen bildirim sınıfları
  repository/       Spring Data JPA arayüzleri
  dto/              istek ve cevap sınıfları
  exception/        GlobalExceptionHandler, hata sınıfları, ErrorCode
  auth/             oturum filtresi, anahtar üretimi, giriş yapan kullanıcı bilgisi
  config/           Security, async ve app.* ayarları; ilk yöneticinin oluşturulması
  scheduler/        temizlik görevleri
backend/src/main/resources/
  application.properties
  db/migration/     Flyway dosyaları
```

Kod adları İngilizce, kullanıcıya görünen metinler Türkçedir.

## 4. Katman kuralları

### Mobil

- Çağrı sırası: ekran → provider → repository → API istemcisi. Ekran backend'i doğrudan çağırmaz.
- Veri gösteren her provider dört durumdan birindedir: yükleniyor, hata, boş, veri (FR-64).
- Listeler `ListView.builder` ile yazılır.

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
- Controller arayüzü adres (`@GetMapping` vb.) ve doğrulama (`@Valid` vb.) anotasyonlarını, `...Impl` sınıfı `@RestController` anotasyonunu taşır. Doğrulama anotasyonu `...Impl` içinde tekrarlanmaz.
- `@Service` ve `@Transactional` service'in `...Impl` sınıfındadır.
- Repository'ler Spring Data arayüzüdür; `impl/` klasörleri yoktur.
- Şemayı yalnız Flyway değiştirir, Hibernate yalnız doğrular. Uygulanmış migration düzenlenmez, yenisi eklenir.

## 5. API ve hata kuralları

- Adresler `/api` ile başlar, gövde JSON'dır. Fotoğraf yükleme `multipart/form-data` kullanır.
- Listeler sayfalıdır: varsayılan 20, en çok 50 kayıt.
- Zaman veritabanında `timestamptz`, API'de ISO 8601'dir; kurallar `Europe/Istanbul` ile hesaplanır. Geçerli saat backend'in saatidir.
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
| 413 | `MaxUploadSizeExceededException` | Dosya çok büyük |
| 422 | `BusinessRuleException` | İş kuralı engeli, ör. iptal süresi geçti |
| 500 | Diğer bütün hatalar | Beklenmeyen hata; ayrıntı loga yazılır, cevaba konmaz |

- Projenin hata sınıfları ortak `AppException` sınıfından türer. `AppException`, `ErrorCode` ve HTTP kodunu taşır.
- Spring Security filtrelerinde oluşan 401 ve 403 controller'a ulaşmaz. `AuthenticationEntryPoint` ve `AccessDeniedHandler`, hatayı `HandlerExceptionResolver` ile aynı `GlobalExceptionHandler`'a iletir.
- Cevap Problem Details (RFC 9457) biçimindedir. Uygulama göstereceği mesajı `code` alanına göre seçer:

```json
{
  "status": 409,
  "title": "Conflict",
  "detail": "Bu saat az önce doldu.",
  "code": "SLOT_ALREADY_TAKEN",
  "fieldErrors": []
}
```

### Mobil istekler

- Bir isteğin cevabı en çok 3 dakika beklenir (dio `receiveTimeout`). Süre uzundur, çünkü Render'ın ücretsiz planında uyuyan backend'in açılması yaklaşık bir dakika sürer.
- Bağlantı kurulamazsa bağlantı hatası, backend 500 veya üstü bir kod döndürürse ya da süre dolarsa sunucu hatası gösterilir.
- Anahtar gönderilen bir istek 401 alırsa uygulama anahtarı telefondan siler ve Giriş ekranını açar.
- Bu durumların görünümü ve yazıları [arayüz dokümanının](05-ui-ux-guidelines.md#4-ortak-durumlar) 4. bölümündedir.

## 6. Oturum

- Oturum; girişte, kayıt kodu doğrulanınca (FR-04) ve oturumu olmayan kişi çalışan davetini kabul edince (FR-67) açılır. Her oturumda rastgele 256 bitlik bir anahtar üretilir. Veritabanında yalnız SHA-256 özeti durur; telefonda güvenli depoda saklanır.
- Uygulama anahtarı `Authorization: Bearer` başlığıyla gönderir. `auth/` altındaki filtre her istekte oturumu, hesabın durumunu ve rolü veritabanından okur.
- Rol değişince hesabın oturum kayıtları silinir. Oturum kaydı silinince erişim hemen kesilir (FR-05, FR-06, FR-14, FR-61, FR-67). 30 gün kullanılmayan oturum geçersizdir.
- Parolalar BCrypt ile saklanır.
- İlk sistem yöneticisi, backend'in ilk açılışında ortam değişkenlerindeki e-posta ve parolayla, "admin" adıyla oluşturulur.

## 7. Takvim ve süreler

- Takvimi değiştiren her işlem (ayırma, telefon rezervasyonu, saat kapatma, çalışma saati değişikliği, yayından kaldırma) aynı transaction'da önce saha satırını kilitler, sonra çakışmayı kontrol eder.
- Son güvence olarak bir sahanın aynı saatinde tek etkin rezervasyona, bir oyuncunun da tek etkin ayırmasına izin veren koşullu benzersiz indeksler bulunur (FR-27, FR-28).
- Ödemesi bekleyen saati olan oyuncu başka saat seçince eski ayırma önce, ayrı bir transaction'da `EXPIRED` yapılır. Yeni saat alınamazsa bu işlem geri alınmaz (FR-28).
- Süreye bağlı kurallar zamanlanmış göreve dayanmaz, çünkü backend uykudayken görev çalışmaz. Süresi dolan ayırma, ilan ve istek, kayıttaki saate göre okunurken geçersiz sayılır. Süresi dolmuş ayırma, takvimi değiştiren her işlemden önce aynı transaction'da `EXPIRED` yapılır.
- `scheduler/` yalnız temizlik yapar: süresi geçmiş oturum ve kod kayıtlarını backend açıldıktan sonra bir kez ve ardından 24 saatte bir siler. Süresi dolan ayırmalar ve reddedilmiş ödeme denemeleri silinmez. Temizlik çalışmasa da kurallar doğru işler. Daha sık çalışan görev eklenmez; Neon'un aylık kotasını tüketir.
- Backend, ayırmada kalan saniyeyi döndürür; geri sayım telefonun saatine bağlı değildir.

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

- Uygulama fotoğrafı en çok 1280 piksele küçültüp JPEG olarak, her istekte bir tane gönderir.
- Backend yetkiyi, türü (JPEG) ve boyutu (en çok 1 MB) kontrol eder; 400 piksellik bir kopya üretir. İkisi de PostgreSQL'de ayrı bir tabloda durur.
- Listeler küçük kopyayı, saha sayfası büyüğünü kullanır.
- Fotoğraflar yalnız ekranda görünecekleri zaman indirilir. Bunu `ListView.builder` ve `cached_network_image` birlikte sağlar.
- Fotoğraf değişince adresi de değişir; bu sayede telefon dosyayı süresiz önbelleğe alır.

## 10. E-posta ve bildirim

### E-posta

E-posta, Brevo'nun HTTPS API'siyle ve tek bir service'ten gönderilir; Render'ın ücretsiz planı SMTP'ye izin vermez. Gönderilemezse kullanıcıya hata döner. Parola sıfırlamada ise hata yalnız loga yazılır ve FR-05'teki yazı gösterilir; yoksa e-postanın kayıtlı olduğu anlaşılırdı. Kod ekranında spam klasörü hatırlatılır.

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

- İkisi de `@TransactionalEventListener` kullanır; bu yüzden olay her zaman transaction içinde yayınlanır.
- Başlık ve açıklama olay anında backend'de oluşturulur; kayıt ve telefon bildirimi aynı metni taşır. Metinler [arayüz dokümanındaki](05-ui-ux-guidelines.md) Ekran 6'dadır.
- Cihazın FCM anahtarı oturum açılınca kaydedilir, çıkışta silinir.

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
- `FIREBASE_CREDENTIALS_BASE64`, Firebase hizmet hesabı JSON dosyasının tek satırlık Base64 hâlidir.
- Render'da `.env` kullanılmaz; aynı adlar Render panelinde ortam değişkeni olarak girilir.

### Mobil

API adresi derlemede `--dart-define=API_BASE_URL=...` ile verilir. `google-services.json` depoya girmez.

## 12. Yerelde çalıştırma ve yayınlama

- Yerelde PostgreSQL 18, Docker Compose ile; backend, `backend/` içinde `./mvnw spring-boot:run` ile çalışır.
- Render, `main` dalındaki `backend/Dockerfile` dosyasını derleyip yayınlar. Render ve Neon aynı bölgede (Frankfurt) kurulur.
- Ücretsiz sunucunun 512 MB belleği için JVM belleği sınırlanır.
- Backend 15 dakika istek almazsa uyur. Uygulama cevabı 90 saniyeye kadar bekler; bu sürede yükleniyor görünümü kalır.
- `/api/health` girişsiz açıktır ve veritabanına gitmez; böylece sağlık kontrolü Neon'un aylık kotasını tüketmez.

## 13. Test

- **Backend:** İş kuralları birim testiyle; API, yetki ve aynı saati aynı anda alma durumu Testcontainers üzerinde gerçek PostgreSQL ile sınanır. Testler Brevo'ya ve FCM'ye bağlanmaz.
- **Mobil:** Provider'lar birim, ana ekranlar widget testiyle sınanır.
- Her test, karşıladığı gereksinimin numarasını adında veya açıklamasında taşır.
