---
tur: konu
durum: aktif
guncelleme: 2027-01-01
tags: [acik-kararlar, yayinlama, arayuz, odeme, web, test]
kaynak:
  - wiki/raw/sessions/aa537604-0ae1-49b8-bd32-6fe28aeae237.jsonl
  - wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl
  - wiki/raw/sessions/2fe311e0-54ae-48cc-8552-e1eefb569728.jsonl
  - wiki/raw/sessions/1fe9ef95-7618-4b21-bf71-33dcb2a0e007.jsonl
  - wiki/raw/sessions/304b6e46-e05c-483e-a907-a3c35284278e.jsonl
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.jsonl
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-25.jsonl
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-26.jsonl
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-26-2.jsonl
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-26-3.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27.jsonl
  - wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.2026-12-28.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2026-12-31-2.jsonl
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01.jsonl
---

# Açık kararlar

> Henüz verilmemiş kararlar ve doğrulanmamış bilgiler.

## Kullanıcının yapacakları
Son teslim 3 Ocak 2027 Pazar 23.59. Yapılan madde bu listeden silinir.

1. **Mobil ekranları telefonda denemek:** aşağıdaki "Telefonda yapılacaklar". Uygulamayı kurmak ve deneme hesaplarını hazırlamak da oradadır.
2. **Backend'i canlıda denemek:** aşağıdaki "Backend'in canlıda denenmesi" adımları.
3. **Yetkisiz rolün reddedildiğine bakmak** ve Supabase seçeneğini kapatmak: "Supabase seçeneği".
4. **Sürümü GitHub'da yayınlamak:** "Telefonda yapılacaklar"daki 39.
5. **SahaBul-Web'i bitirmek:** aşağıdaki "SahaBul-Web'de kalanlar".

## Telefonda yapılacaklar
Aşağıdaki prompt'ların kodu bitti, testleri geçiyor. RUNBOOK'ta "Uygulandı" olmaları için yalnız buradaki adımlar kaldı; kullanıcı bunları sonra kendisi deneyecek.

- Bir prompt'un bütün adımları geçince RUNBOOK'taki satırı "Uygulandı" yapılır ve başlığı bu listeden silinir.
- Çalışmayan adım, ne görüldüğüyle birlikte agent'a yazılır; prompt "Yazıldı" kalır.
- Adımlar canlı veriyi değiştirir. Deneme işletmesi, deneme sahası ve test kartı kullanılır; parolaları kullanıcı yazar.
- **⏳** işaretli adım henüz yazılmamış bir ekranı bekler; şimdi denenemez ve prompt'unu "Uygulandı" olmaktan alıkoyar.

### Önce hazırlık
1. İmzalı sürüm 2026-12-31'de SM A127F'ye kuruldu. Başka telefona kurarken eski sürüm varsa imzası farklıdır, önce o silinir; yalnız telefondaki oturum gider, hesaplar kalır. Kablo takılıp depo klasöründe çalıştırılır:
   ```powershell
   & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" uninstall com.sahabul
   ```
   ```powershell
   & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install mobile\build\app\outputs\flutter-apk\app-release.apk
   ```
2. Beş ayrı e-posta hazırlanır: sahip, iki oyuncu, davet edilecek iki kişi. Yöneticinin hesabı zaten var.
3. İkinci telefon olarak kullanıcının bilgisayarındaki `SahaBul_2` emülatörü (Android 14, Google Play yok) kullanılabilir. Telefon bildirimi ve Google Haritalar onda denenmez, gerçek telefonda denenir. Açmak için:
   ```powershell
   & "$env:LOCALAPPDATA\Android\Sdk\emulator\emulator.exe" -avd SahaBul_2
   ```
4. Backend uzun süre kullanılmadıysa ilk cevap yaklaşık bir dakika sürer; bu hata değildir.

Adımlar yazıldığı sırayla denenir. Onaylı işletme ve yayındaki saha 2027-01-01'de hazırlandı, silinmez.

### 38 — Bildirimler ekranı ve telefon bildirimi ([38-notification-screen.md](../../docs/prompts/38-notification-screen.md))
Yayında sahası olan sahip ve iki oyuncu gerekir. `google-services.json` yerinde ve imzalı APK'nın içindedir. Yayındaki backend'de `FIREBASE_CREDENTIALS_BASE64` değerinin dolu ve aynı Firebase projesinden olduğuna bakılır; değer hiçbir yere yazılmaz.

Bildirimler ekranı, uygulama kapalıyken ve açıkken gelen bildirim ve çıkış yapan telefona bildirim gelmemesi 2027-01-01'de geçti. Kalan:
1. Uygulama silinip yeniden kurulur ve izin verilmez: bildirimler listede görünür, uygulama yeniden açılınca izin bir daha sorulmaz.

### Yorumlar'daki küçük eksik (25)
Listenin devamı yüklenirken, o sırada kaldırılmış bir yoruma cevap yazılırsa uyarı çıkar ama kart sonraki yenilemeye kadar kalabilir. 20'den çok yorum istediği için telefonda denenmesi zor; prompt 25'in "Uygulandı" olmasını etkilemedi.

### 39 — İmzalı APK ve uçtan uca deneme ([39-release.md](../../docs/prompts/39-release.md))
Bütün ekranların testi, uygulama simgesi ve README hazır. İmzalı APK 2026-12-31'de `google-services.json` ile derlendi; imzası, sürümü, simgesi ve Firebase ayarı kontrol edildi. Kalan adımlar yukarıdaki prompt'lar bitince sırayla yapılır:

1. Yukarıdaki denemelerde kod değiştiyse imzalı APK yeniden derlenir.
2. Kod `main`'e gönderilir. GitHub'da `v1.0.0` sürümü açılıp `app-release.apk` dosyası `sahabul-1.0.0.apk` adıyla eklenir. README'deki bağlantı oturumsuz bir tarayıcıda dosyayı indirmelidir.
3. T1–T11 senaryoları, GitHub'dan indirilen APK ile yapılır.
4. Görünüme bakılır: 320 genişlikte ve en büyük yazıda dört rolün ana ekranları, tablet emülatöründe dikey ve yatay, karanlık tema. Sahibin ekranlarına en büyük yazıda emülatörde bakıldı, taşma yok; oyuncu, çalışan ve yönetici kaldı.
5. Simgeye bakılır: Android 7.0 emülatöründe ve temalı simgesi açık bir Android 13 veya üstünde.

Denenmeyenler:
- İmzalı APK telefona kuruldu ve Giriş ekranı açıldı; Firebase telefonda başladı.
- Simge ve tablet görünümü telefonda veya emülatörde görülmedi, yalnız testte.
- README'deki indirme bağlantısı sürüm açılana kadar çalışmaz.

## SahaBul-Web'de kalanlar
İşlerin sırası ve durumu [WEB-PLAN.md](https://github.com/eneshasanbese/SahaBul-Web/blob/main/WEB-PLAN.md) dosyasındadır. Biten madde bu listeden silinir.

1. **AI Agent aşamasının GitHub'da ilk çalışması (2.5):** Aşama yazıldı ve yerelde sahte GitHub ile denendi. Push'tan önce kullanıcı GitHub'a gizli `GEMINI_API_KEY` değerini girer ve Actions ayarlarından pull request açma iznini verir.
2. **"Hiçbir test çalışmazsa yayın durur" kuralı:** Gerçek Gemini ile 8 denemenin birinde ajan tek eksik buldu, testini yanlış yazdı ve uygulama doğruyken aşama düştü. Kuralın kalıp kalmayacağına kullanıcı karar verecek.
3. **Yayının durduğunu denemek (2.6):** Bir test düşünce yayındaki sürümün değişmediği görülür. Bu, [03](../../docs/prompts/03-deployment.md)'ün kalan iki denemesinden biridir.
4. **Kalan 15 web ekranı (3. aşama):** Süre yettikçe eklenir.
5. **Web sayfalarını canlıda ve gerçek telefonda denemek:** Yerelde gerçek backend'le denendi.

YDG dersinin teslim tarihi iki depoda da yazmıyor.

## Zamanı gelen kontrol

### Supabase seçeneği
[[2026-12-19-supabase-kontrol-noktasi]] kararına göre giriş modülü yayına alınınca üç ölçüte bir kez bakılacak; üçü de sağlanırsa Supabase seçeneği kapanacak.
- Telefondan kayıt ve giriş: kullanıcının denemesinde çalıştı.
- Doğrulama kodunun e-postaya gelmesi: aynı denemede geldi.
- Yetkisiz rolün reddedilmesi: canlıda denenmedi. Yalnız oturumsuz istek denendi, 401 döndü.

## Teslimden önce verilecek karar

### Bulunamayan rezervasyonun yazısı
[docs/05](../../docs/05-ui-ux-guidelines.md)'te, bulunamayan veya kişinin görme yetkisi olmayan rezervasyon için özel yazı yok. Rezervasyon ayrıntısı şimdilik genel hata görünümünü gösteriyor. Özel bir yazı istenip istenmediğine kullanıcı karar verecek.

## Doğrulanmamış bilgiler

### Render'ın bölgesi
Mimari, Render ve Neon'un Frankfurt'ta kurulmasını söylüyor. Bölge ikisinin de güncel listesinde var; Render'ın ücretsiz planında seçilebildiği hesap açılırken görülecek.

### Render'ın kart şartı
Ücretsiz planın kart isteyip istemediği konusunda kaynaklar çelişiyor. Hesap açılırken görülecek; isterse kart girilmeden kullanıcıya sorulacak.

### Backend'in canlıda denenmesi
Aşağıdakilerin kodu bitti ve testleri geçiyor; yayındaki backend'de denenmedi. Kullanıcı sonra deneyecek. Çalışan başlık bu listeden silinir.

**Çalışan daveti** ([30](../../docs/prompts/30-employee-api.md))
1. Onaylı işletmenin sahibi, kendi okuyabildiği bir e-posta adresini çalışan olarak davet eder; davet e-postası gelir.
2. E-postadaki kodla davet kabul edilir; kişi çalışan olarak işletmenin takvimini görür.
3. Sahip çalışanı çıkarır; kişinin açık oturumu hemen kapanır.

**Askıya alma** ([32](../../docs/prompts/32-user-management-api.md))
1. Yönetici bir deneme oyuncusunu adıyla arar ve askıya alır; oyuncunun açık oturumu hemen kapanır, yeniden giriş yapamaz.
2. Yönetici hesabı yeniden açar; oyuncu giriş yapar.

**Şikâyet** ([33](../../docs/prompts/33-complaint-api.md))
1. Bir deneme oyuncusu, başka oyuncunun yorumunu şikâyet eder; şikâyet yöneticinin bekleyenler listesinde görünür.
2. Yönetici yorumu kaldırır; yorum saha sayfasından ve puan ortalamasından çıkar, şikâyet sonuçlananlara geçer.
3. Aynısı bir ilanla denenir; ilan aramadan çıkar, bekleyen isteğin sahibine "İlan kapandı" bildirimi gider.

**Raporlar** ([36](../../docs/prompts/36-report-api.md))
1. Sahip, geçmiş bir haftanın raporunu açar; açık, dolu ve kapatılmış saatler takvimin aynı günlerindekilerle aynıdır.
2. Ödenmiş bir maçın ve bir telefon rezervasyonunun tutarı gelirde doğru satıra yazılmıştır; iptal edilip iadesi yapılan maçın tutarı yoktur.

**Yayın hattı:** SahaBul-Web'de Actions 2.4'ün commit'ine (`85703b6`) kadar yeşildir. [03](../../docs/prompts/03-deployment.md)'ün "Uygulandı" olması için iki deneme kaldı: ilgisiz bir dosyadaki değişiklik pipeline'ı başlatmaz, bir test düşünce yayındaki sürüm değişmez.

## Bağlantılar
- [[2026-12-19-render-ve-neon-ucretsiz-plan]] — bölge ve kart şartının bağlı olduğu karar
- [[2026-12-19-supabase-kontrol-noktasi]] — zamanı gelen kontrol
- [[2026-12-20-veri-modeli-24-tablo]] — bu listeden kapanan, tabloların denenmesi
- [[arayuz]] — arayüz parçalarının konusu
- [[2026-12-24-saha-gezme-ekranlari-kurallari]] — bu listeden kapanan iki soru: girişsiz kişinin alt menüsü, görünmeyen favori
- [[2026-12-24-arama-siralama-ve-puan-yuvarlama]] — bu listeden kapanan, Neon'da Türkçe sıralama
- [[2026-12-24-baglanti-hatasi-ve-secim-pencereleri]] — sunucu hatası sorusunun çıktığı karar
- [[2026-12-25-odemeden-cikinca-saat-bosalir]] — bu listeden kapanan ödeme soruları
- [[2026-12-25-isletme-ekranlari-kurallari]] — bu listeden kapanan başvuru, takvim ve giriş soruları
- [[2026-12-26-yonetici-ekranlari-kurallari]] — bu listeden kapanan, oyuncu ve yöneticinin ilk ekranı sorusu
- [[2026-12-26-sunucu-hatasi-ve-oturum-dusmesi]] — bu listeden kapanan hata yazıları ve uyanma cevabı soruları
- [[2026-12-26-bildirim-metinleri]] — bu listeden kapanan bildirim metinleri sorusu
- [[2026-12-26-ikinci-parca-olcu-ayrintilari]] — bu listeden kapanan on ölçü ayrıntısı
- [[2026-12-26-prompt-sirasi]] — bu listeden kapanan, ekran başına prompt sorusu
- [[2026-12-27-davet-kabul-engelleri]] — bu listeden kapanan davet sorusu
- [[2026-12-26-davet-ekrani-iki-adim]] — davet sorusunun çıktığı karar
- [[2026-12-28-saatler-uygulama-one-gelince-yenilenir]] — bu listeden kapanan yenilenme sorusu
- [[2026-12-28-mac-baslasa-da-odeme-alinir]] — bu listeden kapanan ödeme sorusu
- [[2026-12-24-hesap-ekranlari-kurallari]] — davetin kullandığı kod ekranının kuralları
- [[2026-12-26-giris-engeli-yazilari]] — bu listeden kapanan giriş engeli sorusu
- [[2026-12-26-teknik-altyapi-ayrintilari]] — harf sırası ve mobil bağlantı kararları
- [[2026-12-27-teslim-ve-uctan-uca-deneme]] — APK'nın dağıtımı ve telefondaki deneme; bu listeden kapanan, deponun herkese açık olması
- [[2026-12-28-kod-asamasi-duzeni]] — telefon denemelerinin sona kalması
- [[2026-12-30-isletme-ve-oyuncu-ekranlari-oturumu]] — denenmeyen ekranların yazıldığı oturum
- [[2026-12-30-rezervasyon-yorum-ve-ilan-kod-ayrintilari]] — bulunamayan rezervasyon sorusunun çıktığı ekranlar
- [[2026-12-30-ilan-sahibi-numaraya-dokunarak-arar]] — telefonda denenecek arama
- [[2026-12-31-calisan-ve-kullanici-ekranlari-kod-ayrintilari]] — telefonda denenecek çalışan ve kullanıcı ekranları
- [[2026-12-31-sikayet-rapor-ve-bildirim-kod-ayrintilari]] — telefonda denenecek 35, 37 ve 38
- [[2026-12-29-mobil-temel-ve-hesap-oturumu]] — denenmeyen diğer ekranların yazıldığı oturum
- [[sahabul-web]] — SahaBul-Web'de kalan işlerin konusu
- [[2026-12-30-web-arayuzu-react-ile]] — kalan web ekranları
- [[2026-12-30-test-turleri-ve-pipeline-sirasi]] — denenecek yayın hattı
- [[2027-01-01-ai-agent-eksik-testleri-yazar]] — denenecek ajan

## Kaynaklar
- Oturum `aa537604-0ae1-49b8-bd32-6fe28aeae237`, 2026-12-18 23:06 — Render'ın kart şartı
- Aynı oturum, 2026-12-19 10:47 ve 11:37 — Frankfurt bölgesi
- Oturum `c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a`, 2026-12-20 03:53 ve 2026-12-23 20:34 — şemanın denenmemiş olması
- Oturum `2fe311e0-54ae-48cc-8552-e1eefb569728`, 2026-12-24 17:43 — arayüzde açık konuların listelenmesi
- Oturum `1fe9ef95-7618-4b21-bf71-33dcb2a0e007`, 2026-12-24 18:49 — girişsiz alt menü ve görünmeyen favori sorularının kapanması
- Aynı oturum, 2026-12-24 19:00 — ödemesi bekleyen saat sorusu
- Aynı oturum, 2026-12-24 19:48 ve 19:49 — sunucu hatası, bildirim metinleri ve veritabanında Türkçe sıralama soruları
- Oturum `304b6e46-e05c-483e-a907-a3c35284278e`, 2026-12-24 21:21 — 2. parçada ölçüsü yazmayan ayrıntılar
- Oturum `5a30863a-a04a-45b0-855e-549a8d9e5375`, 2026-12-25 20:37 — ödeme sorularının kapanması
- Aynı oturum, 2026-12-25 21:28 — başvuru, takvim, giriş ve dolmuş saat sorularının kapanması
- Aynı oturum, 2026-12-26 00:10 — oyuncu ve yöneticinin ilk ekranı
- Aynı oturum, 2026-12-26 11:12 — hata yazıları ve bildirim metinleri sorularının kapanması
- Aynı oturum, 2026-12-26 11:18 ve 11:25 — on ölçünün kapanması, ekran başına prompt önerisi
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 12:10 ve 12:24 — ekran başına prompt sorusunun kapanması, giriş ve davet soruları
- Aynı oturum, 2026-12-26 13:04 — tabloların denenmesi ve harf sırası
- Aynı oturum, 2026-12-26 13:23 — bölge, kart şartı ve bekleme sayfası
- Aynı oturum, 2026-12-26 13:54 — giriş engeli sorusunun kapanması
- Aynı oturum, 2026-12-26 13:35, 14:06, 14:19 ve 14:34 — denenmeyen telefon, e-posta ve bildirim
- Aynı oturum, 2026-12-26 21:08 — takvimin yenilenmesinin açık bırakılması
- Aynı oturum, 2026-12-27 02:32 — ödeme beklerken maçın başlaması sorusunun açık bırakılması
- Aynı oturum, 2026-12-27 14:22 — davet sorusunun kapanması
- Oturum `fb2ea14f-1cce-4689-beab-10ff9b9bcf1e`, 2026-12-28 00:01 — deponun herkese açılması ve 39'da denenmeyenler
- Aynı oturum, 2026-12-28 21:30 — yenilenme ve ödeme sorularının kapanması
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-29 02:58 — telefonda bakılacak yön ve büyük yazı
- Aynı oturum, 2026-12-29 10:20 — uyanma cevabı sorusunun kapanması, oturumsuz isteğin 401 dönmesi
- Aynı oturum, 2026-12-29 10:38 ve 10:44 — telefonda açılış ve e-posta sorularının kapanması
- Oturum `a1df5dde-47d6-4956-83e5-8b638aa58f8f`, 2026-12-30 — backend'in canlı denemelerinin sonraya bırakılması
- Oturum `cade9c1d-c0db-4df9-9ae8-5a7c838e5243`, 2026-12-30 — mobil ekranların telefon denemelerinin sonraya bırakılması
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-30 19:05 ve 19:57 — 23'ün denenmeyenleri; telefon adımlarının prompt prompt toplanması isteği
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-31 — 39'un kalan adımları; deponun herkese açık kalması sorusunun kapanması
- Oturum `44d99d9e-9d03-4be6-aa46-a744a2d741d8`, 2026-12-29 10:01 — Neon'daki Türkçe sıralamanın doğrulanması, pipeline denemelerinin sonraya kalması
- Aynı oturum, 2026-12-31 20:00 ve 2027-01-01 02:50 — E2E aşamasının geçmesi, Testcontainers ile koşan testler, ajanın kalan işleri
