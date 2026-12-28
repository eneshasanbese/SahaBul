# SahaBul: Kurulum Rehberi

Proje, aşağıdaki prompt'lar numara sırasıyla ve her seferinde yalnız biri uygulanarak kurulur. "FR-NN" [işlevsel gereksinimlere](../02-functional-requirements.md), "Ekran N" [arayüz dokümanına](../05-ui-ux-guidelines.md) gönderir. Bütün prompt'lar [aynı şablonla](TEMPLATE.md) yazılır.

- Bir prompt, kendinden önceki bütün prompt'ların bittiğini varsayar.
- Backend ve mobil ayrı prompt'lardır. API adresini, istek ve cevap JSON'unu ve hata kodlarını backend prompt'u tanımlar; ekran prompt'u oraya gönderir, yeniden yazmaz.
- **Durum:** "Yazılacak" prompt dosyası henüz yok, "Yazıldı" dosya hazır ama kodu yok, "Uygulandı" kodu yazıldı ve kabul kriterleri geçti.

## Gerekenler

| Araç | Sürüm | Ne için |
|---|---|---|
| Git | Güncel | Depo |
| JDK | 21 | Backend |
| Docker ve Docker Compose | Güncel; Windows ve macOS'ta Docker Desktop | Yerel PostgreSQL ve backend testleri |
| Flutter | 3.47.2 (Dart 3.13.2 birlikte gelir) | Mobil uygulama |
| Android SDK | Android Studio ile kurulur; lisanslar `flutter doctor --android-licenses` ile kabul edilir | Android derlemesi |
| Android telefon veya emülatör | Android 7.0 (API 24) ve üstü | Uygulamayı denemek |
| GitHub, Neon ve Render hesapları | Ücretsiz plan | Backend'i (03) ve APK'yı (39) yayınlamak |
| Brevo hesabı | Ücretsiz plan | Kod ve davet e-postaları (06, 30) |
| Firebase projesi | Ücretsiz plan (Spark); Google hesabıyla açılır | Telefon bildirimi (08, 38) |

Maven ayrıca kurulmaz; proje kendi Maven Wrapper'ını kullanır.

## Sıra tablosu

### Temel

| No | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|
| 00 | `00-project-setup.md` | Backend ve mobil projenin iskeleti, klasörler, paketler, yerel PostgreSQL, ayar dosyaları, `/api/health` | — | — | Yazıldı |
| 01 | `01-database-schema.md` | 24 tablonun Flyway dosyaları, il ve ilçe verisi, entity, enum ve repository'ler, Türkçe arama ve sıralama | — | — | Yazıldı |
| 02 | `02-backend-foundation.md` | Hata yönetimi, oturum filtresi, rol kontrolü, girişsiz adres listesi, sayfalama, Türkiye saati | — | FR-10 | Yazıldı |
| 03 | `03-deployment.md` | Backend'in Render'da, veritabanının Neon'da yayına alınması | — | — | Yazıldı |
| 04 | `04-mobile-foundation.md` | Açık ve karanlık tema, simgeler, yönlendirme, role göre alt menü, API istemcisi, güvenli depo | — | FR-64, 74 | Yazıldı |
| 05 | `05-mobile-components.md` | Ortak bileşenler, yazım biçimleri, yükleniyor, hata ve boş durumları, ekran boyutları | — | FR-64, 65 | Yazıldı |

### Hesap

| No | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|
| 06 | `06-account-api.md` | Kayıt, e-posta kodu, giriş, çıkış, parola sıfırlama, hesap bilgileri, ilk yönetici, oturum ve kod temizliği | — | FR-01–08 | Yazıldı |
| 07 | `07-account-screens.md` | Açılış, giriş, kayıt, parola sıfırlama, Hesabım, tema seçimi, oturumun sürmesi ve düşmesi | 1, 2, 3, 5 | FR-01–08, 74 | Yazıldı |
| 08 | `08-notification-api.md` | Bildirim altyapısı: olaylar, iki dinleyici, FCM gönderimi, bildirim listesi ve okunmamış sayısı | — | FR-56–58 | Yazıldı |

### İşletme ve saha

| No | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|
| 09 | `09-business-api.md` | İl ve ilçe listesi, işletme başvurusu, onay ve ret, işletme bilgileri, yöneticinin işletme listesi | — | FR-11, 12, 68, 75 | Yazıldı |
| 10 | `10-pitch-api.md` | Saha bilgileri, fotoğraflar, fiyatlar, yayına alma ve kaldırma, saha durumu, ortalama puan | — | FR-15, 17, 19, 21, 46, 70 | Yazıldı |
| 11 | `11-working-hours-api.md` | Çalışma saatleri ve geçmişi, bir günün saatlerinin ve fiyatlarının hesabı, çakışma kontrolü | — | FR-16, 18, 21, 25 | Yazıldı |
| 12 | `12-calendar-api.md` | İşletme takvimi, saat kapatma ve açma, telefon rezervasyonu | — | FR-20, 21, 26, 27, 30, 69, 70 | Yazıldı |
| 13 | `13-business-screens.md` | İşletmem ve yöneticinin İşletmeler ekranı | 16, 22 | FR-11, 12, 68–70, 75 | Yazıldı |
| 14 | `14-pitch-screens.md` | Sahalar, saha ekleme, Saha düzenle'nin Bilgiler sekmesi, fotoğraflar, yayın durumu | 18, 19 | FR-15, 17, 21, 70 | Yazıldı |
| 15 | `15-pitch-hours-prices-screens.md` | Saha düzenle'nin Çalışma saatleri ve Fiyatlar sekmeleri | 19 | FR-16–19, 21 | Yazıldı |
| 16 | `16-calendar-screen.md` | Takvim | 17 | FR-18, 20, 21, 25–27, 30, 43, 69, 70 | Yazıldı |

### Saha gezme ve rezervasyon

| No | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|
| 17 | `17-discovery-api.md` | Saha arama ve sıralama, saha sayfası, boş ve dolu saatler, yorumları okuma, favoriler | — | FR-09, 17, 18, 22–24, 26, 46 | Yazıldı |
| 18 | `18-booking-payment-api.md` | Saat ayırma ve bırakma, test ödeme modülü, ödeme sonucunu sorma | — | FR-25–29, 32–39 | Yazıldı |
| 19 | `19-booking-management-api.md` | Rezervasyon listesi ve ayrıntısı, oyuncu, işletme ve yönetici iptali, iade | — | FR-31, 41–44, 69 | Yazıldı |
| 20 | `20-search-screen.md` | Saha arama, filtreler, favoriler | 7 | FR-09, 17, 22, 24 | Yazıldı |
| 21 | `21-pitch-screen.md` | Saha sayfası ve saat seçimi | 8 | FR-09, 15, 17, 18, 23–27, 46 | Yazıldı |
| 22 | `22-payment-screen.md` | Ödeme | 10 | FR-28, 29, 32, 33, 35–38, 40 | Yazıldı |
| 23 | `23-booking-screens.md` | Rezervasyonlarım, rezervasyon ayrıntısı ve iptal | 11, 12 | FR-23, 30, 31, 36, 41, 42, 44, 69, 70 | Yazıldı |

### Yorum

| No | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|
| 24 | `24-review-api.md` | Değerlendirme ve cevap yazma | — | FR-45, 47 | Yazıldı |
| 25 | `25-review-screens.md` | Saha yorumları, cevap yazma, değerlendirme penceresi | 9, 11, 12 | FR-09, 45–47, 63 | Yazıldı |

### Oyuncu ilanı

| No | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|
| 26 | `26-player-ad-api.md` | İlan açma, listeleme, filtreleme, ayrıntı ve kapanma | — | FR-48–50, 55, 73 | Yazıldı |
| 27 | `27-join-request-api.md` | Katılma isteği, kabul ve ret, vazgeçme, çıkarma, telefon paylaşımı | — | FR-51–55, 72, 73 | Yazıldı |
| 28 | `28-ad-list-screens.md` | İlanlar ve İlan aç; rezervasyon ekranlarındaki ilan satırları | 11, 12, 13, 15 | FR-48–51, 53–55, 73 | Yazıldı |
| 29 | `29-ad-detail-screen.md` | İlan ayrıntısının katılan ve ilan sahibi görünümleri | 14 | FR-49, 51–55, 71, 72 | Yazıldı |

### Çalışan

| No | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|
| 30 | `30-employee-api.md` | Çalışan daveti, kontenjan, daveti kabul etme, çalışan çıkarma | — | FR-13, 14, 66, 67, 70 | Yazıldı |
| 31 | `31-employee-screens.md` | Daveti kabul et ve Çalışanlar | 4, 20 | FR-01, 03, 13, 14, 66, 67, 70 | Yazıldı |

### Yönetim

| No | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|
| 32 | `32-user-management-api.md` | Kullanıcı listesi ve arama, askıya alma ve yeniden açma | — | FR-61, 70, 71 | Yazıldı |
| 33 | `33-complaint-api.md` | Şikâyet etme, şikâyetleri sonuçlandırma, içerik kaldırma | — | FR-62, 63, 75 | Yazıldı |
| 34 | `34-user-management-screen.md` | Kullanıcılar | 23 | FR-61, 70, 71 | Yazıldı |
| 35 | `35-complaint-screens.md` | Şikâyetler; yorum ve ilan ekranlarındaki şikâyet penceresi | 9, 14, 24 | FR-62, 63, 75 | Yazıldı |

### Rapor, bildirim ve teslim

| No | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|
| 36 | `36-report-api.md` | Doluluk ve gelir hesabı | — | FR-59, 60 | Yazıldı |
| 37 | `37-report-screen.md` | Raporlar | 21 | FR-59, 60 | Yazıldı |
| 38 | `38-notification-screen.md` | Bildirimler, telefon bildirimi, okunmamış rozeti, bildirimden ekran açma | 6 | FR-56–58 | Yazıldı |
| 39 | `39-release.md` | Yetki tablosunun bütünüyle sınanması, bütün ekranların durum ve boyut kontrolü, uçtan uca senaryolar, uygulama simgesi, imzalı Android kurulum dosyası (APK), README | — | FR-10, 64, 65 | Yazıldı |

## Birden çok prompt'a bölünen işler

| İş | Hangi prompt neyi yapar |
|---|---|
| Ekran adresleri | 04, 24 ekranın adresini tanımlar; ekranı henüz yazılmamış adres geçici boş ekran açar. Ekranın kendi prompt'u geçici ekranın yerine gerçeğini koyar |
| Bileşenler | 05 birden çok ekranda kullanılanları yazar. Tek ekranda kullanılan bileşeni o ekranın prompt'u yazar; dağılım [05'in 5. bölümündedir](05-mobile-components.md#diğer-promptların-yazacağı-bileşenler) |
| Bildirimler | 08 altyapıyı kurar. Bildirim doğuran her backend prompt'u kendi olayını ve metnini ekler. 38 bunları telefonda gösterir |
| Menü rozetleri | Bekleyen başvuru 13, bekleyen şikâyet 35, okunmamış bildirim 38 |
| Türkçe arama ve sıralama (FR-22) | 01 kurar, 03 Neon'da dener; 09, 17 ve 32 kullanır |
| Onay ve askı durumunun etkisi | Her backend prompt'u kendi işlemlerinde [duruma bağlı yetkileri](../06-authentication-authorization.md#5-duruma-bağlı-yetkiler) kontrol eder. 32 askıya alma işlemini, oyuncunun ilanının kapanmasını ve isteklerinin düşmesini ekler |
| Rezervasyon iptalinin ilana etkisi (FR-55) | 19 iptali yazar; 26 ilanın kapanmasını, 27 isteklerin düşmesini ekler |
| Yorumlar | 17 okumayı, 24 yazmayı kurar |
| Ekran 9 | 25 ekranı, 35 şikâyet bayrağını ve penceresini yazar |
| Ekran 11 ve 12 | 23 ekranları, 25 değerlendirmeyi, 28 ilan etiketini ve satırlarını yazar |
| Ekran 14 | 29 ekranı, 35 şikâyet bayrağını ve penceresini yazar |
| Ekran 19 | 14 Bilgiler sekmesini ve yeni sahayı, 15 diğer iki sekmeyi yazar |
| Ekran 22 | 09 başvuruları ve işletme listesini, 10 işletmenin sahalarını ve durumlarını verir; 13 ekranı yazar |
