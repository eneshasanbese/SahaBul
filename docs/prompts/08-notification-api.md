# [08] Bildirim API'si

## 1. Amaç ve kapsam

- **Hedef:** Bir service olay yayınlayınca bildirim, işlemle birlikte kaydedilir ve kişinin telefonlarına Firebase (FCM) ile gönderilir. Kişi bildirimlerini listeler, okunmamış sayısını görür, birini veya hepsini okunmuş yapar.
- **Karşılanan gereksinimler:** FR-56, FR-57; FR-58'in altyapısı
- **Kapsam dışı:**
  - FR-58'deki olaylar ve alıcıları → olayı doğuran backend prompt'u: 09, 18, 19, 24, 26, 27, 30, 32, 33
  - Rolü değişen kişinin bildirimlerinin süzülmesi (FR-57'nin son kuralı) → 30
  - Bildirimler ekranı, telefonda izin, anahtarın alınması, bildirimden ekran açma, `google-services.json` → 38

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `01-database-schema.md`, `02-backend-foundation.md`, `03-deployment.md`, `06-account-api.md`
- **Diğer modüllerden kullandıkları:**
  - 00 → `firebase-admin` paketi
  - 01 → `Notification`, `NotificationType`, `NotificationTargetType`, `Session`, `Review` ve repository'leri; `uk_sessions_fcm_token` indeksi
  - 02 → `AccessRules`, `CurrentUser`, `PageQuery`, `PageResponse`, `NotFoundException`, `ISessionService`, `SessionProperties`, `TurkeyTime`, `Clock`, `TestUsers`
  - 03 → `Dockerfile`, Render servisi
  - 06 → test ayar dosyası, çıkışta oturumun silinmesi
- **Diğer modüllere verdikleri:**
  - Bildirim doğuran backend prompt'ları → `NotificationEvent`, `NotificationTexts`, `FakePushSender`
  - 30 → liste, sayı, "tümünü okundu say" ve telefon bildirimi sorguları; rol ölçütü eklenir
  - 38 → 5. bölümdeki API ve telefon bildiriminin `data` alanları

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/02](../02-functional-requirements.md) | FR-56 – FR-58 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Backend), 5. API ve hata kuralları, 10. Bildirim, 11. Ayarlar, 13. Test |
| [docs/04](../04-database-design.md) | 3.2 `sessions` (`fcm_token`), 9.1 `notifications` |
| [docs/05](../05-ui-ux-guidelines.md) | Yazım biçimleri; Ekran 6: Bildirimler (metin tablosu ve İşlemler) |
| [docs/06](../06-authentication-authorization.md) | 3. Yetki tablosu, "Bildirimleri görme" |

## 4. Dosyalar

Yollar `backend/src/main/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `SahabulApplication.java` | değişecek | `main`'in ilk satırı `Locale.setDefault(Locale.ROOT)` |
| `config/AsyncConfig.java` | yeni | `@EnableAsync` |
| `config/FirebaseProperties.java` | yeni | `app.firebase` ayarı: `credentials` |
| `auth/AccessRules.java` | değişecek | 5. bölümdeki 5 adres |
| `enums/NotificationType.java` | değişecek | Her değer, docs/04'teki `target_type`'ını `getTargetType()` ile verir |
| `repository/NotificationRepository.java`, `SessionRepository.java` | değişecek | 5. bölümdeki sorgular |
| `dto/notification/` | yeni | `NotificationResponse`, `UnreadCountResponse`, `DeviceTokenRequest` |
| `service/event/NotificationEvent.java` | yeni | Bütün bildirim olaylarının arayüzü |
| `service/event/NotificationTexts.java` | yeni | Açıklamalardaki saha, maç ve para yazımı |
| `service/interfaces/INotificationService.java`, `service/impl/NotificationServiceImpl.java` | yeni | `save(event)`, `preparePushes(event)` → `List<Push>`; listeleme, okunmamış sayısı, okunmuş yapma |
| `service/interfaces/IPushSender.java`, `service/impl/FirebasePushSenderImpl.java` | yeni | FCM'ye gönderim; Firebase sınıfları yalnız burada kullanılır |
| `service/interfaces/ISessionService.java`, `service/impl/SessionServiceImpl.java` | değişecek | `setDeviceToken(sessionId, token)`, `clearDeviceTokens(tokens)` |
| `service/listener/NotificationRecordListener.java`, `PushNotificationListener.java` | yeni | docs/03'ün 10. bölümündeki iki dinleyici |
| `controller/interfaces/INotificationController.java`, `controller/impl/NotificationControllerImpl.java` | yeni | `/api/notifications...` |

Diğer dosyalar:

| Yol | Durum | İçerik |
|---|---|---|
| `backend/Dockerfile` | değişecek | Sınıf arşivi üreten `RUN java` komutuna `-DFIREBASE_CREDENTIALS_BASE64=` (değeri boş) |
| `backend/src/test/resources/config/application.properties` | değişecek | `app.firebase.credentials=` (değeri boş) |
| `backend/src/test/java/com/sahabul/support/FakePushSender.java` | yeni | Gönderileni saklar; istenince hata verir, bekler veya bir anahtarı geçersiz sayar |
| `backend/src/test/java/com/sahabul/support/TestNotificationEvent.java` | yeni | Testlerin yayınladığı olay |
| `backend/src/test/java/com/sahabul/support/TestReviews.java` | yeni | Yorum yapılmış maç hazırlar: sahip, işletme, saha, rezervasyon, yorum |
| `backend/src/test/java/com/sahabul/notification/NotificationEventTest.java`, `NotificationApiTest.java`, `DeviceTokenTest.java` | yeni | Olaydan kayda ve gönderime, API, cihaz anahtarı |
| `backend/src/test/java/com/sahabul/service/event/NotificationTextsTest.java`, `service/impl/FirebasePushSenderTest.java` | yeni | Metinler ve FCM isteği |
| `backend/src/test/java/com/sahabul/enums/NotificationTypeTest.java`, `ApplicationLanguageTest.java` | yeni | Türlerin hedefi; `main`'in dili `Locale.ROOT` yapması |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Migration:** Yok.
- **Ortam değişkenleri** (`backend/.env` ve Render paneli):

| Ad | Nasıl elde edilir |
|---|---|
| `FIREBASE_CREDENTIALS_BASE64` | Firebase konsolu → Project settings → Service accounts → Generate new private key. İnen JSON dosyası tek satır Base64'e çevrilir |

Çevirme komutları:

```bash
base64 -w0 anahtar.json          # Linux, Git Bash
base64 -i anahtar.json           # macOS
[Convert]::ToBase64String([IO.File]::ReadAllBytes("C:\tam\yol\anahtar.json"))   # PowerShell
```

### API

| Metot ve adres | Roller | Başarılı cevap | Hata kodları |
|---|---|---|---|
| `GET /api/notifications?page=0&size=20` | oyuncu, sahip, çalışan | 200 `PageResponse<NotificationResponse>`, yeniden eskiye | 400 `VALIDATION_FAILED` |
| `GET /api/notifications/unread-count` | oyuncu, sahip, çalışan | 200 `UnreadCountResponse` | — |
| `POST /api/notifications/{id}/read` | oyuncu, sahip, çalışan | 204 | 404 `NOT_FOUND` |
| `POST /api/notifications/read-all` | oyuncu, sahip, çalışan | 204 | — |
| `PUT /api/notifications/device-token` | oyuncu, sahip, çalışan | 204 | 400 `VALIDATION_FAILED`, 409 `CONFLICT` |

Kişi yalnız kendi bildirimini görür ve okunmuş yapar.

```json
// GET /api/notifications
{"items": [
  {"id": 12, "type": "REVIEW_REPLIED", "title": "Yorumuna cevap geldi", "body": "Merkez Halı Saha · A Sahası", "targetType": "REVIEW", "targetId": 5, "pitchId": 3, "read": false, "createdAt": "2026-12-26T18:00:00Z"},
  {"id": 11, "type": "BOOKING_CONFIRMED", "title": "Rezervasyonun kesinleşti", "body": "Merkez Halı Saha · A Sahası, Cmt 26 Ara, 21:00", "targetType": "BOOKING", "targetId": 40, "pitchId": null, "read": true, "createdAt": "2026-12-25T09:30:00Z"}
], "page": 0, "size": 20, "totalItems": 2, "hasNext": false}
// GET /api/notifications/unread-count
{"count": 1}
// PUT /api/notifications/device-token: boş olamaz, en çok 512 karakter
{"token": "<FCM anahtarı>"}
```

`pitchId` yalnız `targetType` `REVIEW` iken doludur; Saha yorumları ekranı sahanın kimliğiyle açılır.

### Olay

```java
public interface NotificationEvent {
    NotificationType type();
    Collection<Long> recipientIds();
    Long targetId();
    String title();
    String body();
}
```

- Olaylar `record`'dur ve `service/event/` altında durur. Entity değil, yalnız kimlik ve düz değer taşırlar; gönderim başka iş parçacığında çalışır.
- Başlık docs/05 Ekran 6'daki tablodandır; açıklama `NotificationTexts` ile kurulur.

| `NotificationTexts` metodu | Sonuç |
|---|---|
| `pitch("Merkez Halı Saha", "A Sahası")` | `Merkez Halı Saha · A Sahası` |
| `match(yer, startsAt)` | `<yer>, Cmt 26 Ara, 21:00`; Türkiye saatiyle |
| `money(tutar)` | `1.500 TL`, `1.250,50 TL` |

Üçü de dili `Locale.forLanguageTag("tr-TR")` ile açıkça verir.

### Telefon bildirimi

`IPushSender.send(List<Push>)`, FCM'nin artık geçersiz dediği anahtarları döndürür. `Push`: `token`, `title`, `body`, `data`. Mesaj şudur:

```json
{"message": {
  "fid": "<FCM anahtarı>",
  "notification": {"title": "Rezervasyonun kesinleşti", "body": "Merkez Halı Saha · A Sahası, Cmt 26 Ara, 21:00"},
  "data": {"notificationId": "11", "targetType": "BOOKING", "targetId": "40"},
  "android": {"priority": "high"}
}}
```

- `data` değerlerinin hepsi yazıdır. `REVIEW` hedefinde `pitchId` de eklenir.
- `FirebaseMessaging.sendEach` tek çağrıda en çok 500 mesaj alır; fazlası 500'lük parçalarla gönderilir.
- Bağlantı için 5, cevap için 10 saniye beklenir.

### Sorgular

- `NotificationRepository`:
  - kişinin bildirimleri, `createdAt` ve `id`'ye göre yeniden eskiye
  - kişinin okunmamış sayısı
  - kişinin bir bildirimini okunmuş yapma; dolu `readAt` değişmez
  - kişinin okunmamışlarının hepsini okunmuş yapma
  - alıcı, tür ve hedefe göre her kişinin en yeni bildiriminin `id`'si
  - yorum kimliklerinden saha kimlikleri, tek sorguda (`review.booking.pitch`)
- `SessionRepository`:
  - alıcıların anahtarı dolu ve son `idleDays` günde kullanılmış oturumları
  - verilen anahtarları oturumlardan silme
  - bir oturuma anahtar yazma

## 6. Adımlar

1. `NotificationType`'ı genişlet, `NotificationEvent` ve `NotificationTexts`'i yaz.
   - Kontrol: `backend/` içinde `./mvnw test -Dtest="NotificationTextsTest,NotificationTypeTest"` → geçer
2. `SahabulApplication`'a dil satırını ekle. `FirebaseProperties`, `IPushSender`, `FirebasePushSenderImpl`'i yaz; test ayar dosyasını ve `Dockerfile`'ı güncelle.
   - Kontrol: `./mvnw test -Dtest="FirebasePushSenderTest,ApplicationLanguageTest"` → geçer
3. Repository sorgularını, `ISessionService`'in iki yeni metodunu ve `INotificationService`'i yaz.
   - Kontrol: `./mvnw -DskipTests package` → `BUILD SUCCESS`
4. `AsyncConfig`'i ve dinleyicileri yaz:
   1. `NotificationRecordListener`, `BEFORE_COMMIT`'te her alıcı için bir satır yazar; listede iki kez geçen kişiye tek satır yazılır.
   2. Aynı sınıftaki düz bir `@EventListener`, olay transaction dışında yayınlandıysa `IllegalStateException` fırlatır.
   3. `PushNotificationListener`, `AFTER_COMMIT`'te ve `@Async("applicationTaskExecutor")` ile çalışır: `preparePushes` ile mesajları hazırlar, `IPushSender` ile gönderir, geçersiz dönen anahtarları siler. Metodun kendisi transaction açmaz. Hata loga yazılır.
   - Kontrol: `./mvnw test -Dtest=NotificationEventTest` → geçer
5. Controller'ı yaz, adresleri `AccessRules`'a ekle.
   - Kontrol: `./mvnw test` → bütün testler geçer
6. Docker imajını derle.
   - Kontrol: `docker build -t sahabul-backend .` → hatasız biter
7. Proje sahibi [Firebase konsolunda](https://console.firebase.google.com) ücretsiz (Spark) planda proje açar, anahtarı indirir, Base64 değerini `backend/.env`'e ve Render paneline yazar, sonra JSON dosyasını siler. Değer sohbete yazılmaz.
   - Kontrol: `./mvnw spring-boot:run` → backend açılır, logda "FIREBASE_CREDENTIALS_BASE64 boş" uyarısı yoktur

## 7. Uç durumlar

- **İşlem geri alınırsa:** Kayıt oluşmaz, telefon bildirimi gitmez.
- **Kayıt yazılamazsa:** İşlemin kendisi de geri alınır.
- **FCM'ye ulaşılamazsa:** Kayıt durur, isteğin cevabı etkilenmez.
- **Gönderim sırasında veritabanı:** FCM çağrısı transaction içinde yapılmaz. Yoksa 5 bağlantılık havuz, FCM beklenirken dolar.
- **Türkçe bilgisayar:** Firebase kütüphanesi önceliği bilgisayarın diliyle küçük harfe çevirir; dil Türkçeyse `high` yerine `hıgh` gider. `Locale.ROOT` bunu önler. `@SpringBootTest` `main`'i çalıştırmadığı için `FirebasePushSenderTest` dili kendisi ayarlar ve sonunda geri alır; `main`'i `ApplicationLanguageTest` sınar.
- **Öncelik yazılmazsa:** Google'ın dokümanları varsayılan konusunda çelişir; bu yüzden `HIGH` açıkça yazılır.
- **Değişken boşsa:** Açılışta tek uyarı loglanır, telefon bildirimi gönderilmez, kayıt tutulur.
- **Değişken bozuksa veya Render'da hiç tanımlı değilse:** Backend açılmaz. Hata mesajı değişkenin adını yazar, değerini yazmaz. Bu yüzden değişken, kod yayınlanmadan önce Render'a girilir.
- **Geçersiz anahtar:** Yalnız `UNREGISTERED` cevabında silinir. `INVALID_ARGUMENT` mesajın kendisi bozukken de gelir; onda silinseydi tek hata bütün anahtarları silerdi.
- **Aynı telefonda başka hesap:** `setDeviceToken` anahtarı önce bulunduğu oturumdan siler, sonra bu oturuma yazar.
- **Aynı anahtarın iki oturuma aynı anda yazılması:** Biri 409 alabilir. Anahtar yalnız bir oturumda kalır; uygulama sonraki açılışta yeniden gönderir.
- **Çıkış yapan veya 30 gün girmeyen kişi:** Telefonuna bildirim gitmez, kayıt tutulur.
- **Zaten okunmuş bildirimi okunmuş yapmak:** 204 döner, `readAt` değişmez.
- **Başkasının bildirimi:** Olmayan kayıtla aynı 404'ü alır.
- **Kaldırılmış yorum:** `pitchId` yine dolar; satır silinmediği için saha bulunur.
- **Yorumla aynı numaralı rezervasyon veya ilan:** `pitchId` boştur; saha yalnız `REVIEW` hedefinde aranır.
- **Alıcısı olmayan olay:** Hata vermez, bir şey yazılmaz.

## 8. Sınırlar

- FR-58'deki olayların `record`'ları ve metinleri burada yazılmaz; test için yalnız `TestNotificationEvent` vardır.
- Service'ler `INotificationService`'i veya `IPushSender`'ı doğrudan çağırmaz; yalnız olay yayınlar.
- FCM anahtarı, bildirim metni ve hizmet hesabı bilgisi loga yazılmaz. Hizmet hesabı JSON'u proje klasörüne konmaz.
- Eski bildirimler silinmez; bildirim silme, tür bazında kapatma ve toplu duyuru eklenmez.
- Gönderilemeyen telefon bildirimi için kuyruk veya yeniden deneme görevi yazılmaz.
- Mesajın alıcısı `Message.Builder.setFid` ile verilir. `setToken` kullanılmaz; Firebase onu kullanımdan kaldırmıştır.
- Android bildirim kanalı adı yazılmaz; 38'in işidir.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

Testlerde FCM yerine `FakePushSender` vardır; arka plandaki gönderim Awaitility ile beklenir.

- [ ] `./mvnw test` → önceki testler dahil hepsi geçer; `AccessRulesTest` 5 yeni adresi de denetler (FR-10)
- [ ] `NotificationEventTest` (FR-56):
  - Bir olay, listede iki kez geçen kişi dahil her alıcıya bir satır yazar; gönderim başka iş parçacığında çalışır ve kayıt onu beklemez
  - Kişinin iki geçerli oturumuna da bildirim gider, 31 gündür kullanılmayan oturumuna gitmez
  - `data` alanındaki `notificationId`, listedeki `id` ile aynıdır
  - Geri alınan işlemde kayıt ve gönderim yoktur
  - 151 karakterlik başlık işlemi geri alır, telefon bildirimi gitmez
  - Gönderim hata verince kayıt durur; gönderim sırasında açık transaction yoktur
  - Aynı türde ve hedefte ikinci bildirimin `data`'sında ikincinin kimliği yazar; `REVIEW` hedefinde `pitchId` vardır
  - Transaction dışında yayınlanan olay `IllegalStateException` verir
- [ ] `NotificationApiTest` (FR-57, 10):
  - Liste yeniden eskiyedir ve sayfalanır; `REVIEW` hedefinde `pitchId` doludur, numarası yorumla aynı olan rezervasyonda boştur
  - Liste çağrısı hiçbir bildirimi okunmuş yapmaz; `read` sayıyı 1 azaltır, `read-all` 0 yapar ve başkasının sayısını değiştirmez
  - İkinci `read` 204 döner ve `read_at` değişmez; başkasının bildirimi 404 alır
  - `read-all`, önceden okunmuş bildirimin `read_at` değerini değiştirmez
  - Oyuncu, sahip ve çalışan 5 adresin hepsini kullanır; girişsiz istek hepsinde 401, yönetici 403 alır
- [ ] `DeviceTokenTest`:
  - Anahtar ikinci hesabın oturumuna geçer; aynı oturum yeni anahtar yazınca eskisi kalmaz; başka telefonların anahtarı durur
  - Anahtar başka bir oturuma yazılırken (işlem henüz bitmemişken) gelen istek onu bekler, sonra 409 alır; anahtar tek oturumda kalır
  - `UNREGISTERED` dönen anahtar oturumdan silinir, bildirim kaydı durur
  - Boş anahtar 400 alır; çıkıştan sonra anahtar veritabanında kalmaz
- [ ] `NotificationTextsTest`: 5. bölümdeki örnekler, yedi gün ve on iki ay kısaltması docs/05'teki gibidir
- [ ] `FirebasePushSenderTest`, sahte `HttpTransport` ile:
  - İstek 5. bölümdeki biçimdedir ve `priority` değeri `high`'dır
  - Yalnız `UNREGISTERED` anahtar döner; 501 mesajın hepsi gönderilir
  - Boş değerde uygulama çalışır; Firebase biçimindeki anahtar kabul edilir; bozuk Base64 ve eksik JSON, değeri yazmayan bir `IllegalStateException` verir
- [ ] `NotificationTypeTest`: 14 türün hedefi docs/04'teki gibidir
- [ ] `ApplicationLanguageTest`: dili Türkçe olan bilgisayarda `main` çalışınca varsayılan dil `Locale.ROOT` olur
- [ ] `docker build -t sahabul-backend .` → hatasız biter
- [ ] Yayındaki backend yeni değişkenle açılır; `GET /api/notifications/unread-count` oyuncuda 200 döner

Gerçek telefona bildirim 38'de sınanır; o zamana kadar geçerli bir FCM anahtarı yoktur.

## 10. Çıktılar

- Olaydan kayda ve telefon bildirimine giden, bütün modüllerin kullanacağı altyapı
- Bildirim listesi, okunmamış sayısı, okunmuş yapma ve cihaz anahtarı için 5 adres
- Firebase bağlantısı
