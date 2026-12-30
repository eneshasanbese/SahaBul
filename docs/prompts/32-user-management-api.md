# [32] Kullanıcı Yönetimi API'si

## 1. Amaç ve kapsam

- **Hedef:** Yönetici kullanıcıları listeler, ad veya e-postayla arar, hesabı askıya alır ve yeniden açar. Askıya alınan hesabın oturumları hemen kapanır; oyuncunun ilanları kapanır, cevaplanmamış istekleri düşer.
- **Karşılanan gereksinimler:** FR-61, FR-70, FR-71
- **Kapsam dışı:**
  - Askıdaki hesabın kayıt, giriş ve daveti kabul etme cevapları → 06, 30
  - Askıdaki sahibin işletmesine getirilen kısıtlar → 10, 12, 17, 18, 19, 30; burada yalnız uçtan uca sınanır
  - Kullanıcılar ekranı → 34

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`, `01-database-schema.md`, `02-backend-foundation.md`, `03-deployment.md`, `06-account-api.md`, `08-notification-api.md`, `09-business-api.md`, `10-pitch-api.md`, `11-working-hours-api.md`, `12-calendar-api.md`, `17-discovery-api.md`, `18-booking-payment-api.md`, `19-booking-management-api.md`, `24-review-api.md`, `26-player-ad-api.md`, `27-join-request-api.md`, `30-employee-api.md`
- **Diğer modüllerden kullandıkları:**
  - 01 → `User`, `Business`, `TurkishText`
  - 02 → `AccessRules`, `ErrorCode` ve hata sınıfları, `PageQuery`, `PageResponse`, `Clock`, `TestUsers`
  - 06 → `ISessionService.closeAll`, `UserRepository.lockById`, `MutableClock`
  - 10, 17 → `TestBusinesses`
  - 26 → testte `TestAds`
  - 18, 26 → `lockActivePlayer` ile başlayan ayırma, istek ve ilan açma
  - 26, 27 → `IAdClosingService.close`, `PlayerAdRepository`, `JoinRequestRepository`, `AdRule`
  - 30 → `FakeMailService` ile okunan davet kodu, testte `TestInvitations`
- **Diğer modüllere verdikleri:**
  - 34 → 5. bölümdeki API

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/02](../02-functional-requirements.md) | FR-61, FR-70, FR-71; arama için FR-22, bildirim için FR-58 |
| [docs/03](../03-technical-architecture.md) | 4. Katman kuralları (Backend), 5. API ve hata kuralları, 6. Oturum, 7. bölümdeki oyuncu kilidi ve `users` satırı maddeleri, 13. Test |
| [docs/04](../04-database-design.md) | 3.1 `users`, 8.1 `player_ads`, 8.3 `join_requests` |
| [docs/05](../05-ui-ux-guidelines.md) | Ekran 23: Kullanıcılar |
| [docs/06](../06-authentication-authorization.md) | 2. Hesap durumları, 5. Duruma bağlı yetkiler, 7. bölümdeki 4, 8 ve 10. kriterler |

## 4. Dosyalar

Yollar `backend/src/main/java/com/sahabul/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `auth/AccessRules.java` | değişecek | 5. bölümdeki 3 adres |
| `util/TurkishText.java` | değişecek | `emailKey` |
| `repository/UserRepository.java`, `PlayerAdRepository.java` | değişecek | 5. bölümdeki sorgular |
| `dto/user/UserSummaryResponse.java` | yeni | Liste satırı ve iki işlemin cevabı |
| `service/interfaces/IAdClosingService.java`, `service/impl/AdClosingServiceImpl.java` | değişecek | `playerSuspended` |
| `service/interfaces/IUserAdminService.java`, `service/impl/UserAdminServiceImpl.java` | yeni | Liste, askıya alma, yeniden açma |
| `controller/interfaces/IUserAdminController.java`, `controller/impl/UserAdminControllerImpl.java` | yeni | `/api/admin/users...` |

Testler `backend/src/test/java/com/sahabul/user/` altındadır:

| Yol | Durum | İçerik |
|---|---|---|
| `UserListTest.java` | yeni | Sıra, arama, alanlar, yönetici |
| `SuspensionTest.java` | yeni | Oturum, ilan ve istekler, işletme, diğer hesap durumları |
| `SuspensionRaceTest.java` | yeni | Aynı anda gelen işlemler |
| `../util/TurkishTextTest.java` | değişecek | `emailKey` |

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Ortam değişkenleri:** Yok.
- **Migration:** Yok.

### API

Üç adres de yalnız yöneticiye açıktır.

| Metot ve adres | Başarılı cevap | Hata kodları |
|---|---|---|
| `GET /api/admin/users?search=&page=0&size=20` | 200 `PageResponse<UserSummaryResponse>` | 400 `VALIDATION_FAILED` |
| `POST /api/admin/users/{id}/suspend` | 200 `UserSummaryResponse` | 404 `NOT_FOUND` |
| `POST /api/admin/users/{id}/reactivate` | 200 `UserSummaryResponse` | 404 `NOT_FOUND` |

İki işlemin gövdesi yoktur; cevap, kullanıcının işlemden sonraki satırıdır.

```json
// UserSummaryResponse
{"id": 16, "fullName": "Örnek Oyuncu", "email": "oyuncu@example.com", "role": "PLAYER", "status": "ACTIVE", "suspendedAt": "2026-12-27T14:10:48Z", "businessApproved": false}
```

| Alan | Kural |
|---|---|
| `status` | `users.status`; askıda da değişmez |
| `suspendedAt` | Askıda değilse null |
| `businessApproved` | Onaylı işletmesi olan sahipte `true`; Ekran 23'ün pencere metinleri buna göre seçilir |

- Telefon ve parola özeti dönmez.
- Yönetici hesabı hiçbir aramada listelenmez; iki işlemde de olmayan kayıt gibi 404 alır.
- İki işlem de yinelenebilir: hesap zaten istenen durumdaysa hiçbir şey değişmez, `suspendedAt` ilk değerinde kalır ve cevap 200'dür.

### Arama

`search`, ad soyadda veya e-postada geçiyorsa kullanıcı listelenir; boşsa hepsi gelir.

| Alan | Anahtar | Karşılaştırma |
|---|---|---|
| Ad soyad | `TurkishText.searchKey(search)` | 01'deki sorgu biçimi |
| E-posta | `TurkishText.emailKey(search)`: önce "I" harfini "i" yapar, sonra `searchKey` uygular | `locate(:email, u.email) > 0`; sütun zaten küçük harflidir |

Yazılan "ı" "i" sayılmaz. Sıra: `fullName` (Türk alfabesi), eşitse `id`.

### Askıya alma

Tek transaction'dadır, sırayla:

1. Kullanıcı `lockById` ile kilitlenir; yoksa veya yöneticiyse 404.
2. Zaten askıdaysa kalan adımlar atlanır.
3. `suspendedAt` yazılır, `ISessionService.closeAll` çağrılır.
4. `IAdClosingService.playerSuspended(id)` çağrılır. İlanı ve isteği olmayan kişide bir şey yapmaz; role bakılmaz.

`playerSuspended`, ilanları kilitledikten sonra her biri için:

| İlan | Ne yapılır |
|---|---|
| Kişinin kendi `OPEN` veya `FULL` ilanı | `close(ad, SUSPENDED)`; bekleyen istekler düşer, sahipleri "İlan kapandı" bildirimi alır |
| Başkasının ilanı | Kişinin `PENDING` isteği `DROPPED` olur, `status_changed_at` yazılır. Kimseye bildirim gitmez |

Yeniden açma satırı kilitler ve `suspendedAt`'i boşaltır; başka bir şey yapmaz.

### Sorgular

- `UserRepository`:
  - yönetici dışındaki kullanıcılar; iki anahtarla, sayfalı. `businessApproved` aynı sorguda `exists` ile bulunur
  - bir kullanıcının `UserSummaryResponse`'u
- `PlayerAdRepository`: maçı `AdRule.earliestMatch`'ten önce olmayan, oyuncunun `OPEN` veya `FULL` ilanları ile `PENDING` isteğinin bulunduğu ilanlar; tek sorguda, `id` sırasıyla, `PESSIMISTIC_WRITE`

## 6. Adımlar

1. Adresleri, `emailKey`'i, DTO'yu ve kullanıcı sorgularını yaz; listeyi tamamla.
   - Kontrol: `backend/` içinde `./mvnw test -Dtest=UserListTest` → askıya alma ve yeniden açma adreslerini kullanmayan testler geçer
2. İlan sorgusunu, `playerSuspended`'ı, askıya almayı ve yeniden açmayı yaz.
   - Kontrol: `./mvnw test -Dtest='UserListTest,SuspensionTest'` → geçer
3. Aynı anda gelen işlemleri sına.
   - Kontrol: `./mvnw test` → bütün testler geçer

## 7. Uç durumlar

- **Dolmuş ilan:** Açık ilan gibi kapanır. Kapanmasa bir oyuncu vazgeçince askıdaki kişinin ilanı yeniden açılırdı.
- **Maça 30 dakikadan az kalan ilan ve istek:** Kayıtları değişmez; [26'daki](26-player-ad-api.md#7-uç-durumlar) gibi zaten kapanmış sayılır.
- **Askıya alınırken açılan ilan veya gönderilen istek:** Ya önce biter ve askı onu da kapatır ya da askıyı bekler ve 401 alır.
- **Askıya alınırken kabul edilen istek veya kapatılan ilan:** Askı, ilanın kilidini bekler ve durumu kilitten sonra okur. Kabul önceyse katılım geçerli kalır; ilan önce kapandıysa nedeni değişmez, ikinci bildirim gitmez.
- **Karşılıklı istek:** İki oyuncu birbirinin ilanına istek göndermişken aynı anda askıya alınırsa iki işlem de aynı ilanları kilitler. `id` sırası olmazsa birbirini bekler ve biri 500 alır.
- **Askıya alınırken giriş:** İkisi de kullanıcı satırını kilitler. Giriş önceyse askı yeni oturumu da siler.
- **Ödemesi bekleyen saat:** Askıya alınan oyuncunun ayırmasına dokunulmaz; oturumu kapandığı için ödeyemez ve saat, süresi dolunca boşalır (en çok 5 dakika). Askıdaki sahibin sahasında ayrılmış saat ödenir (FR-70).
- **Yeniden açılan oyuncu:** Eski oturumu geri gelmez, giriş yapar. Kapanan ilanı ve düşen istekleri öyle kalır; aynı rezervasyona yeni ilan açar, aynı ilana yeniden istek gönderemez (FR-51).
- **Askıdaki çalışanı sahibin çıkarması:** Çalışır; rol veya durum FR-14'e göre değişir, askı sürer.

## 8. Sınırlar

- Askı nedeni, süresi ve geçmişi saklanmaz; kullanıcıya bildirim veya e-posta gitmez.
- Rezervasyon iptal edilmez, iade yapılmaz, kabul edilmiş katılıma dokunulmaz.
- Çalışanların oturumu, sahibi askıya alınınca kapanmaz.
- Yönetici ad, e-posta, rol veya parola değiştirmez; hesap silmez. Kullanıcı ayrıntısı adresi eklenmez.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

- [ ] `./mvnw test` → önceki testler dahil hepsi geçer; `AccessRulesTest` 3 yeni adresi de denetler (FR-10)
- [ ] `UserListTest` (FR-61):
  - Cem, Çınar, Irmak, İnci, Su, Şule bu sırayla gelir; aynı adlılar `id` sırasındadır. İkişerli sayfalarda tekrar yoktur, `totalItems` doğrudur
  - "ırmak" ve "IRMAK" "Irmak"ı bulur, "irmak" bulmaz; "  İNCİ " "İnci"yi bulur. "%" ve "_" yalnız adında bu karakter olanı bulur; boşluktan oluşan arama hepsini döndürür
  - `ilgaz@example.com` "ilgaz", "ILGAZ" ve "İLGAZ" ile bulunur, "ılgaz" ile bulunmaz
  - Rol, durum ve `suspendedAt` doğrudur; `businessApproved` yalnız onaylı işletmede `true`'dur, bekleyen ve reddedilende `false`. Cevapta telefon yoktur
  - Yönetici adıyla ve e-postasıyla aranınca çıkmaz; askıya alma ve yeniden açma 404 alır, hesabı değişmez
  - Sorgu sayısı 3 ve 9 kullanıcıda aynıdır
- [ ] `SuspensionTest` (FR-61, 70, 71):
  - Kişinin iki oturumu da hemen 401 alır, girişi `ACCOUNT_SUSPENDED` döner. 5 dakika sonraki ikinci askıya alma `suspendedAt`'i değiştirmez. Yeniden açınca eski oturum 401 almayı sürdürür, giriş çalışır; ikinci yeniden açma 200 alır
  - Doğrulanmamış ve pasif hesap askıya alınır, yeniden açılınca eski durumuna döner; askıdayken aynı e-postayla kayıt 409 alır. Askıya alınan çalışan 401 alır, sahibi etkilenmez; sahibi onu çıkarınca hesap pasif olur, askısı sürer
  - Oyuncunun açık ve dolmuş ilanları `SUSPENDED` ile kapanır, bekleyenler düşer ve tek "İlan kapandı" bildirimi alır. Kabul edilen, katılımını ve telefonu görmeyi sürdürür. Önceden kapattığı ilanın nedeni `OWNER` kalır
  - Oyuncunun başka ilanlara gönderdiği bekleyen istek düşer; kabul ve ret edilmiş olanlar değişmez, o ilanlar açık kalır, ilan sahibine bildirim gitmez. Aynı ilandaki başka oyuncunun isteği `PENDING` kalır
  - Maça 31 dakika varken ilan kapanır ve bildirim gider; 20 dakika varken ilanın ve isteğin kaydı değişmez
  - Sahip askıya alınınca sahası 404 alır, saat ayrılamaz, telefon rezervasyonu `OWNER_SUSPENDED`, davet kodu `INVITATION_UNAVAILABLE` alır. Çalışan takvimi görür ve iptal eder; önceden ayrılmış saat ödenir; sahadaki oyuncu ilanı açık kalır. Yeniden açınca hepsi eski hâline döner
- [ ] `SuspensionRaceTest` (FR-61, 71); ilk madde dışındakiler 6–10 tekrar:
  - Test, ilanı bir transaction'da kilitler; bu sırada gelen askı bekler. Kilit altında `ACCEPTED` yapılan istek askıdan sonra da `ACCEPTED`, `OWNER` ile kapatılan ilanın nedeni `OWNER` kalır
  - Askı ve ilan açmadan sonra açık ilan; askı ve girişten sonra oturum kalmaz
  - Birbirinin ilanına istek göndermiş iki oyuncu aynı anda askıya alınır; bu sırada iki kabul ve yeni bir istek gelir. Hiçbiri 500 almaz, `PENDING` istek ve açık ilan kalmaz
  - Askı ve rezervasyon iptalinden sonra bekleyen oyuncuya tek bildirim gider
  - Askı ve davet kabulünden sonra hesap askıda ve oturumsuzdur

## 10. Çıktılar

- Aranabilen, sayfalı kullanıcı listesi
- Oturumları hemen kapatan askıya alma ve hesabı eski durumuna döndüren yeniden açma
- Askıya alınan oyuncunun kapanan ilanları ve düşen istekleri
