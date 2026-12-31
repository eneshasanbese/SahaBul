# SahaBul: Kurulum Rehberi

## Önce sor: hangi backend?

Yapay zekâ kod yazmadan önce kullanıcıya bir kez şunu sorar ve cevap gelmeden başlamaz:

> Hazır uzak backend'e mi bağlanalım, yoksa backend'i kendimiz mi kuralım?

| Cevap | Ne yapılır |
|---|---|
| **Uzak backend** | Türü "Backend" olan prompt'lar ile [00 ve 39'un backend kısımları](#00-ve-39un-kısımları) uygulanmaz, bitmiş sayılır; yalnız API bilgisi için okunur. Mobil, aşağıdaki canlı adrese ek ayar olmadan bağlanır |
| **Kendi backend'imiz** | Bütün prompt'lar sırayla uygulanır. Mobilin varsayılan adresi, 03'te oluşan kendi yayın adresiyle değiştirilir |

| Uzak backend | Değer |
|---|---|
| Canlı adres (`API_BASE_URL`) | https://sahabul.onrender.com |
| Backend kaynak kodu | https://github.com/eneshasanbese/SahaBul-Web |

- Canlı adres, uygulamadaki `API_BASE_URL`'nin varsayılan değeridir ve `mobile/lib/core/api_base_url.dart`'ta yazar. Uygulama düz `flutter run` ile veya editörün Run düğmesiyle ona bağlanır. Adres değişirse ikisi birlikte değiştirilir.
- Kendi backend'ini kuran kişi o dosyadaki varsayılanı kendi yayın adresi yapar; yoksa uygulama bu uzak backend'e bağlanır. Yerel backend'i denerken dosya değişmez, adres [04'teki](04-mobile-foundation.md#5-teknik-sözleşme) gibi `--dart-define` ile verilir.
- Canlı adres boşsa veya çalışmıyorsa kullanıcıya söylenir, cevabı beklenir.
- Adres, `<adres>/api/health` ile denenir. Uyuyan backend'in ilk cevabı 3 dakikayı bulabilir; bu süre dolmadan "çalışmıyor" denmez.
- Telefon bildirimi (38) için `google-services.json`, uzak backend'in bağlı olduğu Firebase projesinden alınır. Dosya yoksa uygulama yine çalışır, yalnız telefon bildirimi almaz.

## Kurallar

Uygulanacak prompt'lar numara sırasıyla ve her seferinde yalnız biri uygulanarak kurulur. "FR-NN" [işlevsel gereksinimlere](../02-functional-requirements.md), "Ekran N" [arayüz dokümanına](../05-ui-ux-guidelines.md) gönderir. Bütün prompt'lar [aynı şablonla](TEMPLATE.md) yazılır.

- Bir prompt, kendinden önceki bütün prompt'ların bittiğini varsayar.
- Backend ve mobil ayrı prompt'lardır; tablodaki **Tür** sütunu hangisi olduğunu gösterir. Yalnız 00 ve 39'da ikisi birden vardır. API adresini, istek ve cevap JSON'unu ve hata kodlarını backend prompt'u tanımlar; ekran prompt'u oraya gönderir, yeniden yazmaz.
- **Durum:** "Yazılacak" prompt dosyası henüz yok, "Yazıldı" dosya hazır ama kodu yok, "Uygulandı" kodu yazıldı ve kabul kriterleri geçti. 00 ve 39'un yalnız bir kısmı bittiyse "Backend uygulandı" veya "Mobil uygulandı" yazılır. Uzak backend seçildiyse backend işlerinin durumuna bakılmaz.

### 00 ve 39'un kısımları

| No | Backend kısmı | Mobil kısmı |
|---|---|---|
| 00 | 1–5. adımlar, `backend/` dosyaları ve ortam değişkenleri | 6–9. adımlar ve `mobile/` dosyaları |
| 39 | 1. adım, `./mvnw test`, `AuthorizationTableTest`, `OwnershipTest`, `ScenarioTest` ve docs/06 maddelerinin testleri | Diğer adımlar ve kabul kriterleri |

`.gitignore` iki kısmın da işidir. Uzak backend seçildiyse 39'un izlenebilirlik kontrolündeki `backend/src/test`, backend'in kaynak kodundan okunur.

## Gerekenler

| Araç | Sürüm | Ne için | Uzak backend seçilirse |
|---|---|---|---|
| Git | Güncel | Depo | Gerekir |
| JDK | 21 | Backend | Gerekmez |
| Docker ve Docker Compose | Güncel; Windows ve macOS'ta Docker Desktop | Yerel PostgreSQL ve backend testleri | Gerekmez |
| Flutter | 3.47.2 (Dart 3.13.2 birlikte gelir) | Mobil uygulama | Gerekir |
| Android SDK | Android Studio ile kurulur; lisanslar `flutter doctor --android-licenses` ile kabul edilir | Android derlemesi | Gerekir |
| Android telefon veya emülatör | Android 7.0 (API 24) ve üstü | Uygulamayı denemek | Gerekir |
| GitHub, Neon ve Render hesapları | Ücretsiz plan | Backend'i (03) ve APK'yı (39) yayınlamak | Yalnız GitHub gerekir |
| Brevo hesabı | Ücretsiz plan | Kod ve davet e-postaları (06, 30) | Gerekmez |
| Firebase projesi | Ücretsiz plan (Spark); Google hesabıyla açılır | Telefon bildirimi (08, 38) | Yeni proje açılmaz; uzak backend'inki kullanılır |

Maven ayrıca kurulmaz; proje kendi Maven Wrapper'ını kullanır.

## Sıra tablosu

### Temel

| No | Tür | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|---|
| 00 | Backend + mobil | `00-project-setup.md` | Backend ve mobil projenin iskeleti, klasörler, paketler, yerel PostgreSQL, ayar dosyaları, `/api/health` | — | — | Uygulandı |
| 01 | Backend | `01-database-schema.md` | 24 tablonun Flyway dosyaları, il ve ilçe verisi, entity, enum ve repository'ler, Türkçe arama ve sıralama | — | — | Uygulandı |
| 02 | Backend | `02-backend-foundation.md` | Hata yönetimi, oturum filtresi, rol kontrolü, girişsiz adres listesi, sayfalama, Türkiye saati | — | FR-10 | Uygulandı |
| 03 | Backend | `03-deployment.md` | Backend'in Render'da, veritabanının Neon'da yayına alınması | — | — | Yazıldı; backend yayında, pipeline'ın son iki kriteri sonra denenecek |
| 04 | Mobil | `04-mobile-foundation.md` | Açık ve karanlık tema, simgeler, yönlendirme, role göre alt menü, API istemcisi, güvenli depo | — | FR-64, 74 | Uygulandı |
| 05 | Mobil | `05-mobile-components.md` | Ortak bileşenler, yazım biçimleri, yükleniyor, hata ve boş durumları, ekran boyutları | — | FR-64, 65 | Uygulandı |

### Hesap

| No | Tür | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|---|
| 06 | Backend | `06-account-api.md` | Kayıt, e-posta kodu, giriş, çıkış, parola sıfırlama, hesap bilgileri, ilk yönetici, oturum ve kod temizliği | — | FR-01–08 | Uygulandı |
| 07 | Mobil | `07-account-screens.md` | Açılış, giriş, kayıt, parola sıfırlama, Hesabım, tema seçimi, oturumun sürmesi ve düşmesi | 1, 2, 3, 5 | FR-01–08, 74 | Uygulandı |
| 08 | Backend | `08-notification-api.md` | Bildirim altyapısı: olaylar, iki dinleyici, FCM gönderimi, bildirim listesi ve okunmamış sayısı | — | FR-56–58 | Uygulandı |

### İşletme ve saha

| No | Tür | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|---|
| 09 | Backend | `09-business-api.md` | İl ve ilçe listesi, işletme başvurusu, onay ve ret, işletme bilgileri, yöneticinin işletme listesi | — | FR-11, 12, 68, 75 | Uygulandı |
| 10 | Backend | `10-pitch-api.md` | Saha bilgileri, fotoğraflar, fiyatlar, yayına alma ve kaldırma, saha durumu, ortalama puan | — | FR-15, 17, 19, 21, 46, 70 | Uygulandı |
| 11 | Backend | `11-working-hours-api.md` | Çalışma saatleri ve geçmişi, bir günün saatlerinin ve fiyatlarının hesabı, çakışma kontrolü | — | FR-16, 18, 21, 25 | Uygulandı |
| 12 | Backend | `12-calendar-api.md` | İşletme takvimi, saat kapatma ve açma, telefon rezervasyonu | — | FR-20, 21, 26, 27, 30, 69, 70 | Uygulandı |
| 13 | Mobil | `13-business-screens.md` | İşletmem ve yöneticinin İşletmeler ekranı | 16, 22 | FR-11, 12, 68–70, 75 | Yazıldı; kodu hazır, testleri geçiyor, telefonda denenecek |
| 14 | Mobil | `14-pitch-screens.md` | Sahalar, saha ekleme, Saha düzenle'nin Bilgiler sekmesi, fotoğraflar, yayın durumu | 18, 19 | FR-15, 17, 21, 70 | Yazıldı; kodu hazır, testleri geçiyor, telefonda denenecek |
| 15 | Mobil | `15-pitch-hours-prices-screens.md` | Saha düzenle'nin Çalışma saatleri ve Fiyatlar sekmeleri | 19 | FR-16–19, 21 | Yazıldı; kodu hazır, testleri geçiyor, telefonda denenecek |
| 16 | Mobil | `16-calendar-screen.md` | Takvim | 17 | FR-18, 20, 21, 25–27, 30, 43, 69, 70 | Yazıldı; kodu hazır, testleri geçiyor, telefonda denenecek |

### Saha gezme ve rezervasyon

| No | Tür | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|---|
| 17 | Backend | `17-discovery-api.md` | Saha arama ve sıralama, saha sayfası, boş ve dolu saatler, yorumları okuma, favoriler | — | FR-09, 17, 18, 22–24, 26, 46 | Uygulandı |
| 18 | Backend | `18-booking-payment-api.md` | Saat ayırma ve bırakma, test ödeme modülü, ödeme sonucunu sorma | — | FR-25–29, 32–39 | Uygulandı |
| 19 | Backend | `19-booking-management-api.md` | Rezervasyon listesi ve ayrıntısı, oyuncu, işletme ve yönetici iptali, iade | — | FR-31, 41–44, 69 | Uygulandı |
| 20 | Mobil | `20-search-screen.md` | Saha arama, filtreler, favoriler | 7 | FR-09, 17, 22, 24 | Yazıldı; kodu hazır, testleri geçiyor, telefonda denenecek |
| 21 | Mobil | `21-pitch-screen.md` | Saha sayfası ve saat seçimi | 8 | FR-09, 15, 17, 18, 23–27, 46 | Yazıldı; kodu hazır, testleri geçiyor, telefonda denenecek |
| 22 | Mobil | `22-payment-screen.md` | Ödeme | 10 | FR-28, 29, 32, 33, 35–38, 40 | Yazıldı; kodu hazır, testleri geçiyor, telefonda denenecek |
| 23 | Mobil | `23-booking-screens.md` | Rezervasyonlarım, rezervasyon ayrıntısı ve iptal | 11, 12 | FR-23, 30, 31, 36, 41, 42, 44, 69, 70 | Yazıldı; kodu hazır, testleri geçiyor, telefonda denenecek |

### Yorum

| No | Tür | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|---|
| 24 | Backend | `24-review-api.md` | Değerlendirme ve cevap yazma | — | FR-45, 47 | Uygulandı |
| 25 | Mobil | `25-review-screens.md` | Saha yorumları, cevap yazma, değerlendirme penceresi | 9, 11, 12 | FR-09, 45–47, 63 | Yazıldı; kodu hazır, testleri geçiyor, telefonda denenecek |

### Oyuncu ilanı

| No | Tür | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|---|
| 26 | Backend | `26-player-ad-api.md` | İlan açma, listeleme, filtreleme, ayrıntı ve kapanma | — | FR-48–50, 55, 73 | Uygulandı |
| 27 | Backend | `27-join-request-api.md` | Katılma isteği, kabul ve ret, vazgeçme, çıkarma, telefon paylaşımı | — | FR-51–55, 72, 73 | Uygulandı |
| 28 | Mobil | `28-ad-list-screens.md` | İlanlar ve İlan aç; rezervasyon ekranlarındaki ilan satırları | 11, 12, 13, 15 | FR-48–51, 53–55, 73 | Yazıldı; kodu hazır, testleri geçiyor, telefonda denenecek |
| 29 | Mobil | `29-ad-detail-screen.md` | İlan ayrıntısının katılan ve ilan sahibi görünümleri | 14 | FR-49, 51–55, 71, 72 | Yazıldı; kodu hazır, testleri geçiyor, telefonda denenecek |

### Çalışan

| No | Tür | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|---|
| 30 | Backend | `30-employee-api.md` | Çalışan daveti, kontenjan, daveti kabul etme, çalışan çıkarma | — | FR-13, 14, 66, 67, 70 | Uygulandı |
| 31 | Mobil | `31-employee-screens.md` | Daveti kabul et ve Çalışanlar | 4, 20 | FR-01, 03, 13, 14, 66, 67, 70 | Yazıldı; kodu hazır, testleri geçiyor, telefonda denenecek |

### Yönetim

| No | Tür | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|---|
| 32 | Backend | `32-user-management-api.md` | Kullanıcı listesi ve arama, askıya alma ve yeniden açma | — | FR-61, 70, 71 | Uygulandı |
| 33 | Backend | `33-complaint-api.md` | Şikâyet etme, şikâyetleri sonuçlandırma, içerik kaldırma | — | FR-62, 63, 75 | Uygulandı |
| 34 | Mobil | `34-user-management-screen.md` | Kullanıcılar | 23 | FR-61, 70, 71 | Yazıldı; kodu hazır, testleri geçiyor, telefonda denenecek |
| 35 | Mobil | `35-complaint-screens.md` | Şikâyetler; yorum ve ilan ekranlarındaki şikâyet penceresi | 9, 14, 24 | FR-62, 63, 75 | Yazıldı; kodu hazır, testleri geçiyor, telefonda denenecek |

### Rapor, bildirim ve teslim

| No | Tür | Dosya | Ne kurar | Ekran | Gereksinimler | Durum |
|---|---|---|---|---|---|---|
| 36 | Backend | `36-report-api.md` | Doluluk ve gelir hesabı | — | FR-59, 60 | Uygulandı |
| 37 | Mobil | `37-report-screen.md` | Raporlar | 21 | FR-59, 60 | Yazıldı; kodu hazır, testleri geçiyor, telefonda denenecek |
| 38 | Mobil | `38-notification-screen.md` | Bildirimler, telefon bildirimi, okunmamış rozeti, bildirimden ekran açma | 6 | FR-56–58 | Yazıldı; kodu hazır, testleri geçiyor, telefonda denenecek |
| 39 | Backend + mobil | `39-release.md` | Yetki tablosunun bütünüyle sınanması, bütün ekranların durum ve boyut kontrolü, uçtan uca senaryolar, uygulama simgesi, imzalı Android kurulum dosyası (APK), README | — | FR-10, 64, 65 | Backend uygulandı; mobil kısmın kodu ve imzalı APK hazır, testleri geçiyor; GitHub sürümü ve telefon senaryoları kaldı |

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
