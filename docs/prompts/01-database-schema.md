# [01] Veritabanı Şeması

## 1. Amaç ve kapsam

- **Hedef:** Backend ilk açılışında 24 tabloyu ve 81 ilin 973 ilçesini kurar. Her tablonun entity'si ve repository'si hazırdır; Hibernate şemayı hatasız doğrular. Adlar Türkçe kurala göre aranır ve sıralanır.
- **Karşılanan gereksinimler:** Tek başına hiçbiri; bütün modüllerin veri zeminini kurar. FR-22'deki harf ve alfabe kuralının veritabanı tarafı buradadır.
- **Kapsam dışı:**
  - Repository sorguları → sorguyu kullanan prompt yazar
  - Hata cevapları ve kısıt ihlalinin 409'a çevrilmesi → 02
  - Şemanın Neon'da denenmesi → 03
  - İlk yöneticinin oluşturulması → 06
  - İl ve ilçe listesinin API'si → 09

## 2. Ön koşullar ve ilişkiler

- **Önce bitmesi gerekenler:** `docs/prompts/00-project-setup.md`
- **Diğer modüllerden kullandıkları:** 00 → yerel PostgreSQL, `application.properties`, `TestcontainersConfiguration`
- **Diğer modüllere verdikleri:**
  - Bütün backend prompt'ları → entity'ler, enum'lar, repository'ler
  - 02 → hata koduna çevrilecek kısıt ve indeks adları
  - 09, 17, 32 → `TurkishText.searchKey` ve Türk alfabesiyle sıralanan ad sütunları

## 3. Önce oku

| Doküman | Bölüm |
|---|---|
| [docs/04](../04-database-design.md) | Tamamı |
| [docs/03](../03-technical-architecture.md) | 3. Klasörler, 4. Katman kuralları (Backend), 5. API ve hata kuralları (zaman ve para), 7. Takvim ve süreler |
| [docs/02](../02-functional-requirements.md) | FR-22 |

## 4. Dosyalar

| Yol | Durum | İçerik |
|---|---|---|
| `backend/src/main/resources/db/migration/V1__account.sql` | yeni | docs/04, 3. bölüm |
| `backend/src/main/resources/db/migration/V2__business.sql` | yeni | docs/04, 4. bölüm |
| `backend/src/main/resources/db/migration/V3__pitch.sql` | yeni | docs/04, 5. bölüm |
| `backend/src/main/resources/db/migration/V4__booking.sql` | yeni | docs/04, 6. bölüm |
| `backend/src/main/resources/db/migration/V5__player_ad.sql` | yeni | docs/04, 8. bölüm |
| `backend/src/main/resources/db/migration/V6__review.sql` | yeni | docs/04, 7. bölüm |
| `backend/src/main/resources/db/migration/V7__notification.sql` | yeni | docs/04, 9. bölüm |
| `backend/src/main/resources/db/migration/V8__province_district_data.sql` | yeni | 81 il ve 973 ilçe |
| `backend/src/main/java/com/sahabul/entity/BaseEntity.java` | yeni | `id` ve `createdAt` |
| `backend/src/main/java/com/sahabul/entity/<Entity>.java` | yeni | 24 entity; adları docs/04'teki başlıklarda, parantez içindedir |
| `backend/src/main/java/com/sahabul/enums/<Enum>.java` | yeni | 5. bölümdeki 17 enum |
| `backend/src/main/java/com/sahabul/repository/<Entity>Repository.java` | yeni | 24 repository |
| `backend/src/main/java/com/sahabul/util/TurkishText.java` | yeni | Aranan metni hazırlayan yöntem |
| `backend/src/test/java/com/sahabul/util/TurkishTextTest.java` | yeni | Aranan metnin hazırlanması; Spring açmaz |
| `backend/src/test/java/com/sahabul/repository/SchemaTest.java` | yeni | Tablo, entity, il ve ilçe sayıları; `createdAt` |
| `backend/src/test/java/com/sahabul/repository/EnumConstraintTest.java` | yeni | Enum'ların veritabanıyla eşleşmesi |
| `backend/src/test/java/com/sahabul/repository/ConstraintTest.java` | yeni | Yanlış verinin reddedilmesi |
| `backend/src/test/java/com/sahabul/repository/TurkishSearchTest.java` | yeni | Türkçe arama ve sıralama |

`complaints` tablosu `player_ads` tablosuna bağlı olduğu için ilan dosyası (V5) yorum dosyasından (V6) önce gelir. İçine dosya giren klasörlerdeki `.gitkeep` silinir.

## 5. Teknik sözleşme

- **Paketler:** Yeni paket yok.
- **Ortam değişkenleri:** Yeni değişken yok.

### Migration

Alanlar, zorunluluklar, indeksler ve ilişkiler docs/04'ten birebir alınır. SQL'e çevirirken:

| docs/04'te | SQL'de |
|---|---|
| `id` | `bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY`; `provinces.id` yalnız `bigint PRIMARY KEY` |
| `created_at` | `timestamptz NOT NULL DEFAULT now()` |
| Enum alan | `varchar(40)` ve izin verilen değerleri sayan `CHECK` |
| Benzersiz | `UNIQUE` kısıtı; yalnız `pitch_photos`'ta sonuna `DEFERRABLE INITIALLY IMMEDIATE` eklenir |
| Koşullu benzersiz | `CREATE UNIQUE INDEX … WHERE …` |
| Diğer indeks, koşullu indeks | `CREATE INDEX`, `CREATE INDEX … WHERE …` |
| Türk alfabesiyle sıralanan ad | `COLLATE "tr-x-icu"` |
| İlişki (FK) | `FOREIGN KEY`; `ON DELETE` yazılmaz |
| Sınırı yazan sayı ("5–11", "eksi olamaz") | `CHECK` |

Kısıt ve indeks adları docs/04'ün 1. bölümündeki kurala uyar. Tek alanın `CHECK` adı alanın adını taşır (`ck_users_phone`). Birden çok alanı birlikte koruyan veya aynı alanın ikinci kısıtı olan `CHECK`'ler şu adları alır:

| Kısıt | Koruduğu kural |
|---|---|
| `ck_verification_codes_pending` | Dört `pending_...` alanı birlikte dolu veya birlikte boş |
| `ck_invitation_recipients_cancelled_at` | `accepted_at` ve `cancelled_at` birlikte dolu olamaz |
| `ck_pitch_working_hours_hours` | Açılış ve kapanış birlikte dolu veya birlikte boş |
| `ck_bookings_app` | `APP` ise `player_id` ve `hold_expires_at` dolu, değilse ikisi de boş |
| `ck_bookings_phone` | `PHONE` ise müşteri ve `created_by_...` alanları dolu, değilse hepsi boş |
| `ck_bookings_cancelled` | `CANCELLED` ise dört `cancelled_...` alanı dolu, değilse hepsi boş |
| `ck_payments_declined` | `decline_reason` yalnız `DECLINED` iken dolu |
| `ck_player_ads_closed` | `close_reason` yalnız `CLOSED` iken dolu |
| `ck_complaints_target` | `review_id`, `reply_id` ve `ad_id`'den tam biri dolu |
| `ck_complaints_resolved` | `result` ve `resolved_at` birlikte dolu veya birlikte boş |

### Entity

| Veritabanı | Java |
|---|---|
| `bigint` | `Long` |
| `smallint` | `int`, boş olabiliyorsa `Integer`; üstünde `@JdbcTypeCode(SqlTypes.SMALLINT)` |
| `char(64)` | `String`; üstünde `@JdbcTypeCode(SqlTypes.CHAR)` |
| `varchar` | `String` |
| Enum | Java enum'ı, `@Enumerated(EnumType.STRING)` |
| `timestamptz`, `date` | `Instant`, `LocalDate` |
| `numeric(10,2)` | `BigDecimal` |
| `boolean`, `uuid`, `bytea` | `boolean`, `UUID`, `byte[]` |

- **`BaseEntity`:** `@MappedSuperclass`. `id` veritabanında üretilir ve setter'ı yoktur. `createdAt` boşsa kayıttan önce `Instant.now()` ile dolar; setter'ı vardır, çünkü `verification_codes` bu alanı yeniler. `Province` dışındaki 23 entity bundan türer.
- **`Province`:** `id`'si üretilmez ve setter'ı yoktur; iller yalnız Flyway ile gelir.
- **Alan adları:** Sütun adının Java yazımıdır. `is_` ile başlayan sütunda ek düşer ve sütun adı `@Column(name = …)` ile verilir: `is_covered` → `covered`. İlişkide `_id` düşer: `created_by_user_id` → `createdByUser`.
- **İlişkiler:** Yalnız FK'nin bulunduğu taraf yazılır: `@ManyToOne(fetch = FetchType.LAZY)`; sütun koşulsuz benzersizse `@OneToOne(fetch = FetchType.LAZY)`. Karşı tarafa liste eklenmez. `JoinRequest`, `ad` ve `adPosition` alanlarını ayrı ayrı bağlar; ikisinin uyumunu veritabanındaki iki alanlı bağlantı korur.
- Zorunluluk ve uzunluk entity'de tekrar yazılmaz; şemanın tek sahibi Flyway'dir.

| Enum | Kullanan alan |
|---|---|
| `UserRole` | `users.role`, `bookings.cancelled_by_role`, `verification_codes.pending_role` |
| `UserStatus` | `users.status` |
| `CodePurpose` | `verification_codes.purpose` |
| `BusinessStatus` | `businesses.status` |
| `BookingSource`, `BookingStatus` | `bookings.source`, `bookings.status` |
| `PaymentStatus`, `DeclineReason` | `payments.status`, `payments.decline_reason` |
| `ComplaintReason`, `ComplaintResult` | `complaints.reason`, `complaints.result` |
| `AdStatus`, `AdCloseReason` | `player_ads.status`, `player_ads.close_reason` |
| `PlayerPosition`, `PlayerLevel` | `ad_positions.position`, `ad_positions.level` |
| `JoinRequestStatus` | `join_requests.status` |
| `NotificationType`, `NotificationTargetType` | `notifications.type`, `notifications.target_type` |

### Repository

Her biri `JpaRepository<<Entity>, Long>` arayüzünden türer ve boştur.

### Türkçe arama ve sıralama

- `TurkishText.searchKey(String)`: baştaki ve sondaki boşlukları atar, metni Türkçe kurala göre (`Locale.of("tr")`) küçük harfe çevirir. `null` için boş metin döner.
- Veritabanı tarafında ek iş yoktur: sütunun harf sırası `tr-x-icu` olduğu için `lower(ad)` ve `order by ad` Türkçe kurala kendiliğinden uyar.
- Sorgu biçimi:

  ```sql
  select b from Business b where locate(:key, lower(b.name)) > 0 order by b.name
  ```

  `:key`, `searchKey`'den gelir. `like` kullanılmaz; kullanıcının yazdığı `%` ve `_` joker sayılır. `lower(:key)` de yazılmaz; parametre sütunun harf kuralını taşımaz ve "I" yanlış çevrilir.

### API

Yok.

### İl ve ilçe listesi

`V8` bu listeden yazılır. Satırın başındaki sayı ilin plaka kodu ve `provinces.id` değeridir; parantezdeki sayı ilçe sayısıdır. Büyükşehir olmayan 51 ilin merkez ilçesinin adı "Merkez"dir.

```text
1 Adana (15): Aladağ, Ceyhan, Çukurova, Feke, İmamoğlu, Karaisalı, Karataş, Kozan, Pozantı, Saimbeyli, Sarıçam, Seyhan, Tufanbeyli, Yumurtalık, Yüreğir
2 Adıyaman (9): Besni, Çelikhan, Gerger, Gölbaşı, Kahta, Merkez, Samsat, Sincik, Tut
3 Afyonkarahisar (18): Başmakçı, Bayat, Bolvadin, Çay, Çobanlar, Dazkırı, Dinar, Emirdağ, Evciler, Hocalar, İhsaniye, İscehisar, Kızılören, Merkez, Sandıklı, Sinanpaşa, Sultandağı, Şuhut
4 Ağrı (8): Diyadin, Doğubayazıt, Eleşkirt, Hamur, Merkez, Patnos, Taşlıçay, Tutak
5 Amasya (7): Göynücek, Gümüşhacıköy, Hamamözü, Merkez, Merzifon, Suluova, Taşova
6 Ankara (25): Akyurt, Altındağ, Ayaş, Bala, Beypazarı, Çamlıdere, Çankaya, Çubuk, Elmadağ, Etimesgut, Evren, Gölbaşı, Güdül, Haymana, Kahramankazan, Kalecik, Keçiören, Kızılcahamam, Mamak, Nallıhan, Polatlı, Pursaklar, Sincan, Şereflikoçhisar, Yenimahalle
7 Antalya (19): Akseki, Aksu, Alanya, Demre, Döşemealtı, Elmalı, Finike, Gazipaşa, Gündoğmuş, İbradı, Kaş, Kemer, Kepez, Konyaaltı, Korkuteli, Kumluca, Manavgat, Muratpaşa, Serik
8 Artvin (9): Ardanuç, Arhavi, Borçka, Hopa, Kemalpaşa, Merkez, Murgul, Şavşat, Yusufeli
9 Aydın (17): Bozdoğan, Buharkent, Çine, Didim, Efeler, Germencik, İncirliova, Karacasu, Karpuzlu, Koçarlı, Köşk, Kuşadası, Kuyucak, Nazilli, Söke, Sultanhisar, Yenipazar
10 Balıkesir (20): Altıeylül, Ayvalık, Balya, Bandırma, Bigadiç, Burhaniye, Dursunbey, Edremit, Erdek, Gömeç, Gönen, Havran, İvrindi, Karesi, Kepsut, Manyas, Marmara, Savaştepe, Sındırgı, Susurluk
11 Bilecik (8): Bozüyük, Gölpazarı, İnhisar, Merkez, Osmaneli, Pazaryeri, Söğüt, Yenipazar
12 Bingöl (8): Adaklı, Genç, Karlıova, Kiğı, Merkez, Solhan, Yayladere, Yedisu
13 Bitlis (7): Adilcevaz, Ahlat, Güroymak, Hizan, Merkez, Mutki, Tatvan
14 Bolu (9): Dörtdivan, Gerede, Göynük, Kıbrıscık, Mengen, Merkez, Mudurnu, Seben, Yeniçağa
15 Burdur (11): Ağlasun, Altınyayla, Bucak, Çavdır, Çeltikçi, Gölhisar, Karamanlı, Kemer, Merkez, Tefenni, Yeşilova
16 Bursa (17): Büyükorhan, Gemlik, Gürsu, Harmancık, İnegöl, İznik, Karacabey, Keles, Kestel, Mudanya, Mustafakemalpaşa, Nilüfer, Orhaneli, Orhangazi, Osmangazi, Yenişehir, Yıldırım
17 Çanakkale (12): Ayvacık, Bayramiç, Biga, Bozcaada, Çan, Eceabat, Ezine, Gelibolu, Gökçeada, Lapseki, Merkez, Yenice
18 Çankırı (12): Atkaracalar, Bayramören, Çerkeş, Eldivan, Ilgaz, Kızılırmak, Korgun, Kurşunlu, Merkez, Orta, Şabanözü, Yapraklı
19 Çorum (14): Alaca, Bayat, Boğazkale, Dodurga, İskilip, Kargı, Laçin, Mecitözü, Merkez, Oğuzlar, Ortaköy, Osmancık, Sungurlu, Uğurludağ
20 Denizli (19): Acıpayam, Babadağ, Baklan, Bekilli, Beyağaç, Bozkurt, Buldan, Çal, Çameli, Çardak, Çivril, Güney, Honaz, Kale, Merkezefendi, Pamukkale, Sarayköy, Serinhisar, Tavas
21 Diyarbakır (17): Bağlar, Bismil, Çermik, Çınar, Çüngüş, Dicle, Eğil, Ergani, Hani, Hazro, Kayapınar, Kocaköy, Kulp, Lice, Silvan, Sur, Yenişehir
22 Edirne (9): Enez, Havsa, İpsala, Keşan, Lalapaşa, Meriç, Merkez, Süloğlu, Uzunköprü
23 Elazığ (11): Ağın, Alacakaya, Arıcak, Baskil, Karakoçan, Keban, Kovancılar, Maden, Merkez, Palu, Sivrice
24 Erzincan (9): Çayırlı, İliç, Kemah, Kemaliye, Merkez, Otlukbeli, Refahiye, Tercan, Üzümlü
25 Erzurum (20): Aşkale, Aziziye, Çat, Hınıs, Horasan, İspir, Karaçoban, Karayazı, Köprüköy, Narman, Oltu, Olur, Palandöken, Pasinler, Pazaryolu, Şenkaya, Tekman, Tortum, Uzundere, Yakutiye
26 Eskişehir (14): Alpu, Beylikova, Çifteler, Günyüzü, Han, İnönü, Mahmudiye, Mihalgazi, Mihalıççık, Odunpazarı, Sarıcakaya, Seyitgazi, Sivrihisar, Tepebaşı
27 Gaziantep (9): Araban, İslahiye, Karkamış, Nizip, Nurdağı, Oğuzeli, Şahinbey, Şehitkamil, Yavuzeli
28 Giresun (16): Alucra, Bulancak, Çamoluk, Çanakçı, Dereli, Doğankent, Espiye, Eynesil, Görele, Güce, Keşap, Merkez, Piraziz, Şebinkarahisar, Tirebolu, Yağlıdere
29 Gümüşhane (6): Kelkit, Köse, Kürtün, Merkez, Şiran, Torul
30 Hakkari (5): Çukurca, Derecik, Merkez, Şemdinli, Yüksekova
31 Hatay (15): Altınözü, Antakya, Arsuz, Belen, Defne, Dörtyol, Erzin, Hassa, İskenderun, Kırıkhan, Kumlu, Payas, Reyhanlı, Samandağ, Yayladağı
32 Isparta (13): Aksu, Atabey, Eğirdir, Gelendost, Gönen, Keçiborlu, Merkez, Senirkent, Sütçüler, Şarkikaraağaç, Uluborlu, Yalvaç, Yenişarbademli
33 Mersin (13): Akdeniz, Anamur, Aydıncık, Bozyazı, Çamlıyayla, Erdemli, Gülnar, Mezitli, Mut, Silifke, Tarsus, Toroslar, Yenişehir
34 İstanbul (39): Adalar, Arnavutköy, Ataşehir, Avcılar, Bağcılar, Bahçelievler, Bakırköy, Başakşehir, Bayrampaşa, Beşiktaş, Beykoz, Beylikdüzü, Beyoğlu, Büyükçekmece, Çatalca, Çekmeköy, Esenler, Esenyurt, Eyüpsultan, Fatih, Gaziosmanpaşa, Güngören, Kadıköy, Kağıthane, Kartal, Küçükçekmece, Maltepe, Pendik, Sancaktepe, Sarıyer, Silivri, Sultanbeyli, Sultangazi, Şile, Şişli, Tuzla, Ümraniye, Üsküdar, Zeytinburnu
35 İzmir (30): Aliağa, Balçova, Bayındır, Bayraklı, Bergama, Beydağ, Bornova, Buca, Çeşme, Çiğli, Dikili, Foça, Gaziemir, Güzelbahçe, Karabağlar, Karaburun, Karşıyaka, Kemalpaşa, Kınık, Kiraz, Konak, Menderes, Menemen, Narlıdere, Ödemiş, Seferihisar, Selçuk, Tire, Torbalı, Urla
36 Kars (8): Akyaka, Arpaçay, Digor, Kağızman, Merkez, Sarıkamış, Selim, Susuz
37 Kastamonu (20): Abana, Ağlı, Araç, Azdavay, Bozkurt, Cide, Çatalzeytin, Daday, Devrekani, Doğanyurt, Hanönü, İhsangazi, İnebolu, Küre, Merkez, Pınarbaşı, Seydiler, Şenpazar, Taşköprü, Tosya
38 Kayseri (16): Akkışla, Bünyan, Develi, Felahiye, Hacılar, İncesu, Kocasinan, Melikgazi, Özvatan, Pınarbaşı, Sarıoğlan, Sarız, Talas, Tomarza, Yahyalı, Yeşilhisar
39 Kırklareli (8): Babaeski, Demirköy, Kofçaz, Lüleburgaz, Merkez, Pehlivanköy, Pınarhisar, Vize
40 Kırşehir (7): Akçakent, Akpınar, Boztepe, Çiçekdağı, Kaman, Merkez, Mucur
41 Kocaeli (12): Başiskele, Çayırova, Darıca, Derince, Dilovası, Gebze, Gölcük, İzmit, Kandıra, Karamürsel, Kartepe, Körfez
42 Konya (31): Ahırlı, Akören, Akşehir, Altınekin, Beyşehir, Bozkır, Cihanbeyli, Çeltik, Çumra, Derbent, Derebucak, Doğanhisar, Emirgazi, Ereğli, Güneysınır, Hadim, Halkapınar, Hüyük, Ilgın, Kadınhanı, Karapınar, Karatay, Kulu, Meram, Sarayönü, Selçuklu, Seydişehir, Taşkent, Tuzlukçu, Yalıhüyük, Yunak
43 Kütahya (13): Altıntaş, Aslanapa, Çavdarhisar, Domaniç, Dumlupınar, Emet, Gediz, Hisarcık, Merkez, Pazarlar, Simav, Şaphane, Tavşanlı
44 Malatya (13): Akçadağ, Arapgir, Arguvan, Battalgazi, Darende, Doğanşehir, Doğanyol, Hekimhan, Kale, Kuluncak, Pütürge, Yazıhan, Yeşilyurt
45 Manisa (17): Ahmetli, Akhisar, Alaşehir, Demirci, Gölmarmara, Gördes, Kırkağaç, Köprübaşı, Kula, Salihli, Sarıgöl, Saruhanlı, Selendi, Soma, Şehzadeler, Turgutlu, Yunusemre
46 Kahramanmaraş (11): Afşin, Andırın, Çağlayancerit, Dulkadiroğlu, Ekinözü, Elbistan, Göksun, Nurhak, Onikişubat, Pazarcık, Türkoğlu
47 Mardin (10): Artuklu, Dargeçit, Derik, Kızıltepe, Mazıdağı, Midyat, Nusaybin, Ömerli, Savur, Yeşilli
48 Muğla (13): Bodrum, Dalaman, Datça, Fethiye, Kavaklıdere, Köyceğiz, Marmaris, Menteşe, Milas, Ortaca, Seydikemer, Ula, Yatağan
49 Muş (6): Bulanık, Hasköy, Korkut, Malazgirt, Merkez, Varto
50 Nevşehir (8): Acıgöl, Avanos, Derinkuyu, Gülşehir, Hacıbektaş, Kozaklı, Merkez, Ürgüp
51 Niğde (6): Altunhisar, Bor, Çamardı, Çiftlik, Merkez, Ulukışla
52 Ordu (19): Akkuş, Altınordu, Aybastı, Çamaş, Çatalpınar, Çaybaşı, Fatsa, Gölköy, Gülyalı, Gürgentepe, İkizce, Kabadüz, Kabataş, Korgan, Kumru, Mesudiye, Perşembe, Ulubey, Ünye
53 Rize (12): Ardeşen, Çamlıhemşin, Çayeli, Derepazarı, Fındıklı, Güneysu, Hemşin, İkizdere, İyidere, Kalkandere, Merkez, Pazar
54 Sakarya (16): Adapazarı, Akyazı, Arifiye, Erenler, Ferizli, Geyve, Hendek, Karapürçek, Karasu, Kaynarca, Kocaali, Pamukova, Sapanca, Serdivan, Söğütlü, Taraklı
55 Samsun (17): 19 Mayıs, Alaçam, Asarcık, Atakum, Ayvacık, Bafra, Canik, Çarşamba, Havza, İlkadım, Kavak, Ladik, Salıpazarı, Tekkeköy, Terme, Vezirköprü, Yakakent
56 Siirt (7): Baykan, Eruh, Kurtalan, Merkez, Pervari, Şirvan, Tillo
57 Sinop (9): Ayancık, Boyabat, Dikmen, Durağan, Erfelek, Gerze, Merkez, Saraydüzü, Türkeli
58 Sivas (17): Akıncılar, Altınyayla, Divriği, Doğanşar, Gemerek, Gölova, Gürün, Hafik, İmranlı, Kangal, Koyulhisar, Merkez, Suşehri, Şarkışla, Ulaş, Yıldızeli, Zara
59 Tekirdağ (11): Çerkezköy, Çorlu, Ergene, Hayrabolu, Kapaklı, Malkara, Marmaraereğlisi, Muratlı, Saray, Süleymanpaşa, Şarköy
60 Tokat (12): Almus, Artova, Başçiftlik, Erbaa, Merkez, Niksar, Pazar, Reşadiye, Sulusaray, Turhal, Yeşilyurt, Zile
61 Trabzon (18): Akçaabat, Araklı, Arsin, Beşikdüzü, Çarşıbaşı, Çaykara, Dernekpazarı, Düzköy, Hayrat, Köprübaşı, Maçka, Of, Ortahisar, Sürmene, Şalpazarı, Tonya, Vakfıkebir, Yomra
62 Tunceli (8): Çemişgezek, Hozat, Mazgirt, Merkez, Nazımiye, Ovacık, Pertek, Pülümür
63 Şanlıurfa (13): Akçakale, Birecik, Bozova, Ceylanpınar, Eyyübiye, Halfeti, Haliliye, Harran, Hilvan, Karaköprü, Siverek, Suruç, Viranşehir
64 Uşak (6): Banaz, Eşme, Karahallı, Merkez, Sivaslı, Ulubey
65 Van (13): Bahçesaray, Başkale, Çaldıran, Çatak, Edremit, Erciş, Gevaş, Gürpınar, İpekyolu, Muradiye, Özalp, Saray, Tuşba
66 Yozgat (14): Akdağmadeni, Aydıncık, Boğazlıyan, Çandır, Çayıralan, Çekerek, Kadışehri, Merkez, Saraykent, Sarıkaya, Sorgun, Şefaatli, Yenifakılı, Yerköy
67 Zonguldak (8): Alaplı, Çaycuma, Devrek, Ereğli, Gökçebey, Kilimli, Kozlu, Merkez
68 Aksaray (8): Ağaçören, Eskil, Gülağaç, Güzelyurt, Merkez, Ortaköy, Sarıyahşi, Sultanhanı
69 Bayburt (3): Aydıntepe, Demirözü, Merkez
70 Karaman (6): Ayrancı, Başyayla, Ermenek, Kazımkarabekir, Merkez, Sarıveliler
71 Kırıkkale (9): Bahşılı, Balışeyh, Çelebi, Delice, Karakeçili, Keskin, Merkez, Sulakyurt, Yahşihan
72 Batman (6): Beşiri, Gercüş, Hasankeyf, Kozluk, Merkez, Sason
73 Şırnak (7): Beytüşşebap, Cizre, Güçlükonak, İdil, Merkez, Silopi, Uludere
74 Bartın (4): Amasra, Kurucaşile, Merkez, Ulus
75 Ardahan (6): Çıldır, Damal, Göle, Hanak, Merkez, Posof
76 Iğdır (4): Aralık, Karakoyunlu, Merkez, Tuzluca
77 Yalova (6): Altınova, Armutlu, Çınarcık, Çiftlikköy, Merkez, Termal
78 Karabük (6): Eflani, Eskipazar, Merkez, Ovacık, Safranbolu, Yenice
79 Kilis (4): Elbeyli, Merkez, Musabeyli, Polateli
80 Osmaniye (7): Bahçe, Düziçi, Hasanbeyli, Kadirli, Merkez, Sumbas, Toprakkale
81 Düzce (8): Akçakoca, Cumayeri, Çilimli, Gölyaka, Gümüşova, Kaynaşlı, Merkez, Yığılca
```

## 6. Adımlar

1. V1–V7 dosyalarını docs/04'teki tablolardan ve 5. bölümdeki kurallardan yaz.
   - Kontrol: `backend/` içinde `docker compose up -d --wait`, ardından `./mvnw spring-boot:run` → logda "Successfully applied 7 migrations"
2. V8'i yaz: önce iller, sonra ilçeler.
   - Kontrol: `./mvnw spring-boot:run` → logda "Successfully applied 1 migration"
3. Enum'ları, `BaseEntity`'yi ve 24 entity'yi yaz.
   - Kontrol: `./mvnw spring-boot:run` → "Schema validation" hatası olmadan açılır
4. 24 repository'yi ve `TurkishText`'i yaz.
   - Kontrol: `./mvnw -DskipTests package` → `BUILD SUCCESS`
5. 9. bölümdeki beş test sınıfını yaz.
   - Kontrol: `./mvnw test` → bütün testler geçer

## 7. Uç durumlar

- **`smallint` ve `char` alanlar:** `@JdbcTypeCode` unutulursa backend "Schema validation: wrong column type" hatasıyla açılmaz.
- **Eksik entity:** Hibernate yalnız yazılmış entity'leri doğrular; unutulan entity hata vermez. Sayıyı `SchemaTest` denetler.
- **Buçuklu saat:** 19:00 ve 19:30 benzersiz indekste çakışmaz. `starts_at` alanlarındaki tam saat `CHECK`'i bu yüzden gereklidir: `extract(epoch FROM starts_at) % 3600 = 0`.
- **Boş değer ve `CHECK`:** Sonucu `NULL` olan `CHECK` geçer. Koşullu zorunluluk `(durum = 'X') = (alan IS NOT NULL)` veya `num_nonnulls(…)` ile yazılır; `alan <> ''` gibi karşılaştırma boş değeri yakalamaz.
- **Oyuncunun iptali:** `cancel_reason`, iptal eden oyuncuysa boş, başkasıysa doludur.
- **Yanlış yazılan migration:** Dosya henüz commit edilmediyse düzeltilir ve yerel veritabanı boş olarak yeniden kurulur: `docker compose down -v`, ardından `docker compose up -d --wait`. Bu, yereldeki bütün verileri siler. Commit edildiyse değiştirilmez, yeni numaralı dosya eklenir (docs/03, 4. bölüm).
- **Veritabanının varsayılan dili:** Yerelde `en_US.utf8`, Neon'da `C.UTF-8`'dir. Harf sırası sütunda yazdığı için sonuç ikisinde de aynıdır; veritabanının varsayılanına güvenilmez.

## 8. Sınırlar

- docs/04'te olmayan tablo, alan, indeks veya kısıt eklenmez.
- Repository'ye sorgu, entity'ye iş kuralı yazılmaz.
- Örnek kullanıcı, işletme veya saha eklenmez; yalnız il ve ilçe verisi yüklenir.
- İl ve ilçe adları 5. bölümdeki listeden alınır, tahmin edilmez.
- `ddl-auto` değeri `validate` kalır; `create` veya `update` yapılmaz.
- Dokümanlarda yazmayan bir karar gerekirse varsayım yapma; dur ve sor.

## 9. Testler ve kabul kriterleri

`TurkishTextTest` dışındaki testler 00'daki Testcontainers PostgreSQL'inde çalışır. Her test kendi eklediği kaydı geri alır.

- [ ] `./mvnw test` → bütün testler geçer; önceki 4 test dahil
- [ ] `TurkishTextTest` (FR-22): "IŞIK İnci" → "ışık inci"; bilgisayarın dili Türkçe olmasa da "ILGIN" → "ılgın"; yalnız baştaki ve sondaki boşluk atılır; `null` ve boşluktan oluşan metin boş metin olur
- [ ] `SchemaTest`: Flyway'in kendi tablosu dışında 24 tablo, 24 entity, 81 il, 973 ilçe; her ilin ilçe sayısı listedekiyle aynı; boş `createdAt` kayıtta dolar, verilmiş değer değişmez
- [ ] `EnumConstraintTest`: 19 enum alanının her birinde Java değerleri `CHECK`'teki değerlerle aynı; yalnız `pending_role` sadece `PLAYER` ve `OWNER` kabul eder
- [ ] `TurkishSearchTest` (FR-22):
  - İller sıralanınca art arda "Iğdır", "Isparta", "İstanbul", "İzmir" gelir; "Çanakkale" "Bursa"dan sonra, "Denizli"den öncedir
  - İlçelerde "  ILG " araması yalnız "Ilgaz" ve "Ilgın"ı bulur
  - "IŞIK Halı Saha" adlı işletmeyi "ışık" bulur; "işik" ve "%" bulmaz
- [ ] `ConstraintTest`: aşağıdaki her kayıt, yanındaki kısıtın adıyla reddedilir

| Denenen kayıt | Kısıt | İlgili |
|---|---|---|
| Doğrulanmış iki hesapta aynı telefon | `uk_users_phone` | FR-01 |
| Telefonsuz oyuncu; telefonlu yönetici | `ck_users_phone` | docs/04, 3.1 |
| Yalnız `pending_phone` dolu kod | `ck_verification_codes_pending` | docs/04, 3.3 |
| Harf içeren vergi numarası | `ck_businesses_tax_number` | FR-11 |
| Gerekçesiz reddedilmiş başvuru | `ck_businesses_rejection_reason` | FR-12 |
| Karar tarihi dolu, bekleyen başvuru | `ck_businesses_decided_at` | FR-12 |
| Bir sahada altıncı sıradaki fotoğraf | `ck_pitch_photos_sort_order` | FR-15 |
| Açılışı dolu, kapanışı boş gün | `ck_pitch_working_hours_hours` | FR-16 |
| Aynı sahanın aynı saatinde ikinci etkin rezervasyon | `uk_bookings_pitch_id_starts_at` | FR-27 |
| Aynı oyuncunun ikinci `HELD` kaydı | `uk_bookings_player_id` | FR-28 |
| 20:30'da başlayan rezervasyon | `ck_bookings_starts_at` | docs/04, 6.1 |
| Oyuncusu olmayan `APP` rezervasyonu | `ck_bookings_app` | docs/04, 6.1 |
| Müşteri adı olmayan `PHONE` rezervasyonu; müşteri adı olan `APP` rezervasyonu | `ck_bookings_phone` | FR-30 |
| İptal bilgisi olmayan `CANCELLED` rezervasyon | `ck_bookings_cancelled` | docs/04, 6.1 |
| Sahibin gerekçesiz iptali | `ck_bookings_cancel_reason` | FR-42 |
| Nedeni olmayan reddedilmiş ödeme | `ck_payments_declined` | FR-37 |
| Aynı rezervasyona ikinci başarılı ödeme | `uk_payments_booking_id` | FR-35 |
| Aynı rezervasyona ikinci açık ilan | `uk_player_ads_booking_id` | docs/04, 8.1 |
| Eksi ücretli oyuncu satırı | `ck_ad_positions_fee_per_person` | FR-49 |
| Başka ilanın satırına katılma isteği | `fk_join_requests_ad_position_id_ad_id` | docs/04, 8.3 |
| Aynı ilana aynı oyuncudan ikinci istek | `uk_join_requests_ad_id_player_id` | FR-51 |
| Hedefi olmayan şikâyet | `ck_complaints_target` | FR-62 |
| Sonucu dolu, tarihi boş şikâyet | `ck_complaints_resolved` | FR-63 |

- [ ] Kabul edilmesi gereken kayıtlar kabul edilir: iptal edilmiş rezervasyonun saatine yeni rezervasyon, oyuncunun gerekçesiz iptali, kapalı ilanı olan rezervasyona yeni ilan, doğrulanmamış hesapta başkasının telefonu

## 10. Çıktılar

- 8 Flyway dosyası; boş veritabanını tek açılışta kurar
- 24 entity, 17 enum, 24 boş repository
- `TurkishText.searchKey` ve Türkçe sıralanan ad sütunları
- Şemayı ve Türkçe aramayı koruyan beş test sınıfı
