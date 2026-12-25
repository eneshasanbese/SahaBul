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
| Çalışan | Takvim (17), Sahalar (18), Bildirimler (6), Hesabım (5) |
| Sistem yöneticisi | İşletmeler (22), Kullanıcılar (23), Şikâyetler (24), Hesabım (5) |

- Sayılar ekran numarasıdır.
- Düğme [simgeleri](#simgeler): Sahalar konum, sahip ve çalışanda saha; Rezervasyon ve Takvim takvim; İlanlar ve Kullanıcılar kişiler; Bildirimler zil; Hesabım kişi; Giriş yap giriş; Raporlar grafik; İşletmeler mağaza; Şikâyetler bayrak.
- Girişsiz kişinin alt menüsü yalnız Saha arama'da görünür; "Giriş yap" Giriş ekranını açar.
- Sahip, İşletmem (16) ve Çalışanlar (20) ekranlarını Hesabım'dan açar.
- Okunmamış bildirim sayısı, Bildirimler simgesinin üstünde rozetle görünür (FR-57).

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
| Şerit zemini | `#17211B` | `#EEF4F0` |
| Şerit yazısı | `#EEF4F0` | `#17211B` |
| Şerit düğmesi | `#5FDA9A` | `#12633D` |
| Açılış ve Giriş başlığının zemini | `#12633D` | `#14301F` |
| Açılış ve Giriş başlığının yazısı | `#FFFFFF` | `#EEF4F0` |
| Seçili parçanın zemini | `#FFFFFF` | `#4CD08A` |
| Seçili parçanın yazısı | `#12633D` | `#08140D` |
| Giriş başlığındaki saha çizgisi | `#FFFFFF`, %28 | `#F2B632`, %75 |

### Ölçü, yazı ve simge

- Ölçüler ve yazı boyutları Flutter'ın mantıksal pikselidir (dp). Satır yüksekliği 1,45'tir.
- Yazı tipi, telefonun sistem yazı tipidir (Android'de Roboto, iOS'ta San Francisco); uygulamaya yazı tipi dosyası eklenmez.
- Kalınlıklar: normal 400, orta 500, yarı kalın 600, kalın 700.
- Rengi yazılmayan yazı "Ana yazı" rengindedir. Renk adları [Temalar](#temalar) tablosundadır.
- Simgeler Lucide setindendir ([paketi](03-technical-architecture.md)); kendi çizgi kalınlığıyla kullanılır. Boyutu bileşeninde yazar; yazmıyorsa 20'dir.

### Simgeler

Ekran bölümleri simgeyi Türkçe adıyla verir; Lucide'deki adı bu tablodadır. Flutter'da `lucide_icons.dart` içindeki `LucideIcons` sınıfı kullanılır; ad tiresiz yazılır, tireden sonraki harf büyür: `map-pin` → `LucideIcons.mapPin`. Kalınlık sınıfları (`LucideIcons100`–`LucideIcons600`) kullanılmaz.

| Simge | Lucide | Simge | Lucide |
|---|---|---|---|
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
| Dış bağlantı | `external-link` | Saha | `land-plot` |
| Duş | `shower-head` | Süre | `timer` |
| Geri | `chevron-left` | Süre doldu | `timer-off` |
| Giriş | `log-in` | Takvim | `calendar` |
| Gizle | `eye-off` | Telefon | `smartphone` |
| Göster | `eye` | Tik | `check` |
| Grafik | `chart-column` | Uyarı | `triangle-alert` |
| Güneş | `sun` | Yıldız | `star` |
| Kalp | `heart` | Yön | `navigation` |
| Kilit | `lock` | Zarf | `mail` |
| Kişi | `user` | Zil | `bell` |

**Dolu simgeler.** Bileşende "dolu" yazan yıldız, kalp ve bayrak `lucide_icons_flutter` ile çizilemez; `flutter_svg` ile `mobile/assets/icons/` altındaki üç dosyadan çizilir: `star-filled.svg`, `heart-filled.svg`, `flag-filled.svg`.

- Dosyalar lucide-static 1.81.0 paketindeki `icons/star.svg`, `icons/heart.svg` ve `icons/flag.svg` dosyalarıdır. Tek değişiklik: kök `<svg>` etiketindeki `fill="none"` yerine `fill="currentColor"` yazılır.
- Renk simgenin bütününe verilir: `ColorFilter.mode(renk, BlendMode.srcIn)`. Boyut, simgenin bileşende yazan boyutudur.
- Bu üç simgenin dolu olmayan hâli de diğer simgeler gibi `LucideIcons` ile çizilir.

### Yazım biçimleri

Tarih, saat, para ve puan her ekranda böyle yazılır.

| Değer | Biçim | Örnek |
|---|---|---|
| Tarih | Ayın günü ve ayın adı; yıl bu yıl değilse sonunda yıl | "20 Aralık", "20 Aralık 2025" |
| Günlü tarih | Kısa gün adı, ayın günü, ayın adı; yıl yazılmaz | "Cmt 26 Aralık" |
| Kısa tarih ve saat | Kısa gün adı, ayın günü, kısa ay adı, virgül, saat; yıl yazılmaz | "Cmt 26 Ara, 21:00" |
| Kısa gün adları | Pazartesiden pazara | "Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz" |
| Kısa ay adları | Ocaktan aralığa | "Oca", "Şub", "Mar", "Nis", "May", "Haz", "Tem", "Ağu", "Eyl", "Eki", "Kas", "Ara" |
| Saat | 24 saat, iki haneli saat ve dakika | "09:00", "21:00" |
| Saat aralığı | İki saat arasında boşluksuz "–" | "21:00–22:00" |
| Para | Binler nokta ile ayrılır, sonunda boşluk ve "TL". Kuruş varsa virgülden sonra iki hane | "1.500 TL", "1.250,50 TL" |
| Para aralığı | İki tutar arasında boşluksuz "–", "TL" bir kez | "1.000–1.500 TL" |
| Puan | Ortalama ([FR-46](02-functional-requirements.md)), virgülden sonra tek hane; tam sayıda da yazılır | "4,6", "4,0" |
| Sayı | Binler nokta ile ayrılır | "1.204 yorum" |
| Telefon | "+90", boşluk, 3-3-2-2 gruplar | "+90 5XX XXX XX XX" |

### Sayfa düzeni

| Kural | Değer |
|---|---|
| Kenar boşluğu | Yanlarda 18, üstte 16, altta 18 |
| Parçalar arası boşluk | 13; Hesabım'da 11; Saha arama'da, Saha yorumları'nda, Rezervasyonlarım'da ve İlanlar'da 10; Bildirimler'de 8 |
| Form ve iç ekran zemini | Kart ve form zemini |
| Liste ekranı zemini | Liste ekranlarının zemini |
| Formda ana düğme | Ekranın en altında durur; üstündeki boşluk esner |

### Ortak bileşenler

Ekran bölümleri bileşenleri buradaki adlarıyla, yukarıdan aşağıya sıralar.

**Başlıklar**

| Bileşen | Görünüm |
|---|---|
| Ana başlık | Alt menülü ekranların başlığı. Geri düğmesi yoktur. 22 boyut, 700. Zemin kart ve form zemini. Boşluk: üstte 20, yanlarda 18, altta 12 |
| İç başlık | Solda geri simgesi (22), 10 sağında başlık (18, 600, sığmazsa sonu "…"). Adımlı formda sağda "1/2" gibi adım sayısı (13, soluk yazı); ayrıntı ekranında sağda simge olabilir (22, bağlantı renginde). Zemin kart ve form zemini. Boşluk: üstte 16, yanlarda 16, altta 12 |
| Başlık bayrağı | İç başlığın sağında bayrak simgesi (22, bağlantı renginde), dokunma alanı 40; Şikâyet penceresini açar. Kişi içeriği şikâyet ettiyse bayrak dolu ve alan içi ipucu renginde; dokunulmaz |
| Sekme çubuğu | Başlığın altında, kart ve form zemininde; altında 1 çizgi (çizgi rengi). Yanlarda 18 boşluk. Sekmeler yazı genişliğinde, 44 yükseklikte, aralarında 22; yazı 14, 600, soluk yazı. Seçili sekme bağlantı renginde, altında 3 kalınlıkta çizgi (bağlantı rengi, üst köşeleri 2). Sığmayan sekmeler yana kayar |
| Fotoğraf alanı | Tam genişlik, 230 yükseklik; fotoğraflar yana kaydırılır. Fotoğraf alanı kaplar, taşan kısmı ortadan kırpılır. Altta ortada nokta göstergesi: 6 çaplı noktalar, aralarında 6, alttan 10; görünen fotoğrafınki beyaz, diğerleri %50 beyaz. Sol üstte geri düğmesi, gerekiyorsa sağ üstte favori düğmesi: 38 çaplı daire, kart zemini, kenarlardan 14; simge 20 (geri ana yazı, favori bağlantı renginde; favorideyse kalp dolu). Fotoğraf yoksa ikincil zemin, ortada resim simgesi (34, alan içi ipucu), nokta yok. Sayfa kayıp fotoğraf alanının tamamı ekrandan çıkınca üstte iç başlık sabit durur; alan yeniden görününce iç başlık kalkar |
| İlerleme çizgisi | İç başlığın altında, adım sayısı kadar parça. Parça 4 yükseklik, 2 köşe, aralarında 6. Biten ve süren adım ana düğme renginde, kalanlar çizgi renginde. Yanlarda 18 boşluk |
| Giriş başlığı | 170 yükseklik, tam genişlik, Giriş başlığının zemini. "SahaBul" 30 boyut, 700; altında slogan 14. Boşluk: üstte 34, yanlarda 18. Sağda saha çizgisi: sağ kenardan 54 içeride dikey orta çizgi, ortasında 44 yarıçaplı daire ve 3 yarıçaplı nokta; çizgi 2 kalınlık |
| Açılış görünümü | Bütün ekran Açılış zemini. Ortada "SahaBul" (32, 700), 22 altında yükleniyor işareti. Başka yazı yoktur |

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
| Hatalı alan | Alan gibi; kutu kenarı hata renginde. Yardım yazısının yerinde hata yazısı (12, 600, hata rengi) |
| Parola alanı | Alan gibi; kutunun sağında göster simgesi (18, soluk yazı). Değer gizli gelir; simgeye dokununca görünür olur ve simge gizle simgesine döner |
| Telefon alanı | Alan gibi; kutunun solunda "+90" (600), sağında 1,5 dikey çizgi (çizgi rengi) ve 10 boşluk. 10 hane yazılır; ipucu "5XX XXX XX XX" |
| Kod alanı | 6 kutu yan yana, aralarında 7. Kutu 50 yükseklik, 10 köşe, 1,5 kenar (alan kenarı rengi); rakam ortada, 21, 600. Sıradaki kutunun kenarı 2 kalınlık, bağlantı renginde |
| Hatalı kod alanı | Kod alanı gibi; bütün kutuların kenarı hata renginde. 7 altında hata yazısı (12, 600, hata rengi) |
| Parçalı seçici | İki veya üç eşit parçalı seçici; birden çok seçenekten biri seçilir. Zemin ikincil zemin, 12 köşe, içte 4. Parça 38 yükseklik, 9 köşe, yazı ortada 14 (üç parçada 13), 600, soluk yazı. Seçili parça "Seçili parçanın zemini" ve "Seçili parçanın yazısı" renginde. Başlığı varsa alan başlığı gibidir |
| Seçim alanı | Alan gibi; kutunun sağında aşağı ok simgesi (18, soluk yazı). Seçilmemişse ipucu "Seç". Dokununca seçim penceresi açılır |
| Pasif seçim alanı | Seçim alanı gibi; kutunun zemini ikincil zemin, kenarı çizgi rengi, yazısı ve oku alan içi ipucu renginde. Dokunulmaz |
| Alan çifti | İki alan yan yana, eşit genişlikte, aralarında 10. Yardım ve hata yazısı ikisi için ortaktır: çiftin altında 4 boşlukla, tam genişlikte. Alanlardan biri hatalıysa hatalı alan olur, ortak yazının yerinde hata yazısı durur |
| Metin alanı | Alan gibi; kutu 104 yükseklik, yazı üstten başlar (içte üstte 11) ve alt satıra geçer. Altında solda yardım yazısı, sağda sayaç ("34/500"; 12, soluk yazı). Sınıra gelince daha fazla yazılmaz |
| Arama alanı | Kutu 44 yükseklik, 12 köşe, 1,5 kenar (alan kenarı rengi), kart zemini; içte solda arama simgesi (18, soluk yazı), 9 sağında yazı (14; boşken ipucu, alan içi ipucu renginde). Kutunun 8 sağında filtre düğmesi: 44 × 44, 12 köşe, 1,5 kenar (alan kenarı rengi), kart zemini, ayar simgesi (20, bağlantı renginde). Seçili filtre varsa düğmenin sağ üst köşesinde, üstten ve sağdan 7 taşan rozet; içinde seçili filtre sayısı. Filtre düğmesi yoksa kutu tam genişliktedir |
| Filtre satırı | Ad araması olmayan listede arama alanının yerini alır. 44 yükseklik; solda not (sonuç sayısı), sağda arama alanındaki filtre düğmesi ve rozeti |
| Onay kutusu | En az 44 yükseklikte satır. Solda 22 × 22 kare, 6 köşe, 2 kenar (alan kenarı rengi); işaretliyse zemini ve kenarı ana düğme renginde, içinde tik simgesi (16, ana düğmenin yazısı renginde). 10 sağında yazı (13,5). Satırın her yeri dokunulur. Hatalıysa karenin kenarı hata renginde, 4 altında hata yazısı (12, 600, hata rengi) |
| Yıldız seçici | Başlığı alan başlığı gibi. Altında ortada 5 dolu yıldız (34), her birinin dokunma alanı 44 × 44, aralarında boşluk yok. Seçilen puana kadar olanlar puan yıldızı renginde, kalanlar alan kenarı renginde. Hatalıysa 4 altında ortada hata yazısı (12, 600, hata rengi) |
| Satır formu | Kart; içte üstte 12, yanlarda 14, altta 14. Üstte solda "1. satır" gibi sıra (14, 700), sağda silme düğmesi: çarpı simgesi (18, soluk yazı), dokunma alanı 40; tek satır varken yoktur. Altında alanlar, 12 aralıkla |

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
| Değerli satır | Satır gibi; okun solunda seçili değer (13, soluk yazı) |
| Çıkış satırı | Satır gibi; simge ve yazı hata renginde, ok yoktur |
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
| Puan satırı | Dolu yıldız (14, puan yıldızı rengi), 4 sağında ortalama ("4,6"; 13, 600), 4 sağında yorum sayısı ("(38 yorum)"; 13, soluk yazı). Yorum yoksa yalnız "Henüz puan yok" (13, soluk yazı) |
| Puan bağlantısı | Dolu yıldız (16, puan yıldızı rengi), 5 sağında ortalama ("4,6"; 14, 700), 5 sağında "·" (soluk yazı), 5 sağında bağlantı: yorum sayısı ("38 yorum"). Yorum yoksa yalnız "Henüz puan yok" (13, soluk yazı) |
| Yıldızlar | 5 yıldız yan yana, aralarında 1. Puan kadarı dolu ve puan yıldızı renginde, kalanı dolu ve alan kenarı renginde. Ortalamada dolu yıldız sayısı, gösterilen ortalamanın tam kısmıdır ("4,6" → 4). Boyutu bulunduğu yerde yazar |
| Özellik etiketi | 30 yükseklik, 8 köşe, ikincil zemin, içte yanlarda 10. Simge (15) ve 6 sağında yazı (12,5, 600), ikisi de alan başlığı renginde. Etiketler yan yana, aralarında 8; sığmayan alt satıra geçer |
| Adres kartı | Kart. Üstte konum simgesi (18, alan başlığı rengi) ve 11 sağında adres (14), içte üstte-altta 12; altında 1 çizgi (çizgi rengi) ve dış bağlantı satırı |
| Fiyat kartı | Kart, iç boşluksuz; 2 × 2 hücre, aralarında 1 çizgi (çizgi rengi). Hücre içte üstte-altta 10, yanlarda 14: etiket (12, soluk yazı) ve altında değer (15, 700). Sıra: "Hafta içi gündüz", "Hafta içi akşam", "Hafta sonu gündüz", "Hafta sonu akşam" |
| Gün seçici | Gün kutuları yan yana, aralarında 8; sağ kenara kadar uzanır ve yana kayar. Kutu 50 × 58, 12 köşe, 1,5 kenar (alan kenarı rengi); üstte gün (11,5, 600, soluk yazı: "Bugün", sonra "Pzt", "Sal", "Çar", "Per", "Cum", "Cmt", "Paz"), altında ayın günü (17, 700). Seçili kutu ana düğme renginde, kenarı da; yazıları ana düğmenin yazısı renginde. Ekran açılınca seçili kutu görünmüyorsa gün seçici, seçili kutu ortada duracak kadar kayar; baştaki ve sondaki kutularda kayma sınırda durur |
| Saat kutuları | 4 sütun, aralarında 8. Kutu 44 yükseklik, 10 köşe, saat ortada ("21:00"; 14). Boş: kart zemini, 1,5 kenar (alan kenarı rengi), 600. Dolu: ikincil zemin, kenarsız, yazı alan içi ipucu renginde, 500, üstü çizili; dokunulmaz. Seçili: ana düğme renginde, yazı ana düğmenin yazısı renginde, 600. Altında 10 boşlukla açıklama: 14'lük kareler (4 köşe, kutularla aynı renkte) ve yanlarında "Boş", "Dolu", saat seçiliyse "Seçili" (12, soluk yazı); kare ile yazı arası 6, ikililer arası 14 |
| Puan özeti | Kart; içte üstte-altta 12, yanlarda 14. Solda ortalama (30, 700); 14 sağında alt alta: varsa başlık (14, 600), yıldızlar (16) ve 6 sağında yorum sayısı ("38 yorum"; 13, soluk yazı) |
| Yorum kartı | Kart; içte üstte-altta 12, yanlarda 14. Yukarıdan aşağıya: baş satırı; 4 altında yıldızlar (14); 6 altında yorum (14); cevabı varsa 10 altında cevap listesi; gerekiyorsa 10 altında bağlantı "Cevap yaz" (13; solunda cevap simgesi 16, 6 boşluk). Baş satırı: yazanın adı soyadı (14, 600), 7 sağında tarih ("20 Aralık"; 12, soluk yazı), en sağda gerekiyorsa şikâyet bayrağı |
| Cevap listesi | Solda 2 kalınlıkta dikey çizgi (çizgi rengi), içte solda 12; cevaplar eskiden yeniye, aralarında 10. Her cevapta baş satırı: yazanın adı (13, 600), 7 sağında tarih (12, soluk yazı), gerekiyorsa en sağda şikâyet bayrağı. İşletme cevabında yazanın adı yerine işletme adı ve yanında küçük rol etiketi "İşletme" (yazı 11, içte üstte-altta 1, yanlarda 6). Altında cevap (13,5, alan başlığı rengi) |
| Şikâyet bayrağı | Bayrak simgesi (16, soluk yazı), dokunma alanı 40; Şikâyet penceresini açar. Kişi içeriği şikâyet ettiyse bayrak dolu ve alan içi ipucu renginde; dokunulmaz |
| Alıntı kutusu | İkincil zemin, 10 köşe, içte üstte-altta 10, yanlarda 12. Yazanın adı (13, 600, ana yazı), 4 sağında metin (13, alan başlığı rengi); en çok 2 satır, sonu "…" |
| Rezervasyon kartı | Kart; içte üstte-altta 12, yanlarda 14. Solda 50 × 58 tarih kutusu (12 köşe, ikincil zemin), içinde ortada alt alta kısa ay adı (11, 600, soluk yazı), ayın günü (18, 700), kısa gün adı (11, 600, soluk yazı). 12 sağında alt alta: işletme adı (15, 700) ve en sağda tutar (14, 600); "saha adı · ilçe" (13, soluk yazı); 3 altında saat aralığı (13,5, 600, alan başlığı rengi) ve yanında durum etiketi veya en sağda ek bilgi. İşletme adı ve saha satırı tek satırda kalır, sığmazsa sonu "…" |
| İlan kartı | Kart. Üstte rezervasyon kartının içeriği, tutarsız; altında 1 çizgi (çizgi rengi) ve aranan oyuncu satırları (içte üstte 9, altta 11, yanlarda 14; aralarında 5). Satırda mevki (13,5, 600), "· seviye" (13, soluk yazı), en sağda kalan yer ve ücret ("2 yer · 150 TL"; 13, 600). Dolu satırın yazıları alan içi ipucu renginde, sağında "Doldu" |
| İstek kartı | İlan kartı gibi; aranan oyuncu satırlarının yerinde tek satır: "İsteğin:" (13, soluk yazı), mevki ve seviye, en sağda durum etiketi |
| Aranan oyuncular kartı | Kart; satırlar en az 58 yükseklik, içte üstte-altta 8, aralarında 1 çizgi (çizgi rengi). Solda seçenek satırındaki halka, 12 sağında alt alta mevki (14, 600) ve "seviye · kişi başı ücret" (13, soluk yazı), en sağda yer (13, 600, bağlantı renginde). Dolu satırın halkası çizgi renginde, yazıları alan içi ipucu renginde; seçilemez. Seçim yapılmayan hâlde halka yoktur |
| Durum kartı | Kart. İçte üstte-altta 12: durum etiketi, 6 altında açıklama (14). Gerekiyorsa altında 1 çizgi (çizgi rengi) ve tehlikeli satır |
| Kişi satırı | Solda 40 çapında daire (bilgi kutusu renginde), içinde adın baş harfleri (14, 700, bağlantı renginde). 11 sağında alt alta ad (14, 600), açıklama (13, soluk yazı), gerekiyorsa telefon (13, alan başlığı rengi). Gerekiyorsa en sağda simge düğmesi (20, dokunma alanı 40). İçinde durduğu kartta üstte-altta 11 boşluk; aynı kartta birden çok kişi varsa aralarında 1 çizgi (çizgi rengi) |
| Gelen istek kartı | Kart; içte üstte-altta 11. Kişi satırı; 10 altında ikincil düğme çifti; gerekiyorsa 10 altında not |
| Test kartı satırı | Pencere içinde, en az 56 yükseklik, aralarında 1 çizgi. Alt alta kart numarası (14, 600) ve sonucu (13, soluk yazı) |

**Ekranın kalıcı ve üst parçaları**

| Bileşen | Görünüm |
|---|---|
| Alt menü | 62 yükseklik, kart zemini, üstte 1 çizgi. Düğmeler eşit genişlikte; her birinde simge (21), altında yazı (10, 600). Seçili düğme bağlantı renginde, diğerleri soluk yazı renginde. Düğmeler [Alt menü](#2-alt-menü) bölümündedir |
| Rozet | Alt menü simgesinin sağ üstünde; rozet renginde zemin, 8 köşe, içte yanlarda 5. Sayı 10, 700, rozet yazısı renginde |
| Şerit | Bağlantı hatasında çıkar ([§4](#4-ortak-durumlar)). Alt menünün veya seçim çubuğunun 12 üstünde, ikisi de yoksa ekranın altından 12 yukarıda; yanlardan 12 içeride. En az 48 yükseklik, 12 köşe, şerit zemini; içte solda 16, sağda 8. Solda yazı (14, şerit yazısı renginde), sağda düğme (14, 700, şerit düğmesi renginde; 40 yükseklik, içte yanlarda 8). İçeriğin üstünde durur, sayfayla kaymaz. 4 saniye sonra kalkar; düğmeye dokununca hemen kalkar. Aynı anda bir şerit görünür; yenisi eskisinin yerini alır |
| Seçim çubuğu | Ekranın altında sabit durur, sayfayla kaymaz. Kart zemini, üstte 1 çizgi (çizgi rengi), içte üstte 12, yanlarda 18, altta 14. Üst satırda solda seçim (13, soluk yazı), sağda tutar (16, 700); 10 altında ana düğme. Hata olunca yalnız hata yazısı durur (12, 600, hata rengi) |
| Pencere | Ekranın altından açılır. Kart zemini, üst köşeleri 20, içte üstte 18, yanlarda 18, altta 22. Başlık 18, 700, altında 6 boşluk; başlığın sağında bağlantı olabilir (14). Alanlar arası 12; ana düğme son alanın 16 altında. Arkası %60 siyahla karartılır; karartılmış yere dokununca pencere kaydetmeden kapanır |
| Seçenek satırı | Pencere içinde, 50 yükseklik, aralarında 1 çizgi. Solda 21 çapında halka (2 kenar, soluk yazı rengi), 12 sağında yazı (14, 500). Seçili olanın halkası bağlantı renginde ve 6,5 kalınlıkta. Satırların üstündeki yazıyla arası 4, altındaki parçayla arası 8; başlığın hemen altındaysa başlığın 6 boşluğu geçerlidir. Seçim zorunluysa ve yapılmadıysa son satırın 4 altında hata yazısı (12, 600, hata rengi) |
| Seçim penceresi | Seçim alanına dokununca açılan pencere. Yukarıdan aşağıya: başlık; ekranın bölümünde yazıyorsa filtre düğmesiz arama alanı (başlıkla arası 6); seçenek satırları (arama alanıyla arası 4). Seçili değerin satırı seçili görünür. Satıra dokununca o değer seçilir ve pencere kapanır; düğme yoktur.<br>Arama alanı olan pencere ekranın %85'i yüksekliğindedir ve yazdıkça küçülmez; arama alanı olmayan pencere içeriği kadar uzar, en çok %85. Başlık ve arama alanı yerinde kalır, satırlar kayar; kayan satırlar pencerenin alt kenarına kadar uzanır, pencerenin alt boşluğu (22) son satırın altına eklenir. Pencere açılınca seçili satır görünmüyorsa liste, seçili satır ortada duracak kadar kayar.<br>Arama alanına yazdıkça satırlar beklemeden süzülür; eşleşme kuralı FR-22'deki ad aramasıyla aynıdır. Eşleşen yoksa satırların yerinde ortalı satır durur; yazısı ekranın bölümündedir. Seçenekler sunucudan geliyorsa, gelene kadar satırların yerinde ortada küçük yükleniyor işareti durur; gelmezse ortalı satır: "Bağlantı kurulamadı." ve bağlantı "Yeniden dene" |
| Onay penceresi | Pencere; yukarıdan aşağıya: başlık, açıklama; gerekiyorsa 12 altında metin alanı veya bilgi kutusu; 16 altında tehlikeli düğme; 4 altında ortalı bağlantı (14, 44 yükseklik), pencereyi işlem yapmadan kapatır |

**Durumlar**

| Bileşen | Görünüm |
|---|---|
| Durum görünümü | Yerinde kalan üst parçalarla alt menü arasında (alt menü yoksa ekranın altına kadar), dikey ve yatay ortada; yanlarda 34 boşluk. 72 çapında daire (bilgi kutusu renginde) ve içinde simge (34, bağlantı renginde); 6 altında başlık (16, 700); 7 altında açıklama (14, soluk yazı). Varsa 12 altında tam genişlik ana düğme |
| İskelet | İçerik gelene kadar onun yerinde duran soluk kutular, ikincil zemin renginde. Kart yerine 74 yükseklik ve 14 köşe; saha kartı yerine 104 yükseklik ve 14 köşe; rezervasyon kartı yerine 86, ilan kartı yerine 150 yükseklik ve 14 köşe; gün başlığı yerine 70 × 14, 5 köşe; fotoğraf alanı yerine tam genişlik, 230 yükseklik, köşesiz |
| Yükleniyor işareti | 34 çapında dönen halka, 3 kalınlık. Halkanın kendisi Giriş başlığındaki saha çizgisi renginde, dönen parçası Açılış ve Giriş başlığının yazısı renginde |
| Küçük yükleniyor işareti | 24 çapında dönen halka, 2,5 kalınlık. Halka çizgi renginde, dönen parçası bağlantı renginde. Ana düğmede 20 çapında; halka ana düğmenin yazısı renginde ve opaklığı %35, dönen parçası ana düğmenin yazısı renginde |

## 4. Ortak durumlar

FR-64'teki durumlar bütün ekranlarda aynı görünür. Yükleniyor, bağlantı hatası ve boş durumlarında başlık, sekme çubuğu, arama alanı, filtre satırı, filtre etiketleri ve alt menü yerinde kalır; iskelet veya durum görünümü kalan yere gelir.

| Durum | Görünüm |
|---|---|
| Açılış | Açılış görünümü |
| Yükleniyor | İçeriğin yerinde iskelet durur. Bildirimler'de: gün başlığı, iki kart, gün başlığı, iki kart. Saha arama'da: dört saha kartı. Saha sayfasında: fotoğraf alanı ve üstünde fotoğraf alanının geri düğmesi; altında kenar boşluklarıyla ve 13 aralıkla 190 × 26 (6 köşe), 140 × 14 (5 köşe) ve 230 × 30 (8 köşe) kutular ve iki kart. Saha yorumları'nda: dört kart. Rezervasyonlarım'da: dört rezervasyon kartı. Rezervasyon ayrıntısında: 84 × 22 (6 köşe), 210 × 26 (6 köşe) ve 160 × 14 (5 köşe) kutular, 140 yükseklikte bir kart, iki kart. İlanlar'da: üç ilan kartı; filtre satırında sayı yazmaz. İlan ayrıntısında: 210 × 26 (6 köşe) ve 160 × 14 (5 köşe) kutular, 150 yükseklikte bir kart, 140 × 22 (6 köşe) kutu, 174 yükseklikte bir kart |
| Bağlantı hatası | Sayfa açılırken bağlantı yoksa durum görünümü: bağlantı yok simgesi, "Bağlantı kurulamadı", "İnternetini kontrol edip yeniden dene.", ana düğme "Yeniden dene". Başlığı fotoğraf alanında olan ekranda üstte yalnız geri simgeli iç başlık durur |
| Boş | Durum görünümü, düğmesiz. Simgesi ve metni ekranının bölümünde yazar |
| Liste devamı | Sayfalı listede son kart veya satır ekrana girince sonraki 20 kayıt istenir. Gelene kadar listenin sonunda, ortada küçük yükleniyor işareti durur; son kartla arası 16. Gelmezse işaretin yerinde ortalı satır: "Devamı yüklenemedi." ve bağlantı "Yeniden dene"; dokununca aynı istek yeniden gönderilir. Liste bitince sonunda bir şey görünmez |
| İşlem hatası | Sayfa açıldıktan sonra bir işlem bağlantı yüzünden yapılamazsa ekranın altında şerit çıkar: "Bağlantı kurulamadı.", düğme "Yeniden dene"; düğme aynı işlemi yeniden yapar. Kalp ve favoriden çıkarma gibi düğmesiz işlemler ekrana hemen yansır; işlem yapılamazsa eski hâline döner. Ana düğmeli işlemde girilen bilgiler ve seçimler silinmez; ana düğmeye yeniden basılabilir.<br>Pencere açıkken şerit çıkmaz; pencere açık kalır ve ana düğmenin 8 üstünde hata yazısı (12, 600, hata rengi) durur: "Bağlantı kurulamadı. Yeniden dene." |

## 5. Hesap ekranları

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
- **Hata:** E-posta veya parola yanlışsa iki alan da hatalı alan olur; hata yazısı yalnız parolanın altında: "E-posta veya parola yanlış." Giriş başka nedenle engellenirse ([hesap durumları](06-authentication-authorization.md)) neden aynı yerde yazar.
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
- **Gereksinimler:** FR-03, 05

### Ekran 4: Daveti kabul et

- **Kim:** Girişsiz, oyuncu
- **Amaç:** Davet koduyla bir işletmenin çalışanı olmak.
- **Zemin:** Kart ve form zemini; alt menü yok.
- **Bileşenler, kişiye göre** (FR-67). Hepsinde en üstte iç başlık "Daveti kabul et" (adım sayısı yok), en altta ana düğme "Çalışan olarak katıl" durur:

  | Hesabı olmayan veya kaydını tamamlamamış | Pasif hesabın sahibi | Giriş yapmış oyuncu |
  |---|---|---|
  | 1. Açıklama: "Davet e-postasındaki kodu gir." | 1. Açıklama: "Davet e-postasındaki kodu gir ve yeni parolanı belirle." | 1. Açıklama: "Davet e-postasındaki kodu gir." |
  | 2. Alan: "E-posta" | 2. Alan: "E-posta" | 2. Kod alanı, başlığı "Davet kodu" |
  | 3. Kod alanı, başlığı "Davet kodu" | 3. Kod alanı, başlığı "Davet kodu" | 3. Bilgi kutusu: "Kabul edince hesabın çalışan hesabına döner. Parolan değişmez, yeniden giriş yaparsın." |
  | 4. Telefon alanı: "Telefon" | 4. Parola alanı: "Yeni parola" ve parola kuralı | |
  | 5. Parola alanı: "Parola" ve parola kuralı | | |

- **Kabul engellenirse:**
  1. İç başlık: "Daveti kabul et"
  2. Açıklama: "**Daveti henüz kabul edemezsin.** Önce bunların bitmesi gerekiyor:"
  3. Engelleyen her kayıt için bir kayıt satırı: simge ve kayıt türü (takvim "Gelecek rezervasyon", kişiler "Açık ilan", zarf "Cevaplanmamış istek"); açıklamada sahası ve saati
  4. Ana düğme: "Tamam"
- **Kontenjan dolduysa:**
  1. İç başlık: "Daveti kabul et"
  2. Durum görünümü: kişiler simgesi, "Kontenjan doldu", "Aranan çalışan sayısı tamamlandı. Hesabında bir şey değişmedi.", ana düğme "Tamam"
- **Gereksinimler:** FR-01, 03, 14, 66, 67, 70

### Ekran 5: Hesabım

- **Kim:** Oyuncu, sahip, çalışan, yönetici
- **Amaç:** Hesap bilgilerini yönetmek ve çıkış yapmak.
- **Zemin:** Liste ekranlarının zemini.
- **Bileşenler, yukarıdan aşağıya:**
  1. Ana başlık: "Hesabım"
  2. Profil başı: adın baş harfleri, ad, rol etiketi (rolün adı)
  3. Bilgi kartı: "E-posta"; yönetici dışında "Telefon" (+90 ile)
  4. Yalnız sahipte satır kartı:
     - Satır, mağaza simgesi: "İşletmem" → Ekran 16
     - Satır, kişiler simgesi: "Çalışanlar" → Ekran 20
  5. Satır kartı:
     - Satır, kişi simgesi: "Adı değiştir" (yönetici dışında)
     - Satır, telefon simgesi: "Telefonu değiştir" (yönetici dışında)
     - Satır, kilit simgesi: "Parolayı değiştir"
     - Satır, zarf simgesi: "Çalışan davetini kabul et" → Ekran 4 (yalnız oyuncuda)
     - Değerli satır, ay simgesi: "Tema", değeri seçili tema
  6. Satır kartı: çıkış satırı, çıkış simgesi, "Çıkış yap"
  7. Alt menü, "Hesabım" seçili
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
  1. Ana başlık: "Bildirimler"
  2. Bildirimler yeniden eskiye; her günün önünde gün başlığı ("Bugün", "Dün", sonra [tarih](#yazım-biçimleri))
  3. Her bildirim için bildirim kartı; okunmamışsa okunmamış bildirim kartı. Simge bildirimin türünü, başlık olayı, açıklama sahayı ve saati veya tutarı gösterir. Kime hangi bildirimin gittiği FR-58'dedir.
  4. Alt menü, "Bildirimler" seçili
- **Bildirim simgeleri,** türe göre (türler [veri modelindedir](04-database-design.md)):

  | Simge | Bildirim türü |
  |---|---|
  | Tik | `BOOKING_CONFIRMED` |
  | Çarpı | `BOOKING_CANCELLED`, `BOOKING_CANCELLED_FOR_BUSINESS`, `AD_CANCELLED` |
  | Para | `REFUND_ISSUED` |
  | Takvim | `NEW_BOOKING` |
  | Mesaj | `REVIEW_REPLIED` |
  | Yıldız | `NEW_REVIEW` |
  | Kişi ekle | `JOIN_REQUEST_RECEIVED` |
  | Kişi onay | `JOIN_REQUEST_ACCEPTED` |
  | Kişi çarpı | `JOIN_REQUEST_REJECTED` |
  | Kişi eksi | `PARTICIPANT_LEFT`, `PARTICIPANT_REMOVED` |
  | Mağaza | `APPLICATION_DECIDED` |

- **İşlemler:** Bildirime dokunup ilgili ekranı açmak.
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
     2. Seçili filtre varsa filtre etiketleri, filtre başına bir tane: il ve ilçe ("İstanbul, Kadıköy" veya yalnız "İstanbul"), tarih ve saat ("Cmt 26 Ara, 21:00"), fiyat ("En az 900 TL", "En çok 1.600 TL" veya "900–1.600 TL"), puan ("4 ve üstü")
     3. Arama veya filtre varsa not: "<sayı> saha bulundu"
     4. Saha kartları, FR-22'deki sırayla. Fiyat, sahanın en düşük ve en yüksek fiyatıdır ("1.000–1.500 TL"; ikisi aynıysa tek fiyat). Tarih ve saat seçiliyse o saatin fiyatıdır: "21:00 · 1.500 TL".
  4. Favorilerim sekmesinde: favori saha kartları, son eklenen üstte; oyunculara görünmeyen saha görünmeyen favori kartıyla (FR-24)
  5. Alt menü, "Sahalar" seçili
- **Kaydırınca:** Kartların üstündeki parçalar yerinde kalır; yalnız kartlar kayar.
- **İşlemler:**
  - Arama alanına yazmayı bırakınca, 0,4 saniye sonra liste işletme ve saha adına göre süzülür (FR-22). Bu sürede yeniden yazılırsa süre baştan başlar.
  - Filtre düğmesi Filtrele penceresini açar. Filtre etiketine dokununca o filtre kalkar.
  - Karta dokununca Saha sayfası açılır; filtrede tarih ve saat varsa sayfaya geçer (Ekran 8, "Saatler").
  - Favorilerim'de kalbe dokununca saha onay sorulmadan favorilerden çıkar ve listeden kalkar.
- **Pencere: Filtrele.** Başlığın sağında bağlantı "Temizle" bütün alanları boşaltır. Bileşenler:
  1. Seçim alanı: "İl". Seçim penceresi "İl seç": arama alanı, ipucu "İl ara"; 81 il, Türk alfabesi sırasıyla. Eşleşen yoksa: "Eşleşen il yok."
  2. Seçim alanı: "İlçe", yardım yazısı "İsteğe bağlı". İl değişince ilçe boşalır. Seçim penceresi "İlçe seç": arama alanı, ipucu "İlçe ara"; ilk satır "Bütün ilçeler", sonra seçilen ilin ilçeleri Türk alfabesi sırasıyla. Eşleşen yoksa: "Eşleşen ilçe yok." "Bütün ilçeler" ilçe seçimini kaldırır ve ilçe seçilmemişken seçili görünür; arama alanına yazı yazılınca görünmez.
  3. Alan çifti: seçim alanı "Tarih", seçim alanı "Saat".
     - Seçim penceresi "Tarih seç": bugün ve sonraki 14 gün, [günlü tarih](#yazım-biçimleri) olarak ("Cmt 26 Aralık"); arama alanı yoktur.
     - Seçim penceresi "Saat seç": 00:00'dan 23:00'a 24 tam saat; arama alanı yoktur. Tarih bugünse başlamış saatler listede yoktur.
     - Filtrele penceresi açılırken veya tarih değişince, seçili saat başlamışsa saat alanı boşalır.
  4. Alan çifti: alan "En az fiyat", alan "En çok fiyat"; ipucu "TL", sayı klavyesi
  5. Parçalı seçici, başlığı "Puan": "Fark etmez" (seçili gelir), "3 ve üstü", "4 ve üstü"
  6. Ana düğme: "Sahaları göster". Basılınca pencere kapanır ve filtre uygulanır.

  İl seçilmemişken ilçe, tarih ve saat pasif seçim alanıdır; tarih ve saat alan çiftinin yardım yazısı: "Tarih ve saat için önce il seç."
- **Hata:** Tarih ve saatten yalnız biri seçiliyse boş olan hatalı alan olur: "Tarih ve saati birlikte seç." En az fiyat en çok fiyattan büyükse en çok fiyat hatalı alan olur: "En çok fiyat, en az fiyattan küçük olamaz." İkisi de alan çiftinin hata yazısıdır.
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
- **Kaydırınca:** Fotoğraf alanı ekrandan çıkınca üstte iç başlık belirir: işletme adı; oyuncuda sağda kalp simgesi (favorideyse dolu).
- **İşlemler:**
  - Oyuncu kalbe dokununca saha favorilere eklenir veya favorilerden çıkar.
  - Boş saate dokununca saat seçilir; seçili saate yeniden dokununca veya başka güne geçince seçim kalkar.
  - "Saati ayır": oyuncuda saat ayrılır ve Ödeme ekranı (10) açılır; girişsizde Giriş yap penceresi açılır.
- **Pencere: Giriş yap** (yalnız girişsiz):
  1. Açıklama: "Saati ayırmak için giriş yapmalısın."
  2. Ana düğme: "Giriş yap" → Ekran 1
  3. Ortalı satır: "Hesabın yok mu?" ve bağlantı "Kayıt ol" → Ekran 2

  Giriş yapan oyuncu Saha sayfasına döner; seçtiği gün seçili gelir, o saat hâlâ boşsa o da seçili gelir.
- **Hata:** Saat başkası tarafından alınmışsa (FR-27) seçim kalkar, saat dolu görünür ve seçim çubuğunda yalnız hata yazısı durur: "Bu saat az önce doldu. Başka bir saat seç."
- **Gereksinimler:** FR-09, 15, 17, 18, 23, 24, 25, 26, 27, 46

### Ekran 9: Saha yorumları

- **Kim:** Girişsiz, oyuncu, sahip, çalışan
- **Amaç:** Bir sahanın bütün yorumlarını okumak.
- **Zemin:** Liste ekranlarının zemini; alt menü yok. Girişsiz ve oyuncu Saha sayfasından, sahip ve çalışan Saha düzenle'den (19) açar.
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
  - Geri sayım, backend'in verdiği kalan saniyeden işler. Süre bitince ekran "Süre doldu" görünümüne geçer.
  - "Öde" basılınca istek bitene kadar düğme, alanlar ve geri simgesi dokunulmaz; geri simgesi alan içi ipucu renginde olur.
  - Ekran, maça 3 saatten fazla varken açılıp ödeme anında süre 3 saatin altına indiyse backend onay ister; bilgi kutusu ve onay kutusu o anda çıkar, sayfa onay kutusuna kayar.
  - Geri simgesi ve telefonun geri tuşu Çıkış onayı penceresini açar.
- **Pencereler:**
  - **Çıkış onayı,** onay penceresi: başlık "Ödemeden çıkılsın mı?"; açıklama "Saati senin için 5 dakikalığına ayırdık. Çıkarsan saat hemen boşalır ve başkası alabilir."; tehlikeli düğme "Saati bırak"; bağlantı "Ödemeye devam et". Saat bırakılınca Saha sayfasına dönülür.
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

  Sonuç öğrenilene kadar bu ekrandan çıkılamaz ve yeniden ödeme başlatılamaz; telefonun geri tuşu işlemez (FR-38). Ödeme alındıktan sonra açılan ekran Ödeme'nin yerine geçer; geri basınca Ödeme'ye dönülmez.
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
  | 7. Not: "Maça 3 saat kalana kadar iptal edersen ücretin tamamı iade edilir."; satır kartında tehlikeli satır, çarpı simgesi, "Rezervasyonu iptal et". Maça 3 saatten az kaldıysa satır yoktur, not: "Maça 3 saatten az kaldığı için iptal edilemez." | 7. Değerlendirdiyse bölüm başlığı "Değerlendirmen"; yorum kartı, cevaplarıyla; şikâyet bayrağı ve "Cevap yaz" olmadan |

  Oyuncunun yorumu kaldırıldıysa (FR-63) ne "Değerlendir" ne "Değerlendirmen" görünür.
- **Oyuncuda, iptal edilmişse** bilgi kartından başlayarak:
  1. Bilgi kartı: "Tarih ve saat" ("Pzt 28 Aralık · 21:00–22:00"); "İptal eden" ve iptal tarihi ("İşletme, 23 Aralık", "Yönetici, 23 Aralık" veya "Sen, 23 Aralık"); kendisi iptal etmediyse "Gerekçe"
  2. Bölüm başlığı "İade"; bilgi kartı: "İade tutarı", "İade tarihi"
  3. Satır kartı: satır, saha simgesi, "Saha sayfası" → Ekran 8
- **Sahip, çalışan ve yöneticide** bilgi kartının altında:
  1. Bölüm başlığı: "Müşteri"
  2. Bilgi kartı: "Ad soyad"; "Kaynak": "Uygulama, kartla ödendi" veya "Telefon, <giren kişinin adı> girdi"
  3. Satır kartı: dış bağlantı satırı, telefon simgesi, müşterinin telefonu; telefonun arama uygulamasını açar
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
  - Gerekçe boşsa metin alanı hatalı alan olur: "Gerekçeyi yaz."
  - Değerlendirmede puan seçilmediyse yıldız seçicinin hata yazısı "Puan seç."; yorum boşsa metin alanı hatalı alan olur: "Yorumunu yaz." Yalnız eksik olanın hatası görünür.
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
  | İlanlarım | Önce açık ve dolmuş ilanlar, maçı en yakın olan üstte; sonra kapananlar, yeniden eskiye | "Açık" (olumlu), "Doldu" (nötr), "Kapandı" (nötr). Cevap bekleyen istek varsa en sağda sayısı: "3 istek" (13, 600, bağlantı renginde) |
  | İsteklerim | Önce cevap bekleyen ve kabul edilenler, maçı en yakın olan üstte; sonra sonuçlananlar, yeniden eskiye | Aşağıdaki tabloda |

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
  1. İç başlık: "İlan"; başlık bayrağı
  2. Ayrıntı başlığı: işletme adı; alt yazı "saha adı · ilçe, il"
  3. Bilgi kartı: "Tarih ve saat" ("Cmt 26 Aralık · 20:00–21:00"; maç bugünse başında "Bugün, "), "İlanı açan" (adı soyadı), varsa "Not"
  4. Bölüm başlığı "Aranan oyuncular"; aranan oyuncular kartı, yeri "2 yer" veya "Doldu", ücreti "kişi başı 150 TL" veya "Ücretsiz"
  5. İsteğin durumuna göre aşağıdaki tablodaki parçalar

  | İstek | "Aranan oyuncular" kartının altında |
  |---|---|
  | Göndermedi | Kartın satırları halkalıdır, dolmamış biri seçilir. Maça 1 saatten az kaldıysa satır seçilmeden de görünen simgeli bilgi kutusu, uyarı simgesi: "**Maça 1 saatten az kaldı.** İsteğin kabul edilirse katılımdan vazgeçemezsin." Sonra bilgi kutusu, yazısı ortalı: "Ücreti sahada ilan sahibine ödersin; uygulama tahsil etmez. İsteğin kabul edilirse birbirinizin telefonunu görürsünüz." Satır seçiliyse seçim çubuğu: "Forvet · İyi", "kişi başı 150 TL", ana düğme "İstek gönder" |
  | Cevap bekliyor | Bölüm başlığı "İsteğin"; durum kartı: "Forvet · İyi satırı için 24 Aralık'ta gönderdin."; tehlikeli satır, çarpı simgesi, "İsteği geri çek" |
  | Kabul edildi | Bölüm başlığı "İsteğin"; durum kartı: "Forvet · İyi olarak maça katılıyorsun."; tehlikeli satır, çarpı simgesi, "Katılımdan vazgeç"; not "Maça 1 saat kalana kadar vazgeçebilirsin." Maça 1 saatten az kaldıysa tehlikeli satır yoktur, not: "Maça 1 saatten az kaldığı için vazgeçemezsin." Sonra bölüm başlığı "İlan sahibi"; kartta kişi satırı: adı, telefonu, sağda telefon simgesi (bağlantı renginde), telefonun arama uygulamasını açar. Rezervasyon iptal edildiyse durum kartı: "Rezervasyon iptal edildiği için ilan kapandı."; tehlikeli satır ve not yoktur |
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
  8. Katılan varsa bölüm başlığı "Katılanlar (2)"; kartta kişi satırları: adı, "Kaleci · Orta", telefonu, sağda kişi eksi simgesi (hata renginde) → Oyuncuyu çıkar penceresi. Maça 1 saatten az kaldıysa simge yoktur.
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
  - "Kabul et" ve "Reddet" onay sormaz; işlem hemen yapılır, kart listeden kalkar. Kabul edilen oyuncu "Katılanlar"a eklenir.
- **Pencereler:** İlk dördü onay penceresidir.

  | Pencere | Açıklama | Tehlikeli düğme | Bağlantı |
  |---|---|---|---|
  | "İstek geri çekilsin mi?" | "Bu ilana yeniden istek gönderemezsin." | "İsteği geri çek" | "Vazgeç" |
  | "Katılımdan vazgeçilsin mi?" | "Yerin boşalır ve ilan sahibine bildirim gider. Bu ilana yeniden istek gönderemezsin." | "Katılımdan vazgeç" | "Katılmaya devam et" |
  | "<oyuncunun adı> çıkarılsın mı?" | "Kaleci · Orta satırındaki yer boşalır. Oyuncuya bildirim gider ve bu ilana yeniden istek gönderemez." | "Çıkar" | "Vazgeç" |
  | "İlan kapatılsın mı?" | "Bekleyen istekler düşer ve ilan yeniden açılmaz. Kabul ettiğin oyuncular maça katılmaya devam eder, telefonlar görünür kalır." Hiç istek ve katılan yoksa yalnız: "İlan yeniden açılmaz." | "İlanı kapat" | "Vazgeç" |
  | Şikâyet et | Ekran 9'daki Şikâyet et penceresinin aynısı, hatasıyla birlikte. Gönderilince pencere kapanır ve başlık bayrağı dolu olur; istek göndermeyi engellemez | — | — |

- **Hata:**
  - İstek gönderilirken seçilen satır dolmuşsa seçim kalkar, satır dolu görünür ve seçim çubuğunda yalnız hata yazısı durur: "Bu yer az önce doldu. Başka bir satır seç." Başka satır seçilince seçim çubuğu normale döner.
  - Vazgeçme penceresi açıkken süre 1 saatin altına indiyse pencere açık kalır; tehlikeli düğmenin 8 üstünde hata yazısı durur: "Maça 1 saatten az kaldığı için vazgeçemezsin."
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
  - İlan yayınlanınca bu ekranın yerine İlan ayrıntısının (14) ilan sahibi görünümü açılır; geri basınca İlan aç'a dönülmez.
- **Seçim penceresi "Mevki seç":** "Kaleci", "Defans", "Orta saha", "Forvet", "Fark etmez"; arama alanı yoktur.
- **Hata:** Hatalı olan alan hatalı alan olur; mevki ve kişi sayısının yazısı alan çiftinin altında durur. Sayfa ilk hatalı alana kayar.

  | Durum | Hata yazısı |
  |---|---|
  | Mevki seçilmedi | "Mevki seç." |
  | Kişi sayısı boş | "Kaç kişi aradığını yaz." |
  | İkisi de boş | "Mevki seç ve kaç kişi aradığını yaz." |
  | Kişi sayısı 1–10 dışında | "Kişi sayısı 1 ile 10 arasında olmalı." |
  | Ücret boş | "Ücreti yaz. Ücretsizse 0 yaz." |

- **Gereksinimler:** FR-48, 49, 53

## 8. İşletme ekranları

### Ekran 16: İşletmem

- **Kim:** Sahip
- **Amaç:** Onaydan önce başvuruyu, onaydan sonra işletme bilgilerini yönetmek.
- **Gösterdiği veri:** Onaydan önce başvuru formu, başvurunun durumu ve ret gerekçesi. Onaydan sonra işletme bilgileri; vergi numarası değiştirilemez.
- **İşlemler:** Başvuruyu göndermek, reddedileni düzeltip yeniden göndermek; onaydan sonra bilgileri kaydetmek.
- **Gereksinimler:** FR-11, 12, 68

### Ekran 17: Takvim

- **Kim:** Sahip, çalışan, yönetici
- **Amaç:** Bir sahanın gün içindeki saatlerini görmek ve yönetmek.
- **Gösterdiği veri:** Seçilen saha ve günün saatleri: boş, uygulamadan rezerve, telefonla rezerve, ödeme bekliyor, kapalı.
- **İşlemler:** Saha ve gün seçmek, rezervasyonun ayrıntısını açmak. Sahip ve çalışan ayrıca telefon rezervasyonu girer, boş saati kapatır, kapalı saati açar.
- **Pencereler:** Telefon rezervasyonu, saat kapatma ve açma
- **Gereksinimler:** FR-18, 20, 21, 25, 26, 27, 30, 43, 69, 70

### Ekran 18: Sahalar

- **Kim:** Sahip, çalışan
- **Amaç:** İşletmenin sahalarını listelemek.
- **Gösterdiği veri:** Sahanın adı, yayın durumu, eksik fiyat uyarısı.
- **İşlemler:** Sahayı açmak; sahip ayrıca saha ekler.
- **Gereksinimler:** FR-15, 17

### Ekran 19: Saha düzenle

- **Kim:** Sahip, çalışan
- **Amaç:** Bir sahanın bütün ayarlarını tek yerden yönetmek.
- **Sekmeler:** Bilgiler, Çalışma saatleri, Fiyatlar (yalnız sahip)
- **Gösterdiği veri:** Saha bilgileri, en çok 5 fotoğraf, yayın durumu; 7 günün çalışma saatleri ve değişikliğin başlangıç tarihi; dört fiyat ve akşamın başlangıç saati. Çakışma varsa çakışan rezervasyonlar.
- **İşlemler:** Bilgileri, fotoğrafları ve çalışma saatlerini değiştirmek, saha yorumlarını açmak. Sahip ayrıca fiyatları girer, sahayı yayından kaldırır veya yeniden yayına alır.
- **Pencereler:** Çakışma listesi, yayından kaldırma onayı
- **Gereksinimler:** FR-15, 16, 17, 19, 21

### Ekran 20: Çalışanlar

- **Kim:** Sahip
- **Amaç:** Çalışanları ve davetleri yönetmek.
- **Gösterdiği veri:** Çalışanlar; davetler, davet edilen kişiler ve durumları.
- **İşlemler:** Davet açmak, kişinin davetini iptal etmek, yeni kod göndermek, çalışanı çıkarmak.
- **Pencereler:** Davet formu, çalışan çıkarma onayı
- **Gereksinimler:** FR-13, 14, 66

### Ekran 21: Raporlar

- **Kim:** Sahip
- **Amaç:** Doluluğu ve geliri görmek.
- **Gösterdiği veri:** Doluluk oranı, gün ve saate göre dağılım; uygulama geliri, telefon rezervasyonu geliri ve toplam.
- **İşlemler:** Tarih aralığı ve saha seçmek.
- **Gereksinimler:** FR-59, 60

## 9. Yönetici ekranları

### Ekran 22: İşletmeler

- **Kim:** Yönetici
- **Amaç:** Başvuruları sonuçlandırmak ve işletmelerin takvimine ulaşmak.
- **Gösterdiği veri:** Bekleyen, onaylı ve reddedilmiş işletmeler; seçilen işletmenin başvuru bilgileri ve sahaları.
- **İşlemler:** Başvuruyu onaylamak veya gerekçe yazarak reddetmek; onaylı işletmenin takvimini açmak.
- **Pencereler:** İşletme ayrıntısı, ret gerekçesi
- **Gereksinimler:** FR-12, 69

### Ekran 23: Kullanıcılar

- **Kim:** Yönetici
- **Amaç:** Hesapları yönetmek.
- **Gösterdiği veri:** Ad, e-posta, rol, hesap durumu.
- **İşlemler:** Kullanıcı aramak, hesabı askıya almak, yeniden açmak.
- **Pencereler:** Askıya alma onayı
- **Gereksinimler:** FR-61, 70, 71

### Ekran 24: Şikâyetler

- **Kim:** Yönetici
- **Amaç:** Şikâyetleri inceleyip sonuçlandırmak.
- **Gösterdiği veri:** Bekleyen ve sonuçlanan şikâyetler; seçilen şikâyetin içeriği, nedeni, açıklaması ve şikâyet eden.
- **İşlemler:** İçeriği kaldırmak veya şikâyeti reddetmek.
- **Pencereler:** Şikâyet ayrıntısı
- **Gereksinimler:** FR-62, 63

## 10. Belirli bir ekrana bağlı olmayan gereksinimler

| FR | Konu | Durum |
|---|---|---|
| FR-10 | Yetkinin backend'de kontrolü | Backend kuralı |
| FR-34 | Kartın ve tutarın backend'de kontrolü | Backend kuralı |
| FR-39 | Kart bilgisinin saklanmaması | Güvenlik kuralı |
| FR-64, 65 | Yükleniyor, hata ve boş durumları; ekran boyutları | Bütün ekranlar için geçerli |
