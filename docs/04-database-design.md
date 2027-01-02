# SahaBul: Veritabanı Tasarımı

"FR-NN" [işlevsel gereksinimlere](02-functional-requirements.md) gönderir. Veritabanı, para ve zaman kuralları ile saat kilitleme yöntemi [teknik mimaridedir](03-technical-architecture.md) (5. ve 7. bölüm).

## 1. Ortak kurallar

- Veritabanında 24 tablo vardır. Tablo adları çoğul, Java entity adları tekildir.
- Her tabloda `id` (bigint, otomatik artan birincil anahtar) ve `created_at` (timestamptz, zorunlu) bulunur; tablolarda tekrar yazılmaz. Tek istisna `provinces.id` alanıdır: otomatik artmaz, plaka kodudur.
- Enum alanlar Java'da enum, veritabanında `varchar` ve izin verilen değerleri sınırlayan `CHECK` ile tutulur.
- "Zorunlu" sütununda **✓** her zaman, koşul yazıyorsa yalnız o durumda dolu olmalıdır; **—** boş olabilir. Koşullu zorunluluk `CHECK` ile iki yönde korunur: koşul sağlanınca alan dolu, sağlanmayınca boştur.
- `..._by_name` alanları ve `complaints.reporter_name`, işlemi yapanın o günkü adını tutar; kişi adını değiştirse de işletmeden çıkarılsa da değişmez (FR-14).
- Kodun, parolanın ve oturum anahtarının kendisi değil, özeti saklanır (`..._hash`).
- Kısıt ve indeks adları `<önek>_<tablo>_<alanlar>` biçimindedir; `uk` benzersiz, `ix` diğer indeks, `fk` ilişki, `ck` `CHECK` demektir. Örnek: `uk_favorites_user_id_pitch_id`.
- `provinces.name`, `districts.name`, `businesses.name`, `pitches.name` ve `users.full_name` alanlarının harf sırası (`COLLATE`) `tr-x-icu`'dur; bu adlar Türk alfabesiyle sıralanır ve Türkçe kurala göre küçük harfe çevrilir (FR-22).
- Benzersiz indeksler ayrıca aşağıda "Benzersiz" diye yazılır. "Koşullu" indeks yalnız koşula uyan satırları kapsar.

## 2. İlişki şeması

```mermaid
erDiagram
    users ||--o{ sessions : "oturum açar"
    users ||--o{ verification_codes : "kod alır"
    provinces ||--o{ districts : "içerir"
    districts ||--o{ businesses : "bulunur"
    users ||--o| businesses : "sahibidir"
    businesses ||--o{ invitations : "davet açar"
    invitations ||--o{ invitation_recipients : "gönderilir"
    businesses ||--o{ employees : "çalıştırır"
    users ||--o{ employees : "çalışır"
    invitation_recipients ||--o| employees : "kabul edilir"
    businesses ||--o{ pitches : "sahaları"
    pitches ||--o{ pitch_photos : "fotoğrafları"
    pitches ||--o{ pitch_working_hours : "çalışma saatleri"
    pitches ||--o{ slot_closures : "kapalı saatleri"
    users ||--o{ slot_closures : "kapatır"
    users ||--o{ favorites : "ekler"
    pitches ||--o{ favorites : "eklenir"
    pitches ||--o{ bookings : "ayrılır"
    users |o--o{ bookings : "yapar, girer, iptal eder"
    bookings ||--o{ payments : "ödenir"
    payments ||--o| refunds : "iade edilir"
    bookings ||--o| reviews : "değerlendirilir"
    reviews ||--o{ review_replies : "cevaplanır"
    users ||--o{ review_replies : "yazar"
    users ||--o{ complaints : "şikâyet eder"
    reviews |o--o{ complaints : "şikâyet edilir"
    review_replies |o--o{ complaints : "şikâyet edilir"
    player_ads |o--o{ complaints : "şikâyet edilir"
    bookings ||--o{ player_ads : "ilanı açılır"
    player_ads ||--|{ ad_positions : "oyuncu arar"
    ad_positions ||--o{ join_requests : "istek alır"
    users ||--o{ join_requests : "gönderir"
    users ||--o{ notifications : "alır"
```

| Grup | Tablolar |
|---|---|
| Hesap | `users`, `sessions`, `verification_codes` |
| İşletme | `provinces`, `districts`, `businesses`, `invitations`, `invitation_recipients`, `employees` |
| Saha | `pitches`, `pitch_photos`, `pitch_working_hours`, `slot_closures`, `favorites` |
| Rezervasyon ve ödeme | `bookings`, `payments`, `refunds` |
| Yorum | `reviews`, `review_replies`, `complaints` |
| Oyuncu ilanı | `player_ads`, `ad_positions`, `join_requests` |
| Bildirim | `notifications` |

## 3. Hesap

### 3.1 `users` (User)

Bütün rollerdeki kullanıcı hesaplarını tutar.

**Gereksinimler:** FR-01, 02, 04, 05, 07, 08, 14, 61, 67, 70, 71

| Alan | Tür | Zorunlu |
|---|---|---|
| full_name | varchar(100) | ✓ |
| email | varchar(254) | ✓ |
| phone | varchar(13) | Yönetici dışında ✓ |
| password_hash | varchar(100) | ✓ |
| role | enum | ✓ |
| status | enum | ✓ |
| suspended_at | timestamptz | — |
| returns_to_player | boolean, varsayılan false | ✓ |
| failed_login_count | smallint, varsayılan 0 | ✓ |
| locked_until | timestamptz | — |

**Alanlar**

- `email` küçük harfe çevrilerek saklanır.
- `full_name`: Yöneticinin adı "admin"dir ve değiştirilemez.
- `phone` yöneticide `NULL`'dur; yöneticinin telefonu yoktur ve eklenemez.
- Doğrulanmamış hesaba aynı e-postayla yeniden kaydolununca ad, telefon, parola ve rol bu satırda hemen değişir. Telefonun benzersizlik kontrolünde hesabın kendi numarası sayılmaz.
- `suspended_at` doluysa hesap askıdadır; `status` ne olursa olsun giriş yapamaz. Askı kalkınca alan boşaltılır ve hesap önceki durumuna döner.
- `returns_to_player`, çalışan işletmeden çıkarılınca ne olacağını belirler: `true` ise hesap yeniden oyuncu olur, `false` ise pasif olur. Oyuncu hesabı daveti kabul edince `true` yapılır; davetle açılan hesapta `false` kalır.
- `failed_login_count` art arda yanlış parola sayısıdır; parola doğru girilince, giriş kilitlenince, parola sıfırlanınca, kayıt tamamlanınca ve davet girişsiz kabul edilince 0 olur.
- `locked_until` gelecekteyse giriş kilitlidir. Geçmişte kalan değer kilit sayılmaz.

**Enum değerleri**

| Alan | Değer | Anlamı |
|---|---|---|
| role | `PLAYER` | Oyuncu |
| | `OWNER` | İşletme sahibi |
| | `EMPLOYEE` | Çalışan |
| | `ADMIN` | Sistem yöneticisi |
| status | `UNVERIFIED` | E-postası doğrulanmamış |
| | `ACTIVE` | Aktif |
| | `PASSIVE` | Davetle açılmış, işletmeden çıkarılmış çalışan |

**İndeksler**

- Benzersiz: `email`
- Koşullu benzersiz: `phone`, `status <> 'UNVERIFIED'` iken (FR-01). Pasif ve askıdaki hesabın numarası dolu sayılır.

**İlişki (FK):** Yok.

### 3.2 `sessions` (Session)

Açık oturumları ve oturumun açıldığı telefonun bildirim anahtarını tutar.

**Gereksinimler:** FR-05, 06, 14, 56, 61, 67

| Alan | Tür | Zorunlu |
|---|---|---|
| user_id | bigint | ✓ |
| token_hash | char(64) | ✓ |
| last_used_at | timestamptz | ✓ |
| fcm_token | varchar(512) | — |

**Alanlar**

- `last_used_at` 30 günlük kullanılmama süresinin başlangıcıdır.
- `fcm_token` telefona bildirim göndermek için kullanılan [FCM anahtarıdır](03-technical-architecture.md#bildirim). Kullanıcı bildirime izin vermediyse boştur.
- Oturum kapanınca satır silinir. 30 gün kullanılmayan oturumu temizlik siler.

**İndeksler**

- Benzersiz: `token_hash`
- Koşullu benzersiz: `fcm_token`, doluyken. Aynı telefonda başka hesap açılınca anahtar yeni oturuma geçer.
- `user_id`

**İlişki (FK):** `user_id` → `users`

### 3.3 `verification_codes` (VerificationCode)

E-posta doğrulama ve parola sıfırlama kodlarını tutar.

**Gereksinimler:** FR-01, 04, 05

| Alan | Tür | Zorunlu |
|---|---|---|
| user_id | bigint | ✓ |
| purpose | enum | ✓ |
| code_hash | varchar(100) | ✓ |
| attempt_count | smallint, varsayılan 0 | ✓ |
| expires_at | timestamptz | ✓ |
| pending_full_name | varchar(100) | — |
| pending_phone | varchar(13) | — |
| pending_password_hash | varchar(100) | — |
| pending_role | enum (`PLAYER`, `OWNER`) | — |

**Alanlar**

- `attempt_count` yanlış deneme sayısıdır; 5 olunca kod geçersizdir.
- `pending_...` alanları yalnız pasif hesap yeniden kaydolurken birlikte dolar. Formdaki bilgiler burada bekler, kod doğrulanınca `users` tablosuna aktarılır; o ana kadar hesap değişmez. Doğrulanmamış hesabın yeni bilgileri bu alanlara değil, doğrudan `users` tablosuna yazılır.
- Yeni kod istenince aynı satır yenilenir; `created_at` son kodun zamanıdır ve 60 saniyelik bekleme ondan hesaplanır.
- Süresi geçen satırları temizlik siler.

**Enum değerleri**

| Alan | Değer | Anlamı |
|---|---|---|
| purpose | `EMAIL_VERIFICATION` | Kayıtta e-posta doğrulama |
| | `PASSWORD_RESET` | Parola sıfırlama |

**İndeksler**

- Benzersiz: (`user_id`, `purpose`)

**İlişki (FK):** `user_id` → `users`

## 4. İşletme

### 4.1 `provinces` (Province)

İl listesini tutar; 81 il Flyway ile yüklenir.

**Gereksinimler:** FR-11, 22, 50

| Alan | Tür | Zorunlu |
|---|---|---|
| name | varchar(50) | ✓ |

**İndeksler**

- Benzersiz: `name`

**İlişki (FK):** Yok.

### 4.2 `districts` (District)

Her ilin ilçelerini tutar; Flyway ile yüklenir.

**Gereksinimler:** FR-11, 22, 50

| Alan | Tür | Zorunlu |
|---|---|---|
| province_id | bigint | ✓ |
| name | varchar(50) | ✓ |

**İndeksler**

- Benzersiz: (`province_id`, `name`)

**İlişki (FK):** `province_id` → `provinces`

### 4.3 `businesses` (Business)

İşletme bilgilerini ve işletmenin başvuru durumunu tutar.

**Gereksinimler:** FR-11, 12, 23, 68, 75

| Alan | Tür | Zorunlu |
|---|---|---|
| owner_id | bigint | ✓ |
| district_id | bigint | ✓ |
| name | varchar(150) | ✓ |
| phone | varchar(13) | ✓ |
| address | varchar(500) | ✓ |
| tax_number | varchar(30) | ✓ |
| status | enum | ✓ |
| rejection_reason | varchar(500) | `REJECTED` iken ✓ |
| submitted_at | timestamptz | ✓ |
| decided_at | timestamptz | `PENDING` dışında ✓ |

**Alanlar**

- `district_id`: İl ayrıca saklanmaz, ilçeden bulunur.
- `tax_number` yalnız rakamdır; bu `CHECK` ile de korunur.
- `submitted_at` başvurunun son gönderilme zamanıdır; reddedilen başvuru yeniden gönderilince yenilenir.
- `decided_at` yöneticinin son kararının zamanıdır. Reddedilen başvuru yeniden gönderilince `status` `PENDING` olur, `rejection_reason` ve `decided_at` boşaltılır. `PENDING` iken satırdaki bilgiler değişmez (FR-12).

**Enum değerleri**

| Alan | Değer | Anlamı |
|---|---|---|
| status | `PENDING` | Yöneticinin kararını bekliyor |
| | `APPROVED` | Onaylandı |
| | `REJECTED` | Reddedildi |

**İndeksler**

- Benzersiz: `owner_id` (bir sahibin tek işletmesi)
- Koşullu benzersiz: `tax_number`, `status <> 'REJECTED'` iken
- `district_id`
- (`status`, `submitted_at`): yöneticinin bekleyen başvuru listesi

**İlişkiler (FK):** `owner_id` → `users`, `district_id` → `districts`

### 4.4 `invitations` (Invitation)

Sahibin tek seferde açtığı çalışan davetini ve kontenjanını tutar.

**Gereksinimler:** FR-13, 66, 70

| Alan | Tür | Zorunlu |
|---|---|---|
| business_id | bigint | ✓ |
| wanted_count | smallint | ✓ |
| expires_at | timestamptz | ✓ |

**Alanlar**

- `wanted_count` aranan çalışan sayısıdır; davet edilen kişi sayısı değildir.
- Davet kabul edilirken, kodu denenirken, yenilenirken veya bir kişinin daveti iptal edilirken bu satır kilitlenir; son yeri tek kişi alır (FR-66).

**İndeksler**

- `business_id`

**İlişki (FK):** `business_id` → `businesses`

### 4.5 `invitation_recipients` (InvitationRecipient)

Bir davetin gönderildiği kişileri ve her birinin kodunu tutar.

**Gereksinimler:** FR-13, 66, 67

| Alan | Tür | Zorunlu |
|---|---|---|
| invitation_id | bigint | ✓ |
| full_name | varchar(100) | ✓ |
| email | varchar(254) | ✓ |
| code_hash | varchar(100) | ✓ |
| attempt_count | smallint, varsayılan 0 | ✓ |
| code_sent_at | timestamptz | — |
| accepted_at | timestamptz | — |
| cancelled_at | timestamptz | — |

**Alanlar**

- `email` küçük harfe çevrilerek saklanır.
- `attempt_count` yanlış deneme sayısıdır; 5 olunca kod geçersizdir. Sahip yeni kod gönderince `code_hash` yenilenir ve sayı sıfırlanır; davetin bitişi değişmez.
- `code_sent_at` kişinin şimdiki kodunun e-postayla gönderildiği andır. Kod kaydedilirken boştur, e-posta gidince dolar; boşsa kişi "kod gitmedi" sayılır (FR-13). Kodun geçerliliğini etkilemez.
- Aynı e-postaya birden çok işletmeden davet gelebilir. Girilen kod, e-postanın süresi dolmamış bütün davetlerinde aranır; hiçbiriyle eşleşmezse hepsinde yanlış deneme sayılır.
- `accepted_at` doluysa kişi kontenjandan yer almıştır. Kontenjan bu alanla sayılır; kişi sonradan işten çıkarılsa da alan boşaltılmaz, bu yüzden yeri eski davetle doldurulamaz (FR-14).
- `cancelled_at` doluysa sahip yalnız bu kişinin davetini iptal etmiştir ve kod artık geçersizdir. `accepted_at` ile birlikte dolu olamaz.

**İndeksler**

- Benzersiz: (`invitation_id`, `email`)
- `email`

**İlişki (FK):** `invitation_id` → `invitations`

### 4.6 `employees` (Employee)

Hangi kullanıcının hangi işletmede, ne zaman çalıştığını tutar.

**Gereksinimler:** FR-14, 66, 67

| Alan | Tür | Zorunlu |
|---|---|---|
| business_id | bigint | ✓ |
| user_id | bigint | ✓ |
| invitation_recipient_id | bigint | ✓ |
| ended_at | timestamptz | — |

**Alanlar**

- `invitation_recipient_id` kişinin hangi davetle işe girdiğini gösterir.
- `ended_at` boşsa kişi hâlâ çalışıyordur. Çıkarılınca satır silinmez, bu alan dolar. Yeniden işe girerse yeni satır açılır.

**İndeksler**

- Benzersiz: `invitation_recipient_id`
- Koşullu benzersiz: `user_id`, `ended_at IS NULL` iken (çalışan tek işletmeye bağlıdır)
- `business_id`

**İlişkiler (FK):** `business_id` → `businesses`, `user_id` → `users`, `invitation_recipient_id` → `invitation_recipients`

## 5. Saha

### 5.1 `pitches` (Pitch)

Sahaları, özelliklerini ve fiyatlarını tutar.

**Gereksinimler:** FR-15, 17, 18, 21, 22

| Alan | Tür | Zorunlu |
|---|---|---|
| business_id | bigint | ✓ |
| name | varchar(100) | ✓ |
| description | varchar(1000) | — |
| is_covered | boolean | ✓ |
| players_per_side | smallint (5–11) | ✓ |
| has_shower | boolean, varsayılan false | ✓ |
| has_parking | boolean, varsayılan false | ✓ |
| weekday_day_price | numeric(10,2) | — |
| weekday_evening_price | numeric(10,2) | — |
| weekend_day_price | numeric(10,2) | — |
| weekend_evening_price | numeric(10,2) | — |
| evening_start_hour | smallint (0–23) | — |
| is_published | boolean, varsayılan false | ✓ |

**Alanlar**

- `is_covered`: `true` kapalı saha, `false` açık sahadır.
- `players_per_side` bir takımdaki oyuncu sayısıdır; 7, "7'ye 7" demektir.
- Dört fiyat ve `evening_start_hour` boş olabilir, çünkü çalışan bunları giremez ve sahip sonradan girebilir. Biri bile boşsa saha oyunculara görünmez (FR-17) ve telefon rezervasyonu girilemez (FR-30).
- `evening_start_hour` akşam fiyatının başladığı saattir.
- `is_published` sahibin yayında tutma seçimidir; yeni sahada `false`tur (FR-15). `false` iken telefon rezervasyonu da girilemez (FR-30). Tek başına görünürlük demek değildir. Saha ancak yayındaysa, fiyatları tamsa, işletmesi onaylıysa ve sahibi askıda değilse oyunculara görünür.

**İndeksler**

- `business_id`

**İlişki (FK):** `business_id` → `businesses`

### 5.2 `pitch_photos` (PitchPhoto)

Saha fotoğraflarını ve küçük kopyalarını tutar.

**Gereksinimler:** FR-15

| Alan | Tür | Zorunlu |
|---|---|---|
| pitch_id | bigint | ✓ |
| sort_order | smallint (1–5) | ✓ |
| image | bytea | ✓ |
| thumbnail | bytea | ✓ |

**Alanlar**

- `sort_order` fotoğrafın ekrandaki sırasıdır; 1'den başlar, arada boşluk kalmaz ve 1 numaralı fotoğraf kapaktır. Kapak yapılan fotoğraf başa geçer, diğerlerinin sırası korunur. 1–5 sınırı ve benzersizlik birlikte, saha başına en çok 5 fotoğraf kuralını korur.
- Fotoğraf değişince eski satır silinir, yenisi eklenir; yeni `id` ile adres de değişir.

**İndeksler**

- Benzersiz: (`pitch_id`, `sort_order`); kontrolü komutun sonunda yapılır (`DEFERRABLE INITIALLY IMMEDIATE`), böylece sıralar tek komutla kayar

**İlişki (FK):** `pitch_id` → `pitches`

### 5.3 `pitch_working_hours` (PitchWorkingHour)

Sahanın haftanın her günündeki çalışma saatlerini, geçmişi ve ileri tarihli değişiklikleriyle tutar.

**Gereksinimler:** FR-16, 18, 21, 25, 59

| Alan | Tür | Zorunlu |
|---|---|---|
| pitch_id | bigint | ✓ |
| day_of_week | smallint (1–7) | ✓ |
| open_hour | smallint (0–23) | Açık günde ✓ |
| close_hour | smallint (0–23) | Açık günde ✓ |
| valid_from | date | ✓ |

**Alanlar**

- `day_of_week`: 1 pazartesi, 7 pazardır.
- `open_hour` ve `close_hour` birlikte doludur veya birlikte `NULL`'dur. `NULL`, sahanın o gün tamamen kapalı olduğunu gösterir.
- `close_hour`, `open_hour`'dan küçükse kapanış ertesi gündür: 16 ve 2, 16:00-02:00 demektir. İkisi eşitse saha 24 saat açıktır. Gece yarısı kapanış 0 yazılır.
- `valid_from` kaydın geçerli olduğu ilk gündür. Bir tarihte, o güne ait kayıtlardan `valid_from` değeri o tarihi geçmeyen en yenisi geçerlidir. Değişiklik eski kaydı silmez, yeni kayıt ekler; geçmiş raporlar bu yüzden değişmez. Aynı gün için aynı başlangıç tarihli kayıt varsa yenisi eklenmez, o kayıt güncellenir.

Örnek: Aynı sahanın pazartesi kayıtları.

| open_hour | close_hour | valid_from | Sonuç |
|---|---|---|---|
| 10 | 0 | 2027-01-01 | 1 Ocak'tan 28 Şubat'a kadar 10:00-00:00 |
| 16 | 2 | 2027-03-01 | 1 Mart'tan itibaren 16:00-02:00 |

**İndeksler**

- Benzersiz: (`pitch_id`, `day_of_week`, `valid_from`)

**İlişki (FK):** `pitch_id` → `pitches`

### 5.4 `slot_closures` (SlotClosure)

Sahip veya çalışanın kapattığı saatleri tutar.

**Gereksinimler:** FR-14, 20, 21, 59

| Alan | Tür | Zorunlu |
|---|---|---|
| pitch_id | bigint | ✓ |
| starts_at | timestamptz | ✓ |
| closed_by_user_id | bigint | ✓ |
| closed_by_name | varchar(100) | ✓ |

**Alanlar**

- `starts_at` kapatılan 1 saatin başlangıcıdır; tam saat olması `CHECK` ile korunur. Her satır tek saattir; üç saat kapatmak üç satırdır.
- Saat yeniden açılınca satır silinir.

**İndeksler**

- Benzersiz: (`pitch_id`, `starts_at`)

**İlişkiler (FK):** `pitch_id` → `pitches`, `closed_by_user_id` → `users`

### 5.5 `favorites` (Favorite)

Oyuncuların favori sahalarını tutar.

**Gereksinimler:** FR-24

| Alan | Tür | Zorunlu |
|---|---|---|
| user_id | bigint | ✓ |
| pitch_id | bigint | ✓ |

**İndeksler**

- Benzersiz: (`user_id`, `pitch_id`)
- `pitch_id`

**İlişkiler (FK):** `user_id` → `users`, `pitch_id` → `pitches`

## 6. Rezervasyon ve ödeme

### 6.1 `bookings` (Booking)

Ödeme için ayrılan saatleri, uygulamadan yapılan rezervasyonları ve telefon rezervasyonlarını tutar.

**Gereksinimler:** FR-14, 18, 19, 21, 25, 26, 27, 28, 30, 31, 36, 41, 42, 43, 59, 60, 69

| Alan | Tür | Zorunlu |
|---|---|---|
| pitch_id | bigint | ✓ |
| source | enum | ✓ |
| status | enum | ✓ |
| starts_at | timestamptz | ✓ |
| price | numeric(10,2) | ✓ |
| player_id | bigint | `APP` ise ✓ |
| hold_expires_at | timestamptz | `APP` ise ✓ |
| customer_name | varchar(100) | `PHONE` ise ✓ |
| customer_phone | varchar(13) | `PHONE` ise ✓ |
| created_by_user_id | bigint | `PHONE` ise ✓ |
| created_by_name | varchar(100) | `PHONE` ise ✓ |
| cancelled_at | timestamptz | `CANCELLED` ise ✓ |
| cancelled_by_user_id | bigint | `CANCELLED` ise ✓ |
| cancelled_by_name | varchar(100) | `CANCELLED` ise ✓ |
| cancelled_by_role | enum | `CANCELLED` ise ✓ |
| cancel_reason | varchar(500) | Oyuncu dışındaki iptalde ✓ |

**Alanlar**

- `starts_at` tam saattir; bu `CHECK` ile de korunur. Bitiş saklanmaz; her zaman başlangıçtan 1 saat sonradır.
- `price` saatin ayrıldığı veya telefon rezervasyonunun girildiği andaki fiyattır; sonraki fiyat değişikliğinden etkilenmez.
- `hold_expires_at` ödeme için ayrılan 5 dakikanın bitişidir. Bu zaman geçtiyse `status` hâlâ `HELD` olsa bile saat boş sayılır. Rezervasyon kesinleştikten sonra anlamı kalmaz.
- `customer_name` ve `customer_phone` yalnız telefon rezervasyonundadır. Uygulamadan yapılan rezervasyonda müşteri bilgisi `player_id` ile `users` tablosundan okunur.
- `created_by_...` telefon rezervasyonunu giren sahip veya çalışandır.
- `cancelled_by_role` iptal edenin o günkü rolüdür; rol sonradan değişebildiği için ayrıca saklanır.

**Enum değerleri**

| Alan | Değer | Anlamı |
|---|---|---|
| source | `APP` | Oyuncu uygulamadan yaptı |
| | `PHONE` | Sahip veya çalışan, telefonla arayan müşteri için girdi |
| status | `HELD` | Ödeme için ayrıldı |
| | `CONFIRMED` | Kesinleşti |
| | `CANCELLED` | Kesinleştikten sonra iptal edildi |
| | `EXPIRED` | Süresinde ödenmedi veya oyuncu ödemeden bıraktı, saat boşaldı |
| cancelled_by_role | `PLAYER`, `OWNER`, `EMPLOYEE`, `ADMIN` | `users.role` ile aynı |

Telefon rezervasyonu doğrudan `CONFIRMED` olarak açılır. `HELD` kaydın süresi geçtiyse kayıt `EXPIRED` sayılır; takvimi değiştiren bir işlem kaydı `EXPIRED` yapar. Süresi dolan ayırmalar ve reddedilmiş ödeme denemeleri silinmez.

**İndeksler**

- Koşullu benzersiz: (`pitch_id`, `starts_at`), `status IN ('HELD', 'CONFIRMED')` iken (aynı saat iki kez verilemez)
- Koşullu benzersiz: `player_id`, `status = 'HELD'` iken (oyuncu aynı anda tek saat ayırır)
- (`pitch_id`, `starts_at`): takvim ve raporlar
- (`player_id`, `starts_at`): oyuncunun rezervasyonları

**İlişkiler (FK):** `pitch_id` → `pitches`; `player_id`, `created_by_user_id`, `cancelled_by_user_id` → `users`

### 6.2 `payments` (Payment)

Her ödeme denemesini ve sonucunu tutar; kart bilgisi tutmaz.

**Gereksinimler:** FR-34, 35, 36, 37, 38, 39, 60

| Alan | Tür | Zorunlu |
|---|---|---|
| booking_id | bigint | ✓ |
| request_id | uuid | ✓ |
| amount | numeric(10,2) | ✓ |
| status | enum | ✓ |
| decline_reason | enum | `DECLINED` ise ✓ |

**Alanlar**

- `request_id` uygulamanın her deneme için ürettiği UUID'dir. Aynı değer yeniden gelirse yeni ödeme alınmaz, ilk sonuç döner.

**Enum değerleri**

| Alan | Değer | Anlamı |
|---|---|---|
| status | `SUCCEEDED` | Ödeme alındı |
| | `DECLINED` | Kart reddedildi |
| decline_reason | `INSUFFICIENT_FUNDS` | Bakiye yetersiz |
| | `CARD_DECLINED` | Kart reddedildi |
| | `NOT_TEST_CARD` | Tanımlı test kartı değil |

**İndeksler**

- Benzersiz: `request_id`
- Koşullu benzersiz: `booking_id`, `status = 'SUCCEEDED'` iken (tek başarılı ödeme)
- `booking_id`

**İlişki (FK):** `booking_id` → `bookings`

### 6.3 `refunds` (Refund)

İptal edilen rezervasyonların iadelerini tutar.

**Gereksinimler:** FR-41, 42, 44, 60, 69

| Alan | Tür | Zorunlu |
|---|---|---|
| payment_id | bigint | ✓ |
| amount | numeric(10,2) | ✓ |

**Alanlar**

- İade tarihi `created_at` alanıdır; iade iptalle aynı transaction'da yazılır.
- Telefon rezervasyonunun ödemesi olmadığı için iadesi de yoktur.

**İndeksler**

- Benzersiz: `payment_id` (aynı ödeme iki kez iade edilemez)

**İlişki (FK):** `payment_id` → `payments`

## 7. Yorum

### 7.1 `reviews` (Review)

Oyuncunun bir rezervasyon için verdiği puanı ve yorumu tutar.

**Gereksinimler:** FR-22, 45, 46, 63

| Alan | Tür | Zorunlu |
|---|---|---|
| booking_id | bigint | ✓ |
| rating | smallint (1–5) | ✓ |
| comment | varchar(500) | ✓ |
| removed_at | timestamptz | — |

**Alanlar**

- Yazan oyuncu ve saha ayrıca saklanmaz, rezervasyondan bulunur.
- `removed_at` doluysa yönetici yorumu kaldırmıştır. Satır silinmez; yorum ve altındaki cevaplar görünmez, puan ortalamaya girmez.
- Ortalama puan ve yorum sayısı saklanmaz, kaldırılmamış yorumlardan hesaplanır.

**İndeksler**

- Benzersiz: `booking_id` (rezervasyon başına bir değerlendirme; yorum kaldırılsa da yenisi yazılamaz)

**İlişki (FK):** `booking_id` → `bookings`

### 7.2 `review_replies` (ReviewReply)

Yorumların altına yazılan cevapları tutar.

**Gereksinimler:** FR-46, 47, 63

| Alan | Tür | Zorunlu |
|---|---|---|
| review_id | bigint | ✓ |
| author_id | bigint | ✓ |
| is_business_reply | boolean | ✓ |
| text | varchar(500) | ✓ |
| removed_at | timestamptz | — |

**Alanlar**

- `review_id` her zaman ana yorumdur. Cevaba cevap yazılamadığı için başka cevaba bağlanan alan yoktur.
- `is_business_reply` cevabın işletme adına yazıldığını gösterir.
- `removed_at` doluysa yönetici cevabı kaldırmıştır; satır silinmez.

**İndeksler**

- (`review_id`, `created_at`)

**İlişkiler (FK):** `review_id` → `reviews`, `author_id` → `users`

### 7.3 `complaints` (Complaint)

Yorum, cevap ve ilan şikâyetlerini ve sonuçlarını tutar.

**Gereksinimler:** FR-14, 62, 63

| Alan | Tür | Zorunlu |
|---|---|---|
| reporter_id | bigint | ✓ |
| reporter_name | varchar(100) | ✓ |
| review_id | bigint | Üçünden tam biri ✓ |
| reply_id | bigint | Üçünden tam biri ✓ |
| ad_id | bigint | Üçünden tam biri ✓ |
| reason | enum | ✓ |
| description | varchar(300) | — |
| result | enum | — |
| resolved_at | timestamptz | `result` doluysa ✓ |

**Alanlar**

- `review_id`, `reply_id` ve `ad_id` şikâyet edilen içeriği gösterir.
- `result` ve `resolved_at` birlikte dolar; ikisi de boşsa şikâyet yöneticiyi bekliyordur.

**Enum değerleri**

| Alan | Değer | Anlamı |
|---|---|---|
| reason | `INSULT` | Hakaret |
| | `SPAM` | Spam |
| | `MISLEADING` | Yanıltıcı bilgi |
| | `OTHER` | Diğer |
| result | `CONTENT_REMOVED` | İçerik veya şikâyet edilen cevabın bağlı olduğu yorum kaldırıldı |
| | `REJECTED` | Şikâyet reddedildi, içeriğe dokunulmadı |

**İndeksler**

- Benzersiz: (`reporter_id`, `review_id`), (`reporter_id`, `reply_id`), (`reporter_id`, `ad_id`). Boş değerler birbirine eşit sayılmaz; aynı kişi aynı içeriği bir kez şikâyet eder.
- `review_id`, `reply_id` ve `ad_id` (ayrı ayrı): içerik kaldırılınca bekleyen şikâyetlerin kapatılması
- Koşullu: `created_at`, `result IS NULL` iken (bekleyen şikâyetler)

**İlişkiler (FK):** `reporter_id` → `users`, `review_id` → `reviews`, `reply_id` → `review_replies`, `ad_id` → `player_ads`

## 8. Oyuncu ilanı

### 8.1 `player_ads` (PlayerAd)

Oyuncunun, kesinleşmiş rezervasyonu için açtığı oyuncu arama ilanını tutar.

**Gereksinimler:** FR-48, 50, 54, 55, 63, 71, 72, 73

| Alan | Tür | Zorunlu |
|---|---|---|
| booking_id | bigint | ✓ |
| note | varchar(500) | — |
| status | enum | ✓ |
| close_reason | enum | `CLOSED` ise ✓ |

**Alanlar**

- İlan sahibi, saha, tarih ve saat saklanmaz, rezervasyondan bulunur.
- Maça 30 dakika kala olan kapanma `status` alanına yazılmaz; rezervasyonun saatinden hesaplanır.

**Enum değerleri**

| Alan | Değer | Anlamı |
|---|---|---|
| status | `OPEN` | Açık |
| | `FULL` | Bütün satırları doldu; yer boşalırsa yeniden `OPEN` olur |
| | `CLOSED` | Kalıcı kapandı, yeniden açılmaz |
| close_reason | `OWNER` | İlan sahibi kapattı |
| | `BOOKING_CANCELLED` | Rezervasyon iptal edildi |
| | `SUSPENDED` | İlan sahibinin hesabı askıya alındı |
| | `REMOVED` | Yönetici kaldırdı; ilan önceden kapandıysa eski nedenin yerine yazılır |

**İndeksler**

- Koşullu benzersiz: `booking_id`, `status IN ('OPEN', 'FULL')` iken
- `booking_id`

**İlişki (FK):** `booking_id` → `bookings`

### 8.2 `ad_positions` (AdPosition)

İlandaki aranan oyuncu satırlarını tutar.

**Gereksinimler:** FR-48, 49, 50, 51, 52

| Alan | Tür | Zorunlu |
|---|---|---|
| ad_id | bigint | ✓ |
| needed_count | smallint | ✓ |
| position | enum | ✓ |
| level | enum | ✓ |
| fee_per_person | numeric(10,2) | ✓ |

**Alanlar**

- `needed_count` bu satırda aranan toplam oyuncu sayısıdır, 1-10 arasındadır (FR-48); oyuncu kabul edilince azalmaz. Kalan yer, kabul edilmiş istekler sayılarak bulunur. İstek veya kalan yer değişirken ilanın `player_ads` satırı kilitlenir.
- `fee_per_person` yalnız bilgidir, uygulama tahsil etmez. 0 olabilir, eksi olamaz (FR-49).

**Enum değerleri**

| Alan | Değer | Anlamı |
|---|---|---|
| position | `GOALKEEPER` | Kaleci |
| | `DEFENDER` | Defans |
| | `MIDFIELDER` | Orta saha |
| | `FORWARD` | Forvet |
| | `ANY` | Fark etmez |
| level | `BEGINNER` | Başlangıç |
| | `INTERMEDIATE` | Orta |
| | `ADVANCED` | İyi |

**İndeksler**

- Benzersiz: (`id`, `ad_id`); `join_requests` tablosundaki iki alanlı bağlantı bunu gerektirir
- `ad_id`

**İlişki (FK):** `ad_id` → `player_ads`

### 8.3 `join_requests` (JoinRequest)

Oyuncuların ilan satırlarına gönderdiği katılma isteklerini tutar.

**Gereksinimler:** FR-51, 52, 53, 54, 55, 67, 71, 72, 73

| Alan | Tür | Zorunlu |
|---|---|---|
| ad_id | bigint | ✓ |
| ad_position_id | bigint | ✓ |
| player_id | bigint | ✓ |
| status | enum | ✓ |
| status_changed_at | timestamptz | ✓ |

**Alanlar**

- `ad_id` satırdan da bulunabilir; aynı ilana ikinci isteği veritabanında engellemek için ayrıca saklanır. İki alanlı bağlantı, satırın gerçekten o ilana ait olmasını sağlar.
- Telefon numaraları yalnız `status` `ACCEPTED` iken iki tarafa görünür.

**Enum değerleri**

| Alan | Değer | Anlamı |
|---|---|---|
| status | `PENDING` | Cevap bekliyor |
| | `ACCEPTED` | Kabul edildi, oyuncu maça katılıyor |
| | `REJECTED` | İlan sahibi reddetti |
| | `WITHDRAWN` | Oyuncu, cevaplanmamış isteğini geri çekti |
| | `LEFT` | Oyuncu, kabul edildikten sonra vazgeçti |
| | `REMOVED` | İlan sahibi, kabul ettiği oyuncuyu çıkardı |
| | `DROPPED` | İlan kapandığı veya oyuncu askıya alındığı için cevaplanmadan düştü |

Maça 30 dakika kala düşen istekte `status` `PENDING` kalabilir; istek, rezervasyonun saatine bakılarak düşmüş sayılır. `ACCEPTED` istek, rezervasyon iptal edilse de `ACCEPTED` kalır; maçın iptali rezervasyonun durumundan anlaşılır.

**İndeksler**

- Benzersiz: (`ad_id`, `player_id`)
- (`ad_position_id`, `status`)
- (`player_id`, `status`)

**İlişkiler (FK):** (`ad_position_id`, `ad_id`) → `ad_positions` (`id`, `ad_id`), `player_id` → `users`

## 9. Bildirim

### 9.1 `notifications` (Notification)

Kullanıcının Bildirimler ekranında gördüğü kayıtları tutar.

**Gereksinimler:** FR-56, 57, 58

| Alan | Tür | Zorunlu |
|---|---|---|
| user_id | bigint | ✓ |
| type | enum | ✓ |
| title | varchar(150) | ✓ |
| body | varchar(500) | ✓ |
| target_type | enum | ✓ |
| target_id | bigint | ✓ |
| read_at | timestamptz | — |

**Alanlar**

- `user_id` bildirimi alan kişidir. Olay birden çok kişiyi ilgilendiriyorsa her kişi için ayrı satır yazılır.
- `title` ve `body` türe göre yazılır; metinleri [arayüz dokümanındaki](05-ui-ux-guidelines.md) Ekran 6'dadır.
- `target_type` ve `target_id` bildirime dokununca açılacak kaydı gösterir. `target_id` farklı tabloları gösterebildiği için FK değildir.
- `read_at` boşsa bildirim okunmamıştır; ne zaman dolduğu FR-57'dedir. Dolu değer sonradan değişmez.

**Enum değerleri: `type`**

| Değer | Alıcı | Olay | target_type |
|---|---|---|---|
| `BOOKING_CONFIRMED` | Oyuncu | Rezervasyon kesinleşti | `BOOKING` |
| `BOOKING_CANCELLED` | Oyuncu | İşletme veya yönetici iptal etti | `BOOKING` |
| `REFUND_ISSUED` | Oyuncu | İade yapıldı | `BOOKING` |
| `REVIEW_REPLIED` | Oyuncu | Yorumuna başkası cevap yazdı | `REVIEW` |
| `JOIN_REQUEST_RECEIVED` | İlan sahibi | Yeni istek geldi | `AD` |
| `PARTICIPANT_LEFT` | İlan sahibi | Kabul edilen oyuncu vazgeçti | `AD` |
| `JOIN_REQUEST_ACCEPTED` | İstek gönderen | İstek kabul edildi | `AD` |
| `JOIN_REQUEST_REJECTED` | İstek gönderen | İstek reddedildi | `AD` |
| `PARTICIPANT_REMOVED` | İstek gönderen | İlan sahibi, kabul ettiği oyuncuyu çıkardı | `AD` |
| `AD_CANCELLED` | İstek gönderen, kapanma türüne göre (FR-58) | İlan kapandı: rezervasyon iptali, sahibin kapatması, askı veya kaldırma | `AD` |
| `NEW_BOOKING` | Sahip ve çalışan | Uygulamadan yeni rezervasyon yapıldı | `BOOKING` |
| `BOOKING_CANCELLED_FOR_BUSINESS` | Sahip ve çalışan | Oyuncu veya yönetici iptal etti | `BOOKING` |
| `APPLICATION_DECIDED` | Sahip | Başvuru sonuçlandı | `BUSINESS` |
| `NEW_REVIEW` | Sahip | Yeni yorum yapıldı | `REVIEW` |

**Enum değerleri: `target_type`**

| Değer | `target_id` hangi tabloyu gösterir |
|---|---|
| `BOOKING` | `bookings` |
| `AD` | `player_ads` |
| `REVIEW` | `reviews` |
| `BUSINESS` | `businesses` |

**İndeksler**

- (`user_id`, `created_at`): bildirim listesi
- Koşullu: `user_id`, `read_at IS NULL` iken (okunmamış sayısı)

**İlişki (FK):** `user_id` → `users`

## 10. Tabloda karşılığı olmayan gereksinimler

Bunlar veri saklamaz; backend veya ekran kuralıdır:

| FR | Konu |
|---|---|
| FR-03 | Parola kuralı |
| FR-09, 10 | Girişsiz erişim ve yetki kontrolü |
| FR-29 | İptal edilemez uyarısının onaylanması |
| FR-32, 33, 40 | Ödeme formu ve uyarısı |
| FR-64, 65 | Ekran durumları ve ekran boyutları |
| FR-74 | Tema seçimi; telefonda saklanır |
