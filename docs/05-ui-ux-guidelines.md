# SahaBul: Ekranlar ve Arayüz Kuralları

"FR-NN" [işlevsel gereksinimlere](02-functional-requirements.md) gönderir. Kimin hangi işlemi yapabildiği [yetki tablosundadır](06-authentication-authorization.md).

## 1. Genel

- Uygulamada 24 ekran vardır. Birden çok rolün kullandığı ekran bir kez yapılır; içeriği, giriş yapan kişinin rolüne göre değişir.
- Her ekranın bölümü, kullandığı [ortak bileşenleri](#ortak-bileşenler) yukarıdan aşağıya sırasıyla ve içlerindeki yazılarla verir.
- **Sekme**, aynı ekranın içeriğini değiştirir. **Adım**, sırayla ilerleyen formdur. **Pencere**, ekranın üstünde açılan form veya onaydır. Üçü de ayrı ekran sayılmaz.
- Saha arama yalnız girişsiz kişiye ve oyuncuya gösterilir; diğer rollerin menüsünde yoktur.

| Rol | Kullandığı ekranlar | Sayı |
|---|---|---|
| Girişsiz | 1–4, 7–9 | 7 |
| Oyuncu | 4–15 | 12 |
| İşletme sahibi | 5, 6, 9, 12, 16–21 | 10 |
| Çalışan | 5, 6, 9, 12, 17–19 | 7 |
| Sistem yöneticisi | 5, 12, 17, 22–24 | 6 |

## 2. Alt menü

Alt menü, rolün ana ekranlarında görünür; formlarda ve ayrıntı ekranlarında görünmez.

| Rol | Alt menü |
|---|---|
| Girişsiz | Sahalar (7), Giriş yap (1) |
| Oyuncu | Sahalar (7), Rezervasyon (11), İlanlar (13), Bildirimler (6), Hesabım (5) |
| İşletme sahibi | Takvim (17), Sahalar (18), Raporlar (21), Bildirimler (6), Hesabım (5) |
| Onaylanmamış işletme sahibi | İşletmem (16), Bildirimler (6), Hesabım (5) |
| Çalışan | Takvim (17), Sahalar (18), Bildirimler (6), Hesabım (5) |
| Sistem yöneticisi | İşletmeler (22), Kullanıcılar (23), Şikâyetler (24), Hesabım (5) |

- Sayılar ekran numarasıdır. Onaylanmamış işletme sahibi, başvurusunu göndermemiş, başvurusu incelenen veya reddedilen sahiptir (FR-12).
- Rolün ilk ekranı oyuncuda Sahalar (7), sahip ve çalışanda Takvim (17), onaylanmamış sahipte İşletmem (16), yöneticide İşletmeler (22)'dir. Giriş yapınca ve kayıt tamamlanınca bu ekran açılır. Saat seçerken giriş yapan veya kaydolan oyuncu Saha sayfasına (8) döner.
- Uygulama açılınca oturum varsa rolün ilk ekranı, yoksa Giriş (1) gelir.
- Düğme [simgeleri](#simgeler): Sahalar konum, sahip ve çalışanda saha; Rezervasyon ve Takvim takvim; İlanlar ve Kullanıcılar kişiler; Bildirimler zil; Hesabım kişi; Giriş yap giriş; Raporlar grafik; İşletmem ve İşletmeler mağaza; Şikâyetler bayrak.
- Girişsiz kişinin alt menüsü yalnız Saha arama'da görünür; "Giriş yap" Giriş ekranını açar.
- Onaylı sahip, İşletmem (16) ve Çalışanlar (20) ekranlarını Hesabım'dan açar.
- Okunmamış bildirim sayısı, Bildirimler simgesinin üstünde rozetle görünür (FR-57).
- Yöneticide İşletmeler simgesinin üstünde bekleyen başvuru, Şikâyetler simgesinin üstünde bekleyen şikâyet sayısı rozetle görünür (FR-75). Sayı 0 ise rozet yoktur; listedeki arama ve filtre sayıyı değiştirmez.
- Rozetlerin sayısı oturum açılınca, alt menüyle ekran değişince, alt menülü ekrana geri dönünce, uygulama öne gelince, uygulama açıkken bildirim gelince ve sayıyı değiştiren işlemden sonra yenilenir. Yenilenemezse eski sayı kalır, hata gösterilmez.

### Ekranlar arası geçişler

Şemalar hangi ekranın nereden açıldığını toplu gösterir; koşullar ekranın kendi bölümündedir.

- Oval kutu, rolün alt menüsündeki ekrandır. Alt menüyle yapılan geçişler çizilmez.
- Düz okla açılan ekranda geri simgesi varsa, geri simgesi ve telefonun geri tuşu açan ekrana döner.
- Kesik okta önceki ekran kapanır; geri basınca ona dönülmez.
- Adımlı formda geri simgesi ve telefonun geri tuşu önceki adımı açar, girilen bilgiler kalır; ilk adımda ekran kapanır. İstek sürerken önceki adıma dönülmez.
- Altıgen kutu ekran değildir: uygulamanın açılışını ve rolün yukarıda yazan ilk ekranını gösterir.
- Çıkış yapınca ve oturum düşünce ([§4](#4-ortak-durumlar)) her rolde Giriş (1) açılır; bu geçişler çizilmez.
- Sekme, adım ve pencereler ekran sayılmadığı için çizilmez.

**Girişsiz**

```mermaid
flowchart LR
    E7(["Saha arama (7)"])
    E1(["Giriş (1)"])
    E2["Kayıt (2)"]
    E3["Parola sıfırlama (3)"]
    E4["Daveti kabul et (4)"]
    E8["Saha sayfası (8)"]
    E9["Saha yorumları (9)"]
    AC{{"Uygulama açılır"}}
    ILK{{"Rolün ilk ekranı"}}
    AC -. "oturum yok" .-> E1
    AC -. "oturum var" .-> ILK
    E1 -. "giriş yapıldı" .-> ILK
    E2 -. "kod doğrulandı" .-> ILK
    E3 -. "parola değişti" .-> E1
    E4 -. "davet kabul edildi" .-> ILK
    E4 -- "Önce giriş yap" --> E1
    E1 -. "davetteki oyuncu giriş yaptı" .-> E4
    E7 -- "saha kartı" --> E8
    E8 -- "Bütün yorumları gör" --> E9
    E8 -- "Saati ayır, Giriş yap" --> E1
    E8 -- "Saati ayır, Kayıt ol" --> E2
    E1 -- "Sahalara göz at" --> E7
    E1 -- "Kayıt ol" --> E2
    E1 -- "Parolamı unuttum" --> E3
    E1 -- "Davet kodum var" --> E4
```

**Oyuncu**

```mermaid
flowchart LR
    E7(["Saha arama (7)"])
    E11(["Rezervasyonlarım (11)"])
    E13(["İlanlar (13)"])
    E6(["Bildirimler (6)"])
    E5(["Hesabım (5)"])
    E8["Saha sayfası (8)"]
    E9["Saha yorumları (9)"]
    E10["Ödeme (10)"]
    E12["Rezervasyon ayrıntısı (12)"]
    E14["İlan ayrıntısı (14)"]
    E15["İlan aç (15)"]
    E4["Daveti kabul et (4)"]
    E1["Giriş (1)"]
    E7 -- "saha kartı" --> E8
    E8 -- "Bütün yorumları gör" --> E9
    E8 -- "Saati ayır" --> E10
    E10 -. "saat bırakıldı veya süre doldu" .-> E8
    E10 -. "Rezervasyonu gör" .-> E12
    E10 -. "Sahalara dön" .-> E7
    E11 -- "rezervasyon kartı" --> E12
    E12 -- "Saha sayfası" --> E8
    E12 -- "İlanım" --> E14
    E12 -- "İlan açıp oyuncu ara" --> E15
    E15 -. "İlanı yayınla" .-> E14
    E13 -- "ilan veya istek kartı" --> E14
    E6 -- "rezervasyon ve iade bildirimi" --> E12
    E6 -- "ilan ve istek bildirimi" --> E14
    E6 -- "yorum bildirimi" --> E9
    E5 -- "Çalışan davetini kabul et" --> E4
    E4 -. "davet kabul edildi" .-> E1
```

**İşletme sahibi ve çalışan**

İşletmem, Çalışanlar ve Raporlar yalnız sahiptedir. Onaylanmamış sahipte İşletmem alt menüdedir.

```mermaid
flowchart LR
    E17(["Takvim (17)"])
    E18(["Sahalar (18)"])
    E21(["Raporlar (21)"])
    E6(["Bildirimler (6)"])
    E5(["Hesabım (5)"])
    E12["Rezervasyon ayrıntısı (12)"]
    E19["Saha düzenle (19)"]
    E9["Saha yorumları (9)"]
    E16["İşletmem (16)"]
    E20["Çalışanlar (20)"]
    E17 -- "rezervasyon" --> E12
    E18 -- "saha kartı, Saha ekle" --> E19
    E19 -. "Sahayı ekle" .-> E19
    E19 -- "Yorumlar" --> E9
    E6 -- "rezervasyon bildirimi" --> E12
    E6 -- "başvuru sonucu" --> E16
    E6 -- "yorum bildirimi" --> E9
    E5 -- "İşletmem" --> E16
    E5 -- "Çalışanlar" --> E20
```

**Sistem yöneticisi**

```mermaid
flowchart LR
    E22(["İşletmeler (22)"])
    E23(["Kullanıcılar (23)"])
    E24(["Şikâyetler (24)"])
    E5(["Hesabım (5)"])
    E17["Takvim (17)"]
    E12["Rezervasyon ayrıntısı (12)"]
    E22 -- "Takvimi aç" --> E17
    E17 -- "rezervasyon" --> E12
```

## 3. Görsel kurallar

### Temalar

Açık ve karanlık tema vardır; seçim kuralı FR-74'tedir.

| Renk | Açık | Karanlık |
|---|---|---|
| Ana düğme ve seçili adım | `#12633D` | `#4CD08A` |
| Ana düğmenin yazısı | `#FFFFFF` | `#08140D` |
| Bağlantı, seçili menü ve simge | `#12633D` | `#5FDA9A` |
| Kart ve form zemini | `#FFFFFF` | `#18211C` |
| Liste ekranlarının zemini | `#F5F7F5` | `#101713` |
| İkincil zemin | `#EDF1EE` | `#222E27` |
| Çizgi ve kart kenarı | `#DDE4DF` | `#2B3931` |
| Alan kenarı | `#C4CEC7` | `#475A4F` |
| Ana yazı | `#17211B` | `#EEF4F0` |
| Alan başlığı ve ikinci yazı | `#3B4A41` | `#C6D3CB` |
| Soluk yazı | `#5C6B62` | `#A3B2A9` |
| Alan içi ipucu | `#6B7970` | `#93A399` |
| Bilgi kutusu ve rol etiketi | `#E0EEE5` | `#1F3A2B` |
| Okunmamış bildirim zemini | `#EAF4EE` | `#1C3024` |
| Okunmamış bildirim kenarı | `#B9D6C5` | `#335843` |
| Hata ve çıkış | `#B3261E` | `#FF9A92` |
| Rozet | `#B3261E` | `#F2B632` |
| Rozet yazısı | `#FFFFFF` | `#1C1606` |
| Puan yıldızı | `#B7791F` | `#F2B632` |
| Doluluk 1 (%0–20) | `#E3EDE7` | `#26332C` |
| Doluluk 2 (%21–40) | `#BCD8C8` | `#254B38` |
| Doluluk 3 (%41–60) | `#8ABB9F` | `#2C6A4B` |
| Doluluk 4 (%61–80) | `#3F8260` | `#3FA273` |
| Doluluk 5 (%81–100) | `#12633D` | `#4CD08A` |
| Doluluk 4 ve 5'in yazısı | `#FFFFFF` | `#08140D` |
| Şerit zemini | `#17211B` | `#EEF4F0` |
| Şerit yazısı | `#EEF4F0` | `#17211B` |
| Şerit düğmesi | `#5FDA9A` | `#12633D` |
| Açılış ve Giriş başlığının zemini | `#12633D` | `#14301F` |
| Açılış ve Giriş başlığının yazısı | `#FFFFFF` | `#EEF4F0` |
| Seçili parçanın zemini | `#FFFFFF` | `#4CD08A` |
| Seçili parçanın yazısı | `#12633D` | `#08140D` |
| Giriş başlığındaki saha çizgisi | `#FFFFFF`, %28 | `#F2B632`, %75 |

### Ölçü, yazı ve simge

- Ölçüler ve yazı boyutları Flutter'ın mantıksal pikselidir (dp) ve 360 genişlikteki telefona göre verilmiştir; bileşenler ekranın genişliğine uyar. Satır yüksekliği 1,45'tir.
- Yazı tipi, telefonun sistem yazı tipidir (Android'de Roboto, iOS'ta San Francisco); uygulamaya yazı tipi dosyası eklenmez.
- Kalınlıklar: normal 400, orta 500, yarı kalın 600, kalın 700.
- Rengi yazılmayan yazı "Ana yazı" rengindedir. Renk adları [Temalar](#temalar) tablosundadır.
- Simgeler Lucide setindendir ([paketi](03-technical-architecture.md)); kendi çizgi kalınlığıyla kullanılır. Boyutu bileşeninde yazar; yazmıyorsa 20'dir.

### Simgeler

Ekran bölümleri simgeyi Türkçe adıyla verir; Lucide'deki adı bu tablodadır. Flutter'da `lucide_icons.dart` içindeki `LucideIcons` sınıfı kullanılır; ad tiresiz yazılır, tireden sonraki harf büyür: `map-pin` → `LucideIcons.mapPin`. Kalınlık sınıfları (`LucideIcons100`–`LucideIcons600`) kullanılmaz.

| Simge | Lucide | Simge | Lucide |
|---|---|---|---|
| Ahize | `phone` | Kişi | `user` |
| Arama | `search` | Kişi çarpı | `user-x` |
| Arama-çarpı | `search-x` | Kişi ekle | `user-plus` |
| Artı | `plus` | Kişi eksi | `user-minus` |
| Aşağı ok | `chevron-down` | Kişi onay | `user-check` |
| Ay | `moon` | Kişiler | `users` |
| Ayar | `sliders-horizontal` | Konum | `map-pin` |
| Bağlantı yok | `wifi-off` | Mağaza | `store` |
| Bayrak | `flag` | Mesaj | `message-circle` |
| Cevap | `reply` | Ok | `chevron-right` |
| Çarpı | `x` | Otopark | `square-parking` |
| Çatı | `warehouse` | Para | `banknote` |
| Çıkış | `log-out` | Resim | `image` |
| Çöp | `trash-2` | Saha | `land-plot` |
| Dış bağlantı | `external-link` | Süre | `timer` |
| Duş | `shower-head` | Süre doldu | `timer-off` |
| Geri | `chevron-left` | Takvim | `calendar` |
| Giriş | `log-in` | Telefon | `smartphone` |
| Gizle | `eye-off` | Tik | `check` |
| Göster | `eye` | Uyarı | `triangle-alert` |
| Grafik | `chart-column` | Yıldız | `star` |
| Güneş | `sun` | Yön | `navigation` |
| Kalp | `heart` | Zarf | `mail` |
| Kilit | `lock` | Zil | `bell` |

**Dolu simgeler.** Bileşende "dolu" yazan yıldız, kalp ve bayrak `lucide_icons_flutter` ile çizilemez; `flutter_svg` ile `mobile/assets/icons/` altındaki üç dosyadan çizilir: `star-filled.svg`, `heart-filled.svg`, `flag-filled.svg`.

- Dosyalar lucide-static 1.81.0 paketindeki `icons/star.svg`, `icons/heart.svg` ve `icons/flag.svg` dosyalarıdır. Tek değişiklik: kök `<svg>` etiketindeki `fill="none"` yerine `fill="currentColor"` yazılır.
- Renk simgenin bütününe verilir: `ColorFilter.mode(renk, BlendMode.srcIn)`. Boyut, simgenin bileşende yazan boyutudur.
- Bu üç simgenin dolu olmayan hâli de diğer simgeler gibi `LucideIcons` ile çizilir.

**Uygulama simgesi.** Telefonun uygulama listesinde görünen simgedir; iki temada aynıdır. `#12633D` zeminde beyaz (`#FFFFFF`) saha çizgisi durur. Ölçüler, simgenin telefonda görünen 72 × 72 birimlik alanına göredir:

- Ortada boydan boya dikey çizgi; ortasında 20 yarıçaplı daire ve 5,5 yarıçaplı dolu nokta. Çizgilerin kalınlığı 4'tür.
- Zemin alanın tamamını kaplar; köşelerini telefon keser. Android 7'de telefon kesmez: zemin kenarlardan 2 içeride, 15 köşeli karedir.
- Android 13 ve üstünün tek renkli simgesinde yalnız çizgiler kullanılır.

### Yazım biçimleri

Tarih, saat, para ve puan her ekranda böyle yazılır.

| Değer | Biçim | Örnek |
|---|---|---|
| Tarih | Ayın günü ve ayın adı; yıl bu yıl değilse sonunda yıl | "20 Aralık", "20 Aralık 2025" |
| Günlü tarih | Kısa gün adı, ayın günü, ayın adı; yıl yazılmaz | "Cmt 26 Aralık" |
| Tarih aralığı | Aynı aydaysa iki gün arasında boşluksuz "–" ve ayın adı; değilse kısa ay adıyla iki tarih, arasında boşluklu "–". İki günden biri bu yıl değilse yıl da yazılır: iki gün aynı yıldaysa sonda bir kez, değilse iki tarihte de. Tek günse yalnız tarih | "1–24 Aralık", "28 Kas – 24 Ara", "28 Kas – 24 Ara 2025", "28 Ara 2025 – 5 Oca 2026" |
| Ekli tarih | Tarih, kesme işareti ve okunuşa uyan "-da" eki: Ocak'ta, Şubat'ta, Mart'ta, Nisan'da, Mayıs'ta, Haziran'da, Temmuz'da, Ağustos'ta, Eylül'de, Ekim'de, Kasım'da, Aralık'ta. Yıl yazılıyorsa ek yıla gelir | "22 Aralık'ta", "20 Aralık 2025'te" |
| Bitiş tarihi | Tarih, kesme işareti, okunuşa uyan "-a" eki ve "kadar": Eylül'e, Ekim'e, diğer aylarda 'a. Yıl yazılıyorsa ek yıla gelir | "29 Aralık'a kadar", "3 Ocak 2027'ye kadar" |
| Başlangıç tarihi | Ekli tarihin sonuna "n" ve "beri" | "10 Eylül'den beri", "20 Aralık 2025'ten beri" |
| Kısa tarih ve saat | Kısa gün adı, ayın günü, kısa ay adı, virgül, saat; yıl yazılmaz | "Cmt 26 Ara, 21:00" |
| Kısa tarih | Kısa tarih ve saatin saatsiz hâli | "Cmt 26 Ara" |
| Kısa gün adları | Pazartesiden pazara | "Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz" |
| Kısa ay adları | Ocaktan aralığa | "Oca", "Şub", "Mar", "Nis", "May", "Haz", "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara" |
| Saat | 24 saat, iki haneli saat ve dakika | "09:00", "21:00" |
| Ekli saat | Saat, kesme işareti ve okunuşa uyan "-da" eki. Ek dakikaya, dakika 00 ise saate göredir | "18:07'de", "18:30'da", "18:40'ta", "10:00'da" |
| Saat aralığı | İki saat arasında boşluksuz "–" | "21:00–22:00" |
| Para | Binler nokta ile ayrılır, sonunda boşluk ve "TL". Kuruş varsa virgülden sonra iki hane | "1.500 TL", "1.250,50 TL" |
| Para aralığı | İki tutar arasında boşluksuz "–", "TL" bir kez | "1.000–1.500 TL" |
| Puan | Ortalama ([FR-46](02-functional-requirements.md)), virgülden sonra tek hane; tam sayıda da yazılır | "4,6", "4,0" |
| Sayı | Binler nokta ile ayrılır | "1.204 yorum" |
| Sayının "-ı" eki | Sayı, kesme işareti ve okunuşa uyan ek: son hane 1, 5, 8 → "i"; 2, 7 → "si"; 3, 4 → "ü"; 6 → "sı"; 9 → "u". Son hane 0 ise onlar basamağına bakılır: 10, 30 → "u"; 20, 50 → "si"; 40, 60, 90 → "ı"; 70, 80 → "i". Son iki hane 00 ise yüzlükte "ü", binlikte "i" | "184'ü", "50'si", "1.000'i" |
| Yüzde | Başında "%", ondalıksız; en yakın tam sayıya yuvarlanır | "%58" |
| Telefon | "+90", boşluk, 3-3-2-2 gruplar | "+90 5XX XXX XX XX" |
| Adın "-ın" eki | Ad, kesme işareti ve son ünlüye uyan ek; ad ünlüyle bitiyorsa ek "n" ile başlar | "Selin Ak'ın", "Ahmet Demir'in", "Can Su'nun" |
| Adın baş harfleri | İlk ve son sözcüğün ilk harfi, Türkçe büyük harfle; ad tek sözcükse tek harf | "Ayşe Nur İnce" → "Aİ" |

**Tutar yazılan alan.** Yalnız rakam, nokta ve virgül yazılabilir. "1500" ile "1.500" aynı tutardır. Kuruş virgülle de noktayla da yazılır: "1250,50" veya "1250.50". Kayıtlı tutar alanda noktasız ve "TL"siz görünür: "1500", "1250,50".

### Sayfa düzeni

| Kural | Değer |
|---|---|
| Kenar boşluğu | Yanlarda 18, üstte 16, altta 18 |
| Parçalar arası boşluk | 13; Hesabım'da 11; Saha arama'da, Saha yorumları'nda, Rezervasyonlarım'da, İlanlar'da, Sahalar'da (18), İşletmeler'de ve Kullanıcılar'da 10; Şikâyetler'de kartlar arasında 10; Bildirimler'de 8 |
| Form ve iç ekran zemini | Kart ve form zemini |
| Liste ekranı zemini | Liste ekranlarının zemini |
| Formda ana düğme | Ekranın en altında durur; üstündeki boşluk esner |

### Ekran boyutları

FR-65 bu kurallarla karşılanır:

| Durum | Kural |
|---|---|
| En küçük telefon | 320 genişlik |
| Yan yana alanlar | Ekran 360'tan darsa veya telefonun yazı boyutu büyütülmüşse alan çifti alt alta dizilir; araları, bulunduğu yerdeki alanların arası kadardır. Ortak yardım ve hata yazısı ikinci alanın altında durur |
| Sığmayan yazı | Bileşeninde sonunun "…" olacağı yazmıyorsa alt satıra geçer, bulunduğu kutu yükselir |
| Büyük yazı | Yazılar telefonun yazı boyutu ayarıyla en çok 1,3 kat büyür; alt menünün yazısı ve rozeti büyümez |
| Tablet | Kısa kenarı 600 ve üstü olan cihaz. Düzen telefondakiyle aynıdır; içerik, başlığın yazı ve simgeleri, alt menünün düğmeleri, ekranın altındaki çubuklar, şerit ve pencereler ortada, kenar boşlukları dahil en çok 600 genişliktedir. Ekranın, başlığın ve alt menünün zemini ile çizgileri ekran boyunca uzar |
| Yön | Telefonda yalnız dikey, tablette dikey ve yatay |

### Ortak bileşenler

Ekran bölümleri bileşenleri buradaki adlarıyla, yukarıdan aşağıya sıralar.

**Başlıklar**

| Bileşen | Görünüm |
|---|---|
| Ana başlık | Alt menülü ekranların başlığı. Geri düğmesi yoktur. 22 boyut, 700. Zemin kart ve form zemini. Boşluk: üstte 20, yanlarda 18, altta 12. Sağda bağlantı (14) veya simgeli bağlantı olabilir; sığmazsa başlığın altına geçer |
| İç başlık | Solda geri simgesi (22), 10 sağında başlık (18, 600, sığmazsa sonu "…"). Adımlı formda sağda "1/2" gibi adım sayısı (13, soluk yazı); ayrıntı ekranında sağda simge olabilir (22, bağlantı renginde). Zemin kart ve form zemini. Boşluk: üstte 16, yanlarda 16, altta 12 |
| Başlık bayrağı | İç başlığın sağında bayrak simgesi (22, bağlantı renginde), dokunma alanı 40; Şikâyet penceresini açar. Kişi içeriği şikâyet ettiyse bayrak dolu ve alan içi ipucu renginde; dokunulmaz |
| Sekme çubuğu | Başlığın altında, kart ve form zemininde; altında 1 çizgi (çizgi rengi). Yanlarda 18 boşluk. Sekmeler yazı genişliğinde, 44 yükseklikte, aralarında 22; yazı 14, 600, soluk yazı. Seçili sekme bağlantı renginde, altında 3 kalınlıkta çizgi (bağlantı rengi, üst köşeleri 2). Sığmayan sekmeler yana kayar |
| Fotoğraf alanı | Tam genişlik, 230 yükseklik; fotoğraflar yana kaydırılır. Fotoğraf alanı kaplar, taşan kısmı ortadan kırpılır. Altta ortada nokta göstergesi: 6 çaplı noktalar, aralarında 6, alttan 10; görünen fotoğrafınki beyaz, diğerleri %50 beyaz; tek fotoğrafta da bir nokta görünür. Sol üstte geri düğmesi, gerekiyorsa sağ üstte favori düğmesi: 38 çaplı daire, kart zemini, içerik genişliğinin kenarlarından 14; simge 20 (geri ana yazı, favori bağlantı renginde; favorideyse kalp dolu). Fotoğraf yoksa ikincil zemin, ortada resim simgesi (34, alan içi ipucu), nokta yok. Sayfa kayıp fotoğraf alanının tamamı ekrandan çıkınca üstte iç başlık sabit durur; alan yeniden görününce iç başlık kalkar |
| İlerleme çizgisi | İç başlığın altında, adım sayısı kadar parça. Parça 4 yükseklik, 2 köşe, aralarında 6. Biten ve süren adım ana düğme renginde, kalanlar çizgi renginde. Yanlarda 18 boşluk |
| Giriş başlığı | 170 yükseklik, tam genişlik, Giriş başlığının zemini. "SahaBul" 30 boyut, 700; altında slogan 14. Boşluk: üstte 34, yanlarda 18. Sağda saha çizgisi: sağ kenardan 54 içeride dikey orta çizgi, ortasında 44 yarıçaplı daire ve 3 yarıçaplı nokta; çizgi 2 kalınlık. Zemin durum çubuğunun arkasına da uzar; 170 yükseklik durum çubuğunun altından başlar. Saat ve pil simgeleri iki temada da açık renktir |
| Açılış görünümü | Bütün ekran Açılış zemini. Ortada "SahaBul" (32, 700), 22 altında yükleniyor işareti. Başka yazı yoktur. Saat ve pil simgeleri açık renktir. Android'in uygulama açılırken gösterdiği ilk ekran da bu zemin rengindedir |

**Yazılar**

| Bileşen | Görünüm |
|---|---|
| Açıklama | 14,5 boyut. Vurgulanan kısım 600 |
| Not | 13 boyut, soluk yazı |
| Bağlantı | Bağlantı renginde, 600. Boyutu bulunduğu yerin yazısıyla aynıdır |
| Pasif bağlantı | Alan içi ipucu renginde, 600; dokunulmaz |
| Ortalı satır | Ortalı, soluk yazı; içinde bağlantı olabilir |
| Bölüm başlığı | 16 boyut, 700. Üstünde 9 fazladan boşluk |
| Ayrıntı başlığı | Ayrıntı ekranında içeriğin başlığı: 22 boyut, 700, satır yüksekliği 1,25. Altında alt yazı (13,5, soluk yazı) |
| Düz yazı | 14 boyut, alan başlığı rengi; satır kırılır |

**Form**

| Bileşen | Görünüm |
|---|---|
| Alan | Üstte başlık (12,5, 600, alan başlığı rengi), 5 altında kutu: 48 yükseklik, 10 köşe, 1,5 kenar (alan kenarı rengi), içte yanlarda 12. Değer 14; boşken ipucu, alan içi ipucu renginde. Varsa altında 4 boşlukla yardım yazısı (12, soluk yazı) |
| Hatalı alan | Alan gibi; kutu kenarı hata renginde. Yardım yazısının yerinde hata yazısı (12, 600, hata rengi). Alanın değeri değişince hata kalkar |
| Parola alanı | Alan gibi; kutunun sağında göster simgesi (18, soluk yazı). Değer gizli gelir; simgeye dokununca görünür olur ve simge gizle simgesine döner |
| Telefon alanı | Alan gibi; kutunun solunda "+90" (600), sağında 1,5 dikey çizgi (çizgi rengi) ve 10 boşluk. 10 hane yazılır; ipucu "5XX XXX XX XX" |
| Kod alanı | 6 kutu yan yana, aralarında 7. Kutu 50 yükseklik, 10 köşe, 1,5 kenar (alan kenarı rengi); rakam ortada, 21, 600. Sıradaki kutunun kenarı 2 kalınlık, bağlantı renginde |
| Hatalı kod alanı | Kod alanı gibi; bütün kutuların kenarı hata renginde. 7 altında hata yazısı (12, 600, hata rengi) |
| Parçalı seçici | İki veya üç eşit parçalı seçici; birden çok seçenekten biri seçilir. Zemin ikincil zemin, 12 köşe, içte 4. Parça 38 yükseklik, 9 köşe, yazı ortada 14 (üç parçada 13), 600, soluk yazı. Seçili parça "Seçili parçanın zemini" ve "Seçili parçanın yazısı" renginde. Başlığı varsa alan başlığı gibidir |
| Seçim alanı | Alan gibi; kutunun sağında aşağı ok simgesi (18, soluk yazı), değerle arası en az 8. Seçilmemişse ipucu "Seç". Dokununca seçim penceresi açılır |
| Pasif seçim alanı | Seçim alanı gibi; kutunun zemini ikincil zemin, kenarı çizgi rengi, yazısı ve oku alan içi ipucu renginde. Dokunulmaz |
| Pasif alan | Pasif seçim alanı gibi, oksuz. Yardım yazısı olabilir |
| Alan çifti | İki alan yan yana, eşit genişlikte, aralarında 10. Yardım ve hata yazısı ikisi için ortaktır: çiftin altında 4 boşlukla, tam genişlikte. Alanlardan biri hatalıysa hatalı alan olur, ortak yazının yerinde hata yazısı durur |
| Metin alanı | Alan gibi; kutu 104 yükseklik, yazı üstten başlar (içte üstte 11) ve alt satıra geçer. Altında solda yardım yazısı, sağda sayaç ("34/500"; 12, soluk yazı). Sınıra gelince daha fazla yazılmaz. Emoji sayaçta birden çok karakterdir |
| Arama alanı | Kutu 44 yükseklik, 12 köşe, 1,5 kenar (alan kenarı rengi), kart zemini; içte solda arama simgesi (18, soluk yazı), 9 sağında yazı (14; boşken ipucu, alan içi ipucu renginde). Kutunun 8 sağında filtre düğmesi: 44 × 44, 12 köşe, 1,5 kenar (alan kenarı rengi), kart zemini, ayar simgesi (20, bağlantı renginde). Seçili filtre varsa düğmenin sağ üst köşesinde, üstten ve sağdan 7 taşan rozet; içinde seçili filtre sayısı. Filtre düğmesi yoksa kutu tam genişliktedir |
| Filtre satırı | Ad araması olmayan listede arama alanının yerini alır. 44 yükseklik; solda not (sonuç sayısı), sağda arama alanındaki filtre düğmesi ve rozeti |
| Onay kutusu | En az 44 yükseklikte satır. Solda 22 × 22 kare, 6 köşe, 2 kenar (alan kenarı rengi); işaretliyse zemini ve kenarı ana düğme renginde, içinde tik simgesi (16, ana düğmenin yazısı renginde). 10 sağında yazı (13,5). Satırın her yeri dokunulur. Hatalıysa karenin kenarı hata renginde, 4 altında hata yazısı (12, 600, hata rengi) |
| Yıldız seçici | Başlığı alan başlığı gibi. Altında ortada 5 dolu yıldız (34), her birinin dokunma alanı 44 × 44, aralarında boşluk yok. Seçilen puana kadar olanlar puan yıldızı renginde, kalanlar alan kenarı renginde. Hatalıysa 4 altında ortada hata yazısı (12, 600, hata rengi) |
| Satır formu | Kart; içte üstte 12, yanlarda 14, altta 14. Üstte solda "1. satır" veya "1. kişi" gibi sıra (14, 700), sağda silme düğmesi: çarpı simgesi (18, soluk yazı), dokunma alanı 40; tek satır varken yoktur. Altında alanlar, 12 aralıkla |
| Anahtar satırı | Satır gibi; ok yerine anahtar: 46 × 28, 14 köşe, içinde kenardan 3 içeride 22 çapında top. Açık: zemini ana düğme renginde, topu sağda ve ana düğmenin yazısı renginde. Kapalı: zemini alan kenarı renginde, topu solda ve kart zemini renginde. Satırın her yeri dokunulur |
| Fotoğraf ızgarası | 3 sütun, aralarında 8. Kutu 78 yükseklik, 10 köşe; fotoğraf kutuyu kaplar, taşan kısmı ortadan kırpılır. İlk fotoğrafın sol altında, kenarlardan 6 içeride "Kapak" yazar (11, 600; kart zemini, 6 köşe, içte üstte-altta 1, yanlarda 6). Son kutu "Ekle": zeminsiz, 1,5 kenar (alan kenarı rengi), ortada alt alta artı simgesi (20) ve yazı (12,5, 600), ikisi de bağlantı renginde. Yüklenen fotoğrafın kutusunda ikincil zemin ve ortada küçük yükleniyor işareti durur |
| Ay takvimi | Üstte 44 yükseklikte satır: iki yanda geri ve ok simgesi (22, bağlantı renginde; dokunma alanı 44), ortada ay ve yıl ("Ocak 2027"; 15, 600). Altında 7 sütun: kısa gün adları (11,5, 600, soluk yazı; 24 yükseklik) ve günler (14, 500; 42 yükseklik), satırlar arası 4. Bugün bağlantı renginde, 700. Seçili gün ana düğme renginde, 12 köşe, yazısı ana düğmenin yazısı renginde, 700. Aralık seçiminde iki uç seçili gün gibidir, aradaki günlerin zemini bilgi kutusu rengindedir. Seçilemeyen gün ve seçilebilir günü olmayan ayın simgesi alan içi ipucu renginde; dokunulmaz |

**Düğmeler**

| Bileşen | Görünüm |
|---|---|
| Ana düğme | Tam genişlik, 48 yükseklik, 12 köşe, ana düğme renginde. Yazı ortada, 15, 600, ana düğmenin yazısı renginde. Bir ekranda bir tanedir. Basılınca istek bitene kadar dokunulmaz; yazısının yerinde ana düğmedeki küçük yükleniyor işareti döner |
| İkincil düğme çifti | Yan yana iki eşit düğme, aralarında 10. Düğme 44 yükseklik, 12 köşe, 1,5 kenar (alan kenarı rengi), zemin yok. Yazı ortada, 13, 600, bağlantı renginde |
| Pasif ikincil düğme | İkincil düğme gibi; kenarı çizgi rengi, yazısı alan içi ipucu renginde. Dokunulmaz |
| Tehlikeli düğme | Ana düğme gibi; zemini hata rengi. Yalnız onay penceresinde kullanılır |
| Simgeli bağlantı | Bağlantı (14), 32 yükseklik; solunda simge (18), 6 boşluk |

**İçerik**

| Bileşen | Görünüm |
|---|---|
| Bilgi kutusu | Bilgi kutusu renginde zemin, 10 köşe, içte üstte-altta 11, yanlarda 13. Yazı 13,5 |
| Simgeli bilgi kutusu | Bilgi kutusu gibi; solda simge (18, bağlantı renginde), 10 sağında yazı |
| Kart | Kart zemini, 1 kenar (çizgi rengi), 14 köşe, gölgesiz. İçte yanlarda 14 |
| Bilgi kartı | Kart; içinde alt alta etiket (12, soluk yazı) ve değer (14, 600) çiftleri. Çiftler arası 7, üstte ve altta 10. Not gibi serbest yazının değeri 400 kalınlıktadır ve satır kırılır |
| Satır kartı | Kart; içinde satırlar. Satırlar arasında 1 çizgi (çizgi rengi) |
| Satır | 48 yükseklik. Solda simge (alan başlığı rengi), 11 boşluk, yazı (14, 500), sağda ok simgesi (16). Dokununca ilgili ekranı veya pencereyi açar |
| Etiketli satır | Satır gibi; okun yerinde durum etiketi. Dokunulmaz |
| Değerli satır | Satır gibi; okun solunda seçili değer (13, soluk yazı) |
| Çıkış satırı | Satır gibi; simge ve yazı hata renginde, ok yoktur. İstek sürerken sağında küçük yükleniyor işareti döner ve satıra dokunulmaz |
| Tehlikeli satır | Çıkış satırı gibi; simgesi ve yazısı ekranın bölümündedir |
| Dış bağlantı satırı | Satır gibi; ok yerine dış bağlantı simgesi (16, soluk yazı). Telefonun başka bir uygulamasını açar |
| Profil başı | Solda 54 çapında daire (ana düğme renginde), içinde adın baş harfleri (18, 600, ana düğmenin yazısı renginde). 13 sağında alt alta ad (17, 700) ve rol etiketi |
| Rol etiketi | Yazı 12, 600, bağlantı renginde; zemin bilgi kutusu renginde, 6 köşe, içte üstte-altta 2, yanlarda 8 |
| Durum etiketi | Rol etiketi gibi, üç renkte. **Olumlu:** zemin bilgi kutusu renginde, yazı bağlantı renginde. **Nötr:** ikincil zemin, yazı alan başlığı renginde. **Olumsuz:** ikincil zemin, yazı hata renginde |
| Gün başlığı | 12,5 boyut, 700, soluk yazı. Listede ilk olmayan gün başlığının üstünde 3 fazladan boşluk |
| Bildirim kartı | Kart; içte üstte-altta 11, yanlarda 12. Solda 34'lük simge kutusu (10 köşe, ikincil zemin, simge 19 ve bağlantı renginde). 11 sağında alt alta başlık (14, 600), açıklama (13, alan başlığı rengi), saat (12, soluk yazı) |
| Okunmamış bildirim kartı | Bildirim kartı gibi; zemin ve kenar okunmamış bildirim renklerinde, başlık 700, simge kutusu ana düğme renginde, simgesi ana düğmenin yazısı renginde |
| Kayıt satırı | 1 kenar (çizgi rengi), 12 köşe, içte üstte-altta 10, yanlarda 12, zemin yok. Solda 32'lik simge kutusu (Bildirim kartındaki gibi), sağında başlık (14, 700) ve açıklama (13, soluk yazı) |
| Filtre etiketi | 30 yükseklik, 8 köşe, bilgi kutusu renginde zemin, içte solda 10, sağda 8. Yazı 12,5, 600, bağlantı renginde; 5 sağında çarpı simgesi (14). Dokununca o filtre kalkar. Etiketler yan yana, aralarında 6; sığmayan alt satıra geçer |
| Saha kartı | Kart; içte 10. Solda 84 × 84 küçük fotoğraf, 10 köşe, kutuyu kaplar ve ortadan kırpılır; fotoğraf yoksa ikincil zemin ve ortada resim simgesi (34, alan içi ipucu). 12 sağında alt alta: işletme adı (15, 700), "saha adı · ilçe" (13, soluk yazı), puan satırı, fiyat (14, 600; kartın altına yaslı). Sığmayan yazı tek satırda kalır, sonu "…" olur. Dokununca Saha sayfası açılır |
| Favori saha kartı | Saha kartı gibi; sağ üstte dolu kalp (20, bağlantı renginde; dokunma alanı 36, kenarlardan 6). İşletme adının sağında 30 boşluk kalır; ad kalbin altına girmez |
| Görünmeyen favori kartı | Favori saha kartı gibi; fotoğraf ve yazılar %50 saydam. Puan satırı yerine "Şu an yayında değil" (13, soluk yazı), fiyat yoktur. Kalp etkin kalır; karta dokunulmaz |
| İşletme saha kartı | Saha kartı gibi; yazılar alt alta: saha adı (15, 700), "tür · kaça kaç" ("Kapalı saha · 7'ye 7"; 13, soluk yazı), puan satırı, kartın altına yaslı durum etiketi. Dokununca Saha düzenle (19) açılır |
| Puan satırı | Dolu yıldız (14, puan yıldızı rengi), 4 sağında ortalama ("4,6"; 13, 600), 4 sağında yorum sayısı ("(38 yorum)"; 13, soluk yazı). Yorum yoksa yalnız "Henüz puan yok" (13, soluk yazı) |
| Puan bağlantısı | Dolu yıldız (16, puan yıldızı rengi), 5 sağında ortalama ("4,6"; 14, 700), 5 sağında "·" (soluk yazı), 5 sağında bağlantı: yorum sayısı ("38 yorum"). Yorum yoksa yalnız "Henüz puan yok" (13, soluk yazı) |
| Yıldızlar | 5 yıldız yan yana, aralarında 1. Puan kadarı dolu ve puan yıldızı renginde, kalanı dolu ve alan kenarı renginde. Ortalamada dolu yıldız sayısı, gösterilen ortalamanın tam kısmıdır ("4,6" → 4). Boyutu bulunduğu yerde yazar |
| Özellik etiketi | 30 yükseklik, 8 köşe, ikincil zemin, içte yanlarda 10. Simge (15) ve 6 sağında yazı (12,5, 600), ikisi de alan başlığı renginde. Etiketler yan yana, aralarında 8; sığmayan alt satıra geçer |
| Adres kartı | Kart. Üstte konum simgesi (18, alan başlığı rengi) ve 11 sağında adres (14), içte üstte-altta 12; adres alt satıra geçerse simge ilk satırla hizalı kalır; altında 1 çizgi (çizgi rengi) ve dış bağlantı satırı |
| Fiyat kartı | Kart, iç boşluksuz; 2 × 2 hücre, aralarında 1 çizgi (çizgi rengi). Hücre içte üstte-altta 10, yanlarda 14: etiket (12, soluk yazı) ve altında değer (15, 700). Sıra: "Hafta içi gündüz", "Hafta içi akşam", "Hafta sonu gündüz", "Hafta sonu akşam" |
| Gün seçici | Gün kutuları yan yana, aralarında 8; sağ kenara kadar uzanır ve yana kayar. Kutu 50 × 58, 12 köşe, 1,5 kenar (alan kenarı rengi); üstte gün (11,5, 600, soluk yazı: "Bugün", diğerlerinde [kısa gün adı](#yazım-biçimleri)), altında ayın günü (17, 700). Geçmiş günün kutusu zeminsizdir, kenarı çizgi renginde, yazıları alan içi ipucu renginde. Seçili kutu ana düğme renginde, kenarı da; yazıları ana düğmenin yazısı renginde. Ekran açılınca seçili kutu görünmüyorsa gün seçici, seçili kutu ortada duracak kadar kayar; baştaki ve sondaki kutularda kayma sınırda durur |
| Saat kutuları | 4 sütun, aralarında 8. Kutu 44 yükseklik, 10 köşe, saat ortada ("21:00"; 14). Boş: kart zemini, 1,5 kenar (alan kenarı rengi), 600. Dolu: ikincil zemin, kenarsız, yazı alan içi ipucu renginde, 500, üstü çizili; dokunulmaz. Seçili: ana düğme renginde, yazı ana düğmenin yazısı renginde, 600. Altında 10 boşlukla açıklama: 14'lük kareler (4 köşe, kutularla aynı renkte) ve yanlarında "Boş", "Dolu", saat seçiliyse "Seçili" (12, soluk yazı); kare ile yazı arası 6, ikililer arası 14 |
| Gün özeti | Solda günlü tarih (14, 700), sağda sayılar ("8 rezervasyon · 2 boş saat"; 13, soluk yazı). Sayılar sığmazsa kendi yerinde alt satıra geçer |
| Saat satırı | Solda saat (13,5, 600, alan başlığı rengi; 40 genişlik, yazı boyutuyla birlikte büyür), 10 sağında kutu: en az 52 yükseklik, 12 köşe, içte üstte-altta 7, yanlarda 12. Kutuda solda alt alta başlık (14, 600) ve varsa açıklama (12,5, soluk yazı); ikisi de tek satırda kalır, sığmazsa sonu "…". En sağda simge (16) ve 5 sağında tür (12, 600). Beş türü vardır:<br>**Uygulama:** bilgi kutusu renginde zemin; telefon simgesi, "Uygulama", bağlantı renginde; açıklama alan başlığı renginde.<br>**Telefon:** kart zemini, 1,5 kenar (bağlantı rengi); ahize simgesi, "Telefon", bağlantı renginde.<br>**Ödeme bekliyor:** ikincil zemin; başlık alan başlığı renginde; süre simgesi (soluk yazı), tür yazısı yok.<br>**Kapalı:** ikincil zemin; başlık alan başlığı renginde; kilit simgesi (soluk yazı), tür yazısı yok.<br>**Boş:** kart zemini, 1 kenar (çizgi rengi); başlık soluk yazı renginde; artı simgesi (20, bağlantı renginde), tür yazısı yok.<br>Başlamış saatte soldaki saat alan içi ipucu renginde; boşsa kutu zeminsiz, başlık alan içi ipucu renginde ve 500, artı simgesi ve açıklama yok |
| Saat arası notu | Ortalı, 12 boyut, soluk yazı; içte üstte-altta 2 |
| Gün saati satırı | Satır gibi, simgesiz: gün adı; değiştiyse olumlu durum etiketi "Değişti", sığmazsa gün adının altında; saat aralığı (13, 600, ana yazı) veya "Kapalı" (13, soluk yazı); ok |
| Puan özeti | Kart; içte üstte-altta 12, yanlarda 14. Solda ortalama (30, 700); 14 sağında alt alta: varsa başlık (14, 600; sığmazsa alt satıra geçer), yıldızlar (16) ve 6 sağında yorum sayısı ("38 yorum"; 13, soluk yazı) |
| Yorum kartı | Kart; içte üstte-altta 12, yanlarda 14. Yukarıdan aşağıya: baş satırı; 4 altında yıldızlar (14); 6 altında yorum (14); cevabı varsa 10 altında cevap listesi; gerekiyorsa 10 altında bağlantı "Cevap yaz" (13; solunda cevap simgesi 16, 6 boşluk). Baş satırı: yazanın adı soyadı (14, 600), 7 sağında tarih ("20 Aralık"; 12, soluk yazı), en sağda gerekiyorsa şikâyet bayrağı |
| Cevap listesi | Solda 2 kalınlıkta dikey çizgi (çizgi rengi), içte solda 12; cevaplar eskiden yeniye, aralarında 10. Her cevapta baş satırı: yazanın adı (13, 600), 7 sağında tarih (12, soluk yazı), gerekiyorsa en sağda şikâyet bayrağı. İşletme cevabında yazanın adı yerine işletme adı ve 6 sağında küçük rol etiketi "İşletme" (yazı 11, içte üstte-altta 1, yanlarda 6). Altında cevap (13,5, alan başlığı rengi) |
| Şikâyet bayrağı | Bayrak simgesi (16, soluk yazı), kartın sağ iç kenarına hizalı; dokunma alanı 40, baş satırını yükseltmez. Şikâyet penceresini açar. Kişi içeriği şikâyet ettiyse bayrak dolu ve alan içi ipucu renginde; dokunulmaz |
| Alıntı kutusu | İkincil zemin, 10 köşe, içte üstte-altta 10, yanlarda 12. Yazanın adı (13, 600, ana yazı), 4 sağında metin (13, alan başlığı rengi); en çok 2 satır, sonu "…" |
| Rezervasyon kartı | Kart; içte üstte-altta 12, yanlarda 14. Solda 50 × 58 tarih kutusu (12 köşe, ikincil zemin), içinde ortada alt alta kısa ay adı (11, 600, soluk yazı), ayın günü (18, 700), kısa gün adı (11, 600, soluk yazı). 12 sağında alt alta: işletme adı (15, 700) ve en sağda tutar (14, 600); "saha adı · ilçe" (13, soluk yazı); 3 altında saat aralığı (13,5, 600, alan başlığı rengi) ve yanında durum etiketi veya en sağda ek bilgi. İşletme adı ve saha satırı tek satırda kalır, sığmazsa sonu "…" |
| İlan kartı | Kart. Üstte rezervasyon kartının içeriği, tutarsız; altında 1 çizgi (çizgi rengi) ve aranan oyuncu satırları (içte üstte 9, altta 11, yanlarda 14; aralarında 5). Satırda mevki (13,5, 600), "· seviye" (13, soluk yazı), en sağda kalan yer ve ücret ("2 yer · 150 TL"; 13, 600). Dolu satırın yazıları alan içi ipucu renginde, sağında "Doldu" |
| İstek kartı | İlan kartı gibi; aranan oyuncu satırlarının yerinde tek satır: "İsteğin:" (13, soluk yazı), mevki ve seviye, en sağda durum etiketi |
| Aranan oyuncular kartı | Kart; satırlar en az 58 yükseklik, içte üstte-altta 8, aralarında 1 çizgi (çizgi rengi). Solda seçenek satırındaki halka, 12 sağında alt alta mevki (14, 600) ve "seviye · kişi başı ücret" (13, soluk yazı), en sağda yer (13, 600, bağlantı renginde). Dolu satırın halkası çizgi renginde, yazıları alan içi ipucu renginde; seçilemez. Seçim yapılmayan hâlde halka yoktur |
| Durum kartı | Kart. İçte üstte-altta 12: durum etiketi, 6 altında açıklama (14). Gerekiyorsa altında 1 çizgi (çizgi rengi) ve tehlikeli satır |
| Davet kartı | Kart, iç boşluksuz. Üst kısım içte üstte-altta 12, yanlarda 14: alt alta aranan sayı (14, 700) ve kabul ile bitiş (13, soluk yazı), sağda durum etiketi. Altında davet edilen kişiler, her birinin üstünde 1 çizgi (çizgi rengi): en az 56 yükseklik, içte üstte-altta 9, yanlarda 14; alt alta ad (14, 600) ve e-posta (13, soluk yazı), tek satırda kalır, sığmazsa sonu "…"; sağda durum etiketi, dokunulabiliyorsa ok simgesi (16, soluk yazı) |
| Doluluk kartı | Kart; içte 14. Yüzde (30, 700) ve 8 sağında "doluluk" (14, soluk yazı); 10 altında çubuk: 8 yükseklik, 4 köşe, ikincil zemin, dolan kısmı ana düğme renginde; 8 altında not |
| Gelir kartı | Kart; içte üstte-altta 4. Satırlar en az 52 yükseklik, içte üstte-altta 7, aralarında 1 çizgi (çizgi rengi). Solda alt alta ad (14, 500) ve açıklama (12,5, soluk yazı), sağda tutar (14, 600). Son satır toplamdır: ad 700, tutar 16 ve 700, açıklaması yok |
| Doluluk tablosu | Kart; içte üstte 12, yanlarda ve altta 14. Solda 36 genişlikte saat sütunu ("10:00"; 11, soluk yazı), sağında pazartesiden pazara 7 eşit sütun; üst satırda kısa gün adları (11, 600, soluk yazı). Hücre 24 yükseklik, 4 köşe, aralarında 2; içinde yüzde işaretsiz sayı (11, 600), zemini sayının doluluk renginde. Yazı doluluk 1–3'te ana yazı, 4 ve 5'te "Doluluk 4 ve 5'in yazısı" renginde. Açık saat yoksa zeminsiz "–" (400, alan içi ipucu). Tablonun 10 altında ölçek: "%0", beş renk kutusu (22 × 10, 3 köşe, aralarında 2), "%100" (12, soluk yazı), aralarında 8 |
| Kişi satırı | Solda 40 çapında daire (bilgi kutusu renginde), içinde adın baş harfleri (14, 700, bağlantı renginde). 11 sağında alt alta ad (14, 600), açıklama (13, soluk yazı), gerekiyorsa üçüncü satır: telefon (13, alan başlığı rengi; dokunulabiliyorsa 600, bağlantı renginde ve dokunma alanı 32 yükseklikte) veya başka bilgi (13, soluk yazı). Gerekiyorsa en sağda simge düğmesi (20, dokunma alanı 40). İçinde durduğu kartta üstte-altta 11 boşluk; aynı kartta birden çok kişi varsa aralarında 1 çizgi (çizgi rengi) |
| Gelen istek kartı | Kart; içte üstte-altta 11. Kişi satırı; 10 altında ikincil düğme çifti; gerekiyorsa 10 altında not |
| İşletme kartı | Kart; içte üstte-altta 12, yanlarda 14. Alt alta işletme adı (15, 700), "ilçe, il" (13, soluk yazı), üçüncü satır (13, alan başlığı rengi); gerekiyorsa 5 altında durum etiketi. 10 sağında, dikey ortada ok simgesi (16, alan başlığı rengi). Yazılar tek satırda kalır, sığmazsa sonu "…" |
| Kullanıcı kartı | Kart; içte üstte-altta 11, yanlarda 14. Kişi satırı: ad, e-posta; 4 altında, adla aynı hizadan başlayan rol etiketi ve gerekiyorsa 6 sağında durum etiketi. En sağda, dikey ortada ok simgesi (16, alan başlığı rengi) |
| Şikâyet kartı | Kart; içte üstte-altta 12, yanlarda 14, parçalar arası 8. Üst satır: nötr durum etiketi (içeriğin türü), 8 sağında şikâyet nedeni (14, 700), en sağda tarih (12, soluk yazı). Altında alıntı kutusu. Alt satır: "Şikâyet eden: <adı soyadı>" (13, soluk yazı), en sağda gerekiyorsa durum etiketi ve 8 sağında ok simgesi (16, alan başlığı rengi) |
| Test kartı satırı | Pencere içinde, en az 56 yükseklik, aralarında 1 çizgi. Alt alta kart numarası (14, 600) ve sonucu (13, soluk yazı) |

**Ekranın kalıcı ve üst parçaları**

| Bileşen | Görünüm |
|---|---|
| Alt menü | 62 yükseklik, kart zemini, üstte 1 çizgi. Düğmeler eşit genişlikte; her birinde simge (21), 3 altında yazı (10, 600). Yazı tek satırdır; düğmeye sığmazsa küçülür. Seçili düğme bağlantı renginde, diğerleri soluk yazı renginde. Düğmeler [Alt menü](#2-alt-menü) bölümündedir |
| Rozet | Alt menü simgesinin sağ üstünde: simgenin sol kenarından 13 içeride başlar, üst kenarından 5 yukarı taşar; rozet renginde zemin, 8 köşe, içte yanlarda 5. Sayı 10, 700, rozet yazısı renginde |
| Şerit | Bağlantı ve sunucu hatasında çıkar ([§4](#4-ortak-durumlar)). Alt menünün veya seçim çubuğunun 12 üstünde, ikisi de yoksa ekranın altından 12 yukarıda; yanlardan 12 içeride. En az 48 yükseklik, 12 köşe, şerit zemini; içte solda 16, sağda 8. Solda yazı (14, şerit yazısı renginde), sağda düğme (14, 700, şerit düğmesi renginde; 40 yükseklik, içte yanlarda 8). İçeriğin üstünde durur, sayfayla kaymaz. 4 saniye sonra kalkar; düğmeye dokununca hemen kalkar. Aynı anda bir şerit görünür; yenisi eskisinin yerini alır |
| Bilgi şeridi | Şeridin düğmesiz hâli; başarılı işlemi veya oturumun kapandığını ([§4](#4-ortak-durumlar)) bildirir, 4 saniye sonra kalkar. Ekranın altında ana düğme, alt çubuk veya ikincil düğme çifti varsa onun 12 üstünde durur |
| Seçim çubuğu | Ekranın altında sabit durur, sayfayla kaymaz. Kart zemini, üstte 1 çizgi (çizgi rengi), içte üstte 12, yanlarda 18, altta 14. Üst satırda solda seçim (13, soluk yazı), sağda tutar (16, 700), satıra sığmazsa altına geçer; 10 altında ana düğme. Hata olunca yalnız hata yazısı durur (12, 600, hata rengi) |
| Alt çubuk | Seçim çubuğu gibi; üst satırı yoktur, içinde yalnız ana düğme durur |
| Pencere | Ekranın altından açılır. Kart zemini, üst köşeleri 20, içte üstte 18, yanlarda 18, altta 22. Başlık 18, 700, altında 6 boşluk; başlığın sağında bağlantı olabilir (14). Başlık, altındaki not veya etiketle birlikte pencerenin en çok %40'ı yüksekliğindedir; sığmazsa kendi içinde kayar. Alanlar arası 12; ana düğme son alanın 16 altında. Ana düğmenin üstünde hata yazısı varsa yazı son alanın 16, ana düğme yazının 8 altındadır. Arkası %60 siyahla karartılır; karartılmış yere dokununca pencere kaydetmeden kapanır. Penceredeki istek sürerken pencere kapanmaz |
| Seçenek satırı | Pencere içinde, 50 yükseklik, aralarında 1 çizgi. Solda 21 çapında halka (2 kenar, soluk yazı rengi), 12 sağında yazı (14, 500). Seçili olanın halkası bağlantı renginde ve 6,5 kalınlıkta. Satırların üstündeki yazıyla arası 4, altındaki parçayla arası 8; başlığın hemen altındaysa başlığın 6 boşluğu geçerlidir. Seçim zorunluysa ve yapılmadıysa son satırın 4 altında hata yazısı (12, 600, hata rengi) |
| Seçim penceresi | Seçim alanına dokununca açılan pencere. Yukarıdan aşağıya: başlık; ekranın bölümünde yazıyorsa filtre düğmesiz arama alanı (başlıkla arası 6); seçenek satırları (arama alanıyla arası 4). Seçili değerin satırı seçili görünür. Satıra dokununca o değer seçilir ve pencere kapanır; düğme yoktur. Seçim alanı bir pencerenin içindeyse (ör. Filtrele) o pencerenin üstünde açılır ve onu karartır; kapanınca o pencereye dönülür, orada girilenler ve seçilenler kaybolmaz.<br>Arama alanı olan pencere ekranın %85'i yüksekliğindedir ve yazdıkça küçülmez; arama alanı olmayan pencere içeriği kadar uzar, en çok %85. Başlık ve arama alanı yerinde kalır, satırlar kayar; kayan satırlar pencerenin alt kenarına kadar uzanır, pencerenin alt boşluğu (22) son satırın altına eklenir. Pencere açılınca seçili satır görünmüyorsa liste, seçili satır ortada duracak kadar kayar.<br>Arama alanına yazdıkça satırlar beklemeden süzülür; eşleşme kuralı FR-22'deki ad aramasıyla aynıdır. Eşleşen yoksa satırların yerinde 50 yükseklikte ortalı satır durur; yazısı ekranın bölümündedir. Seçenekler sunucudan geliyorsa, gelene kadar satırların yerinde ortada küçük yükleniyor işareti durur; gelmezse ortalı satır: "Bağlantı kurulamadı." ve bağlantı "Yeniden dene" |
| Onay penceresi | Pencere; yukarıdan aşağıya: başlık, açıklama; gerekiyorsa 12 altında metin alanı veya bilgi kutusu; 16 altında tehlikeli düğme (geri alınabilen veya kimseye zarar vermeyen işlemde, ekranın bölümünde yazıyorsa ana düğme); 4 altında ortalı bağlantı (14, 44 yükseklik), pencereyi işlem yapmadan kapatır |
| Kayan form penceresi | Pencere gibi, ekranın %85'i yüksekliğinde. Başlık üstte, ana düğme altta yerinde kalır; aradaki parçalar kayar |
| Karar penceresi | Pencere; yukarıdan aşağıya: başlık; gerekiyorsa altında not veya durum etiketi; 10 altında ekranın bölümündeki parçalar, aralarında 13 (bölüm başlığının üstündeki fazladan boşluk burada 4'tür); 16 altında ikincil düğme çifti, solda reddetme. Yalnız okunan pencerede düğme yoktur. Pencere en çok ekranın %85'i yüksekliğindedir; sığmazsa parçalar kayar, başlık ve düğmeler yerinde kalır |
| Çakışma penceresi | Pencere; yukarıdan aşağıya: başlık; açıklama; 12 altında çakışan her saat için kayıt satırı, aralarında 12; ana düğme "Tamam", pencereyi kapatır. Kayıt satırının simgesi: uygulama rezervasyonunda takvim, telefon rezervasyonunda ahize, ödeme bekleyen saatte süre. Başlığı [kısa tarih ve saat](#yazım-biçimleri), açıklaması "<müşterinin adı> · Uygulama · 1.500 TL" (telefon rezervasyonunda "Telefon"); ödeme bekleyende "Ödeme bekliyor · En geç 18:07'de boşalır". Rezervasyon satırının sağında ok simgesi (16, soluk yazı) vardır, dokununca pencere kapanır ve Rezervasyon ayrıntısı (12) açılır; ödeme bekleyen satıra dokunulmaz. Satırlar sığmazsa pencere en çok %85 yükseklikte olur ve satırlar kayar |

**Durumlar**

| Bileşen | Görünüm |
|---|---|
| Durum görünümü | Yerinde kalan üst parçalarla alt menü arasında (alt menü yoksa ekranın altına kadar), dikey ve yatay ortada; yanlarda 34 boşluk. 72 çapında daire (bilgi kutusu renginde) ve içinde simge (34, bağlantı renginde); 6 altında başlık (16, 700); 7 altında açıklama (14, soluk yazı). Varsa 12 altında tam genişlik ana düğme |
| İskelet | İçerik gelene kadar onun yerinde duran soluk kutular, ikincil zemin renginde. Kart yerine 74 yükseklik ve 14 köşe; saha kartı yerine 104 yükseklik ve 14 köşe; rezervasyon kartı yerine 86, ilan kartı yerine 150, işletme kartı yerine 88, kullanıcı kartı yerine 94, şikâyet kartı yerine 134 yükseklik ve 14 köşe; gün başlığı yerine 70 × 14, 5 köşe; fotoğraf alanı yerine tam genişlik, 230 yükseklik, köşesiz |
| Yükleniyor işareti | 34 çapında dönen halka, 3 kalınlık. Halkanın kendisi Giriş başlığındaki saha çizgisi renginde, dönen parçası Açılış ve Giriş başlığının yazısı renginde |
| Küçük yükleniyor işareti | 24 çapında dönen halka, 2,5 kalınlık. Halka çizgi renginde, dönen parçası bağlantı renginde. Ana düğmede 20 çapında; halka ana düğmenin yazısı renginde ve opaklığı %35, dönen parçası ana düğmenin yazısı renginde |

**Ekran okuyucu**

Ekran okuyucu, telefonun ekrandakileri sesli okuyan özelliğidir. Yazısı olan parça kendi yazısıyla okunur. Yazısı olmayan veya yazısı yetmeyen ortak parçalarda şunlar okunur; yalnız bir ekranda bulunan simgenin yazısı o ekranın prompt'undadır:

| Parça | Okunan |
|---|---|
| Geri simgesi ve fotoğraf alanının geri düğmesi | "Geri" |
| Parola alanının simgesi | "Göster"; parola görünürken "Gizle" |
| Kod alanı | "Kod" |
| Filtre düğmesi | "Filtrele" |
| Filtre etiketi | Kendi yazısı ve "Filtreyi kaldır" ipucu |
| Satır formunun silme düğmesi | Satırın sırası ve "sil": "1. satır, sil", "1. kişi, sil" |
| Ay takviminin okları | "Önceki ay", "Sonraki ay" |
| Ay takviminin günü | [Günlü tarih](#yazım-biçimleri): "Cmt 26 Aralık" |
| Saat kutularında dolu saat | Saat ve "Dolu" |
| Yıldızlar | "5 üzerinden 4 yıldız" |
| Fotoğraf alanındaki ve ızgarasındaki fotoğraf | Sırası: "Fotoğraf 1" |
| İskelet ve yükleniyor işaretleri | "Yükleniyor" |
| İstek sürerken ana düğme | Düğmenin yazısı |

- Başlıklar başlık, dokunulan parçalar düğme olarak tanıtılır. Dokunulmayan düğmenin etkin olmadığı, seçili olanın seçili olduğu da okunur.
- Alanın ve formun hata yazısı, ekrana çıkınca kendiliğinden okunur.

## 4. Ortak durumlar

FR-64'teki durumlar bütün ekranlarda aynı görünür. Yükleniyor, bağlantı hatası, sunucu hatası ve boş durumlarında başlık, sekme çubuğu, arama alanı, filtre satırı, filtre etiketleri ve alt menü yerinde kalır; iskelet veya durum görünümü kalan yere gelir.

| Durum | Görünüm |
|---|---|
| Açılış | Açılış görünümü. Oturum sorulurken bağlantı veya sunucu hatası olursa yerine, kart ve form zemininde o hatanın durum görünümü gelir |
| Yükleniyor | İçeriğin yerinde iskelet durur. Bildirimler'de: gün başlığı, iki kart, gün başlığı, iki kart. Saha arama'da: dört saha kartı. Saha sayfasında: fotoğraf alanı ve üstünde fotoğraf alanının geri düğmesi; altında kenar boşluklarıyla ve 13 aralıkla 190 × 26 (6 köşe), 140 × 14 (5 köşe) ve 230 × 30 (8 köşe) kutular ve iki kart. Saha yorumları'nda: dört kart. Rezervasyonlarım'da: dört rezervasyon kartı. Rezervasyon ayrıntısında: 84 × 22 (6 köşe), 210 × 26 (6 köşe) ve 160 × 14 (5 köşe) kutular, 140 yükseklikte bir kart, iki kart. İlanlar'da: üç ilan kartı; filtre satırında sayı yazmaz. İlan ayrıntısında: 210 × 26 (6 köşe) ve 160 × 14 (5 köşe) kutular, 150 yükseklikte bir kart, 140 × 22 (6 köşe) kutu, 174 yükseklikte bir kart. İşletmem'de ve Saha düzenle'de: 13 aralıkla dört alan, her biri 90 × 12 (5 köşe) kutu ve 7 altında 48 yükseklikte (10 köşe) kutu. Takvim'de: 150 × 16 (5 köşe) kutu ve 10 aralıkla sekiz satır; satırda solda 34 × 14 (5 köşe), sağda 52 yükseklikte (12 köşe) kutu; gün seçici yerinde kalır. Sahalar'da (18): üç saha kartı. Çalışanlar'da: 64 yükseklikte iki kart, 110 × 22 (6 köşe) kutu, 230 yükseklikte bir kart. Raporlar'da: 112 yükseklikte bir kart, 70 × 22 (6 köşe) kutu, 166 yükseklikte bir kart, 210 × 22 (6 köşe) kutu, 420 yükseklikte bir kart; saha ve tarih alanları yerinde kalır. İşletmeler'de: dört işletme kartı. Kullanıcılar'da: dört kullanıcı kartı. Şikâyetler'de: dört şikâyet kartı |
| Bağlantı hatası | Sayfa açılırken bağlantı yoksa durum görünümü: bağlantı yok simgesi, "Bağlantı kurulamadı", "İnternetini kontrol edip yeniden dene.", ana düğme "Yeniden dene". Başlığı fotoğraf alanında olan ekranda üstte yalnız geri simgeli iç başlık durur |
| Sunucu hatası | Sunucu hata verirse (HTTP 500 ve üstü) veya cevap [bekleme süresi](03-technical-architecture.md#mobil-istekler) içinde gelmezse çıkar. Bağlantı hatasıyla aynı yerlerde ve aynı düzende görünür, yazıları farklıdır:<br>Sayfa açılırken uyarı simgesi, "Bir sorun oluştu", "Sorun bizden kaynaklanıyor. Biraz sonra yeniden dene.", ana düğme "Yeniden dene".<br>Şeritte ve seçim penceresinde "Bir sorun oluştu.", "Yeniden dene".<br>Pencerede ana düğmenin üstünde "Bir sorun oluştu. Yeniden dene."<br>"Devamı yüklenemedi." ve "Fotoğraf yüklenemedi." yazıları aynı kalır. Ekranın bölümünde yazısı olmayan beklenmedik hatalar da sunucu hatası gibi görünür. Ödeme isteğinde bu yazılar çıkmaz, bağlantı kopmuş gibi sonuç sorulur (Ekran 10) |
| Oturum düşmesi | Oturum kapanmışsa hangi ekranda olunursa olunsun Giriş (1) açılır ve bilgi şeridi çıkar: "Oturumun kapandı. Yeniden giriş yap." Nedeni yazmaz. Uygulama açılırken anlaşılırsa da böyledir. Önceki ekranlara geri dönülmez; girişten sonra açılan ekran [§2](#2-alt-menü)'dedir |
| Boş | Durum görünümü, düğmesiz. Simgesi ve metni ekranının bölümünde yazar |
| Ekrana dönme | Alt menüyle veya geri tuşuyla dönülen ekran bırakıldığı gibi durur: kaydırma yeri, seçili sekme ve filtreler korunur. Bilgiler arkada yenilenir; bu sırada iskelet çıkmaz, yenilenemezse eski bilgi kalır. Formda kaydedilmemiş bilgiler değişmez |
| Liste devamı | Sayfalı listede son kart veya satır ekrana girince sonraki 20 kayıt istenir. Gelene kadar listenin sonunda, ortada küçük yükleniyor işareti durur; son kartla arası 16. Gelmezse işaretin yerinde ortalı satır: "Devamı yüklenemedi." ve bağlantı "Yeniden dene"; dokununca aynı istek yeniden gönderilir. Liste bitince sonunda bir şey görünmez. Arama veya filtre değişince liste en üstten başlar |
| İşlem hatası | Sayfa açıldıktan sonra bir işlem bağlantı yüzünden yapılamazsa ekranın altında şerit çıkar: "Bağlantı kurulamadı.", düğme "Yeniden dene"; düğme aynı işlemi yeniden yapar. Kalp ve favoriden çıkarma gibi düğmesiz işlemler ekrana hemen yansır; işlem yapılamazsa eski hâline döner. Ana düğmeli işlemde girilen bilgiler ve seçimler silinmez; ana düğmeye yeniden basılabilir.<br>Pencere açıkken şerit çıkmaz; pencere açık kalır ve ana düğmenin 8 üstünde hata yazısı (12, 600, hata rengi) durur: "Bağlantı kurulamadı. Yeniden dene." |

## 5. Hesap ekranları

Bu bölümdeki ekranlarda alan hataları aynıdır:

| Durum | Hata yazısı |
|---|---|
| Ad boş | "Adını yaz." |
| Ad 100 karakterden uzun | "Ad en çok 100 karakter olabilir." |
| E-posta boş veya biçimi yanlış | "Geçerli bir e-posta yaz." |
| Telefon boş veya biçimi yanlış | "Cep telefonu 5 ile başlar ve 10 hanedir." |
| Belirlenen parola boş, kısa, harfsiz veya rakamsız | "Parola en az 8 karakter olmalı; bir harf ve bir rakam içermeli." |
| Belirlenen parola FR-03'teki üst sınırı aşıyor | "Parola çok uzun." |
| Girişte parola boş | "Parolanı yaz." |
| Parola değiştirirken mevcut parola boş | "Mevcut parolanı yaz." |
| Kod 6 haneden kısa | "6 haneli kodu yaz." |

### Ekran 1: Giriş

- **Kim:** Girişsiz
- **Amaç:** Hesaba girmek.
- **Zemin:** Kart ve form zemini; alt menü yok.
- **Bileşenler, yukarıdan aşağıya:**
  1. Giriş başlığı: "SahaBul", "Boş saati gör, yerini ayırt."
  2. Alan: "E-posta", e-posta klavyesi
  3. Parola alanı: "Parola"
  4. Bağlantı, sağa yaslı, 13 boyut: "Parolamı unuttum" → Ekran 3
  5. Ana düğme: "Giriş yap"
  6. Ortalı satır: "Hesabın yok mu?" ve bağlantı "Kayıt ol" → Ekran 2
  7. Esneyen boşluk
  8. İkincil düğme çifti: "Davet kodum var" → Ekran 4, "Sahalara göz at" → Ekran 7
- **Hata:** E-posta veya parola yanlışsa iki alan da hatalı alan olur; hata yazısı yalnız parolanın altında: "E-posta veya parola yanlış." Giriş başka nedenle engellenirse aynı görünümde bunun yerine şu yazılır ([ne zaman söylendiği](06-authentication-authorization.md#2-hesap-durumları)):

  | Neden | Hata yazısı |
  |---|---|
  | Giriş kilitli (FR-07) | "Çok fazla yanlış deneme yapıldı. 15 dakika sonra yeniden dene." |
  | Kayıt tamamlanmamış | "Kaydın tamamlanmadı. Aynı e-postayla yeniden kayıt ol." |
  | Hesap pasif | "Hesabın kapalı. Aynı e-postayla yeniden kayıt ol veya yeni bir davet kabul et." |
  | Hesap askıda | "Hesabın askıya alındı." |

- **Gereksinimler:** FR-06, 07

### Ekran 2: Kayıt

- **Kim:** Girişsiz
- **Amaç:** Oyuncu veya işletme sahibi hesabı açmak.
- **Zemin:** Kart ve form zemini; alt menü yok.
- **1. adım, bileşenler:**
  1. İç başlık: "Kayıt ol", "1/2"
  2. İlerleme çizgisi: 2 parça, 1. dolu
  3. Parçalı seçici: "Oyuncu" (seçili gelir), "İşletme sahibi". Alanlar iki rolde de aynıdır.
  4. Alan: "Ad soyad"
  5. Alan: "E-posta"
  6. Telefon alanı: "Telefon"
  7. Parola alanı: "Parola", yardım yazısı "En az 8 karakter, bir harf ve bir rakam"
  8. Yalnız işletme sahibi seçiliyse bilgi kutusu: "İşletme bilgilerini kayıttan sonra başvuru formunda yazarsın."
  9. Ana düğme: "Devam et"
- **2. adım, bileşenler:**
  1. İç başlık: "E-postanı doğrula", "2/2"
  2. İlerleme çizgisi: 2 parça, ikisi de dolu
  3. Açıklama: "6 haneli kodu **<e-posta>** adresine gönderdik."
  4. Kod alanı
  5. Not: "Kod 10 dakika geçerlidir. Gelmediyse spam klasörüne bak."
  6. Ortalı satır: bağlantı "Yeni kod iste". Bekleme sürerken pasif bağlantı olur ve kalan süreyi yazar: "Yeni kod iste (0:45)"
  7. Ana düğme: "Doğrula"
- **Hata:**
  - E-posta kayıtlıysa yalnız e-posta, telefon kayıtlıysa yalnız telefon hatalı alan olur; ikisi de kayıtlıysa ikisi birden. Backend iki hatayı tek cevapta, `fieldErrors` içinde döndürür. Yazılar FR-01'dedir.
  - Kod yanlışsa kod alanı hatalı kod alanı olur: "Kod yanlış veya süresi dolmuş."
  - Kod e-postası gönderilemezse bulunulan adımda kalınır ve şerit çıkar: "Kod gönderilemedi.", düğme "Yeniden dene".
- **Tamamlanınca:** Kod doğrulanınca oturum açılır (FR-04); açılan ekran [§2](#2-alt-menü)'dedir.
- **Gereksinimler:** FR-01, 02, 03, 04

### Ekran 3: Parola sıfırlama

- **Kim:** Girişsiz
- **Amaç:** Unutulan parolanın yerine yenisini belirlemek.
- **Zemin:** Kart ve form zemini; alt menü yok.
- **1. adım, bileşenler:**
  1. İç başlık: "Parolanı sıfırla", "1/3"
  2. İlerleme çizgisi: 3 parça, 1. dolu
  3. Açıklama: "E-postanı yaz, sana 6 haneli bir kod gönderelim."
  4. Alan: "E-posta"
  5. Ana düğme: "Kod gönder"
- **2. adım, bileşenler:**
  1. İç başlık: "Kodu gir", "2/3"
  2. İlerleme çizgisi: 3 parça, 2'si dolu
  3. Bilgi kutusu: FR-05'teki yazı
  4. Kod alanı
  5. Not: "Kod 10 dakika geçerlidir. Gelmediyse spam klasörüne bak."
  6. Ortalı satır: "Yeni kod iste", Ekran 2'deki gibi
  7. Ana düğme: "Kodu doğrula"
- **3. adım, bileşenler** (yalnız kod doğruysa açılır):
  1. İç başlık: "Yeni parola belirle", "3/3"
  2. İlerleme çizgisi: 3 parça, hepsi dolu
  3. Açıklama: "Kod doğrulandı. Şimdi yeni parolanı yaz."
  4. Parola alanı: "Yeni parola", yardım yazısı "En az 8 karakter, bir harf ve bir rakam"
  5. Not: "Parolan değişince açık oturumların hepsi kapanır."
  6. Ana düğme: "Parolayı değiştir"
- **Hata:** Kod yanlışsa 2. adımda kalınır ve kod alanı hatalı kod alanı olur: "Kod yanlış veya süresi dolmuş." Kod 3. adımda geçersizleşirse 2. adıma dönülür ve aynı yazı çıkar. Yazı, e-postanın kayıtlı olup olmamasına göre değişmez.
- **Tamamlanınca:** Giriş (1) açılır ve bilgi şeridi çıkar: "Parolan değişti. Yeni parolanla giriş yap."
- **Gereksinimler:** FR-03, 05

### Ekran 4: Daveti kabul et

- **Kim:** Girişsiz, oyuncu
- **Amaç:** Davet koduyla bir işletmenin çalışanı olmak.
- **Zemin:** Kart ve form zemini; alt menü yok.
- **Girişsizde 1. adım, bileşenler:**
  1. İç başlık: "Daveti kabul et", "1/2"
  2. İlerleme çizgisi: 2 parça, 1. dolu
  3. Açıklama: "Davet e-postasındaki kodu gir."
  4. Alan: "E-posta"
  5. Kod alanı, başlığı "Davet kodu"
  6. Ana düğme: "Devam et"
- **Girişsizde 2. adım, bileşenler** (yalnız kod doğruysa açılır). Alanlar, hesabın durumuna göredir (FR-67):

  | Hesabı olmayan veya kaydını tamamlamamış | Pasif hesabın sahibi |
  |---|---|
  | 1. İç başlık: "Daveti kabul et", "2/2" | 1. İç başlık: "Daveti kabul et", "2/2" |
  | 2. İlerleme çizgisi: 2 parça, ikisi de dolu | 2. İlerleme çizgisi: 2 parça, ikisi de dolu |
  | 3. Açıklama: "Kod doğrulandı. Şimdi telefonunu ve parolanı yaz." | 3. Açıklama: "Kod doğrulandı. Şimdi yeni parolanı yaz." |
  | 4. Telefon alanı: "Telefon" | 4. Parola alanı: "Yeni parola" ve parola kuralı |
  | 5. Parola alanı: "Parola" ve parola kuralı | 5. Ana düğme: "Çalışan olarak katıl" |
  | 6. Ana düğme: "Çalışan olarak katıl" | |

- **Giriş yapmış oyuncuda tek adım, bileşenler:**
  1. İç başlık: "Daveti kabul et" (adım sayısı ve ilerleme çizgisi yok)
  2. Açıklama: "Davet e-postasındaki kodu gir."
  3. Kod alanı, başlığı "Davet kodu"
  4. Bilgi kutusu: "Kabul edince hesabın çalışan hesabına döner. Parolan değişmez, yeniden giriş yaparsın."
  5. Ana düğme: "Çalışan olarak katıl"
- **Hata:**
  - Kod yanlışsa kod alanı hatalı kod alanı olur: "Kod yanlış veya süresi dolmuş." Kod 2. adımda geçersizleşirse 1. adıma dönülür ve aynı yazı çıkar.
  - "Çalışan olarak katıl" isteği sürerken ekrandan çıkılmaz.
  - Telefon kayıtlıysa telefon hatalı alan olur; yazısı FR-01'dedir.
- **Kabul engellenirse:**
  1. İç başlık: "Daveti kabul et"
  2. Açıklama: "**Daveti henüz kabul edemezsin.** Önce bunların bitmesi gerekiyor:"
  3. Engelleyen her kayıt için bir kayıt satırı: simge ve kayıt türü (süre "Ayırdığın saat", takvim "Gelecek rezervasyon", kişiler "Açık ilan", zarf "Cevaplanmamış istek", kişi onay "Katılacağın maç"); açıklamada işletme, saha ve saat: "Merkez Halı Saha · A Sahası · Cmt 26 Ara, 21:00"
  4. Ana düğme: "Tamam"
- **Kontenjan dolduysa:**
  1. İç başlık: "Daveti kabul et"
  2. Durum görünümü: kişiler simgesi, "Kontenjan doldu", "Aranan çalışan sayısı tamamlandı. Hesabında bir şey değişmedi.", ana düğme "Tamam"
- **Kod doğru ama hesap uygun değilse** iç başlık "Daveti kabul et" ve durum görünümü:

  | Durum | Simge | Başlık | Açıklama | Ana düğme |
  |---|---|---|---|---|
  | Oyuncu hesabı var, giriş yapılmamış | Giriş | "Önce giriş yap" | "Bu e-postayla oyuncu hesabın var. Giriş yapınca davete buradan devam edersin." | "Giriş yap" → Ekran 1 |
  | İşletme sahibi | Kişi çarpı | "Daveti kabul edemezsin" | "Bu e-postayla işletme hesabın var. İşletme hesabı çalışan olamaz." | "Tamam" |
  | Yönetici | Kişi çarpı | "Daveti kabul edemezsin" | "Yönetici hesabı çalışan olamaz." | "Tamam" |
  | Bir işletmede çalışıyor | Kişi çarpı | "Daveti kabul edemezsin" | "Zaten bir işletmede çalışıyorsun. Önce oradan ayrılman gerekiyor." | "Tamam" |
  | Hesap askıda | Kişi çarpı | "Daveti kabul edemezsin" | "Hesabın askıya alındı." | "Tamam" |
  | Davet eden işletmenin sahibi askıda | Kişi çarpı | "Daveti kabul edemezsin" | "Bu davet şu an kabul edilemez. Davet eden işletmeyle görüş." | "Tamam" |

  "Giriş yap" Giriş'i e-posta dolu açar. Bu hesapla giriş yapılınca Daveti kabul et, giriş yapmış oyuncunun görünümüyle ve kod dolu gelir; başka bir hesapla giriş yapılırsa o hesabın ilk ekranı açılır.
- **Tamamlanınca:** Hesabı olmayan, kaydını tamamlamamış veya pasif hesabı olan kişinin oturumu açılır ve Takvim (17) gelir. Giriş yapmış oyuncunun oturumu kapanır ve Giriş (1) açılır ([oturum düşmesi](#4-ortak-durumlar)). Diğer görünümlerdeki "Tamam", önceki ekrana döner.
- **Gereksinimler:** FR-01, 03, 14, 66, 67, 70

### Ekran 5: Hesabım

- **Kim:** Oyuncu, sahip, çalışan, yönetici
- **Amaç:** Hesap bilgilerini yönetmek ve çıkış yapmak.
- **Zemin:** Liste ekranlarının zemini.
- **Bileşenler, yukarıdan aşağıya:**
  1. Ana başlık: "Hesabım"
  2. Profil başı: adın baş harfleri, ad, rol etiketi (rolün adı)
  3. Bilgi kartı: "E-posta"; yönetici dışında "Telefon" (+90 ile)
  4. Yalnız onaylı sahipte satır kartı:
     - Satır, mağaza simgesi: "İşletmem" → Ekran 16
     - Satır, kişiler simgesi: "Çalışanlar" → Ekran 20
  5. Satır kartı:
     - Satır, kişi simgesi: "Adı değiştir" (yönetici dışında)
     - Satır, telefon simgesi: "Telefonu değiştir" (yönetici dışında)
     - Satır, kilit simgesi: "Parolayı değiştir"
     - Satır, zarf simgesi: "Çalışan davetini kabul et" → Ekran 4 (yalnız oyuncuda)
     - Değerli satır, ay simgesi: "Tema", değeri seçili tema
  6. Satır kartı: çıkış satırı, çıkış simgesi, "Çıkış yap" → Ekran 1
  7. Alt menü, "Hesabım" seçili
- **Yükleniyor:** Yoktur; bilgiler oturumla birlikte gelir. Ekran açılınca ve [ekrana dönünce](#4-ortak-durumlar) arkada yenilenir.
- **Pencereler:** Başarılı olunca pencere kapanır ve ekrandaki bilgi yenilenir.

  | Pencere | Bileşenler | Hata |
  |---|---|---|
  | Adı değiştir | Alan "Ad soyad" (mevcut ad dolu); ana düğme "Kaydet" | |
  | Telefonu değiştir | Telefon alanı (mevcut telefon dolu); ana düğme "Kaydet" | Telefon hatalı alan olur, yazısı FR-01'deki telefon hatasıdır |
  | Parolayı değiştir | Parola alanı "Mevcut parola"; parola alanı "Yeni parola" ve parola kuralı; ana düğme "Parolayı değiştir" | Mevcut parola hatalı alan olur: "Mevcut parola yanlış." |
  | Tema | Seçenek satırları: "Telefon ayarına uy", "Açık", "Karanlık". Düğme yoktur; seçince uygulanır ve pencere kapanır | |

- **Gereksinimler:** FR-03, 06, 08, 74

### Ekran 6: Bildirimler

- **Kim:** Oyuncu, sahip, çalışan
- **Amaç:** Kişiyi ilgilendiren olayları izlemek.
- **Zemin:** Liste ekranlarının zemini.
- **Bileşenler, yukarıdan aşağıya:**
  1. Ana başlık: "Bildirimler"; okunmamış bildirim varsa sağda bağlantı: "Tümünü okundu say"
  2. Bildirimler yeniden eskiye; her günün önünde gün başlığı ("Bugün", "Dün", sonra [tarih](#yazım-biçimleri))
  3. Her bildirim için bildirim kartı; okunmamışsa okunmamış bildirim kartı. Simge, başlık ve açıklama aşağıdaki tablodadır. Kime hangi bildirimin gittiği FR-58'dedir.
  4. Alt menü, "Bildirimler" seçili
- **Bildirimlerin simgesi ve metni,** türe göre (türler [veri modelindedir](04-database-design.md)). Telefon bildiriminde de aynı başlık ve açıklama yazar. Açıklamada "Maç" yazan türler rezervasyonun sahasını, tarihini ve saatini gösterir: oyuncuya giden bildirimde "Merkez Halı Saha · A Sahası, Cmt 26 Ara, 21:00", sahip ve çalışana gidende "A Sahası, Cmt 26 Ara, 21:00".

  | Bildirim türü | Simge | Başlık | Açıklama |
  |---|---|---|---|
  | `BOOKING_CONFIRMED` | Tik | "Rezervasyonun kesinleşti" | Maç |
  | `BOOKING_CANCELLED` | Çarpı | "Rezervasyonun iptal edildi" | Maç |
  | `REFUND_ISSUED` | Para | "Ücretin iade edildi" | "1.500 TL kartına iade edildi." |
  | `REVIEW_REPLIED` | Mesaj | "Yorumuna cevap geldi" | "Merkez Halı Saha · A Sahası" |
  | `JOIN_REQUEST_RECEIVED` | Kişi ekle | "İlanına istek geldi" | Maç |
  | `PARTICIPANT_LEFT` | Kişi eksi | "Bir oyuncu maçtan vazgeçti" | Maç |
  | `JOIN_REQUEST_ACCEPTED` | Kişi onay | "İsteğin kabul edildi" | Maç |
  | `JOIN_REQUEST_REJECTED` | Kişi çarpı | "İsteğin reddedildi" | Maç |
  | `PARTICIPANT_REMOVED` | Kişi eksi | "Maçtan çıkarıldın" | Maç |
  | `AD_CANCELLED`, rezervasyon iptal edildi | Çarpı | "Maç iptal edildi" | Maç |
  | `AD_CANCELLED`, ilan başka nedenle kapandı | Çarpı | "İlan kapandı" | Maç |
  | `NEW_BOOKING` | Takvim | "Yeni rezervasyon" | Maç |
  | `BOOKING_CANCELLED_FOR_BUSINESS` | Çarpı | "Rezervasyon iptal edildi" | Maç |
  | `APPLICATION_DECIDED`, onaylandı | Mağaza | "İşletmen onaylandı" | "Merkez Halı Saha" |
  | `APPLICATION_DECIDED`, reddedildi | Mağaza | "Başvurun reddedildi" | "Gerekçeyi görmek için dokun." |
  | `NEW_REVIEW` | Yıldız | "Yeni yorum yapıldı" | "A Sahası" |

  Bildirimde kişi adı yazmaz, çünkü bildirim telefonun kilit ekranında da görünür. "İlan kapandı" bildiriminde ilanın neden kapandığı yazmaz.
- **İşlemler:** Bildirime dokununca, `target_type` değerine göre ilgili ekran açılır: `BOOKING` Rezervasyon ayrıntısı (12), `AD` İlan ayrıntısı (14), `REVIEW` Saha yorumları (9), `BUSINESS` İşletmem (16). Dokunulan bildirim hemen okunmuş görünür; "Tümünü okundu say" hepsini okunmuş yapar (FR-57). Dokunulan bildirimin okunduğu kaydedilemezse hata çıkmaz; liste yenilenince bildirim yine okunmamış görünür.
- **Yenileme:** Liste ekrana dönünce, uygulama öne gelince ve uygulama açıkken bildirim gelince arkada yenilenir.
- **Telefon bildirimi:**
  - **İzin:** Android'in izin penceresi, kişi giriş yapıp veya kaydolup ilk ekranı açılınca bir kez çıkar. İzin verilmezse uygulama bir daha istemez ve hatırlatmaz; bu ekran ve rozet çalışmayı sürdürür. Kişi izni sonradan telefonun ayarlarından verebilir. Yöneticiden istenmez, çünkü ona bildirim gitmez.
  - **Uygulama açıkken** gelen bildirim için telefon bildirimi veya şerit çıkmaz; yalnız rozet ve bu liste yenilenir.
  - **Dokununca** rolün ilk ekranı, onun üstüne yukarıdaki ekran açılır; geri tuşu ilk ekrana döner. Ekran kişinin rolüne kapalıysa yalnız ilk ekran açılır. Oturum yoksa Giriş (1) açılır; girişten sonra bildirimin ekranı açılmaz.
  - **Görünüşü:** Simgesi zil, rengi açık temadaki ana düğme rengidir. Telefonun ayarlarında bildirim türünün adı "Bildirimler"dir.
- **Boş:** Durum görünümü, zil simgesi, "Henüz bildirimin yok", "Rezervasyon ve ilanlarındaki gelişmeler burada görünür." Sahip ve çalışanda ikinci cümle: "Rezervasyonlardaki gelişmeler burada görünür."
- **Gereksinimler:** FR-56, 57, 58

## 6. Saha gezme ekranları

### Ekran 7: Saha arama

- **Kim:** Girişsiz, oyuncu
- **Amaç:** Uygun sahayı bulmak.
- **Zemin:** Liste ekranlarının zemini.
- **Bileşenler, yukarıdan aşağıya:**
  1. Ana başlık: "Sahalar"
  2. Yalnız oyuncuda sekme çubuğu: "Tüm sahalar" (seçili gelir), "Favorilerim"
  3. Tüm sahalar sekmesinde:
     1. Arama alanı, ipucu "Saha veya işletme adı"
     2. Seçili filtre varsa filtre etiketleri, filtre başına bir tane: il ve ilçe ("İstanbul, Kadıköy" veya yalnız "İstanbul"), tarih ve saat ("Cmt 26 Ara, 21:00"), fiyat ("En az 900 TL", "En çok 1.600 TL" veya "900–1.600 TL"; ikisi aynıysa "900 TL"), puan ("4 ve üstü")
     3. Arama veya filtre varsa not: "<sayı> saha bulundu"
     4. Saha kartları, FR-22'deki sırayla. Fiyat, sahanın en düşük ve en yüksek fiyatıdır ("1.000–1.500 TL"; ikisi aynıysa tek fiyat). Tarih ve saat seçiliyse o saatin fiyatıdır: "21:00 · 1.500 TL".
  4. Favorilerim sekmesinde: favori saha kartları, son eklenen üstte; oyunculara görünmeyen saha görünmeyen favori kartıyla (FR-24)
  5. Alt menü, "Sahalar" seçili
- **Kaydırınca:** Kartların üstündeki parçalar yerinde kalır; yalnız kartlar kayar. Kısa ekranda veya klavye açıkken kartlara en az 120 yükseklik kalır; üstteki parçalar kalan yere sığmazsa kendi içinde kayar.
- **İşlemler:**
  - Arama alanına yazmayı bırakınca, 0,4 saniye sonra liste işletme ve saha adına göre süzülür (FR-22). Bu sürede yeniden yazılırsa süre baştan başlar.
  - Filtre düğmesi Filtrele penceresini açar. Filtre etiketine dokununca o filtre kalkar; il ve ilçe kalkınca tarih ve saat de kalkar.
  - Karta dokununca Saha sayfası açılır; filtrede tarih ve saat varsa sayfaya geçer (Ekran 8, "Saatler"). Favorilerim'den açılan sayfaya filtre geçmez.
  - Favorilerim'de kalbe dokununca saha onay sorulmadan favorilerden çıkar ve listeden kalkar.
- **Pencere: Filtrele.** Başlığın sağında bağlantı "Temizle" bütün alanları boşaltır. Bileşenler:
  1. Seçim alanı: "İl". Seçim penceresi "İl seç": arama alanı, ipucu "İl ara"; 81 il, Türk alfabesi sırasıyla. Eşleşen yoksa: "Eşleşen il yok."
  2. Seçim alanı: "İlçe", yardım yazısı "İsteğe bağlı". İl değişince ilçe boşalır. Seçim penceresi "İlçe seç": arama alanı, ipucu "İlçe ara"; ilk satır "Bütün ilçeler", sonra seçilen ilin ilçeleri Türk alfabesi sırasıyla. Eşleşen yoksa: "Eşleşen ilçe yok." "Bütün ilçeler" ilçe seçimini kaldırır ve ilçe seçilmemişken seçili görünür; arama alanına yazı yazılınca görünmez.
  3. Alan çifti: seçim alanı "Tarih", seçim alanı "Saat".
     - Seçim penceresi "Tarih seç": bugün ve sonraki 14 gün, [günlü tarih](#yazım-biçimleri) olarak ("Cmt 26 Aralık"); arama alanı yoktur. Bugünün bütün saatleri başladıysa bugün listede yoktur.
     - Seçim penceresi "Saat seç": 00:00'dan 23:00'a 24 tam saat; arama alanı yoktur. Tarih bugünse başlamış saatler listede yoktur.
     - Filtrele penceresi açılırken, tarih değişince ve "Sahaları göster"e basınca, seçili saat başlamışsa saat alanı boşalır. Seçili günün hiç saati kalmadıysa tarih de boşalır. "Sahaları göster"e basınca boşalan alan olursa pencere kapanmaz, hata yazısı çıkar.
  4. Alan çifti: alan "En az fiyat", alan "En çok fiyat"; ipucu "TL", sayı klavyesi. 0 yazılan alan boş sayılır.
  5. Parçalı seçici, başlığı "Puan": "Fark etmez" (seçili gelir), "3 ve üstü", "4 ve üstü"
  6. Ana düğme: "Sahaları göster". Basılınca pencere kapanır ve filtre uygulanır.

  İl seçilmemişken ilçe, tarih ve saat pasif seçim alanıdır; tarih ve saat alan çiftinin yardım yazısı: "Tarih ve saat için önce il seç."
- **Hata:** Tarih ve saatten yalnız biri seçiliyse boş olan hatalı alan olur: "Tarih ve saati birlikte seç." En az fiyat en çok fiyattan büyükse en çok fiyat hatalı alan olur: "En çok fiyat, en az fiyattan küçük olamaz." Fiyat Ekran 19'daki sınırlardan uzunsa: "Geçerli bir fiyat yaz." Hepsi alan çiftinin hata yazısıdır.
- **Boş:** Durum görünümü.
  - Tüm sahalar: arama-çarpı simgesi, "Uygun saha bulunamadı", "Aramayı veya filtreleri değiştirip yeniden dene."
  - Favorilerim: kalp simgesi, "Henüz favori sahan yok", "Saha sayfasındaki kalp simgesiyle sahayı buraya eklersin."
- **Gereksinimler:** FR-09, 17, 22, 24

### Ekran 8: Saha sayfası

- **Kim:** Girişsiz, oyuncu
- **Amaç:** Sahayı incelemek ve saat seçmek.
- **Zemin:** Kart ve form zemini; alt menü yok. Sayfa kayar; seçim çubuğu altta sabit durur.
- **Bileşenler, yukarıdan aşağıya:**
  1. Fotoğraf alanı: sahanın en çok 5 fotoğrafı. Favori düğmesi yalnız oyuncuda.
  2. Ayrıntı başlığı: işletme adı; alt yazı "saha adı · ilçe, il"
  3. Puan bağlantısı, ayrıntı başlığıyla arası 7; yorum sayısı → Ekran 9
  4. Özellik etiketleri: çatı simgesiyle "Kapalı saha" veya güneş simgesiyle "Açık saha"; kişiler simgesiyle "7'ye 7"; varsa duş simgesiyle "Duş", otopark simgesiyle "Otopark"
  5. Varsa düz yazı: sahanın açıklaması
  6. Bölüm başlığı "Adres"; adres kartı: işletmenin açık adresi, "ilçe / il"; dış bağlantı satırı, yön simgesi, "Yol tarifi" (FR-23)
  7. Bölüm başlığı "Fiyatlar"; fiyat kartı; 8 altında not: "Akşam fiyatı başlangıcı: 18:00. Hafta sonu: cumartesi ve pazar."
  8. Bölüm başlığı "Saat seç"; gün seçici; saat kutuları. Ayrıntılar aşağıda, "Saatler" maddesinde.
  9. Bölüm başlığı "Yorumlar"; başlıksız puan özeti; en yeni 2 yorum kartı, cevaplarıyla, şikâyet bayrağı ve "Cevap yaz" olmadan; ortalı satır: bağlantı "Bütün yorumları gör (38)" → Ekran 9. Yorum yoksa bu bölümde yalnız not: "Henüz yorum yok."
  10. Saat seçiliyse seçim çubuğu: "Cmt 26 Aralık · 21:00–22:00", tutar (FR-18'e göre), ana düğme "Saati ayır"
- **Saatler:**
  - Gün seçicide bugün ve sonraki 14 gün vardır (FR-26).
  - Sayfa Saha arama'dan tarih ve saat filtresiyle açıldıysa o gün seçili gelir; o saat hâlâ boşsa o da seçili gelir. Diğer durumlarda "Bugün" seçili gelir, saat seçili gelmez.
  - Saat kutuları seçilen günde başlayan saatleri sırayla gösterir. Gece yarısından sonraki saatler gerçek tarihinde, günün başında yer alır (FR-18).
  - Bugünün başlamış saatleri görünmez.
  - Rezerve edilmiş, ödeme için ayrılmış ve kapatılmış saat oyuncuya "dolu" görünür.
  - Sahanın o gün açık saati yoksa saat kutuları yerine bilgi kutusu: "Saha bu gün kapalı. Başka bir gün seç." Bugünün saatlerinin hepsi başladıysa: "Bugün için saat kalmadı. Başka bir gün seç."
  - Gün değişince saat kutularının yerinde, o yerin yüksekliği değişmeden, ortada küçük yükleniyor işareti durur. Saatler gelmezse ortalı satır: "Bağlantı kurulamadı." (sunucu hatasında "Bir sorun oluştu.") ve bağlantı "Yeniden dene".
- **Yenilenme:** [Sayfaya dönünce](#4-ortak-durumlar) ve uygulama öne gelince saha bilgileri ve saatler arkada yenilenir; seçili saat artık boş değilse seçim kalkar. Sayfa açık dururken kendiliğinden yenilenmez. O sırada dolan saat boş görünmeyi sürdürür, ayrılmak istenince dolduğu anlaşılır (FR-27).
- **Kaydırınca:** Fotoğraf alanı ekrandan çıkınca üstte iç başlık belirir: işletme adı; oyuncuda sağda kalp simgesi (favorideyse dolu).
- **İşlemler:**
  - Oyuncu kalbe dokununca saha favorilere eklenir veya favorilerden çıkar.
  - Boş saate dokununca saat seçilir; seçili saate yeniden dokununca veya başka güne geçince seçim kalkar.
  - "Saati ayır": oyuncuda saat ayrılır ve Ödeme ekranı (10) açılır; girişsizde Giriş yap penceresi açılır. İstek sürerken başka saat veya gün seçilemez, geri tuşu çalışmaz. Saat ayrılınca seçim kalkar, gün seçili kalır.
- **Pencere: Giriş yap** (yalnız girişsiz):
  1. Açıklama: "Saati ayırmak için giriş yapmalısın."
  2. Ana düğme: "Giriş yap" → Ekran 1
  3. Ortalı satır: "Hesabın yok mu?" ve bağlantı "Kayıt ol" → Ekran 2

  Giriş yapan veya kaydolan oyuncu Saha sayfasına döner; seçtiği gün seçili gelir, o saat hâlâ boşsa o da seçili gelir.
- **Hata:**
  - Saat başkası tarafından alınmışsa (FR-27) seçim kalkar, saat dolu görünür ve seçim çubuğunda yalnız hata yazısı durur: "Bu saat az önce doldu. Başka bir saat seç." Sayfa açıkken saat başladıysa veya çalışma saatlerinden çıkarıldıysa aynı yerde: "Bu saat artık seçilemez. Başka bir saat seç." Yazı, bir saate veya başka güne dokununca kalkar.
  - Saha oyunculara görünmüyorsa sayfanın yerinde geri simgeli iç başlık ve düğmesiz durum görünümü durur: saha simgesi, "Saha şu an yayında değil", "Başka bir saha seçebilirsin." Sayfa açılırken, yenilenirken, favoriye eklerken ve saat ayırırken anlaşılırsa da böyledir.
  - Harita açılamazsa bilgi şeridi: "Harita açılamadı." Ekran 12'de de aynıdır.
- **Gereksinimler:** FR-09, 15, 17, 18, 23, 24, 25, 26, 27, 46

### Ekran 9: Saha yorumları

- **Kim:** Girişsiz, oyuncu, sahip, çalışan
- **Amaç:** Bir sahanın bütün yorumlarını okumak.
- **Zemin:** Liste ekranlarının zemini; alt menü yok. Girişsiz ve oyuncu Saha sayfasından, sahip ve çalışan Saha düzenle'den (19) açar; bildirimden de açılır.
- **Bileşenler, yukarıdan aşağıya:**
  1. İç başlık: "Yorumlar"
  2. Puan özeti, başlığı "<işletme adı> · <saha adı>"
  3. Yorum kartları, yeniden eskiye. Kaldırılan yorum, altındaki cevaplar ve kaldırılan cevap görünmez (FR-63).
- **Role göre farklar:**

  | | Girişsiz | Oyuncu | Sahip | Çalışan |
  |---|---|---|---|---|
  | "Cevap yaz" | — | Her yorumda | Her yorumda | — |
  | Şikâyet bayrağı | — | Kendi yazdıkları dışında her yorum ve cevapta | İşletme cevapları dışında her yorum ve cevapta | İşletme cevapları dışında her yorum ve cevapta |

- **Pencereler:**

  | Pencere | Bileşenler | Hata |
  |---|---|---|
  | Cevap yaz | Alıntı kutusu: yorumu yazan ve yorum; metin alanı "Cevabın", sayaç "0/500"; yalnız sahipte bilgi kutusu "Cevabın, işletme adıyla ve "İşletme" etiketiyle görünür."; ana düğme "Gönder" | Cevap boşsa metin alanı hatalı alan olur: "Cevabını yaz." |
  | Şikâyet et | Not: "Neden şikâyet ediyorsun?"; seçenek satırları "Hakaret", "Spam", "Yanıltıcı bilgi", "Diğer" (hiçbiri seçili gelmez); metin alanı "Açıklama (isteğe bağlı)", ipucu "Yazmak istersen…", sayaç "0/300"; ana düğme "Şikâyet et" | Neden seçilmemişse seçenek satırlarının hata yazısı: "Bir neden seç." |

  Cevap gönderilince pencere kapanır ve cevap yorumun altında en sona eklenir. Şikâyet gönderilince pencere kapanır ve bayrak dolu olur.
- **Boş:** Durum görünümü, mesaj simgesi, "Henüz yorum yok", "Bu sahada oynayanlar maçtan sonra puan ve yorum yazabilir."
- **Hata:**
  - Saha oyunculara görünmüyorsa girişsiz kişide ve oyuncuda kartların yerinde Ekran 8'deki "Saha şu an yayında değil" görünümü durur. Sahibin hesabı askıdaysa çalışanda Ekran 18'deki durum görünümü durur.
  - Cevap yazılırken yorum kaldırıldıysa pencere kapanır, liste yenilenir ve bilgi şeridi çıkar: "Yorum kaldırıldığı için cevap yazılamaz."
  - Şikâyet edilirken yorum veya cevap kaldırıldıysa pencere kapanır, liste yenilenir ve bilgi şeridi çıkar: "İçerik kaldırıldığı için şikâyet edilemez."
  - Cevap veya şikâyet isteği hata aldıktan sonra pencere kapatılırsa liste yenilenir, çünkü istek kaydedilmiş olabilir.
- **Gereksinimler:** FR-09, 46, 47, 62, 63

## 7. Oyuncu ekranları

### Ekran 10: Ödeme

- **Kim:** Oyuncu
- **Amaç:** Ayrılan saatin ücretini ödemek.
- **Zemin:** Kart ve form zemini; alt menü yok.
- **Bileşenler, yukarıdan aşağıya:**
  1. İç başlık: "Ödeme"
  2. Simgeli bilgi kutusu, uyarı simgesi: "**Test ortamıdır, gerçek kart girmeyin.**" ve bağlantı "Test kartları" → Test kartları penceresi
  3. Rezervasyon kartı: ayrılan saat ve tutarı
  4. Bölüm başlığı: "Kart bilgileri"
  5. Alan: "Kart üzerindeki isim"
  6. Alan: "Kart numarası", ipucu "0000 0000 0000 0000", sayı klavyesi; rakamlar yazıldıkça dörderli gruplanır
  7. Alan çifti: alan "Son kullanma", ipucu "AA/YY"; parola alanı "CVV", ipucu "3 hane". İkisi de sayı klavyesiyle yazılır.
  8. Yalnız maça 3 saatten az kaldıysa (FR-29):
     1. Bilgi kutusu: "**Maça 3 saatten az kaldı.** Bu rezervasyon iptal ve iade edilemez."
     2. Onay kutusu, işaretsiz gelir: "İptal ve iade edilemeyeceğini anladım."
  9. Seçim çubuğu: solda süre simgesi (16), 6 sağında "Kalan süre" ve süre ("4:32"; 14, 700, ana yazı); sağda tutar; ana düğme "Öde"
- **Kaydırınca:** İç başlık, test uyarısı ve seçim çubuğu yerinde kalır; aradaki parçalar kayar.
- **İşlemler:**
  - Geri sayım, backend'in verdiği kalan saniyeden işler. Süre bitince ekran "Süre doldu" görünümüne geçer; açık pencere varsa kapanır. Ödeme isteği sürerken veya sonucu sorulurken süre biterse önce sonuç beklenir.
  - "Öde" basılınca istek bitene kadar düğme, alanlar, "Test kartları" bağlantısı ve geri simgesi dokunulmaz; geri simgesi alan içi ipucu renginde olur.
  - Telefon, kart bilgilerini kaydetmeyi ve doldurmayı önermez.
  - Ekran, maça 3 saatten fazla varken açılıp ödeme anında süre 3 saatin altına indiyse backend onay ister; bilgi kutusu ve onay kutusu o anda çıkar, sayfa onay kutusuna kayar.
  - Geri simgesi ve telefonun geri tuşu Çıkış onayı penceresini açar.
- **Pencereler:**
  - **Çıkış onayı,** onay penceresi: başlık "Ödemeden çıkılsın mı?"; açıklama "Saati senin için 5 dakikalığına ayırdık. Çıkarsan saat hemen boşalır ve başkası alabilir."; tehlikeli düğme "Saati bırak"; bağlantı "Ödemeye devam et". Saat bırakılınca Saha sayfasına dönülür. O sırada ödemenin alındığı anlaşılırsa pencere kapanır, "Rezervasyonun kesinleşti" görünümü gelir.
  - **Test kartları,** pencere: not "Birine dokununca numarası kart alanına yazılır. Son kullanma için geçmemiş bir tarih, CVV için 3 hane yaz."; [test kartlarının](03-technical-architecture.md) her biri için test kartı satırı, sonuçları "Ödeme başarılı", "Bakiye yetersiz", "Kart reddedildi". Satıra dokununca numara kart alanına yazılır ve pencere kapanır; düğme yoktur.
- **Hata:** Hatalı olan alan hatalı alan olur.

  | Durum | Hata yazısı |
  |---|---|
  | İsim boş | "Kart üzerindeki ismi yaz." |
  | Kart numarası eksik veya Luhn'a uymuyor | "Kart numarası geçersiz." |
  | Son kullanma boş veya AA/YY değil | "Son kullanma tarihini AA/YY olarak yaz." |
  | Son kullanma geçmiş | "Son kullanma tarihi geçmiş." |
  | CVV eksik | "CVV 3 hane olmalı." |
  | Onay kutusu işaretsiz | "Ödemek için bu kutuyu işaretle." |
  | Kart reddedildi, `INSUFFICIENT_FUNDS` | "Bakiye yetersiz. Başka bir kartla dene." |
  | Kart reddedildi, `CARD_DECLINED` | "Kart reddedildi. Başka bir kartla dene." |
  | Kart reddedildi, `NOT_TEST_CARD` | "Bu kart test kartı değil. Test kartlarından birini kullan." |

  Ret nedeni kart numarasının altında yazar; oyuncu kalan süre içinde yeniden dener. Son kullanma ve CVV birlikte hatalıysa iki yazı alan çiftinin altında art arda durur.
- **Ödemenin sonucu:** Form ve seçim çubuğu kalkar, yerine durum görünümü gelir.

  | Durum | İç başlıkta geri | Durum görünümü |
  |---|---|---|
  | Bağlantı koptu, sonuç soruluyor | Yok | Simge yerine küçük yükleniyor işareti; "Ödemenin sonucunu soruyoruz", "Bağlantı koptu. Bağlantı gelince sonucu öğreneceğiz…" |
  | Sonuç öğrenilemedi | Yok | Bağlantı yok simgesi; "Ödemenin sonucu öğrenilemedi", "İnternetini kontrol edip yeniden sor."; ana düğme "Yeniden sor", aynı ödeme denemesinin sonucunu yeniden sorar |
  | Süre doldu | Var | Süre doldu simgesi; "Süre doldu", "Ayırdığın saat boşaldı. Hâlâ boşsa yeniden seçebilirsin."; ana düğme "Saha sayfasına dön", Saha sayfasını aynı gün seçili açar. Geri simgesi de aynı yere döner, onay sorulmaz |
  | Ödeme alındı | Yok | Tik simgesi; "Rezervasyonun kesinleşti", "<işletme adı> · <saha adı>" ve alt satırda "Cmt 26 Aralık, 21:00–22:00"; ana düğme "Rezervasyonu gör" → Ekran 12; 12 altında ortalı bağlantı "Sahalara dön" → Ekran 7 |

  Sonuç kendiliğinden, en çok 30 saniye boyunca yeniden sorulur; öğrenilemezse "Ödemenin sonucu öğrenilemedi" görünümü gelir. Öğrenilen sonuca göre:

  | Sonuç | Ne olur |
  |---|---|
  | Ödeme alındı | "Rezervasyonun kesinleşti" |
  | Kart reddedildi | Form girilen bilgilerle geri gelir, ret nedeni kart numarasının altında yazar |
  | Ödeme alınmadı | Form girilen bilgilerle geri gelir; şerit: "Ödeme alınmadı.", düğme "Yeniden dene" yeniden öder |
  | Son ikisinde süre dolmuşsa | "Süre doldu" |

  Hata tablosunda olmayan bir nedenle ödeme yapılamazsa da "Ödeme alınmadı." şeridi çıkar. Sonuç öğrenilene kadar bu ekrandan çıkılamaz ve yeniden ödeme başlatılamaz (FR-38). Geri simgesinin olmadığı görünümlerde telefonun geri tuşu işlemez. Ödeme alındıktan sonra açılan ekran Ödeme'nin yerine geçer; geri basınca Ödeme'ye dönülmez.
- **Gereksinimler:** FR-28, 29, 32, 33, 35, 36, 37, 38, 40

### Ekran 11: Rezervasyonlarım

- **Kim:** Oyuncu
- **Amaç:** Kendi rezervasyonlarını izlemek.
- **Zemin:** Liste ekranlarının zemini.
- **Bileşenler, yukarıdan aşağıya:**
  1. Ana başlık: "Rezervasyonlarım"
  2. Sekme çubuğu: "Gelecek" (seçili gelir), "Geçmiş", "İptal edilmiş"
  3. Rezervasyon kartları; dokununca Rezervasyon ayrıntısı (12) açılır
  4. Alt menü, "Rezervasyon" seçili
- **Sekmeler:** Ödemesi tamamlanmamış saat hiçbir sekmede görünmez.

  | Sekme | İçerik ve sıra | Saatin yanında |
  |---|---|---|
  | Gelecek | Maçı bitmemiş rezervasyonlar; maçı en yakın olan üstte | Açık ilanı varsa olumlu durum etiketi "İlan açık"; ilanı dolduysa nötr "İlan doldu" |
  | Geçmiş | Maçı bitmiş rezervasyonlar; yeniden eskiye | En sağda: değerlendirildiyse verilen puan, yıldızlarla (12); değerlendirme hakkı varsa dolu yıldız simgesi (14) ve 4 sağında "Değerlendir" (13, 600), ikisi de bağlantı renginde |
  | İptal edilmiş | İptal edilenler; maç tarihine göre yeniden eskiye | "İşletme iptal etti" veya "Yönetici iptal etti", olumsuz; "Sen iptal ettin", nötr |

- **Kaydırınca:** Ana başlık ve sekme çubuğu yerinde kalır; kartlar kayar.
- **Boş:** Durum görünümü, takvim simgesi.
  - Gelecek: "Gelecek rezervasyonun yok", "Sahalar'dan boş bir saat seçip yerini ayırtabilirsin."
  - Geçmiş: "Geçmiş rezervasyonun yok", "Oynadığın maçlar burada görünür."
  - İptal edilmiş: "İptal edilmiş rezervasyonun yok", "İptal edilen rezervasyonlar ve iadeleri burada görünür."
- **Gereksinimler:** FR-31, 45

### Ekran 12: Rezervasyon ayrıntısı

- **Kim:** Oyuncu, sahip, çalışan, yönetici
- **Amaç:** Tek bir rezervasyonu görmek ve yönetmek.
- **Zemin:** Liste ekranlarının zemini; alt menü yok. Oyuncu Rezervasyonlarım'dan (11), diğer roller Takvim'den (17) açar; bildirimden de açılır.
- **Bütün rollerde üstte:**
  1. İç başlık: "Rezervasyon"
  2. Durum etiketi: "Kesinleşti" (olumlu); maç bittiyse "Oynandı" (nötr); iptal edildiyse "İptal edildi" (olumsuz)
  3. Ayrıntı başlığı, etiketle arası 6: işletme adı; alt yazı "saha adı · ilçe, il"
  4. Bilgi kartı: "Tarih" ("Cmt 26 Aralık"), "Saat" ("21:00–22:00"), "Tutar" ("1.500 TL"; telefon rezervasyonunda "1.500 TL, tesiste ödenir")
- **Oyuncuda altında, rezervasyonun durumuna göre:**

  | Gelecek | Geçmiş |
  |---|---|
  | 5. Satır kartı: satır, saha simgesi, "Saha sayfası" → Ekran 8; dış bağlantı satırı, yön simgesi, "Yol tarifi" (FR-23) | 5. Satır kartı: satır, saha simgesi, "Saha sayfası" → Ekran 8 |
  | 6. Satır kartı, kişiler simgesi. Açık veya dolmuş ilanı varsa değerli satır "İlanım", değeri "Açık · 2 yer" veya "Doldu" → Ekran 14. Yoksa ve maça en az 30 dakika varsa satır "İlan açıp oyuncu ara" → Ekran 15 | 6. Değerlendirme hakkı varsa bilgi kutusu: "Maç nasıldı? Puanın ve yorumun diğer oyunculara yol gösterir."; esneyen boşluk; ana düğme "Değerlendir" → Değerlendirme penceresi |
  | 7. Not: "Maça 3 saat kalana kadar iptal edersen ücretin tamamı iade edilir."; satır kartında tehlikeli satır, çarpı simgesi, "Rezervasyonu iptal et". Maça 3 saatten az kaldıysa satır yoktur, not: "Maça 3 saatten az kaldığı için iptal edilemez." Maç sürüyorsa not: "Maç oynanıyor, artık iptal edilemez." | 7. Değerlendirdiyse bölüm başlığı "Değerlendirmen"; yorum kartı, cevaplarıyla; şikâyet bayrağı ve "Cevap yaz" olmadan |

  Oyuncunun yorumu kaldırıldıysa (FR-63) ne "Değerlendir" ne "Değerlendirmen" görünür.
- **Oyuncuda, iptal edilmişse** bilgi kartından başlayarak:
  1. Bilgi kartı: "Tarih ve saat" ("Pzt 28 Aralık · 21:00–22:00"); "İptal eden" ve iptal tarihi ("İşletme, 23 Aralık", "Yönetici, 23 Aralık" veya "Sen, 23 Aralık"); kendisi iptal etmediyse "Gerekçe"
  2. Bölüm başlığı "İade"; bilgi kartı: "İade tutarı", "İade tarihi"
  3. Satır kartı: satır, saha simgesi, "Saha sayfası" → Ekran 8
- **Sahip, çalışan ve yöneticide** bilgi kartının altında:
  1. Bölüm başlığı: "Müşteri"
  2. Bilgi kartı: "Ad soyad"; "Kaynak": "Uygulama, kartla ödendi" veya "Telefon, <giren kişinin adı> girdi"
  3. Satır kartı: dış bağlantı satırı, telefon simgesi, müşterinin telefonu; telefonun arama uygulamasını açar. Açılamazsa bilgi şeridi: "Arama uygulaması açılamadı."
  4. Maç başlamadıysa satır kartı: tehlikeli satır, çarpı simgesi, "Rezervasyonu iptal et"
  5. İptal edildiyse tehlikeli satır yoktur; bilgi kartına "İptal eden" (adı ve iptal tarihi) ve varsa "Gerekçe" eklenir
- **Pencereler:**
  - **Rezervasyonu iptal et,** onay penceresi. Tehlikeli düğme "İptal et", bağlantı "Vazgeç".
    - Oyuncuda açıklama: işletme ve saha adı, alt satırda günlü tarih ve saat aralığı. Bilgi kutusu: "Ücretin tamamı, **1.500 TL**, kartına iade edilir." Açık veya dolmuş ilanı varsa kutuya eklenir: "Açık ilanın kapanır; katılan oyunculara bildirim gider."
    - Diğer rollerde açıklama: "A Sahası, Cmt 26 Aralık, 19:00–20:00". Metin alanı "Gerekçe", ipucu "Neden iptal ediyorsun?", sayaç "0/500". Bilgi kutusu: uygulama rezervasyonunda "Oyuncuya 1.500 TL iade edilir ve bildirim gider.", telefon rezervasyonunda "Telefon rezervasyonunda uygulamadan iade yapılmaz."
    - Başarılı olunca pencere kapanır, ekran iptal edilmiş hâline geçer.
  - **Değerlendir,** pencere: not "<işletme adı> · <saha adı>, Pzt 21 Aralık"; yıldız seçici "Puanın" (seçili gelmez); metin alanı "Yorumun", sayaç "0/500"; not "Gönderdikten sonra değiştiremezsin."; ana düğme "Gönder". Gönderilince pencere kapanır ve ekranda "Değerlendirmen" çıkar.
- **Hata:**
  - Oyuncunun iptal penceresi açıkken süre 3 saatin altına indiyse pencere açık kalır; tehlikeli düğmenin 8 üstünde hata yazısı durur: "Maça 3 saatten az kaldığı için iptal edilemez."
  - Diğer rollerin iptal penceresi açıkken maç başladıysa pencere yine açık kalır, hata yazısı aynı yerde durur: "Maç başladığı için iptal edilemez."
  - Pencere açıkken rezervasyonu başkası iptal ettiyse pencere kapanır ve ekran iptal edilmiş hâline geçer; hata yazısı çıkmaz.
  - İptal isteği hata aldıktan sonra "Vazgeç" denirse ekran yenilenir, çünkü bağlantı koptuğunda iptal gerçekleşmiş olabilir.
  - Gerekçe boşsa metin alanı hatalı alan olur: "Gerekçeyi yaz."
  - Değerlendirmede puan seçilmediyse yıldız seçicinin hata yazısı "Puan seç."; yorum boşsa metin alanı hatalı alan olur: "Yorumunu yaz." Yalnız eksik olanın hatası görünür.
  - Değerlendirme isteği hata aldıktan sonra pencere kapatılırsa ekran yenilenir, çünkü değerlendirme kaydedilmiş olabilir.
- **Gereksinimler:** FR-30, 31, 36, 41, 42, 44, 45, 48, 63, 69, 70

### Ekran 13: İlanlar

- **Kim:** Oyuncu
- **Amaç:** Oynanacak maç bulmak; kendi ilanlarına ve isteklerine ulaşmak.
- **Zemin:** Liste ekranlarının zemini.
- **Bileşenler, yukarıdan aşağıya:**
  1. Ana başlık: "İlanlar"
  2. Sekme çubuğu: "Tüm ilanlar" (seçili gelir), "İlanlarım", "İsteklerim"
  3. Tüm ilanlar sekmesinde:
     1. Filtre satırı; not "14 açık ilan", filtre varsa "2 ilan bulundu". Sayı, o ana kadar yüklenen kartların değil, listeye uyan bütün ilanların sayısıdır.
     2. Seçili filtre varsa filtre etiketleri, filtre başına bir tane: il ve ilçe ("İstanbul, Kadıköy" veya yalnız "İstanbul"), tarih ("Cmt 26 Ara"), mevki ("Forvet"), seviye ("İyi")
     3. İlan kartları
  4. İlanlarım sekmesinde ilan kartları, saatin yanında ilanın durumu
  5. İsteklerim sekmesinde istek kartları
  6. Alt menü, "İlanlar" seçili
- **Kartlar:** Karta dokununca İlan ayrıntısı (14) açılır. Kalan yer "2 yer", ücret "150 TL"; ücret 0 ise "Ücretsiz".

  | Sekme | İçerik ve sıra | Durum etiketi |
  |---|---|---|
  | Tüm ilanlar | Açık ilanlar; kendi ilanları, dolmuş ve kapanmış ilanlar yoktur. Maçı en yakın olan üstte | — |
  | İlanlarım | Önce açık ve dolmuş ilanlar, maçı en yakın olan üstte; sonra kapananlar, maç tarihine göre yeniden eskiye | "Açık" (olumlu), "Doldu" (nötr), "Kapandı" (nötr). Cevap bekleyen istek varsa en sağda sayısı: "3 istek" (13, 600, bağlantı renginde) |
  | İsteklerim | Önce cevap bekleyen ve kabul edilenler, maçı en yakın olan üstte; sonra sonuçlananlar ile maçı oynanmış veya iptal edilmiş olanlar, maç tarihine göre yeniden eskiye | Aşağıdaki tabloda |

  | İsteğin durumu | Etiket | Renk |
  |---|---|---|
  | `PENDING` | "Cevap bekliyor" | Nötr |
  | `ACCEPTED` | "Kabul edildi"; rezervasyon iptal edildiyse "Maç iptal edildi" | Olumlu; iptalde olumsuz |
  | `REJECTED` | "Reddedildi" | Olumsuz |
  | `REMOVED` | "Çıkarıldın" | Olumsuz |
  | `WITHDRAWN` | "Geri çektin" | Nötr |
  | `LEFT` | "Vazgeçtin" | Nötr |
  | `DROPPED` veya maça 30 dakikadan az kalmış `PENDING` | "Sona erdi" | Nötr |

- **Kaydırınca:** Ana başlık, sekme çubuğu, filtre satırı ve filtre etiketleri yerinde kalır; kartlar kayar. İlk 20 ilan gelir, sona yaklaştıkça 20'şer 20'şer devamı yüklenir ([Liste devamı](#4-ortak-durumlar)).
- **İşlemler:** Filtre düğmesi Filtrele penceresini açar. Filtre etiketine dokununca o filtre kalkar.
- **Pencere: Filtrele.** Başlığın sağında bağlantı "Temizle" bütün alanları boşaltır. Bileşenler:
  1. Seçim alanı: "İl" ve seçim alanı: "İlçe", Ekran 7'deki gibi; il seçilmemişken ilçe pasif seçim alanıdır
  2. Seçim alanı: "Tarih"; seçim penceresi "Tarih seç", Ekran 7'deki gibi. İl seçilmeden de seçilebilir.
  3. Alan çifti: seçim alanı "Mevki", seçim alanı "Seviye"
     - Seçim penceresi "Mevki seç": "Kaleci", "Defans", "Orta saha", "Forvet"; arama alanı yoktur. "Fark etmez" satırı olan ilan her mevki filtresine uyar.
     - Seçim penceresi "Seviye seç": "Başlangıç", "Orta", "İyi"; arama alanı yoktur.
  4. Ana düğme: "İlanları göster". Basılınca pencere kapanır ve filtre uygulanır.
- **Boş:** Durum görünümü.
  - Tüm ilanlar, filtre varken: arama-çarpı simgesi, "Uygun ilan bulunamadı", "Filtreleri değiştirip yeniden dene."
  - Tüm ilanlar, filtre yokken: kişiler simgesi, "Şu an açık ilan yok", "Yeni ilanlar açıldıkça burada görünür."
  - İlanlarım: kişiler simgesi, "Henüz ilan açmadın", "Kesinleşmiş bir rezervasyonun ayrıntısından oyuncu arayabilirsin."
  - İsteklerim: kişi ekle simgesi, "Henüz istek göndermedin", "Tüm ilanlar'dan bir maça katılma isteği gönderebilirsin."

  Tüm ilanlar boşken filtre satırında sayı yazmaz.
- **Gereksinimler:** FR-49, 50, 51, 54, 55, 73

### Ekran 14: İlan ayrıntısı

- **Kim:** Oyuncu
- **Amaç:** İlana katılmak veya kendi ilanını yönetmek.
- **Zemin:** Liste ekranlarının zemini; alt menü yok.
- **Katılmak isteyende bileşenler, yukarıdan aşağıya:**
  1. İç başlık: "İlan"; başlık bayrağı. Yönetici ilanı kaldırdıysa bayrak yalnız ilanı şikâyet etmiş kişide durur
  2. Ayrıntı başlığı: işletme adı; alt yazı "saha adı · ilçe, il"
  3. Bilgi kartı: "Tarih ve saat" ("Cmt 26 Aralık · 20:00–21:00"; maç bugünse başında "Bugün, "), "İlanı açan" (adı soyadı), varsa "Not"
  4. Bölüm başlığı "Aranan oyuncular"; aranan oyuncular kartı, yeri "2 yer" veya "Doldu", ücreti "kişi başı 150 TL" veya "Ücretsiz"
  5. İsteğin durumuna göre aşağıdaki tablodaki parçalar

  | İstek | "Aranan oyuncular" kartının altında |
  |---|---|
  | Göndermedi | Kartın satırları halkalıdır, dolmamış biri seçilir. Maça 1 saatten az kaldıysa satır seçilmeden de görünen simgeli bilgi kutusu, uyarı simgesi: "**Maça 1 saatten az kaldı.** İsteğin kabul edilirse katılımdan vazgeçemezsin." Sonra bilgi kutusu, yazısı ortalı: "Ücreti sahada ilan sahibine ödersin; uygulama tahsil etmez. İsteğin kabul edilirse birbirinizin telefonunu görürsünüz." Satır seçiliyse seçim çubuğu: "Forvet · İyi", "kişi başı 150 TL", ana düğme "İstek gönder" |
  | Cevap bekliyor | Bölüm başlığı "İsteğin"; durum kartı: "Forvet · İyi satırı için 24 Aralık'ta gönderdin."; tehlikeli satır, çarpı simgesi, "İsteği geri çek" |
  | Kabul edildi | Bölüm başlığı "İsteğin"; durum kartı: "Forvet · İyi olarak maça katılıyorsun."; tehlikeli satır, çarpı simgesi, "Katılımdan vazgeç"; not "Maça 1 saat kalana kadar vazgeçebilirsin." Maça 1 saatten az kaldıysa tehlikeli satır yoktur, not: "Maça 1 saatten az kaldığı için vazgeçemezsin."; maç sürüyorsa not: "Maç oynanıyor, artık vazgeçemezsin." Maç bittiyse durum kartı: "Forvet · İyi olarak maça katıldın."; tehlikeli satır ve not yoktur. Sonra bölüm başlığı "İlan sahibi"; kartta kişi satırı: adı, telefonu, sağda telefon simgesi (bağlantı renginde), telefonun arama uygulamasını açar; açılamazsa Ekran 12'deki bilgi şeridi çıkar. Rezervasyon iptal edildiyse durum kartı: "Rezervasyon iptal edildiği için ilan kapandı."; tehlikeli satır ve not yoktur |
  | Sonuçlandı | Bölüm başlığı "İsteğin"; durum kartı: "Bu ilana yeniden istek gönderemezsin." |

  Durum kartının etiketleri Ekran 13'teki tablodadır. İstek gönderildikten sonra "Aranan oyuncular" kartında halka yoktur.
- **İlan sahibinde bileşenler, yukarıdan aşağıya:**
  1. İç başlık: "İlan"; bayrak yoktur
  2. Durum etiketi: "Açık" (olumlu), "Doldu" veya "Kapandı" (nötr)
  3. Ayrıntı başlığı, etiketle arası 6: işletme adı; alt yazı "saha adı · ilçe, il"
  4. Bilgi kartı: "Tarih ve saat", varsa "Not"
  5. İlan dolduysa veya kapandıysa bilgi kutusu; yazıları aşağıdadır
  6. Bölüm başlığı "Aranan oyuncular"; halkasız aranan oyuncular kartı, yeri "dolan/aranan" ("1/2")
  7. Bölüm başlığı "İstekler (3)"; geliş sırasıyla gelen istek kartları: adı, "Forvet · İyi için istek", "Reddet" ve "Kabul et". Satırı doluysa "Kabul et" pasif ikincil düğme olur, altında not: "Bu satır dolu. Bir oyuncu ayrılırsa kabul edebilirsin."
  8. Katılan varsa bölüm başlığı "Katılanlar (2)"; kartta kişi satırları: adı, "Kaleci · Orta", dokunulabilir telefonu (telefonun arama uygulamasını açar; açılamazsa Ekran 12'deki bilgi şeridi çıkar), sağda kişi eksi simgesi (hata renginde) → Oyuncuyu çıkar penceresi. Maça 1 saatten az kaldıysa simge yoktur.
  9. Not: "Kabul ettiğin oyuncularla birbirinizin telefonunu görürsünüz."
  10. Satır kartı: tehlikeli satır, çarpı simgesi, "İlanı kapat"

  Cevap bekleyen istek yoksa bölüm başlığı yalnız "İstekler" olur ve altında not durur: hiç istek gelmediyse "Henüz istek yok. Yeni istek gelince bildirim alırsın.", hepsi cevaplandıysa "Cevap bekleyen istek yok."

  İlan kapandıysa 6, 7, 9 ve 10 görünmez; "Katılanlar"da kişi eksi simgesi yoktur.

  | İlan | Bilgi kutusu |
  |---|---|
  | Doldu | "Bütün yerler doldu. Biri ayrılırsa ilan yeniden açılır." |
  | Maça 30 dakikadan az kaldı | "Maça 30 dakikadan az kaldığı için ilan kapandı." |
  | Sahibi kapattı | "İlanı kapattın." |
  | Rezervasyon iptal edildi | "Rezervasyon iptal edildiği için ilan kapandı." |
  | Yönetici kaldırdı | "İlan yönetici tarafından kaldırıldı." |
  | Sahibi askıya alındı (FR-71) | "Hesabın askıya alındığı için ilan kapandı." |

- **Kaydırınca:** İç başlık ve seçim çubuğu yerinde kalır; aradaki parçalar kayar.
- **İşlemler:**
  - Satıra dokununca satır seçilir; başka satıra dokununca seçim değişir. Seçili satıra yeniden dokununca seçim ve seçim çubuğu kalkar.
  - "İstek gönder" onay sormaz; istek gidince "İsteğin" bölümü gelir.
  - "Kabul et" ve "Reddet" onay sormaz; işlem hemen yapılır, kart listeden kalkar. Kabul edilen oyuncu "Katılanlar"a eklenir. İşlem sürerken diğer isteklerin düğmelerine de basılamaz.
- **Pencereler:** İlk dördü onay penceresidir.

  | Pencere | Açıklama | Tehlikeli düğme | Bağlantı |
  |---|---|---|---|
  | "İstek geri çekilsin mi?" | "Bu ilana yeniden istek gönderemezsin." | "İsteği geri çek" | "Vazgeç" |
  | "Katılımdan vazgeçilsin mi?" | "Yerin boşalır ve ilan sahibine bildirim gider. Bu ilana yeniden istek gönderemezsin." | "Katılımdan vazgeç" | "Katılmaya devam et" |
  | "<oyuncunun adı> çıkarılsın mı?" | "Kaleci · Orta satırındaki yer boşalır. Oyuncuya bildirim gider ve bu ilana yeniden istek gönderemez." | "Çıkar" | "Vazgeç" |
  | "İlan kapatılsın mı?" | "Bekleyen istekler düşer ve ilan yeniden açılmaz. Kabul ettiğin oyuncular maça katılmaya devam eder, telefonlar görünür kalır." Cevap bekleyen istek ve katılan yoksa yalnız: "İlan yeniden açılmaz." | "İlanı kapat" | "Vazgeç" |
  | Şikâyet et | Ekran 9'daki Şikâyet et penceresinin aynısı, hatasıyla birlikte. Gönderilince pencere kapanır ve başlık bayrağı dolu olur; istek göndermeyi engellemez | — | — |

- **Hata:**
  - İstek gönderilirken seçilen satır dolmuşsa seçim kalkar, satır dolu görünür ve seçim çubuğunda yalnız hata yazısı durur: "Bu yer az önce doldu. Başka bir satır seç."; boş satır kalmadıysa "Bu yer az önce doldu. Başka boş yer yok." Başka satır seçilince seçim çubuğu normale döner.
  - Kabul veya ret sırasında istek artık beklemiyorsa (ör. oyuncu geri çektiyse) ekran yenilenir ve bilgi şeridi çıkar: "Bu istek artık cevap beklemiyor." Satır bu sırada dolduysa ekran yalnız yenilenir.
  - Vazgeçme veya çıkarma penceresi açıkken işlem yapılamaz hâle geldiyse pencere açık kalır; tehlikeli düğmenin 8 üstünde hata yazısı durur:

    | Pencere | Neden | Yazı |
    |---|---|---|
    | Vazgeçme | Süre 1 saatin altına indi | "Maça 1 saatten az kaldığı için vazgeçemezsin." |
    | Çıkarma | Süre 1 saatin altına indi | "Maça 1 saatten az kaldığı için oyuncu çıkarılamaz." |
    | Çıkarma | İlan kapandı | "İlan kapandığı için oyuncu çıkarılamaz." |
  - Pencere açıkken isteği karşı taraf değiştirdiyse veya rezervasyon iptal edildiyse pencere kapanır ve ekran güncel hâline geçer; hata yazısı çıkmaz.
  - Şikâyet edilirken ilan kaldırıldıysa pencere kapanır ve ekran yenilenir. İlan ona isteği olduğu için hâlâ görünüyorsa bilgi şeridi çıkar: "İlan kaldırıldığı için şikâyet edilemez."
  - Penceredeki işlem hata aldıktan sonra pencere kapatılırsa ekran yenilenir, çünkü bağlantı koptuğunda işlem yapılmış olabilir.
- **İlan kapandıysa veya kaldırıldıysa** ve kişi ilan sahibi değilse, bu ilana isteği de yoksa: bayraksız iç başlık ve durum görünümü; kişiler simgesi, "Bu ilan artık yok", "İlan kaldırılmış veya kapanmış olabilir."
- **Gereksinimler:** FR-49, 51, 52, 53, 54, 55, 62, 63, 71, 72

### Ekran 15: İlan aç

- **Kim:** Oyuncu
- **Amaç:** Kesinleşmiş rezervasyon için oyuncu aramak.
- **Zemin:** Kart ve form zemini; alt menü yok. Rezervasyon ayrıntısından (12) açılır.
- **Bileşenler, yukarıdan aşağıya:**
  1. İç başlık: "İlan aç"
  2. Rezervasyon kartı, tutarsız: ilanın açılacağı rezervasyon; dokunulmaz
  3. Bölüm başlığı: "Aranan oyuncular"
  4. Satır formları; ekran tek satırla açılır. Her satırda:
     1. Alan çifti: seçim alanı "Mevki"; alan "Kaç kişi", ipucu "1", sayı klavyesi
     2. Parçalı seçici, başlığı "Seviye": "Başlangıç", "Orta" (seçili gelir), "İyi"
     3. Alan: "Kişi başı ücret", ipucu "TL", sayı klavyesi, yardım yazısı "Yalnız bilgidir; uygulama tahsil etmez."
  5. Simgeli bağlantı, artı simgesi: "Satır ekle". 5 satır olunca görünmez (FR-48).
  6. Metin alanı: "Not (isteğe bağlı)", ipucu "Örn. maçtan 15 dakika önce sahada olalım.", sayaç "0/500"
  7. Bilgi kutusu: "İsteğini kabul ettiğin oyuncularla birbirinizin telefon numarasını görürsünüz."
  8. Ana düğme: "İlanı yayınla"
- **Kaydırınca:** İç başlık yerinde kalır; ana düğme dahil diğer parçalar kayar.
- **İşlemler:**
  - "Satır ekle" sona boş satır ekler. Silme düğmesi satırı onay sormadan siler; kalanların sırası yeniden numaralanır.
  - İlan yayınlanınca bu ekranın yerine İlan ayrıntısının (14) ilan sahibi görünümü açılır; geri basınca İlan aç'a dönülmez. Yayınlanırken forma dokunulmaz, geri tuşu çalışmaz.
  - Form açıldığı hâlden farklıysa geri simgesi ve telefonun geri tuşu, Ekran 19'daki yeni sahanın çıkış onayını açar.
- **Seçim penceresi "Mevki seç":** "Kaleci", "Defans", "Orta saha", "Forvet", "Fark etmez"; arama alanı yoktur.
- **Hata:** Hatalı olan alan hatalı alan olur; mevki ve kişi sayısının yazısı alan çiftinin altında durur. Sayfa ilk hatalı alana kayar.

  | Durum | Hata yazısı |
  |---|---|
  | Mevki seçilmedi | "Mevki seç." |
  | Kişi sayısı boş | "Kaç kişi aradığını yaz." |
  | İkisi de boş | "Mevki seç ve kaç kişi aradığını yaz." |
  | Kişi sayısı 1–10 dışında | "Kişi sayısı 1 ile 10 arasında olmalı." |
  | Mevki seçilmedi, kişi sayısı da 1–10 dışında | "Mevki seç. Kişi sayısı 1 ile 10 arasında olmalı." |
  | Ücret boş | "Ücreti yaz. Ücretsizse 0 yaz." |
  | Ücretin tam kısmı 8 haneden veya kuruşu 2 haneden uzun | "Geçerli bir ücret yaz." |

  İlan artık açılamıyorsa ekran kapanır, Rezervasyon ayrıntısı (12) güncel hâliyle görünür ve bilgi şeridi çıkar:

  | Durum | Bilgi şeridi |
  |---|---|
  | Maça 30 dakikadan az kaldı | "Maça 30 dakikadan az kaldığı için ilan açılamaz." |
  | Rezervasyon bu sırada iptal edildi | "Rezervasyon iptal edildiği için ilan açılamaz." |

  Rezervasyonun zaten açık ilanı varsa, örneğin ilan yayınlandı ama bağlantı koptuysa, o ilanın ayrıntısı açılır; hata yazısı çıkmaz.
- **Gereksinimler:** FR-48, 49, 53

## 8. İşletme ekranları

### Ekran 16: İşletmem

- **Kim:** Sahip
- **Amaç:** Onaydan önce başvuruyu, onaydan sonra işletme bilgilerini yönetmek.
- **Zemin:** Formda kart ve form zemini, başvuru incelenirken liste ekranlarının zemini. Onaydan önce alt menü vardır, "İşletmem" seçilidir. Onaydan sonra Hesabım'dan (5) açılır, alt menü yoktur.
- **Başvuru formu, yukarıdan aşağıya:**
  1. Ana başlık: "İşletmem"
  2. Açıklama: "İşletmeni tanıt. Yönetici onaylayınca saha ekleyip rezervasyon almaya başlarsın."
  3. Alan: "İşletme adı", ipucu "Örn. Merkez Halı Saha"
  4. Parçalı seçici, başlığı "İşletme telefonu": "Cep telefonu" (seçili gelir), "Sabit hat / 0850"
  5. Alan: "Numara", sayı klavyesi; ipucu cep telefonunda "5XX XXX XX XX", sabit hatta "2XX XXX XX XX". Alanda "+90" yazmaz; kişi yalnız kendi yazdığı 10 haneyi görür, rakamlar yazıldıkça gruplanır ("216 000 00 00").
  6. Alan çifti: seçim alanı "İl", seçim alanı "İlçe". İl seçilmemişken ilçe pasif seçim alanıdır; il değişince ilçe boşalır. Seçim pencereleri Ekran 7'deki gibidir, "Bütün ilçeler" satırı yoktur.
  7. Metin alanı: "Açık adres", ipucu "Mahalle, cadde veya sokak, numara", sayaç "0/500"
  8. Alan: "Vergi numarası", ipucu "Yalnız rakam", yardım yazısı "En çok 30 hane, boşluksuz.", sayı klavyesi
  9. Ana düğme: "Başvuruyu gönder"
- **Başvurunun durumuna göre:**

  | Durum | Ekran |
  |---|---|
  | Başvuru gönderilmedi | Başvuru formu |
  | `PENDING` | Ana başlık "İşletmem"; durum kartı: nötr etiket "İnceleniyor", "Başvurun yöneticinin kararını bekliyor. Sonuç bildirimle gelir."; bölüm başlığı "Başvurun"; bilgi kartı: "İşletme adı", "Telefon" (+90 ile), "İl / ilçe" ("İstanbul / Kadıköy"), "Açık adres", "Vergi numarası". Başvuru bu durumdayken değiştirilemez |
  | `REJECTED` | Başvuru formu, açıklamanın yerinde durum kartı: olumsuz etiket "Reddedildi", "**Gerekçe:** <yöneticinin gerekçesi>". Form son gönderilen bilgilerle dolu gelir, vergi numarası da değiştirilebilir. Ana düğme "Yeniden gönder" |
  | `APPROVED` | İç başlık "İşletmem"; formun 3–7. parçaları kayıtlı bilgilerle dolu; pasif alan "Vergi numarası", yardım yazısı "Vergi numarası değiştirilemez."; ana düğme "Kaydet" |

- **Kaydırınca:** Başlık ve alt menü yerinde kalır; ana düğme dahil diğer parçalar kayar.
- **İşlemler:**
  - Başvuru gönderilince ekran `PENDING` hâline geçer. Başvuru başka bir cihazdan gönderildiyse veya reddedildiyse ekran son hâlini gösterir; onaylandıysa rolün alt menüsü değişir ve Takvim (17) açılır. Uygulama öne gelince de son hâl istenir.
  - "Kaydet" yeniden onay istemez; ekranda kalınır ve bilgi şeridi çıkar: "Değişiklikler kaydedildi."
  - Onaydan sonra kaydedilmemiş değişiklik varken geri simgesi ve telefonun geri tuşu **çıkış onayı** açar. Onay penceresi: başlık "Kaydetmeden çıkılsın mı?"; açıklama "İşletme bilgilerinde yaptığın değişiklik silinir."; tehlikeli düğme "Kaydetmeden çık"; bağlantı "Düzenlemeye devam et". Kaydetme sürerken geri tuşu çalışmaz.
  - Telefon türü değişince yazılan numara silinmez.
- **Hata:** Hatalı olan alan hatalı alan olur; il ve ilçenin yazısı alan çiftinin altında durur, il seçilmediyse yalnız il, seçildiyse yalnız ilçe alanının kenarı hata renginde olur. Sayfa ilk hatalı alana kayar.

  | Durum | Hata yazısı |
  |---|---|
  | İşletme adı boş | "İşletme adını yaz." |
  | İşletme adı 150 karakterden uzun | "İşletme adı en çok 150 karakter olabilir." |
  | Cep telefonu seçili, numara boş veya biçimi yanlış | "Cep telefonu 5 ile başlar ve 10 hanedir." |
  | Sabit hat / 0850 seçili, numara boş veya biçimi yanlış | "Sabit hat 2, 3 veya 4 ile, 0850 numarası 850 ile başlar." |
  | İl seçilmedi | "İl ve ilçe seç." |
  | Yalnız ilçe seçilmedi | "İlçe seç." |
  | Açık adres boş | "Açık adresi yaz." |
  | Vergi numarası boş | "Vergi numarasını yaz." |
  | Vergi numarasında rakam dışında karakter var | "Yalnız rakam yaz." |
  | Vergi numarası 30 haneden uzun | "Vergi numarası en çok 30 hane olabilir." |
  | Vergi numarası başka başvuruda kullanılıyor (FR-11) | "Bu vergi numarasıyla başvuru yapılmış." |

- **Gereksinimler:** FR-11, 12, 68

### Ekran 17: Takvim

- **Kim:** Sahip, çalışan, yönetici
- **Amaç:** Bir sahanın gün içindeki saatlerini görmek ve yönetmek.
- **Zemin:** Liste ekranlarının zemini. Yönetici İşletmeler'den (22) açar; onda alt menü yoktur.
- **Bileşenler, yukarıdan aşağıya:**
  1. Ana başlık: "Takvim". Yöneticide iç başlık: işletme adı; ad gelene kadar "Takvim".
  2. Sekme çubuğu: işletmenin sahaları, ekleniş sırasıyla; ilki seçili gelir. Saha değişince seçili gün korunur
  3. Gün seçici: önceki 30 gün, bugün ve sonraki 14 gün; "Bugün" seçili gelir
  4. Gün özeti: "Cmt 26 Aralık"; sağda "8 rezervasyon · 2 boş saat". Uygulama ve telefon rezervasyonları birlikte sayılır, boş saatlerden yalnız başlamamış olanlar sayılır. Başlamamış saati kalmayan günde yalnız "8 rezervasyon" yazar.
  5. Seçilen günün saat satırları, sırayla
  6. Sahip ve çalışanda alt menü, "Takvim" seçili
- **Saatler:** Gece yarısından sonraki saatler gerçek tarihinde, günün başında yer alır (FR-18). Arada sahanın kapalı olduğu süre varsa yerinde saat arası notu durur: "02:00–10:00 arası kapalı". Bugünün çalışma saatleri gün içinde değiştirildiyse, yeni saatlerin dışında kalan başlamış rezervasyon da satırında görünür.

  | Saat | Başlık | Açıklama | Dokununca |
  |---|---|---|---|
  | Uygulama rezervasyonu | Müşterinin adı soyadı | Tutar | Rezervasyon ayrıntısı (12) |
  | Telefon rezervasyonu | Müşterinin adı soyadı | Tutar | Rezervasyon ayrıntısı (12) |
  | Ödeme bekliyor | "Ödeme bekliyor" | "En geç 18:07'de boşalır" | Dokunulmaz |
  | Kapalı | "Kapalı" | "<kapatanın adı> kapattı" | Başlamadıysa Saat açılsın mı? penceresi |
  | Boş | "Boş" | Saatin fiyatı; sahanın fiyatı eksikse "Fiyat eksik" | Başlamadıysa saat penceresi |

- **Role göre farklar:** Yönetici rezervasyonları görür ve ayrıntısından iptal eder; boş ve kapalı saate dokunamaz, boş saatte artı simgesi yoktur (FR-69). Sahibin hesabı askıdaysa çalışanda da böyledir ve gün seçicinin üstünde simgeli bilgi kutusu durur, uyarı simgesi: "**İşletme sahibinin hesabı askıda.** Yalnız takvimi görebilir ve rezervasyon iptal edebilirsin." (FR-70)
- **Saha o gün kapalıysa** gün özetinde yalnız tarih yazar, saat satırlarının yerinde bilgi kutusu durur: "Saha bu gün kapalı. Çalışma saatlerini Sahalar'dan değiştirebilirsin." Çalışma saati hiç girilmediyse: "Bu sahanın çalışma saatleri girilmemiş. Sahalar'dan ekleyebilirsin." Yöneticide ve sahibin hesabı askıdaysa çalışanda kutuda yalnız ilk cümle yazar.
- **Kaydırınca:** Gün özeti ve üstündeki parçalar yerinde kalır; saat satırları kayar. Kısa ekranda gün özetine ve saatlere en az 160 yükseklik kalır; üstteki parçalar kalan yere sığmazsa kendi içinde kayar. Bugün açılınca liste, içinde bulunulan saat üstte duracak kadar kayar.
- **Yenilenme:** [Ekrana dönünce](#4-ortak-durumlar) ve uygulama öne gelince saatler arkada yenilenir. "Bugün" seçiliyken gece yarısı geçtiyse yeni gün gelir. Ekran açık dururken kendiliğinden yenilenmez; ödeme süresi dolan saat, ekran yenilenene kadar "Ödeme bekliyor" görünür.
- **Yükleniyor ve hata:** İşletmenin sahaları gelene kadar sekme çubuğu görünmez; gelmezse yalnız başlık, durum görünümü ve alt menü kalır. Bir günün saatleri gelmezse gün seçici de yerinde kalır.
- **Pencereler:** İşlem başarılı olunca saatler yenilenir ve pencere kapanır. Saatler yenilenemezse eski saatler kalmaz, yerlerine hatanın durum görünümü gelir.

  | Pencere | Bileşenler |
  |---|---|
  | Saat penceresi, başlığı "Cmt 26 Aralık, 20:00–21:00" | Not: "A Sahası · Boş · 1.500 TL"; satır, ahize simgesi, "Telefon rezervasyonu gir"; satır, kilit simgesi, "Saati kapat". Satırlar kendi penceresini bu pencerenin yerine açar.<br>Sahanın fiyatı eksikse (FR-30) not "A Sahası · Boş · Fiyat eksik" olur, "Telefon rezervasyonu gir" satırının yerinde bilgi kutusu durur: "Fiyatlar girilmeden telefon rezervasyonu girilemez." "Saati kapat" kalır.<br>Saha yayında değilse (FR-30) aynı satırın yerinde bilgi kutusu durur: "Yayında olmayan sahaya telefon rezervasyonu girilemez." Fiyatı da eksikse yalnız bu yazı çıkar; "Saati kapat" kalır |
  | Telefon rezervasyonu | Not: "A Sahası, Cmt 26 Aralık, 20:00–21:00"; alan "Müşterinin adı soyadı"; telefon alanı "Müşterinin telefonu"; bilgi kutusu "Tutar **1.500 TL**, tesiste ödenir. Rezervasyon bu fiyatla kaydedilir."; ana düğme "Rezervasyonu kaydet" |
  | Saati kapat | Not: "A Sahası, Cmt 26 Aralık"; alan çifti: seçim alanı "Başlangıç" (dokunulan saat seçili gelir), seçim alanı "Bitiş" (bir saat sonrası seçili gelir), yardım yazısı "3 saat kapanacak."; bilgi kutusu "Oyuncular bu saatleri dolu görür. İstediğin zaman yeniden açabilirsin."; ana düğme "Kapat" |
  | Saat açılsın mı? | Onay penceresi; açıklama "A Sahası, Per 24 Aralık, 23:00–00:00. Oyuncular bu saati yeniden ayırabilir."; tehlikeli düğmenin yerinde ana düğme "Saati aç"; bağlantı "Vazgeç". Saatler tek tek açılır |

  Saati kapat'ın seçim pencereleri "Başlangıç seç" ve "Bitiş seç"tir; arama alanı yoktur. Başlangıçta günün başlamamış açık saatleri, bitişte başlangıçtan sonra aralıksız açık olan saatlerin bitişleri vardır; en geç bitiş gece yarısıdır ("00:00"). Başlangıç değişince bitiş bir saat sonrasına döner.
- **Hata:**
  - Müşterinin adı boşsa: "Müşterinin adını yaz." 100 karakterden uzunsa: "Müşterinin adı en çok 100 karakter olabilir." Telefon boşsa veya biçimi yanlışsa: "Cep telefonu 5 ile başlar ve 10 hanedir."
  - Telefon rezervasyonu girilirken saat dolduysa (FR-27) ana düğmenin 8 üstünde hata yazısı durur: "Bu saat az önce doldu. Başka bir saat seç." Pencere kapanınca saatler yenilenir.
  - Ekran açıkken saat başladıysa veya çalışma saatlerinden çıkarıldıysa telefon rezervasyonunda hata yazısının yeri aynıdır: "Bu saat artık seçilemez. Başka bir saat seç." Saat kapatırken ve açarken pencere kapanır, saatler yenilenir ve aynı yazı bilgi şeridinde çıkar.
  - Pencere açıkken saha yayından kaldırıldıysa aynı yerde hata yazısı durur: "Yayında olmayan sahaya telefon rezervasyonu girilemez."
  - Pencere açıkken sahibin hesabı askıya alındıysa pencere kapanır, takvim çalışanın askı hâline geçer; hata yazısı ve şerit çıkmaz.
  - Açılacak saati bu sırada başkası açtıysa pencere kapanır ve saatler yenilenir; hata yazısı çıkmaz.
  - Kapatılacak saatlerden birinde rezervasyon veya ödeme bekleyen saat varsa hiçbir saat kapanmaz (FR-21) ve Saati kapat'ın yerine çakışma penceresi açılır: başlık "Saatler kapatılamadı", açıklama "Önce bu rezervasyonu iptal etmelisin:"; birden çoksa "Önce bu rezervasyonları iptal etmelisin:"
- **Boş:** İşletmenin sahası yoksa sekme çubuğu ve gün seçici görünmez. Durum görünümü, saha simgesi.
  - Sahip: "Henüz sahan yok", "Sahalar'dan ilk sahanı ekleyince saatleri burada görünür."
  - Çalışan: "Henüz saha yok", "İşletme sahibi saha ekleyince saatleri burada görünür."
  - Yönetici: "Henüz saha yok", "İşletme sahibi henüz saha eklemedi."
- **Gereksinimler:** FR-18, 20, 21, 25, 26, 27, 30, 43, 69, 70

### Ekran 18: Sahalar

- **Kim:** Sahip, çalışan
- **Amaç:** İşletmenin sahalarını listelemek.
- **Zemin:** Liste ekranlarının zemini.
- **Bileşenler, yukarıdan aşağıya:**
  1. Ana başlık: "Sahalar"; yalnız sahipte sağda simgeli bağlantı, artı simgesi, "Saha ekle" → Ekran 19, yeni saha
  2. İşletme saha kartları, ekleniş sırasıyla; fotoğrafı sahanın kapak fotoğrafıdır
  3. Alt menü, "Sahalar" seçili
- **Saha durumu:** Kartta tek durum etiketi vardır; tabloda koşulu sağlanan ilk satır yazılır.

  | Etiket | Renk | Koşul |
  |---|---|---|
  | "Yayında değil" | Nötr | Saha yayında değil |
  | "Çalışma saati eksik" | Olumsuz | Çalışma saatleri hiç girilmemiş; oyuncular saat ayıramaz |
  | "Fiyat eksik" | Olumsuz | Dört fiyattan biri veya akşamın başlangıcı girilmemiş; oyuncular sahayı görmez (FR-17) |
  | "Yayında" | Olumlu | Diğer durumlar |

- **Kaydırınca:** Ana başlık yerinde kalır; kartlar kayar.
- **Boş:** Durum görünümü, saha simgesi.
  - Sahip: "Henüz sahan yok", ""Saha ekle" ile ilk sahanı ekle."
  - Çalışan: "Henüz saha yok", "İşletme sahibi saha ekleyince burada görünür."
- **Sahibin hesabı askıdaysa** çalışanda kartların yerinde durum görünümü: kilit simgesi, "İşletme sahibinin hesabı askıda", "Saha bilgileri şu an görüntülenemez ve değiştirilemez." (FR-70)
- **Gereksinimler:** FR-15, 17, 70

### Ekran 19: Saha düzenle

- **Kim:** Sahip, çalışan
- **Amaç:** Bir sahanın bütün ayarlarını tek yerden yönetmek.
- **Zemin:** Kart ve form zemini; alt menü yok. Sahalar'dan (18) açılır.
- **Üstte:** İç başlık: saha adı, gelene kadar "Saha düzenle". Sekme çubuğu: "Bilgiler" (seçili gelir), "Çalışma saatleri", yalnız sahipte "Fiyatlar".
- **Bilgiler sekmesi, yukarıdan aşağıya:**
  1. Yalnız sahipte durum kartı, yayın durumu; ayrıntısı aşağıda, "Yayın durumu" maddesinde
  2. Satır kartı: değerli satır, yıldız simgesi, "Yorumlar", değeri "4,6 · 38 yorum"; yorum yoksa "Henüz puan yok" → Ekran 9
  3. Bölüm başlığı "Fotoğraflar", sağında fotoğraf sayısı ("3/5"; 13, 400, soluk yazı)
  4. Fotoğraf ızgarası; 5 fotoğraf varsa "Ekle" kutusu görünmez
  5. Bölüm başlığı "Bilgiler"
  6. Alan: "Saha adı", ipucu "Örn. A Sahası"
  7. Metin alanı: "Açıklama (isteğe bağlı)", ipucu "Zemin, aydınlatma, soyunma odası…", sayaç "0/1000"
  8. Parçalı seçici, başlığı "Saha türü": "Kapalı saha", "Açık saha"
  9. Seçim alanı: "Kaça kaç". Seçim penceresi "Kaça kaç seç": "5'e 5", "6'ya 6", "7'ye 7", "8'e 8", "9'a 9", "10'a 10", "11'e 11"; arama alanı yoktur
  10. Satır kartı: anahtar satırı, duş simgesi, "Duş var"; anahtar satırı, otopark simgesi, "Otopark var"
  11. Ana düğme: "Kaydet"
- **Yayın durumu:** Durum etiketi Ekran 18'deki tabloya göredir.

  | Etiket | Açıklama | Çizginin altındaki satır |
  |---|---|---|
  | "Yayında" | "Oyuncular sahayı görür ve saat ayırabilir." | Tehlikeli satır, gizle simgesi, "Yayından kaldır" |
  | "Çalışma saati eksik" | "Çalışma saatleri girilmeden oyuncular saat ayıramaz."; fiyat da eksikse "Çalışma saatleri ve fiyatlar girilmeden oyuncular sahayı görmez." | Aynı |
  | "Fiyat eksik" | "Fiyatlar girilmeden oyuncular sahayı görmez." | Aynı |
  | "Yayında değil" | "Oyuncular sahayı görmez. Fiyatlar ve çalışma saatleri tamam."; eksik varsa ikinci cümle "Eksik: fiyatlar, çalışma saatleri.", yalnız eksik olanlar yazılır | Satır, göster simgesi, "Yayına al"; simgesi ve yazısı bağlantı renginde, ok yok |

  "Yayına al" onay sormaz; istek sürerken satırın sağında küçük yükleniyor işareti döner. "Yayından kaldır" yayından kaldırma onayını açar.
- **Çalışma saatleri sekmesi, yukarıdan aşağıya:**
  1. Not: "Saatler tam saattir. Gece yarısından sonra kapanan günde kapanış, ertesi günün saatidir."
  2. İleri tarihli her değişiklik için simgeli bilgi kutusu, takvim simgesi: "**1 Ocak 2027'de değişecek:** pazartesi–perşembe 16:00–00:00, pazar kapalı." Tarih [ekli tarihtir](#yazım-biçimleri). Yalnız bir önceki saatlerden farklı olan günler yazılır; art arda gelen ve yeni saati aynı olan günler birleştirilir. Hiçbir günü farklı değilse kutu yoktur.
  3. Seçim alanı: "Değişiklik ne zaman başlasın?", "Bugün" seçili gelir; yardım yazısı "Geçmiş günler değişmez." Dokununca Başlangıç tarihi penceresi açılır.
  4. Satır kartı: pazartesiden pazara 7 gün saati satırı, seçilen başlangıç tarihinde geçerli saatlerle ("10:00–02:00"); saati girilmemiş günde saat yerine "Seç" (13, soluk yazı). Dokununca gün penceresi açılır; saati girilmemiş günde anahtar açık, açılış ve kapanış seçilmemiş gelir.
  5. Ana düğme: "Kaydet"
- **Fiyatlar sekmesi, yukarıdan aşağıya:**
  1. Fiyat veya akşam saati eksikse simgeli bilgi kutusu, uyarı simgesi: "**Fiyatlar tamamlanmadan** saha oyunculara görünmez."
  2. Bölüm başlığı "Hafta içi"; alan çifti: alan "Gündüz", alan "Akşam"
  3. Bölüm başlığı "Hafta sonu"; alan çifti: alan "Gündüz", alan "Akşam"; yardım yazısı "Cumartesi ve pazar."
  4. Seçim alanı: "Akşam fiyatı ne zaman başlasın?", yardım yazısı "Gece yarısından sonraki saat, başladığı günün akşam fiyatıyla satılır." Seçim penceresi "Saat seç": 00:00'dan 23:00'a 24 tam saat; arama alanı yoktur
  5. Bilgi kutusu: "Yeni fiyat, yapılmış rezervasyonları ve ödemesi süren saatleri değiştirmez."
  6. Ana düğme: "Kaydet"

  Fiyat alanlarının ipucu "TL"dir, sayı klavyesiyle yazılır.
- **Yeni saha** (yalnız sahip, Sahalar'daki "Saha ekle" ile):
  1. İç başlık: "Saha ekle"; sekme çubuğu yoktur
  2. Açıklama: "Önce bilgileri kaydet. Fotoğraf, çalışma saati ve fiyatları sonra eklersin."
  3. Bilgiler sekmesinin 6–10. parçaları, boş; saha türünde "Kapalı saha" seçili gelir, anahtarlar kapalıdır
  4. Ana düğme: "Sahayı ekle"

  Saha "Yayında değil" durumunda eklenir. Bu ekranın yerine yeni sahanın Saha düzenle ekranı, Çalışma saatleri sekmesiyle açılır; geri basınca Sahalar'a dönülür.
- **Kaydırınca:** İç başlık ve sekme çubuğu yerinde kalır; ana düğme dahil diğer parçalar kayar.
- **İşlemler:**
  - "Kaydet" yalnız bulunulan sekmeyi kaydeder. Ekranda kalınır ve bilgi şeridi çıkar: "Değişiklikler kaydedildi."
  - Fotoğraf seçilince hemen yüklenir, "Kaydet" beklenmez. "Ekle" telefonun fotoğraf seçicisini açar. İlk fotoğraf kapaktır; saha listelerinde o görünür. "Kapak fotoğrafı yap" fotoğrafı başa alır, diğerlerinin sırası değişmez: pencere kapanır, sıra hemen değişir; işlem yapılamazsa eski sıra geri gelir ve şerit çıkar.
  - Fotoğraflar tek tek yüklenir. Yüklenirken "Ekle" kutusunun yerinde yükleniyor kutusu durur ve diğer fotoğraflara dokunulmaz.
  - Çalışma saatlerinde yapılan değişiklikler listede toplanır; değişen günde "Değişti" etiketi durur. "Kaydet"e basılmadan hiçbiri geçerli olmaz. "Kaydet", listedeki yedi günün saatlerini seçilen başlangıç tarihiyle kaydeder; tarih seçili kalır.
  - Başlangıç tarihi değişince liste o tarihte geçerli saatlere geçer, değiştirilmiş günler olduğu gibi kalır. "Değişti" etiketi, o tarihte geçerli saatten farklı olan günde durur.
  - İleri tarihli değişikliği geri almak için ayrı düğme yoktur; o tarih seçilir, eski saatler girilir ve kaydedilir.
  - Kaydedilmemiş değişiklik varken geri simgesi, telefonun geri tuşu ve sekme değiştirme çıkış onayı penceresini açar. Yalnız başlangıç tarihini seçmek değişiklik sayılmaz. Kaydetme sürerken üçü de çalışmaz; günlere ve başlangıç tarihine de dokunulmaz.
- **Pencereler:**

  | Pencere | Bileşenler |
  |---|---|
  | Yayından kaldırma onayı | Onay penceresi: "Saha yayından kaldırılsın mı?"; açıklama "Oyuncular sahayı göremez ve saat ayıramaz, telefon rezervasyonu da girilemez. Takvim, yorumlar ve bilgiler silinmez."; tehlikeli düğme "Yayından kaldır"; bağlantı "Vazgeç" |
  | Fotoğraf | Izgaradaki fotoğrafa dokununca açılır. Fotoğraf, tam genişlik, 180 yükseklik, 10 köşe; satır, resim simgesi, "Kapak fotoğrafı yap", ok yok (kapak fotoğrafında görünmez); tehlikeli satır, çöp simgesi, "Fotoğrafı sil" |
  | Fotoğraf silme onayı | Onay penceresi: "Fotoğraf silinsin mi?"; açıklama yoktur; tehlikeli düğme "Sil"; bağlantı "Vazgeç" |
  | Gün penceresi, başlığı günün adı ("Cuma") | Anahtar satırı, simgesiz, "Bu gün açık"; 8 altında alan çifti: seçim alanı "Açılış", seçim alanı "Kapanış"; 6 altında onay kutusu "Bütün günlere uygula", işaretsiz gelir; 8 altında ana düğme "Tamam", listeyi değiştirir ama kaydetmez. Anahtar kapalıyken açılış ve kapanış pasif seçim alanıdır. Seçim pencereleri "Açılış seç" ve "Kapanış seç": 00:00'dan 23:00'a 24 tam saat; arama alanı yoktur |
  | Başlangıç tarihi | Ay takvimi, tek gün seçimi. Bugünden önceki günler seçilemez. Güne dokununca seçilir ve pencere kapanır; düğme yoktur. Seçilen gün alanda "Cum 1 Ocak" yazar |
  | Çıkış onayı | Onay penceresi: "Kaydetmeden çıkılsın mı?"; açıklama "Fiyatlarda yaptığın değişiklik silinir.", Bilgiler'de "Bilgilerde", Çalışma saatleri'nde "Çalışma saatlerinde" ile başlar, yeni sahada "Yazdığın bilgiler silinir."; tehlikeli düğme "Kaydetmeden çık"; bağlantı "Düzenlemeye devam et" |

  Gün penceresinde alan çiftinin yardım yazısı: kapanış ertesi güne taşıyorsa "Kapanış ertesi gün, cumartesi 02:00."; açılış ve kapanış aynıysa "24 saat açık."; diğer durumlarda yoktur.
- **Çakışma:** İşlem gelecekteki bir rezervasyonla veya ödeme bekleyen saatle çakışırsa (FR-21) hiçbir şey değişmez ve çakışma penceresi açılır.

  | İşlem | Başlık | Açıklama |
  |---|---|---|
  | Yayından kaldırma | "Saha yayından kaldırılamadı" | "Bu sahada 2 kayıt var. Önce bunlar iptal edilmeli veya bitmeli:" |
  | Çalışma saati değişikliği | "Çalışma saatleri değiştirilemedi" | "Yeni saatlerin dışında kalan 2 kayıt var. Önce bunlar iptal edilmeli veya bitmeli:" |

- **Hata:** Hatalı olan alan hatalı alan olur. Sayfa ilk hatalı alana kayar.

  | Durum | Hata yazısı |
  |---|---|
  | Saha adı boş | "Saha adını yaz." |
  | Saha adı 100 karakterden uzun | "Saha adı en çok 100 karakter olabilir." |
  | Kaça kaç seçilmedi | "Kaça kaç oynandığını seç." |
  | Açılış veya kapanış seçilmedi | "Açılış ve kapanış saatini seç.", alan çiftinin altında |
  | Çalışma saati girilmemiş gün var | "Bütün günlerin saatini gir veya günü kapalı işaretle.", 7 günün 4 altında |
  | Bir günün kapanışı ertesi günün açılışını geçiyor (FR-16) | "Cuma, cumartesi 11:00'de kapanıyor ama cumartesi 10:00'da açılıyor.", 7 günün 4 altında; birden çoksa haftanın ilki yazılır |
  | Başlangıç tarihi, ekran açıkken geçmişte kaldı | "Bugün veya sonraki bir gün seç." |
  | Fiyat boş | Eksik olana göre "Gündüz ve akşam fiyatını yaz.", "Gündüz fiyatını yaz." veya "Akşam fiyatını yaz.", alan çiftinin altında |
  | Fiyat 0 | "Fiyat 0'dan büyük olmalı.", alan çiftinin altında |
  | Fiyatın tam kısmı 8 haneden veya kuruşu 2 haneden uzun | "Geçerli bir fiyat yaz.", alan çiftinin altında |
  | Akşamın başlangıcı seçilmedi | "Bir saat seç." |

  Alan çiftinin iki alanında ayrı hatalar varsa tabloda önce gelenin yazısı görünür, iki alan da hatalı alan olur. Dört fiyat ve akşamın başlangıcı birlikte kaydedilir; biri eksikse hiçbiri kaydedilmez. Fotoğraf yüklenemezse yükleniyor kutusu kalkar ve şerit çıkar: "Fotoğraf yüklenemedi.", düğme "Yeniden dene". Yeniden denemenin yararı olmayan iki durumda bunun yerine bilgi şeridi çıkar: dosya resim olarak açılamıyorsa "Bu fotoğraf açılamadı. Başka bir fotoğraf seç."; sahaya bu sırada başka cihazdan beşinci fotoğraf eklendiyse "Bir sahaya en çok 5 fotoğraf eklenir." ve ızgara yenilenir.
- **Sahibin hesabı askıdaysa** çalışanda sekmenin yerinde Ekran 18'deki durum görünümü durur. Askı, çalışan ekrandayken başladıysa ilk işlemde görünür; kaydedilmemiş bilgiler kaybolur, çıkış onayı sorulmaz.
- **Gereksinimler:** FR-15, 16, 17, 18, 19, 21

### Ekran 20: Çalışanlar

- **Kim:** Sahip
- **Amaç:** Çalışanları ve davetleri yönetmek.
- **Zemin:** Liste ekranlarının zemini; alt menü yok. Hesabım'dan (5) açılır.
- **Bileşenler, yukarıdan aşağıya:**
  1. İç başlık: "Çalışanlar"
  2. Bölüm başlığı "Çalışanlar (2)"; kartta kişi satırları: adı, e-postası, işe başladığı tarih ("10 Eylül'den beri"), sağda kişi eksi simgesi (hata renginde) → çalışan çıkarma onayı. Çalışan yokken davet varsa başlık yalnız "Çalışanlar" olur, altında not: "Henüz kabul eden yok."
  3. Davet varsa bölüm başlığı "Davetler"; davet kartları, yeniden eskiye
  4. Alt çubuk: ana düğme "Çalışan davet et" → davet formu
- **Davet kartı:** Başlığı "2 çalışan aranıyor". Altında kabul eden sayısı ("1 kişi kabul etti", yoksa "Kimse kabul etmedi") ve bitiş ("· 29 Aralık'a kadar", süresi dolduysa "· 17 Eylül'de bitti"); davet dolduysa bitiş yazmaz.

  | Davetin durumu | Renk |
  |---|---|
  | "Açık" | Olumlu |
  | "Doldu": aranan sayı tamamlandı | Nötr |
  | "Süresi doldu" | Nötr |

  | Kişinin durumu | Renk | Dokununca |
  |---|---|---|
  | "Bekliyor" | Nötr | Kişi penceresi |
  | "Kod gitmedi": e-posta gönderilemedi | Olumsuz | Kişi penceresi |
  | "Kod kilitlendi": 5 yanlış deneme yapıldı | Olumsuz | Kişi penceresi |
  | "Kabul etti" | Olumlu | Dokunulmaz |
  | "İptal ettin" | Nötr | Dokunulmaz |
  | "Süresi doldu": davetin süresi, kişi kabul etmeden doldu | Nötr | Dokunulmaz |
  | "Geçersiz": aranan sayı, kişi kabul etmeden doldu | Nötr | Dokunulmaz |

- **Kaydırınca:** İç başlık ve alt çubuk yerinde kalır; diğer parçalar kayar.
- **Pencereler:**
  - **Çalışan davet et,** kayan form penceresi:
    1. Not: "Her kişiye 6 haneli kod gider; davet 7 gün geçerlidir. İlk kabul edenler, aradığın sayı dolana kadar çalışan olur."
    2. Alan: "Kaç çalışan arıyorsun?", sayı klavyesi
    3. Satır formları, sırası "1. kişi"; pencere tek satırla açılır. Her satırda alan "Ad soyad"; alan "E-posta", ipucu "ad@ornek.com", e-posta klavyesi
    4. Simgeli bağlantı, artı simgesi: "Kişi ekle"; 10 kişi olunca görünmez
    5. Ana düğme: "Daveti gönder". Davet gidince pencere kapanır ve kartı "Davetler"in başına gelir. Bazı kişilere kod gönderilemediyse o kişiler kartta "Kod gitmedi" olur ve bilgi şeridi çıkar: "2 kişiye kod gönderilemedi."
  - **Kişi penceresi,** başlığı kişinin adı: not "selin@ornek.com · Bekliyor · 29 Aralık'a kadar"; satır, zarf simgesi, "Yeni kod gönder", ok yok; tehlikeli satır, çarpı simgesi, "Daveti iptal et". Yeni kod gönderilince pencere kapanır ve bilgi şeridi çıkar: "Yeni kod gönderildi."
  - **Onay pencereleri.** Bağlantıları "Vazgeç"tir.

  | Pencere | Açıklama | Tehlikeli düğme |
  |---|---|---|
  | "Selin Ak'ın daveti iptal edilsin mi?" | "Kodu geçersiz olur. Diğer kişilerin daveti sürer, aradığın çalışan sayısı değişmez." | "Daveti iptal et" |
  | "Ahmet Demir çıkarılsın mı?" | "İşletmene erişimi hemen kesilir. Yaptığı işlemlerin kayıtları kalır. Yerine birini almak için yeni davet açmalısın." | "Çıkar" |

- **Hata:** Hatalı olan alan hatalı alan olur.

  | Durum | Hata yazısı |
  |---|---|
  | Aranan sayı boş veya 0 | "Kaç çalışan aradığını yaz." |
  | Aranan sayı kişi sayısından fazla | "Aradığın sayı, davet ettiğin kişi sayısından fazla olamaz." |
  | Ad boş | "Adını yaz." |
  | E-posta boş veya biçimi yanlış | "Geçerli bir e-posta yaz." |
  | Aynı e-posta iki kez yazılmış | "Bu e-posta listede iki kez var." |
  | Kişi zaten işletmenin çalışanı | "Bu kişi zaten çalışanın." |

  Kod hiç kimseye gönderilemezse pencere açık kalır, ana düğmenin 8 üstünde hata yazısı durur: "Davet gönderilemedi. Yeniden dene." Yeni kod gönderilemezse pencere kapanır, kişi "Kod gitmedi" olur ve şerit çıkar: "Kod gönderilemedi.", düğme "Yeniden dene"; bağlantı veya sunucu hatasında da pencere kapanır, şeritte o hatanın yazısı durur.

  Yeni kod gönderilirken veya davet iptal edilirken kişi kabul ettiyse ya da davetin durumu başka nedenle değiştiyse pencere kapanır, liste yenilenir ve bilgi şeridi çıkar: "Davetin durumu değişti."
- **Boş:** Çalışan da davet de yoksa durum görünümü, kişiler simgesi, "Henüz çalışanın yok", "Davet ettiğin kişiler kabul edince takvimi seninle birlikte yönetir." Alt çubuk yerinde kalır.
- **Gereksinimler:** FR-13, 14, 66

### Ekran 21: Raporlar

- **Kim:** Sahip
- **Amaç:** Doluluğu ve geliri görmek.
- **Zemin:** Liste ekranlarının zemini.
- **Bileşenler, yukarıdan aşağıya:**
  1. Ana başlık: "Raporlar"
  2. Alan çifti: seçim alanı "Saha" ("Bütün sahalar" seçili gelir), seçim alanı "Tarih" ("Bu ay" seçili gelir). Tek sahası olan sahipte saha alanı yoktur, tarih alanı tam genişliktedir. İşletmenin sahaları ilk kez gelene kadar saha alanı "Bütün sahalar" yazan pasif seçim alanıdır.
  3. Doluluk kartı: yüzde; not "339 açık saatin 184'ü doldu. 4 kapatılmış saat sayılmadı."; kapatılmış saat yoksa ikinci cümle yazmaz. Hiç dolu saat yoksa ilk cümle "339 açık saatin hiçbiri dolmadı." olur
  4. Bölüm başlığı "Gelir"; gelir kartı: "Uygulama", "107 rezervasyon, iadeler düşülmüş"; "Telefon", "77 rezervasyon, tesiste ödenir"; "Toplam"
  5. Not: "Gelir, ödemenin değil maçın tarihine yazılır."
  6. Bölüm başlığı "Gün ve saate göre doluluk", sağında "yüzde" (13, 400, soluk yazı); doluluk tablosu. Satırlar, seçilen aralıkta en az bir gün açık olan saatlerdir; 00:00'dan başlayarak sıralanır.
  7. Alt menü, "Raporlar" seçili
- **Hesap:** Doluluk ve gelir FR-59 ve FR-60'a göredir.
- **Kaydırınca:** Ana başlık yerinde kalır; saha ve tarih alanları dahil diğer parçalar kayar.
- **Pencereler:**

  | Pencere | Bileşenler |
  |---|---|
  | Saha seç | Seçim penceresi, arama alanı yok: "Bütün sahalar", sonra işletmenin sahaları ekleniş sırasıyla. Yayında olmayan saha da listededir |
  | Tarih seç | Seçim penceresi, arama alanı yok: "Bu hafta" (pazartesiden bugüne), "Bu ay" (ayın 1'inden bugüne), "Geçen ay", "Son 30 gün" (bugün dahil), "Aralık seç". Son satır Aralık seç penceresini bu pencerenin yerine açar |
  | Aralık seç | Not: seçilen aralık ("1 Aralık – 24 Aralık"; tek günse "24 Aralık"); ay takvimi, aralık seçimi; ana düğme "Uygula".<br>Pencere, o an geçerli olan aralık seçili ve son gününün ayıyla açılır. Önce başlangıç, sonra bitiş gününe dokunulur; üçüncü dokunuş veya başlangıçtan önceki bir güne dokunuş yeni başlangıçtır. Gelecek günler seçilemez. Yalnız başlangıç seçiliyken "Uygula" o tek günü seçer; pencere "Uygula"ya basılmadan kapatılırsa önceki seçim kalır. Tarih alanında [tarih aralığı](#yazım-biçimleri) yazar |

- **Boş:** Durum görünümü, grafik simgesi.
  - Seçilen aralıkta açık saat yoksa saha ve tarih alanlarının altında: "Bu aralıkta veri yok", "Saha bu tarihlerde açık değildi. Başka bir tarih veya saha seç."
  - İşletmenin sahası yoksa saha ve tarih alanları görünmez: "Henüz sahan yok", "Saha ekleyip rezervasyon alınca doluluk ve gelir burada görünür."
- **Gereksinimler:** FR-59, 60

## 9. Yönetici ekranları

### Ekran 22: İşletmeler

- **Kim:** Yönetici
- **Amaç:** Başvuruları sonuçlandırmak ve işletmelerin takvimine ulaşmak.
- **Zemin:** Liste ekranlarının zemini.
- **Bileşenler, yukarıdan aşağıya:**
  1. Ana başlık: "İşletmeler"
  2. Sekme çubuğu: "Bekleyen" (seçili gelir), "Onaylı", "Reddedilen"
  3. Yalnız Onaylı sekmesinde filtre düğmesiz arama alanı, ipucu "İşletme adı"; arama varsa altında not: "2 işletme bulundu"
  4. İşletme kartları
  5. Alt menü, "İşletmeler" seçili
- **Kartlar:** Karta dokununca işletmenin penceresi açılır. İlçe ve il "Kadıköy, İstanbul" biçimindedir.

  | Sekme | Başvurunun durumu | Sıra | Üçüncü satır | Durum etiketi |
  |---|---|---|---|---|
  | Bekleyen | `PENDING` | En eski gönderilen üstte | "<sahibin adı soyadı> · <gönderilme tarihi>" | — |
  | Onaylı | `APPROVED` | Türk alfabesi | "<sahibin adı soyadı> · 4 saha"; sahası yoksa "· Henüz saha yok" | Sahibin hesabı askıdaysa "Sahibi askıda" (olumsuz) |
  | Reddedilen | `REJECTED` | Son reddedilen üstte | "<sahibin adı soyadı> · <ret tarihi>" | "Reddedildi" (olumsuz) |

- **Kaydırınca:** Kartların üstündeki parçalar yerinde kalır; kartlar kayar. İlk 20 işletme gelir, devamı [Liste devamı](#4-ortak-durumlar) gibi yüklenir.
- **Arama:** Yazmayı bırakınca, 0,4 saniye sonra liste işletme adına göre süzülür (FR-75). Bu sürede yeniden yazılırsa süre baştan başlar.
- **İşletme pencereleri:** Başlığı işletmenin adıdır. Pencere karta dokununca hemen açılır; diğer bilgiler gelene kadar başlığın altında, ortada küçük yükleniyor işareti durur; gelmezse ortalı satır: "Bağlantı kurulamadı.", sunucu hatasında "Bir sorun oluştu." ve bağlantı "Yeniden dene". Başvurunun durumu bu sırada değiştiyse pencere yeni duruma göre çizilir, kapanınca liste yenilenir.
  - **Bekleyen:** Karar penceresi. Not "22 Aralık'ta başvurdu"; başvuru bilgileri; düğme çifti "Reddet", "Onayla".
  - **Onaylı:** Kayan form penceresi. Not "12 Eylül'de onaylandı", kaymaz; kayan parçalar, aralarında 13: bölüm başlığı "Sahalar (4)"; satır kartı, sahalar ekleniş sırasıyla etiketli satırlarda: saha simgesi, saha adı, Ekran 18'deki durum etiketi; bölüm başlığı "Başvuru bilgileri"; başvuru bilgileri. Ana düğme "Takvimi aç" → Ekran 17, bu işletmenin takvimi. Sahası yoksa başlık "Sahalar" olur ve satır kartının yerinde not durur: "Henüz saha eklenmemiş."; düğme yine görünür.
  - **Reddedilen:** Karar penceresi, düğmesiz. Not "23 Aralık'ta reddedildi"; bilgi kartı: "Ret gerekçesi" (serbest yazı); başvuru bilgileri.

  Başvuru bilgileri bir bilgi kartıdır: "Sahibi", "Sahibin e-postası", "İşletme telefonu" (+90 ile), "İl / ilçe" ("İstanbul / Kadıköy"), "Açık adres", "Vergi numarası".
- **Karar pencereleri:** İşletme penceresinin yerine açılır; "Vazgeç" listeye döner. İşlem başarılı olunca pencere kapanır, kart listeden kalkar ve bilgi şeridi çıkar. Sahibe bildirim gider (FR-58).

  | Pencere | Bileşenler | Bilgi şeridi |
  |---|---|---|
  | Onaylama | Onay penceresi: başlık "Moda Spor Tesisi onaylansın mı?"; açıklama "Sahibi saha ekleyip rezervasyon almaya başlayabilir. Onay geri alınamaz."; tehlikeli düğmenin yerinde ana düğme "Onayla"; bağlantı "Vazgeç" | "Moda Spor Tesisi onaylandı." |
  | Reddetme | Onay penceresi: başlık "Başvuruyu reddet"; açıklama, işletmenin adı; metin alanı "Gerekçe", ipucu "Neyi düzeltmesi gerekiyor?", sayaç "0/500"; 12 altında bilgi kutusu "Gerekçeyi işletme sahibi görür. Başvurusunu düzeltip yeniden gönderebilir."; tehlikeli düğme "Reddet"; bağlantı "Vazgeç" | "Moda Spor Tesisi reddedildi." |

- **Hata:** Gerekçe boşsa metin alanı hatalı alan olur: "Gerekçeyi yaz." Başvuru bu sırada sonuçlandıysa pencere kapanır, liste yenilenir ve bilgi şeridi çıkar: "Bu başvuru zaten sonuçlanmış."
- **Yükleniyor:** İşletme kartlarının yerinde iskelet; başlık, sekme çubuğu ve arama alanı yerinde kalır.
- **Boş:** Durum görünümü.
  - Bekleyen: mağaza simgesi, "Bekleyen başvuru yok", "Yeni başvurular burada görünür."
  - Onaylı: mağaza simgesi, "Henüz onaylı işletme yok", "Onayladığın işletmeler burada görünür."
  - Onaylı, arama varken: arama-çarpı simgesi, "İşletme bulunamadı", "Adı kontrol edip yeniden ara." Arama alanı yerinde kalır, not görünmez.
  - Reddedilen: mağaza simgesi, "Reddedilen başvuru yok", "Reddettiğin başvurular burada görünür."
- **Gereksinimler:** FR-12, 69, 70, 75

### Ekran 23: Kullanıcılar

- **Kim:** Yönetici
- **Amaç:** Hesapları yönetmek.
- **Zemin:** Liste ekranlarının zemini.
- **Bileşenler, yukarıdan aşağıya:**
  1. Ana başlık: "Kullanıcılar"
  2. Filtre düğmesiz arama alanı, ipucu "Ad veya e-posta"; arama varsa altında not: "2 kullanıcı bulundu"
  3. Kullanıcı kartları, ad soyada göre Türk alfabesi sırasıyla; rol etiketi "Oyuncu", "İşletme sahibi" veya "Çalışan". Yönetici hesabı listede yoktur (FR-61).
  4. Alt menü, "Kullanıcılar" seçili
- **Hesap durumu:** Tek etiket yazılır; tabloda koşulu sağlanan ilk satır geçerlidir.

  | Koşul | Etiket | Renk |
  |---|---|---|
  | Hesap askıda (`suspended_at` dolu) | "Askıda" | Olumsuz |
  | `UNVERIFIED` | "Doğrulanmamış" | Nötr |
  | `PASSIVE` | "Pasif" | Nötr |
  | `ACTIVE` | Kartta etiket yoktur, pencerede "Aktif" | Nötr |

- **Kaydırınca:** Ana başlık, arama alanı ve not yerinde kalır; kartlar kayar. İlk 20 kullanıcı gelir, devamı [Liste devamı](#4-ortak-durumlar) gibi yüklenir.
- **Arama:** Yazmayı bırakınca, 0,4 saniye sonra liste ada ve e-postaya göre süzülür (FR-61). Bu sürede yeniden yazılırsa süre baştan başlar.
- **Pencereler:** Karta dokununca kullanıcı penceresi açılır. İşlem başarılı olunca pencere kapanır, kart yerinde kalır, etiketi değişir ve bilgi şeridi çıkar.

  | Pencere | Bileşenler | Bilgi şeridi |
  |---|---|---|
  | Kullanıcı, askıda değil | Pencere, başlığı ad soyad. Not: e-posta; 8 altında rol etiketi ve 6 sağında durum etiketi; 8 altında tehlikeli satır, kilit simgesi, "Hesabı askıya al" → askıya alma onayı, bu pencerenin yerine açılır | — |
  | Askıya alma onayı | Onay penceresi: başlık "Burak Yılmaz askıya alınsın mı?"; açıklama aşağıdaki tabloda; tehlikeli düğme "Hesabı askıya al"; bağlantı "Vazgeç" | "Burak Yılmaz askıya alındı." |
  | Kullanıcı, askıda | Pencere, başlığı ad soyad. Not: "burak@ornek.com · 24 Aralık'ta askıya alındı"; 8 altında rol etiketi ve durum etiketi; 12 altında bilgi kutusu, metni aşağıdaki tabloda; ana düğme "Hesabı yeniden aç". Ayrıca onay sormaz | "Burak Yılmaz yeniden açıldı." |

  | Kullanıcı | Askıya alma onayının açıklaması | Askıdaki hesabın bilgi kutusu |
  |---|---|---|
  | Oyuncu | "Oturumu hemen kapanır ve giriş yapamaz. Açık ilanı kapanır, cevaplanmamış istekleri düşer. Rezervasyonları ve kabul edildiği maçlar geçerli kalır." | "Yeniden açınca hesap askıdan önceki durumuna döner. Kapanan ilanı yeniden açılmaz." |
  | Onaylı işletmesi olan sahip | "Oturumu hemen kapanır ve giriş yapamaz. Sahaları oyunculara görünmez, yeni rezervasyon alınmaz. Yapılmış rezervasyonlar geçerli kalır; çalışanları yalnız takvimi görür ve rezervasyon iptal eder." | "Yeniden açınca hesap askıdan önceki durumuna döner. İşletmesi eski hâline döner." |
  | Çalışan ve onaylı işletmesi olmayan sahip | "Oturumu hemen kapanır ve giriş yapamaz." | "Yeniden açınca hesap askıdan önceki durumuna döner." |

- **Yükleniyor:** Kullanıcı kartlarının yerinde iskelet; başlık ve arama alanı yerinde kalır.
- **Boş:** Durum görünümü. Arama alanı yerinde kalır, not görünmez.
  - Arama yokken: kişiler simgesi, "Henüz kullanıcı yok", "Kayıt olan kişiler burada görünür."
  - Arama varken: arama-çarpı simgesi, "Kullanıcı bulunamadı", "Adı veya e-postayı kontrol edip yeniden ara."
- **Gereksinimler:** FR-61, 70, 71

### Ekran 24: Şikâyetler

- **Kim:** Yönetici
- **Amaç:** Şikâyetleri inceleyip sonuçlandırmak.
- **Zemin:** Liste ekranlarının zemini.
- **Bileşenler, yukarıdan aşağıya:**
  1. Ana başlık: "Şikâyetler"
  2. Sekme çubuğu: "Bekleyen" (seçili gelir), "Sonuçlanan"
  3. Filtre satırı; not "4 bekleyen şikâyet" veya "3 sonuçlanan şikâyet", filtre varsa iki sekmede de "2 şikâyet bulundu". Sayı, yüklenen kartların değil, listeye uyan bütün şikâyetlerin sayısıdır.
  4. Filtre seçiliyse filtre etiketi: "Yorum", "Cevap" veya "İlan"
  5. Şikâyet kartları
  6. Alt menü, "Şikâyetler" seçili
- **Kartlar:** Her şikâyet ayrı karttır. İçeriğin türü "Yorum", "Cevap" veya "İlan"; neden "Hakaret", "Spam", "Yanıltıcı bilgi" veya "Diğer". Alıntı kutusunda içeriği yazan ve metin durur; ilanda ilanı açan ve ilanın notu. İlanın notu yoksa metnin yerinde işletme adı ve maçın [kısa tarih ve saati](#yazım-biçimleri) yazar: "Rıhtım Spor Tesisi, Cmt 26 Ara, 22:00". Karta dokununca şikâyet ayrıntısı açılır.

  | Sekme | Sıra | Tarih | Durum etiketi |
  |---|---|---|---|
  | Bekleyen | En eski şikâyet üstte | Şikâyet tarihi | — |
  | Sonuçlanan | Son sonuçlanan üstte | Sonuç tarihi | `CONTENT_REMOVED`: "İçerik kaldırıldı" (olumsuz); `REJECTED`: "Reddedildi" (nötr) |

- **Filtre:** Filtre düğmesi, Filtrele penceresi yerine doğrudan seçim penceresini açar: başlık "Türe göre filtrele"; seçenek satırları "Bütün türler" (seçili gelir), "Yorum", "Cevap", "İlan"; arama alanı yoktur. Seçim iki sekmede de geçerlidir. "Bütün türler" seçilince veya filtre etiketine dokununca filtre kalkar.
- **Kaydırınca:** Ana başlık, sekme çubuğu, filtre satırı ve filtre etiketi yerinde kalır; kartlar kayar. İlk 20 şikâyet gelir, devamı [Liste devamı](#4-ortak-durumlar) gibi yüklenir.
- **Şikâyet ayrıntısı:** Karar penceresi. Karta dokununca türün başlığıyla hemen açılır; beklerken ve hatada [işletme pencereleri](#ekran-22-işletmeler) gibi görünür. Parçaları yukarıdan aşağıya:
  1. Bilgi kartı: "Neden"; yazıldıysa "Açıklama" (serbest yazı); "Şikâyet eden" ("Selin Kaya, 22 Aralık"); sonuçlandıysa "Sonuçlandı" (tarih)
  2. İçeriğin türüne göre:

     | Tür | Başlık | Bölüm başlığı | İçerik | Düğme çifti |
     |---|---|---|---|---|
     | Yorum | "Yorum şikâyeti" | "Şikâyet edilen yorum" | Yorum kartı, cevapsız ve bayraksız; not "Merkez Halı Saha · A Sahası" | "Şikâyeti reddet", "Yorumu kaldır" |
     | Cevap | "Cevap şikâyeti" | "Şikâyet edilen cevap" | Kart, içte üstte-altta 12: cevap, cevap listesindeki gibi, çizgisiz ve bayraksız; not "Şu yoruma yazıldı:"; alıntı kutusu: yorumu yazan ve yorum; not "Sahil Gol Merkezi · Açık Saha" | "Şikâyeti reddet", "Cevabı kaldır" |
     | İlan | "İlan şikâyeti" | "Şikâyet edilen ilan" | İlan kartı, dokunulmaz; bilgi kartı: "İlanı açan", not varsa "Not" (serbest yazı) | "Şikâyeti reddet", "İlanı kaldır" |

  3. Aynı içeriğin bekleyen başka şikâyeti varsa bilgi kutusu: "Bu yorum için 1 şikâyet daha bekliyor." Cevapta "Bu cevap için", ilanda "Bu ilan için" ile başlar.

  Sonuçlanan şikâyette başlığın altında kartın durum etiketi durur; 3. parça ve düğmeler yoktur. Kaldırılan içerik burada görünmeye devam eder (FR-63).
- **İşlemler:**
  - "Şikâyeti reddet" onay sormaz ve yalnız bu şikâyeti kapatır. Pencere kapanır, kart listeden kalkar, bilgi şeridi: "Şikâyet reddedildi."
  - İçeriği kaldırma, ayrıntının yerine onay penceresi açar; bağlantısı "Vazgeç"tir. Başarılı olunca pencere kapanır ve o içeriğin bütün kartları listeden kalkar; yorum kaldırıldıysa altındaki cevapların kartları da.

  | Başlık | Açıklama | Tehlikeli düğme | Bilgi şeridi |
  |---|---|---|---|
  | "Yorum kaldırılsın mı?" | "Yorum ve altındaki cevaplar artık görünmez, puanı ortalamadan çıkar. Bu işlem geri alınamaz." | "Yorumu kaldır" | "Yorum kaldırıldı." |
  | "Cevap kaldırılsın mı?" | "Cevap artık görünmez. Yorum ve diğer cevaplar kalır. Bu işlem geri alınamaz." | "Cevabı kaldır" | "Cevap kaldırıldı." |
  | "İlan kaldırılsın mı?" | "İlan kapanır ve cevap bekleyen istekler düşer. Kabul edilmiş oyuncular maça katılmaya devam eder. Bu işlem geri alınamaz." | "İlanı kaldır" | "İlan kaldırıldı." |

  İçeriğin birden çok bekleyen şikâyeti varsa "Bu işlem geri alınamaz."dan önce "Yorumun bekleyen 2 şikâyeti birlikte kapanır." yazar (cevapta "Cevabın", ilanda "İlanın"); bilgi şeridi "Yorum kaldırıldı, 2 şikâyet kapandı." olur. Yorumda bu sayıya altındaki cevapların bekleyen şikâyetleri de girer; cevaplardan gelen varsa "Yorumun ve cevaplarının bekleyen 3 şikâyeti birlikte kapanır." yazar.

  Şikâyet edilen ilan zaten kapanmışsa onay penceresinin açıklaması "İlan zaten kapalı. Kaldırınca ilan sahibi, ilanın yönetici tarafından kaldırıldığını görür. Bu işlem geri alınamaz." olur; başlık ve düğmeler aynıdır.
- **Yükleniyor:** Şikâyet kartlarının yerinde iskelet; üstteki parçalar yerinde kalır, filtre satırında sayı yazmaz.
- **Boş:** Durum görünümü; filtre satırı yerinde kalır, sayı yazmaz.
  - Bekleyen: bayrak simgesi, "Bekleyen şikâyet yok", "Yeni şikâyetler burada görünür."
  - Sonuçlanan: bayrak simgesi, "Henüz sonuçlanan şikâyet yok", "Kapattığın şikâyetler burada görünür."
  - İki sekmede de filtre varken: arama-çarpı simgesi, "Uygun şikâyet bulunamadı", "Filtreyi değiştirip yeniden dene."
- **Hata:**
  - Karar verilirken şikâyetin sonuçlanmış olduğu anlaşılırsa pencere kapanır, kart listeden kalkar ve bilgi şeridi çıkar: "Bu şikâyet zaten sonuçlanmış."
  - Bekleyen sekmesinden açılan şikâyet sonuçlanmışsa ayrıntısı sonuçlanan şikâyet gibi açılır. Kapanınca kart listeden kalkar; şerit çıkmaz.
  - Penceredeki işlem hata aldıktan sonra pencere kapatılırsa liste yenilenir, çünkü işlem yapılmış olabilir.
- **Gereksinimler:** FR-62, 63, 75

## 10. Belirli bir ekrana bağlı olmayan gereksinimler

| FR | Konu | Durum |
|---|---|---|
| FR-10 | Yetkinin backend'de kontrolü | Backend kuralı |
| FR-34 | Kartın ve tutarın backend'de kontrolü | Backend kuralı |
| FR-39 | Kart bilgisinin saklanmaması | Güvenlik kuralı |
| FR-64, 65 | Yükleniyor, hata ve boş durumları; ekran boyutları | Bütün ekranlar için geçerli |
