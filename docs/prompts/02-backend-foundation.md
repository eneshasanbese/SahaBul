# [02] Backend Altyapısı

## 1. Amaç ve kapsam

- **Hedef:** Backend her istekte oturumu ve rolü veritabanından okur, izin listesinde olmayan isteği reddeder ve bütün hataları aynı JSON biçiminde döndürür. Sayfalama, Türkiye saati ve test yardımcıları sonraki modüller için hazırdır.
- **Karşılanan gereksinimler:** FR-10
- **Kapsam dışı:**
  - Oturumun açılması ve kapanması, parola, ilk yönetici, süresi geçmiş oturumların silinmesi → 06
  - Olaylar ve `@Async` → 08
  - Kişinin bağlı olduğu işletmenin bulunması, işletme onayı ve askı kontrolü → 09 ve sonrası
  - Fotoğraf yükleme → 10

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `docs/prompts/01-database-schema.md`
- **Diğer modüllerden kullandıkları:**
  - 00 → `SecurityConfig`, `/api/health`, `TestcontainersConfiguration`
  - 01 → `User`, `Session`, `UserRole`, `UserStatus`, `UserRepository`, `SessionRepository`, benzersiz indeks adları
- **Diğer modüllere verdikleri** (bütün backend prompt'larına):
  - `AccessRules` → her modül kendi adreslerini ve rollerini ekler
  - `CurrentUser` → giriş yapan kullanıcı
  - `ErrorCode` ve hata sınıfları → her modül kendi hata kodlarını ekler
  - `PageQuery`, `PageResponse`, `Clock`, `TurkeyTime`
  - `ISessionService`, `SessionTokens` → 06 genişletir
  - `TestUsers` → testte kullanıcı ve oturum oluşturur

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/03](../03-technical-architecture.md) | 3. Klasörler, 4. Katman kuralları (Backend), 5. API ve hata kuralları, 6. Oturum, 11. Ayarlar, 13. Test |
| [docs/06](../06-authentication-authorization.md) | 1. Roller, 2. Hesap durumları, 6. Backend'de uygulama |
| [docs/04](../04-database-design.md) | 3.1 `users`, 3.2 `sessions` |

## 4. Dosyalar

Yollar `backend/src/main/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `SahabulApplication.java` | değişecek | `@ConfigurationPropertiesScan` eklenir |
| `config/SecurityConfig.java` | değişecek | İzin listesi, oturum filtresi ve hata cevapları bağlanır |
| `config/SessionProperties.java` | yeni | `app.session` ayarları: `idleDays` |
| `config/TimeConfig.java` | yeni | `Clock` bean'i, `Europe/Istanbul` |
| `auth/AccessRule.java` | yeni | Bir adresin kuralı: metot, adres, girişsiz mi, roller |
| `auth/AccessRules.java` | yeni | Bütün adreslerin izin listesi |
| `auth/CurrentUser.java` | yeni | `record`: `sessionId`, `userId`, `role` |
| `auth/SessionTokens.java` | yeni | Anahtar üretme ve özetini alma |
| `auth/SessionAuthenticationFilter.java` | yeni | `Authorization` başlığını okuyan filtre |
| `auth/SecurityErrorHandler.java` | yeni | 401 ve 403'ü `GlobalExceptionHandler`'a iletir |
| `service/interfaces/ISessionService.java`, `service/impl/SessionServiceImpl.java` | yeni | Anahtardan kullanıcıyı bulma |
| `repository/SessionRepository.java` | değişecek | İki sorgu: kullanıcısıyla birlikte bulma, son kullanımı yenileme |
| `exception/ErrorCode.java` | yeni | Hata kodları |
| `exception/AppException.java` | yeni | Projenin hata sınıflarının atası |
| `exception/UnauthorizedException.java`, `ForbiddenException.java`, `NotFoundException.java`, `ConflictException.java`, `BusinessRuleException.java` | yeni | 401, 403, 404, 409 ve 422 |
| `exception/FieldErrorDetail.java` | yeni | `record`: `field`, `message` |
| `exception/GlobalExceptionHandler.java` | yeni | Bütün hata cevapları |
| `dto/PageQuery.java`, `dto/PageResponse.java` | yeni | Sayfa isteği ve cevabı |
| `util/TurkeyTime.java` | yeni | Tarih ve saat çevirileri |

Testler `backend/src/test/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `support/TestUsers.java` | yeni | Rolüne göre kullanıcı oluşturur, oturum açıp başlık değerini döndürür |
| `support/ITestController.java`, `support/TestControllerImpl.java` | yeni | Yalnız testte var olan `/api/test/...` adresleri |
| `support/TestAccessRules.java` | yeni | Asıl izin listesine test adreslerini ekler |
| `auth/SessionAuthenticationTest.java` | yeni | Oturum kontrolü |
| `auth/AccessRulesTest.java` | yeni | İzin listesinin denetimi |
| `auth/SessionTokensTest.java`, `auth/AccessRuleTest.java` | yeni | Anahtar üretme ve özet; rolsüz kuralın reddi |
| `exception/GlobalExceptionHandlerTest.java` | yeni | Hata cevapları |
| `dto/PageQueryTest.java`, `dto/PageResponseTest.java`, `util/TurkeyTimeTest.java` | yeni | Sayfalama ve saat |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Ortam değişkenleri:** Yeni değişken yok.
- **Migration:** Yok.

### Oturum

| Gelen istek | Sonuç |
|---|---|
| `Authorization` başlığı yok veya `Bearer` ile başlamıyor | Girişsiz istek sayılır |
| `Bearer` anahtarı geçerli | `CurrentUser` ve `ROLE_<rol>` yetkisiyle devam eder |
| `Bearer` anahtarı geçersiz | Girişsiz açık adreste bile 401 |

- **Geçerli anahtar:** Oturum kaydı vardır, son kullanımı `idleDays` günden yenidir, hesap `ACTIVE` durumdadır ve askıda değildir.
- **`SessionTokens.generate()`:** `SecureRandom` ile 32 bayt; dolgusuz, URL'ye uygun Base64 (43 karakter). **`hash(token)`:** SHA-256, küçük harfli onaltılık (64 karakter).
- **`ISessionService.authenticate(token)`:** `Optional<CurrentUser>` döndürür. Oturumu ve kullanıcıyı tek sorguda okur. Son kullanım 1 saatten eskiyse onu tek `update` sorgusuyla yeniler; `Session` entity'si kaydedilmez. Kaydedilseydi bütün alanları yazar, o sırada değişen bildirim anahtarını eski değeriyle ezebilirdi.
- **Controller'da kullanımı:** `@AuthenticationPrincipal CurrentUser user` parametresi arayüzde yazılır. Girişsiz istekte `null`'dur.

### İzin listesi

```java
open(GET, "/api/health")
allow(POST, "/api/bookings", PLAYER)          // örnek; bu prompt'ta eklenmez
```

- `AccessRules.all()` sıralı `List<AccessRule>` döndürür. `SecurityConfig` listeyi sırayla Spring Security'ye aktarır, sonuna `anyRequest().denyAll()` koyar.
- `allow` rol verilmeden çağrılırsa `IllegalArgumentException` fırlatır.
- Adres, controller arayüzündekiyle harfi harfine aynı yazılır (`/api/pitches/{id}`).
- Bu prompt'ta listede yalnız `/api/health` vardır.

### Hata cevabı

Biçim docs/03'ün 5. bölümündedir. `AppException`, `ErrorCode` ve HTTP kodunun yanında iki şey daha taşıyabilir:

- `withField(alan, mesaj)` → `fieldErrors` listesine satır ekler
- `with(ad, değer)` → cevaba, en üst düzeyde aynı adla alan ekler (ör. çakışan rezervasyonlar)

`ErrorCode` değerinin `detail` metni ve isteğe bağlı bir benzersiz indeks adı vardır. Bu prompt'taki kodlar:

| Kod | HTTP | `detail` | Ne zaman |
|---|---|---|---|
| `INVALID_REQUEST` | 400; Spring'in 405, 406 ve 415 hatalarında kendi kodu | İstek okunamadı. | Bozuk JSON, eksik veya yanlış türde parametre |
| `VALIDATION_FAILED` | 400 | Bazı alanlar geçersiz. | Doğrulama anotasyonu; `fieldErrors` dolar |
| `UNAUTHENTICATED` | 401 | Oturum yok veya kapanmış. | Anahtar yok veya geçersiz |
| `ACCESS_DENIED` | 403 | Bu işlem için yetkin yok. | Rolün izni yok, adres listede yok |
| `NOT_FOUND` | 404 | Kayıt bulunamadı. | Genel |
| `CONFLICT` | 409 | Bu kayıt zaten var. | İndeks adı hiçbir koda bağlanmamış benzersiz indeks ihlali |
| `FILE_TOO_LARGE` | 413 | Dosya çok büyük. | Yükleme sınırı aşıldı |
| `INTERNAL_ERROR` | 500 | Beklenmeyen bir hata oluştu. | Diğer bütün hatalar |

### Sayfalama ve saat

- **`PageQuery(page, size)`:** Sorgu parametreleridir. `page` 0'dan başlar, boşsa 0; `size` boşsa 20, 1–50 arasındadır. Controller arayüzünde `@Valid PageQuery` olarak yazılır; `toPageable()` sıralama eklemez.
- **`PageResponse<T>`:** `items`, `page`, `size`, `totalItems`, `hasNext`. `of(Page<T>)` ile üretilir.
- **`TurkeyTime`:** `ZONE`; `at(LocalDate, int hour)` → `Instant`; `dateOf(Instant)` → `LocalDate`; `hourOf(Instant)` → `int`.
- Service'ler saati `Clock` bean'inden okur (`clock.instant()`); `Instant.now()` yazmaz. Yalnız 01'deki `BaseEntity` bunun dışındadır; süre hesabına giren zamanı service kendisi yazar.

### API

Yeni adres yok.

## 6. Adımlar

1. `ErrorCode`, `AppException`, beş hata sınıfı, `FieldErrorDetail` ve `GlobalExceptionHandler`'ı yaz.
   - Kontrol: `backend/` içinde `./mvnw -DskipTests package` → `BUILD SUCCESS`
2. `TimeConfig`, `TurkeyTime`, `PageQuery`, `PageResponse`, `PageResponseTest` ve `TurkeyTimeTest`'i yaz.
   - Kontrol: `./mvnw test -Dtest='PageResponseTest,TurkeyTimeTest'` → geçer
3. `SessionProperties`, `SessionTokens`, `CurrentUser`, `SessionRepository` sorguları ve `ISessionService`'i yaz.
   - Kontrol: `./mvnw -DskipTests package` → `BUILD SUCCESS`
4. `AccessRule`, `AccessRules`, `SecurityErrorHandler` ve `SessionAuthenticationFilter`'ı yaz, `SecurityConfig`'i bunlara bağla.
   - Kontrol: `./mvnw spring-boot:run`, ardından `curl -i http://localhost:8080/api/unknown` → 401 ve `"code":"UNAUTHENTICATED"`
5. `support/` sınıflarını ve kalan testleri yaz.
   - Kontrol: `./mvnw test` → bütün testler geçer

## 7. Uç durumlar

- **Adres sırası:** İlk uyan kural geçerlidir. Sabit adres (`/api/ads/mine`), aynı yerde değişken olan adresten (`/api/ads/{id}`) önce yazılmazsa onun kuralı geçerli olur.
- **Rol ve doğrulama sırası:** Rol, istek gövdesi okunmadan kontrol edilir. Yanlış rolün gövdesi hatalı olsa da cevap 400 değil 403'tür.
- **Filtredeki hata:** Filtrede oluşan her hata, veritabanı hatası dahil, `SecurityErrorHandler` ile aynı JSON biçiminde döner.
- **Filtrenin iki kez çalışması:** `SessionAuthenticationFilter` bean yapılmaz, `SecurityConfig` içinde `new` ile oluşturulur. Bean olursa Spring Boot onu ayrıca sunucuya da kaydeder.
- **Sunucunun kendi hata yönlendirmesi:** `DispatcherType.ERROR` isteklerine izin verilir; yoksa gerçek hata kodu yerine 401 döner.
- **`HandlerExceptionResolver`:** Birden çok bean olduğu için `@Qualifier("handlerExceptionResolver")` ile alınır.
- **Aynı alanda iki hata:** Alan başına tek hata döner. `@NotBlank`, `@NotNull` ve `@NotEmpty` hatası diğerlerinden önce gelir; boş alana "çok kısa" denmez.
- **Yanlış türde sorgu parametresi:** `page=abc` alan hatası değil `INVALID_REQUEST`'tir; Spring'in İngilizce açıklaması cevaba girmez.
- **Benzersiz olmayan kısıt ihlali:** `CHECK`, FK veya boş değer ihlali 409 değil 500'dür; service'in eksik kontrolünü gösterir.
- **Test bean'leri:** `src/test` altındaki controller ve yardımcılar `@TestComponent` taşır ve `@Import` ile alınır. Yoksa bileşen taraması test controller'ını bütün testlere ekler.
- **Testte izin listesi:** Test adresleri, `AccessRules`'u genişleten `@Primary` bir bean ile eklenir; asıl listeye yazılmaz.

## 8. Sınırlar

- Rol kontrolü yalnız `AccessRules`'ta yapılır; `@PreAuthorize` veya controller içinde rol `if`'i yazılmaz.
- Controller ve service `HttpServletRequest`'ten kullanıcı okumaz; istekte gelen kullanıcı veya rol bilgisi kullanılmaz.
- Sonraki modüllerin hata kodları ve adresleri önceden eklenmez.
- İstek gövdesi, `Authorization` başlığı ve anahtar loga yazılmaz. Yalnız 500 hataları ayrıntısıyla loglanır.
- JWT, sunucu oturumu veya önbellek eklenmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `./mvnw test` → önceki testler dahil hepsi geçer
- [ ] `SessionAuthenticationTest` (FR-10):
  - Anahtarsız istek kapalı adreste 401, açık adreste 200 alır; açık adreste `CurrentUser` `null`'dur
  - Geçerli anahtarla `CurrentUser`'ın rolü ve kimliği doğrudur
  - Tanınmayan anahtar, silinmiş oturum, 30 gün 1 dakikadır kullanılmayan oturum, askıdaki hesap ve pasif hesap 401 alır; `/api/health` adresinde de
  - 30 güne 5 dakika kalan oturum geçerlidir
  - Son kullanım 61 dakika önceyse yenilenir, 30 dakika önceyse değişmez
  - Yanlış rol, gövdesiz istekte bile 403 alır; doğru rol 200 alır
  - Rolü değişen kullanıcı, açık oturumunda yeni rolüyle işlem görür
  - `Bearer` ile başlamayan başlık girişsiz sayılır: açık adreste 200, `CurrentUser` `null`
- [ ] `SessionTokensTest` (FR-10): anahtar 43 karakterdir, URL'ye uygundur ve her seferinde farklıdır; özet SHA-256'dır
- [ ] `AccessRuleTest` (FR-10): `allow` rolsüz çağrılınca hata verir
- [ ] `AccessRulesTest` (FR-10); listeyi okur, sonraki prompt'larda eklenen adresleri kendiliğinden kapsar:
  - `com.sahabul` controller'larındaki her metot ve adres listede tam bir kez vardır; listede karşılığı olmayan kural yoktur
  - Açık olmayan her adres anahtarsız 401, izinli olmayan her rolle 403 döner
- [ ] `GlobalExceptionHandlerTest`:
  - 5. bölümdeki her kod, yanındaki HTTP koduyla ve `application/problem+json` türünde döner
  - Cevapta yalnız `status`, `title`, `detail`, `code`, `fieldErrors` ve hatanın eklediği alanlar vardır
  - İki alan hatası taşıyan `ConflictException`, `fieldErrors` içinde ikisini de döndürür
  - Aynı e-postayla ikinci kullanıcı kaydı 409 `CONFLICT`, telefonsuz oyuncu kaydı 500 `INTERNAL_ERROR` olur
  - 500 cevabında hatanın iç metni yoktur
  - XML gövde 415 alır
- [ ] `PageQueryTest`: boş istek 0 ve 20; `size=51`, `size=0` ve `page=-1` → `VALIDATION_FAILED`
- [ ] `PageResponseTest`: kayıtlar ve sayfa bilgileri doğrudur; `hasNext` ortadaki sayfada `true`, son sayfada `false`'tur
- [ ] `TurkeyTimeTest`: 10 Ocak 2027 saat 21 → `2027-01-10T18:00:00Z`; `2027-01-10T22:30:00Z` → 11 Ocak 2027, saat 1

## 10. Çıktılar

- Her istekte veritabanından okunan oturum ve rol; listede olmayan adrese kapalı API
- Tek biçimli hata cevapları ve genişletilebilir hata kodları
- Sayfalama, Türkiye saati ve test yardımcıları
- Sonraki bütün adresleri kendiliğinden denetleyen `AccessRulesTest`
