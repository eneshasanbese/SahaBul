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
| Oyuncu | Sahalar (7), Rezervasyon (11), İlanlar (13), Bildirimler (6), Hesabım (5) |
| İşletme sahibi | Takvim (17), Sahalar (18), Raporlar (21), Bildirimler (6), Hesabım (5) |
| Çalışan | Takvim (17), Sahalar (18), Bildirimler (6), Hesabım (5) |
| Sistem yöneticisi | İşletmeler (22), Kullanıcılar (23), Şikâyetler (24), Hesabım (5) |

- Sayılar ekran numarasıdır.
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
| Açılış ve Giriş başlığının zemini | `#12633D` | `#14301F` |
| Açılış ve Giriş başlığının yazısı | `#FFFFFF` | `#EEF4F0` |
| Seçili rolün zemini | `#FFFFFF` | `#4CD08A` |
| Seçili rolün yazısı | `#12633D` | `#08140D` |
| Giriş başlığındaki saha çizgisi | `#FFFFFF`, %28 | `#F2B632`, %75 |

### Ölçü, yazı ve simge

- Ölçüler ve yazı boyutları Flutter'ın mantıksal pikselidir (dp). Satır yüksekliği 1,45'tir.
- Yazı tipi, telefonun sistem yazı tipidir (Android'de Roboto, iOS'ta San Francisco); uygulamaya yazı tipi dosyası eklenmez.
- Kalınlıklar: normal 400, orta 500, yarı kalın 600, kalın 700.
- Rengi yazılmayan yazı "Ana yazı" rengindedir. Renk adları [Temalar](#temalar) tablosundadır.
- Simgeler Lucide setindendir ([paketi](03-technical-architecture.md)); kendi çizgi kalınlığıyla kullanılır. Boyutu bileşeninde yazar; yazmıyorsa 20'dir.

### Sayfa düzeni

| Kural | Değer |
|---|---|
| Kenar boşluğu | Yanlarda 18, üstte 16, altta 18 |
| Parçalar arası boşluk | 13; Hesabım'da 11; Bildirimler'de 8 |
| Form ve iç ekran zemini | Kart ve form zemini |
| Liste ekranı zemini | Liste ekranlarının zemini |
| Formda ana düğme | Ekranın en altında durur; üstündeki boşluk esner |

### Ortak bileşenler

Ekran bölümleri bileşenleri buradaki adlarıyla, yukarıdan aşağıya sıralar.

**Başlıklar**

| Bileşen | Görünüm |
|---|---|
| Ana başlık | Alt menülü ekranların başlığı. Geri düğmesi yoktur. 22 boyut, 700. Boşluk: üstte 20, yanlarda 18, altta 12 |
| İç başlık | Solda geri simgesi (22), yanında başlık (18, 600); adımlı formda sağda "1/2" gibi adım sayısı (13, soluk yazı). Boşluk: üstte 16, yanlarda 16, altta 12 |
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

**Form**

| Bileşen | Görünüm |
|---|---|
| Alan | Üstte başlık (12,5, 600, alan başlığı rengi), 5 altında kutu: 48 yükseklik, 10 köşe, 1,5 kenar (alan kenarı rengi), içte yanlarda 12. Değer 14; boşken ipucu, alan içi ipucu renginde. Varsa altında 4 boşlukla yardım yazısı (12, soluk yazı) |
| Hatalı alan | Alan gibi; kutu kenarı hata renginde. Yardım yazısının yerinde hata yazısı (12, 600, hata rengi) |
| Parola alanı | Alan gibi; kutunun sağında göster/gizle simgesi (18, soluk yazı). Değer gizli gelir |
| Telefon alanı | Alan gibi; kutunun solunda "+90" (600), sağında 1,5 dikey çizgi (çizgi rengi) ve 10 boşluk. 10 hane yazılır; ipucu "5XX XXX XX XX" |
| Kod alanı | 6 kutu yan yana, aralarında 7. Kutu 50 yükseklik, 10 köşe, 1,5 kenar (alan kenarı rengi); rakam ortada, 21, 600. Sıradaki kutunun kenarı 2 kalınlık, bağlantı renginde |
| Hatalı kod alanı | Kod alanı gibi; bütün kutuların kenarı hata renginde. 7 altında hata yazısı (12, 600, hata rengi) |
| Rol seçimi | İki eşit parçalı seçici. Zemin ikincil zemin, 12 köşe, içte 4. Parça 38 yükseklik, 9 köşe, yazı ortada 14, 600, soluk yazı. Seçili parça "Seçili rolün zemini" ve "Seçili rolün yazısı" renginde |

**Düğmeler**

| Bileşen | Görünüm |
|---|---|
| Ana düğme | Tam genişlik, 48 yükseklik, 12 köşe, ana düğme renginde. Yazı ortada, 15, 600, ana düğmenin yazısı renginde. Bir ekranda bir tanedir. Basılınca istek bitene kadar pasif olur |
| İkincil düğme çifti | Yan yana iki eşit düğme, aralarında 10. Düğme 44 yükseklik, 12 köşe, 1,5 kenar (alan kenarı rengi), zemin yok. Yazı ortada, 13, 600, bağlantı renginde |

**İçerik**

| Bileşen | Görünüm |
|---|---|
| Bilgi kutusu | Bilgi kutusu renginde zemin, 10 köşe, içte üstte-altta 11, yanlarda 13. Yazı 13,5 |
| Kart | Kart zemini, 1 kenar (çizgi rengi), 14 köşe, gölgesiz. İçte yanlarda 14 |
| Bilgi kartı | Kart; içinde alt alta etiket (12, soluk yazı) ve değer (14, 600) çiftleri. Çiftler arası 7, üstte ve altta 10 |
| Satır kartı | Kart; içinde satırlar. Satırlar arasında 1 çizgi (çizgi rengi) |
| Satır | 48 yükseklik. Solda simge (alan başlığı rengi), 11 boşluk, yazı (14, 500), sağda ok simgesi (16). Dokununca ilgili ekranı veya pencereyi açar |
| Değerli satır | Satır gibi; okun solunda seçili değer (13, soluk yazı) |
| Çıkış satırı | Satır gibi; simge ve yazı hata renginde, ok yoktur |
| Profil başı | Solda 54 çapında daire (ana düğme renginde), içinde adın baş harfleri (18, 600, ana düğmenin yazısı renginde). 13 sağında alt alta ad (17, 700) ve rol etiketi |
| Rol etiketi | Yazı 12, 600, bağlantı renginde; zemin bilgi kutusu renginde, 6 köşe, içte üstte-altta 2, yanlarda 8 |
| Gün başlığı | 12,5 boyut, 700, soluk yazı. Listede ilk olmayan gün başlığının üstünde 3 fazladan boşluk |
| Bildirim kartı | Kart; içte üstte-altta 11, yanlarda 12. Solda 34'lük simge kutusu (10 köşe, ikincil zemin, simge 19 ve bağlantı renginde). 11 sağında alt alta başlık (14, 600), açıklama (13, alan başlığı rengi), saat (12, soluk yazı) |
| Okunmamış bildirim kartı | Bildirim kartı gibi; zemin ve kenar okunmamış bildirim renklerinde, başlık 700, simge kutusu ana düğme renginde, simgesi ana düğmenin yazısı renginde |
| Kayıt satırı | 1 kenar (çizgi rengi), 12 köşe, içte üstte-altta 10, yanlarda 12, zemin yok. Solda 32'lik simge kutusu (Bildirim kartındaki gibi), sağında başlık (14, 700) ve açıklama (13, soluk yazı) |

**Ekranın kalıcı ve üst parçaları**

| Bileşen | Görünüm |
|---|---|
| Alt menü | 62 yükseklik, kart zemini, üstte 1 çizgi. Düğmeler eşit genişlikte; her birinde simge (21), altında yazı (10, 600). Seçili düğme bağlantı renginde, diğerleri soluk yazı renginde. Düğmeler [Alt menü](#2-alt-menü) bölümündedir |
| Rozet | Alt menü simgesinin sağ üstünde; rozet renginde zemin, 8 köşe, içte yanlarda 5. Sayı 10, 700, rozet yazısı renginde |
| Pencere | Ekranın altından açılır. Kart zemini, üst köşeleri 20, içte üstte 18, yanlarda 18, altta 22. Başlık 18, 700, altında 6 boşluk. Alanlar arası 12; ana düğme son alanın 16 altında. Arkası %60 siyahla karartılır; karartılmış yere dokununca pencere kaydetmeden kapanır |
| Seçenek satırı | Pencere içinde, 50 yükseklik, aralarında 1 çizgi. Solda 21 çapında halka (2 kenar, soluk yazı rengi), 12 sağında yazı (14, 500). Seçili olanın halkası bağlantı renginde ve 6,5 kalınlıkta |

**Durumlar**

| Bileşen | Görünüm |
|---|---|
| Durum görünümü | Başlık ile alt menü arasında, dikey ve yatay ortada; yanlarda 34 boşluk. 72 çapında daire (bilgi kutusu renginde) ve içinde simge (34, bağlantı renginde); 6 altında başlık (16, 700); 7 altında açıklama (14, soluk yazı). Varsa 12 altında tam genişlik ana düğme |
| İskelet | İçerik gelene kadar onun yerinde duran soluk kutular, ikincil zemin renginde. Kart yerine 74 yükseklik ve 14 köşe; gün başlığı yerine 70 × 14, 5 köşe |
| Yükleniyor işareti | 34 çapında dönen halka, 3 kalınlık. Halkanın kendisi Giriş başlığındaki saha çizgisi renginde, dönen parçası Açılış ve Giriş başlığının yazısı renginde |

## 4. Ortak durumlar

FR-64'teki durumlar bütün ekranlarda aynı görünür:

| Durum | Görünüm |
|---|---|
| Açılış | Açılış görünümü |
| Yükleniyor | Başlık ve alt menü yerinde kalır; içeriğin yerinde iskelet durur. Bildirimler'de: gün başlığı, iki kart, gün başlığı, iki kart |
| Bağlantı hatası | Durum görünümü: bağlantı yok simgesi, "Bağlantı kurulamadı", "İnternetini kontrol edip yeniden dene.", ana düğme "Yeniden dene" |
| Boş | Durum görünümü, düğmesiz. Simgesi ve metni ekranının bölümünde yazar |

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
  3. Rol seçimi: "Oyuncu" (seçili gelir), "İşletme sahibi". Alanlar iki rolde de aynıdır.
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
  3. Engelleyen her kayıt için bir kayıt satırı: simge, kayıt türü ("Gelecek rezervasyon", "Açık ilan", "Cevaplanmamış istek"), sahası ve saati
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
  2. Bildirimler yeniden eskiye; her günün önünde gün başlığı ("Bugün", "Dün", sonra tarih)
  3. Her bildirim için bildirim kartı; okunmamışsa okunmamış bildirim kartı. Simge bildirimin türünü, başlık olayı, açıklama sahayı ve saati veya tutarı gösterir. Kime hangi bildirimin gittiği FR-58'dedir.
  4. Alt menü, "Bildirimler" seçili
- **İşlemler:** Bildirime dokunup ilgili ekranı açmak.
- **Boş:** Durum görünümü, zil simgesi, "Henüz bildirimin yok", "Rezervasyon ve ilanlarındaki gelişmeler burada görünür." Sahip ve çalışanda ikinci cümle: "Rezervasyonlardaki gelişmeler burada görünür."
- **Gereksinimler:** FR-56, 57, 58

## 6. Saha gezme ekranları

### Ekran 7: Saha arama

- **Kim:** Girişsiz, oyuncu
- **Amaç:** Uygun sahayı bulmak.
- **Sekmeler:** Tüm sahalar, Favorilerim
- **Gösterdiği veri:** Sahanın küçük fotoğrafı, adı, ilçesi, fiyatı ve puanı.
- **İşlemler:** Ada göre aramak, filtrelemek, sahayı açmak. Favorilerim sekmesinde sahayı favorilerden çıkarmak.
- **Pencereler:** Filtre
- **Gereksinimler:** FR-09, 17, 22, 24

### Ekran 8: Saha sayfası

- **Kim:** Girişsiz, oyuncu
- **Amaç:** Sahayı incelemek ve saat seçmek.
- **Gösterdiği veri:** Fotoğraflar, saha bilgileri, adres, fiyatlar, 14 gün sonrasına kadar boş ve dolu saatler, ortalama puan, yorum sayısı, son yorumlar ve cevapları.
- **İşlemler:** Saat ayırmak, favoriye eklemek veya çıkarmak, yol tarifi almak, bütün yorumları açmak.
- **Gereksinimler:** FR-09, 15, 17, 18, 23, 24, 25, 26, 27, 46

### Ekran 9: Saha yorumları

- **Kim:** Girişsiz, oyuncu, sahip, çalışan
- **Amaç:** Bir sahanın bütün yorumlarını okumak.
- **Gösterdiği veri:** Yorumlar, puanları ve her yorumun altında cevapları.
- **İşlemler:** Oyuncu ve sahip cevap yazar; oyuncu, sahip ve çalışan şikâyet eder.
- **Pencereler:** Cevap yazma, şikâyet
- **Gereksinimler:** FR-09, 46, 47, 62

## 7. Oyuncu ekranları

### Ekran 10: Ödeme

- **Kim:** Oyuncu
- **Amaç:** Ayrılan saatin ücretini ödemek.
- **Gösterdiği veri:** Saha, tarih, saat, tutar, geri sayım, test ortamı uyarısı; maça 3 saatten az kaldıysa iptal edilemez uyarısı.
- **İşlemler:** Kart bilgilerini girmek, gerekiyorsa uyarıyı onaylamak, ödemek.
- **Gereksinimler:** FR-28, 29, 32, 33, 35, 36, 37, 38, 40

### Ekran 11: Rezervasyonlarım

- **Kim:** Oyuncu
- **Amaç:** Kendi rezervasyonlarını izlemek.
- **Sekmeler:** Gelecek, Geçmiş, İptal edilmiş
- **Gösterdiği veri:** Saha, tarih, saat, tutar.
- **İşlemler:** Rezervasyonun ayrıntısını açmak.
- **Gereksinimler:** FR-31

### Ekran 12: Rezervasyon ayrıntısı

- **Kim:** Oyuncu, sahip, çalışan, yönetici
- **Amaç:** Tek bir rezervasyonu görmek ve yönetmek.
- **Gösterdiği veri:** Saha, tarih, saat, tutar, durum; iptal edildiyse gerekçesi. Oyuncuya ayrıca iade tutarı ve tarihi; sahip, çalışan ve yöneticiye ayrıca müşterinin adı, telefonu ve rezervasyonun kaynağı.
- **İşlemler:** Oyuncu iptal eder, değerlendirir ve ilan açar. Sahip, çalışan ve yönetici gerekçe yazarak iptal eder.
- **Pencereler:** İptal, değerlendirme
- **Gereksinimler:** FR-30, 31, 36, 41, 42, 44, 45, 48, 69, 70

### Ekran 13: İlanlar

- **Kim:** Oyuncu
- **Amaç:** Oynanacak maç bulmak; kendi ilanlarına ve isteklerine ulaşmak.
- **Sekmeler:** Tüm ilanlar, İlanlarım, İsteklerim
- **Gösterdiği veri:** Saha, tarih, saat, aranan sayı, mevki, seviye ve ücret. İlanlarım ve İsteklerim sekmelerinde ayrıca durum.
- **İşlemler:** Filtrelemek, ilanı açmak.
- **Pencereler:** Filtre
- **Gereksinimler:** FR-49, 50, 51, 54, 55, 73

### Ekran 14: İlan ayrıntısı

- **Kim:** Oyuncu
- **Amaç:** İlana katılmak veya kendi ilanını yönetmek.
- **Gösterdiği veri:** Saha, tarih, saat, aranan oyuncu satırları, kalan yerler, not. İlan sahibine ayrıca gelen istekler ve katılanlar. Kabulden sonra iki tarafa birbirinin telefonu.
- **İşlemler:** Katılmak isteyen oyuncu satır seçip istek gönderir, isteğini geri çeker, katılımdan vazgeçer, ilanı şikâyet eder. İlan sahibi isteği kabul veya reddeder, kabul ettiği oyuncuyu çıkarır, ilanı kapatır.
- **Pencereler:** Şikâyet, onaylar
- **Gereksinimler:** FR-49, 51, 52, 53, 54, 55, 62, 71, 72

### Ekran 15: İlan aç

- **Kim:** Oyuncu
- **Amaç:** Kesinleşmiş rezervasyon için oyuncu aramak.
- **Gösterdiği veri:** Rezervasyonun sahası, tarihi ve saati; telefon paylaşımı bilgisi.
- **İşlemler:** Aranan oyuncu satırı eklemek ve silmek, not yazmak, ilanı yayınlamak.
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
