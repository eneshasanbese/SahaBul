# [00] Proje Kurulumu

## 1. Amaç ve kapsam

- **Hedef:** Backend yerelde PostgreSQL'e bağlanarak açılır ve `/api/health` adresine cevap verir. Mobil uygulama bütün paketleriyle derlenir ve telefonda "SahaBul" yazan boş bir ekran açar.
- **Karşılanan gereksinimler:** Yok. Sonraki bütün prompt'ların zeminini kurar.
- **Kapsam dışı:**
  - Tablolar, entity'ler ve Flyway dosyaları → 01
  - Hata cevapları, oturum filtresi ve rol kontrolü → 02
  - `Dockerfile`, Render ve Neon → 03
  - Tema, simge dosyaları, yönlendirme ve API istemcisi → 04
  - Firebase projesi → 08, `google-services.json` → 38

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** Yok. Bilgisayarda [Gerekenler](RUNBOOK.md#gerekenler) listesindeki araçlar kurulu olmalı; backend kısmı için Docker da çalışır durumda olmalı.
- **Diğer modüllerden kullandıkları:** Yok.
- **Diğer modüllere verdikleri:**
  - 01 → çalışan yerel veritabanı, boş `db/migration/` klasörü, `TestcontainersConfiguration`
  - 02 → genişleteceği `SecurityConfig`
  - 03 → sağlık kontrolü için `/api/health`
  - 04 ve sonrası → paketleri eklenmiş mobil proje

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/03](../03-technical-architecture.md) | 2. Teknolojiler, 3. Klasörler, 4. Katman kuralları, 11. Ayarlar, 12. Yerelde çalıştırma ve yayınlama, 13. Test |
| [docs/06](../06-authentication-authorization.md) | 6. Backend'de uygulama |

## 4. Dosyalar

| Yol | Durum | İçerik |
|---|---|---|
| `.gitignore` | yoksa yeni | En az iki satır: `/backend/.env`, `google-services.json` |
| `backend/pom.xml`, `mvnw`, `mvnw.cmd`, `.mvn/`, `.gitignore`, `.gitattributes` | yeni | Spring Initializr'ın ürettiği dosyalar; `pom.xml`'e Firebase Admin SDK eklenir |
| `backend/compose.yaml` | yeni | Yerel PostgreSQL |
| `backend/.env.example` | yeni | [docs/03, 11. bölümdeki](../03-technical-architecture.md#env) `.env` içeriği, değerler boş |
| `backend/.env` | yeni, depoya girmez | Aynı adlar, yerel değerlerle |
| `backend/src/main/resources/application.properties` | yeni | [docs/03, 11. bölümdeki](../03-technical-architecture.md#applicationproperties) içerik, birebir |
| `backend/src/main/resources/db/migration/.gitkeep` | yeni | Boş klasör |
| `backend/src/main/java/com/sahabul/SahabulApplication.java` | yeni | Başlangıç sınıfı |
| `backend/src/main/java/com/sahabul/config/SecurityConfig.java` | yeni | Girişsiz açık adres ve 401 kuralı |
| `backend/src/main/java/com/sahabul/controller/interfaces/IHealthController.java` | yeni | `/api/health` adresi |
| `backend/src/main/java/com/sahabul/controller/impl/HealthControllerImpl.java` | yeni | Cevabı döndüren sınıf |
| `backend/src/main/java/com/sahabul/dto/HealthResponse.java` | yeni | Tek alanlı `record`: `status` |
| `backend/src/test/java/com/sahabul/TestcontainersConfiguration.java` | yeni | Testlerin PostgreSQL'i |
| `backend/src/test/java/com/sahabul/SahabulApplicationTests.java` | yeni | Uygulamanın açıldığını sınayan test |
| `backend/src/test/java/com/sahabul/controller/HealthControllerTest.java` | yeni | `/api/health` ve 401 testleri |
| `backend/src/test/java/com/sahabul/controller/impl/HealthControllerImplTest.java` | yeni | Cevabın birim testi; Spring ve veritabanı açmaz |
| `mobile/` | yeni | `flutter create` ile üretilen Android projesi |
| `mobile/pubspec.yaml` | değişecek | Paketler ve `assets/icons/` |
| `mobile/lib/main.dart` | değişecek | "SahaBul" yazan boş ekran |
| `mobile/android/app/src/main/AndroidManifest.xml` | değişecek | Uygulama adı ve internet izni |
| `mobile/test/app_test.dart` | yeni | Açılış testi |

Klasörler docs/03'ün 3. bölümündeki ağaçlardır. İçinde dosya olmayan her klasöre `.gitkeep` konur.

## 5. Teknik sözleşme

### Backend

- **Spring Initializr** (`https://start.spring.io`) seçimleri:

  | Alan | Değer |
  |---|---|
  | Project, Language | Maven, Java |
  | Spring Boot | 4.2.1 |
  | Group, Artifact, Name | `com.sahabul`, `backend`, `sahabul` |
  | Package name | `com.sahabul` |
  | Packaging, Java, Configuration | Jar, 21, Properties |
  | Dependencies | Spring Web, Spring Security, Validation, Spring Data JPA, PostgreSQL Driver, Flyway Migration, Lombok, Testcontainers |

- **Elle eklenen paket:** `com.google.firebase:firebase-admin:9.12.0`. İçindeki `com.google.cloud:google-cloud-storage` `<exclusion>` ile çıkarılır: proje onu kullanmaz ve getirdiği XML paketi, API'nin JSON yanında XML de kabul etmesine yol açar. Diğer paketlerin sürümünü Spring Boot belirler; `pom.xml`'e yazılmaz.
- **Yerel veritabanı** (`backend/compose.yaml`):

  | Ayar | Değer |
  |---|---|
  | Proje adı, servis | `sahabul`, `db` |
  | İmaj | `postgres:18.7` |
  | Veritabanı | `sahabul` |
  | Kullanıcı ve parola | `.env` dosyasındaki `DATABASE_USERNAME` ve `DATABASE_PASSWORD`; dosyaya değer yazılmaz |
  | Port | Bilgisayarda 5433, kapsayıcıda 5432 |
  | Kalıcı alan | `sahabul-db` adlı birim, `/var/lib/postgresql` yolunda |
  | Sağlık kontrolü | `pg_isready`, 2 saniyede bir |

- **Güvenlik:** Yalnız `GET /api/health` girişsiz açıktır. Diğer bütün istekler gövdesiz 401 alır. Backend çerez ve sunucu oturumu kullanmaz; CSRF koruması, form girişi, HTTP Basic ve Spring'in hazır çıkış adresi kapalıdır.

### Mobil

- **Proje:** `flutter create --org com --project-name sahabul --platforms android --empty mobile`. Android uygulama kimliği `com.sahabul` olur ve sonradan değiştirilmez.
- **Paketler:** Sürümler sabittir, başlarına `^` konmaz.

  | Paket | Sürüm | Paket | Sürüm |
  |---|---|---|---|
  | `provider` | 6.1.6 | `image_picker` | 1.2.4 |
  | `dio` | 5.11.1 | `cached_network_image` | 4.1.2 |
  | `go_router` | 18.2.1 | `url_launcher` | 6.3.3 |
  | `flutter_secure_storage` | 11.2.0 | `intl` | 0.20.3 |
  | `firebase_core` | 5.3.0 | `lucide_icons_flutter` | 4.0.5 |
  | `firebase_messaging` | 17.2.0 | `flutter_svg` | 2.6.0 |
  | `image` | 4.13.1 | | |

  `flutter_localizations` Flutter SDK'sından alınır (`sdk: flutter`).
- **Dil:** Uygulamanın tek dili `tr_TR`'dir; Flutter'ın kendi yazıları da ("Kopyala", "Yapıştır") Türkçe çıkar.
- **Kod biçimi:** Kod satırı en çok 100 karakterdir (`analysis_options.yaml`, `formatter: page_width: 100`).

### Ortam değişkenleri

Adların tamamı docs/03'ün 11. bölümündedir. Bu prompt'ta yalnız üçü doldurulur, diğerleri boş kalır:

| Ad | Yerel değer |
|---|---|
| `DATABASE_URL` | `jdbc:postgresql://localhost:5433/sahabul` |
| `DATABASE_USERNAME` | `sahabul` |
| `DATABASE_PASSWORD` | Yalnız harf ve rakamdan oluşan, bu bilgisayar için üretilmiş rastgele bir parola |

### Migration

Yok.

### API

| Metot ve adres | Roller | Başarılı cevap | Hata kodları |
|---|---|---|---|
| `GET /api/health` | Girişsiz | 200 | — |

İstek gövdesi yoktur. Cevap:

```json
{ "status": "UP" }
```

## 6. Adımlar

Komutlar Linux, macOS ve Git Bash içindir. Windows PowerShell'de `./mvnw` yerine `.\mvnw.cmd`, `curl` yerine `curl.exe` yazılır.

1. Spring Initializr projesini 5. bölümdeki seçimlerle üretip `backend/` klasörüne çıkar. `HELP.md` ve `TestSahabulApplication.java` dosyalarını sil, `firebase-admin` paketini ekle.
   - Kontrol: `backend/` içinde `./mvnw -DskipTests package` → `BUILD SUCCESS`
2. Backend klasörlerini, `application.properties`, `.env.example` ve `.env` dosyalarını oluştur. Kökteki `.gitignore`'da iki satırın bulunduğunu doğrula.
   - Kontrol: Depo kökünde `git check-ignore backend/.env` → `backend/.env` yazar
3. `compose.yaml` dosyasını yaz ve veritabanını başlat.
   - Kontrol: `backend/` içinde `docker compose up -d --wait` → `db` servisi `healthy` olur
4. Başlangıç sınıfında `UserDetailsServiceAutoConfiguration`'ı devre dışı bırak. `SecurityConfig` ile `/api/health` sınıflarını yaz.
   - Kontrol: `backend/` içinde `./mvnw spring-boot:run`, başka bir terminalde `curl -i http://localhost:8080/api/health` → 200 ve `{"status":"UP"}`
5. `TestcontainersConfiguration`'da imajı `postgres:18.7` yap ve sınıfı `public` yap. `HealthControllerTest`'i yaz: `/api/health` oturumsuz 200 ve `UP` döner; `/api/unknown` oturumsuz 401 döner. Bu sınıf ve `SahabulApplicationTests` `@Tag("integration")` taşır; böylece veritabanı isteyen testler ayrı koşulabilir. `HealthControllerImplTest`'i yaz: cevap `UP`'tır.
   - Kontrol: `backend/` içinde `./mvnw test` → 4 test geçer; `./mvnw test -DexcludedGroups=integration` → 1 test geçer
6. Depo kökünde mobil projeyi üret ve paketleri `flutter pub add <paket>:<sürüm>` ile ekle.
   - Kontrol: `mobile/` içinde `flutter pub get` → hatasız biter; `pubspec.yaml`'daki paket sürümlerinde `^` yok
7. Mobil klasörleri oluştur, `assets/icons/` klasörünü `pubspec.yaml`'a ekle, projenin açıklamasını "SahaBul mobil uygulaması" yap.
   - Kontrol: `mobile/` içinde `flutter pub get` → hatasız biter
8. `AndroidManifest.xml`'de uygulama adını "SahaBul" yap ve `android.permission.INTERNET` iznini ekle. `main.dart`'ı ortada "SahaBul" yazan tek ekrana indir, dil ayarını yap. `app_test.dart`'ı yaz: "SahaBul" yazısı görünür ve Flutter'ın kopyalama düğmesinin yazısı "Kopyala"dır.
   - Kontrol: `mobile/` içinde `flutter analyze` → sorun yok; `flutter test` → 1 test geçer
9. Uygulamayı derle.
   - Kontrol: `mobile/` içinde `flutter build apk --debug` → `app-debug.apk` oluşur. İlk derleme eksik Android SDK parçalarını indirdiği için birkaç dakika sürer.

## 7. Uç durumlar

- **5432 portu dolu:** Bilgisayarda başka bir PostgreSQL çalışıyor olabilir. Projenin veritabanı bu yüzden 5433'tedir; diğerine dokunulmaz.
- **PostgreSQL 18'in veri yolu:** Kalıcı alan `/var/lib/postgresql/data` yoluna değil `/var/lib/postgresql` yoluna bağlanır.
- **Parolanın değişmesi:** PostgreSQL parolayı yalnız ilk açılışta, birim boşken oluşturur. `.env`'deki parola sonradan değişirse bağlantı reddedilir; eski parolaya dönülür.
- **"No migrations found" uyarısı:** `db/migration/` boş olduğu için beklenir; 01'den sonra çıkmaz.
- **Testler `.env` istemez:** Bağlantı bilgisini Testcontainers verir. Docker kapalıysa testler başarısız olur.
- **Veritabanı kapanırsa:** Çalışan backend `/api/health` adresine yine 200 döner, çünkü bu adres veritabanına gitmez.
- **Yeri değişen sınıflar:** Spring Boot 4 ve Testcontainers 2'de şu paket adları kullanılır. İlk ikisinin eski adı derlenmez; üçüncünün eski adı (`org.testcontainers.containers`) hâlâ durur ama kullanılmaz:
  - `org.springframework.boot.security.autoconfigure.UserDetailsServiceAutoConfiguration`
  - `org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc`
  - `org.testcontainers.postgresql.PostgreSQLContainer`
- **`mvnw` çalıştırma izni:** Windows izni depoya kaydetmez. Dosya depoya `git add --chmod=+x backend/mvnw` ile eklenir; yoksa Linux'ta çalışmaz.

## 8. Sınırlar

- Listede olmayan paket eklenmez, sürümler yükseltilmez.
- Entity, tablo, örnek veri ve `/api/health` dışında adres yazılmaz.
- iOS, web ve masaüstü klasörleri üretilmez.
- `app.*` ayarları için sınıf yazılmaz; her ayarın sınıfını onu kullanan prompt yazar.
- `.env` içindeki değerler başka dosyaya, loga veya sohbete yazılmaz.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `backend/` içinde `./mvnw test` → 4 test geçer
- [ ] Backend çalışırken `curl -i http://localhost:8080/api/health` → 200, `{"status":"UP"}`, `Set-Cookie` başlığı yok
- [ ] Oturumsuz `curl -i http://localhost:8080/api/unknown` → 401
- [ ] Oturumsuz `curl -i -X POST http://localhost:8080/api/health` → 401
- [ ] Backend çalışırken `docker compose stop db`, ardından `curl -i http://localhost:8080/api/health` → yine 200; sonra `docker compose start db` ile veritabanı açılır
- [ ] Backend'in açılış logunda "Using generated security password" yazısı yok
- [ ] `git status` çıktısında `backend/.env` görünmez; `backend/.env.example` içinde değer yoktur
- [ ] `mobile/` içinde `flutter analyze` ve `flutter test` → sorun yok, 1 test geçer
- [ ] `mobile/` içinde `flutter build apk --debug` → APK oluşur
- [ ] Emülatörde veya telefonda `flutter run` → uygulama kapanmadan açılır, ekranda "SahaBul" yazar, uygulama listesinde adı "SahaBul"dur

## 10. Çıktılar

- Yerelde çalışan backend ve PostgreSQL
- Girişsiz açık `/api/health`; oturum isteyen diğer bütün adresler
- Paketleri eklenmiş, derlenen Android uygulaması
- docs/03'teki klasör düzeni
