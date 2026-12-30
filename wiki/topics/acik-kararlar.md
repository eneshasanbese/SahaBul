---
tur: konu
durum: aktif
guncelleme: 2026-12-30
tags: [acik-kararlar, yayinlama, arayuz, odeme]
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
---

# Açık kararlar

> Henüz verilmemiş kararlar ve doğrulanmamış bilgiler.

## Kullanıcının yapacakları
Son teslim 3 Ocak 2027 Pazar 23.59. Yapılan madde bu listeden silinir.

1. **Güncel uygulamayı telefona kurmak.** 2026-12-30'da telefon bağlı görünmediği için 22'li sürüm kurulamadı, telefonda 21'li sürüm var. Kablo takılıp depo klasöründe çalıştırılır:
   ```powershell
   & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r mobile\build\app\outputs\flutter-apk\app-debug.apk
   ```
2. **Deneme hesaplarını ve sahasını hazırlamak.** İşletme sahibi başvurur, yönetici onaylar, sahip fotoğrafı, çalışma saatleri ve fiyatları girilmiş bir sahayı yayına alır. Bu, 13–15'in denemesidir; arama, saat seçimi ve ödeme ondan sonra denenir. Parolaları kullanıcı kendisi yazar.
3. **Mobil ekranları denemek:** aşağıdaki "Mobil ekranların telefonda ve canlıda denenmesi" adımları.
4. **Backend'i canlıda denemek:** aşağıdaki "Backend'in canlıda denenmesi" adımları.
5. **Yetkisiz rolün reddedildiğine bakmak** ve Supabase seçeneğini kapatmak: "Supabase seçeneği".
6. **Deponun herkese açılmasına karar vermek:** "Depoyu herkese açmak"; teslimden önce.

## Zamanı gelen kontrol

### Supabase seçeneği
[[2026-12-19-supabase-kontrol-noktasi]] kararına göre giriş modülü yayına alınınca üç ölçüte bir kez bakılacak; üçü de sağlanırsa Supabase seçeneği kapanacak.
- Telefondan kayıt ve giriş: kullanıcının denemesinde çalıştı.
- Doğrulama kodunun e-postaya gelmesi: aynı denemede geldi.
- Yetkisiz rolün reddedilmesi: canlıda denenmedi. Yalnız oturumsuz istek denendi, 401 döndü.

## Teslimden önce verilecek karar

### Depoyu herkese açmak
APK [[2026-12-27-teslim-ve-uctan-uca-deneme|GitHub Releases'tan verilecek]]. Herkesin indirebilmesi için deponun herkese açık olması gerekir; o zaman bütün geçmiş, wiki ve commit'lerdeki e-posta adresi de görünür. Agent geçmişte bilinen anahtar biçimlerini taradı, eşleşme çıkmadı. [39 numaralı prompt](../../docs/prompts/39-release.md) bu adımı proje sahibine bırakır.

## Doğrulanmamış bilgiler

### Render'ın bölgesi
Mimari, Render ve Neon'un Frankfurt'ta kurulmasını söylüyor. Bölge ikisinin de güncel listesinde var; Render'ın ücretsiz planında seçilebildiği hesap açılırken görülecek.

### Render'ın kart şartı
Ücretsiz planın kart isteyip istemediği konusunda kaynaklar çelişiyor. Hesap açılırken görülecek; isterse kart girilmeden kullanıcıya sorulacak.

### Veritabanında Türkçe arama ve sıralama
[Ad araması](../../docs/02-functional-requirements.md) (FR-22) Türkçe küçük harf kuralı ve Türk alfabesi sırası istiyor. `tr-x-icu` harf sırası seçildi ve yerel PostgreSQL'de çalıştı. Neon'un dokümanı bunu desteklediğini yazıyor; 03'ün kodu uygulanınca Neon'da denenecek.

### Gerçek telefon ve bildirim
Hesap ekranları telefonda denendi, kayıt kodu e-postayla geldi. Şunlar bu oturumlarda denenmedi:
- 13 ve sonraki ekranların telefondaki görünümü
- Telefon çevrilince ekranın dikey kalması ve büyük yazının en çok 1,3 kat büyümesi (05); testleri geçiyor, telefonda bakılmadı
- Firebase'in gerçek telefona bildirim göndermesi (38)
- Backend testlerinin Testcontainers (Docker) ile koşması
- Uçtan uca senaryoların telefonda, yayındaki backend'le denenmesi ve APK'nın GitHub Releases'tan kurulması (39)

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

**Yayın hattı:** Son commit'lerin GitHub'daki Actions sonucu yeşil mi, bakılacak; agent bunu bilgisayardan göremiyor.

### Mobil ekranların telefonda ve canlıda denenmesi
13–16 ve 20–22'nin kodu bitti ve testleri geçiyor; telefonda ve canlı girişle denenmedi. Kullanıcı sonra deneyecek; kaydetme adımları canlı veriyi değiştirdiği için deneme işletmesi ve sahası kullanılır. Çalışan başlık bu listeden silinir, prompt'unun durumu RUNBOOK'ta "Uygulandı" yapılır.

**İşletme ve başvuru** ([13](../../docs/prompts/13-business-screens.md))
1. Yeni işletme sahibi hesabı başvuru gönderir; "İnceleniyor" görünür.
2. Yöneticinin İşletmeler simgesinde sayı görünür; yönetici başvuruyu gerekçeyle reddeder.
3. Sahip gerekçeyi görür, düzeltip yeniden gönderir; yönetici onaylayınca sahipte Takvim açılır.

**Saha ve fotoğraf** ([14](../../docs/prompts/14-pitch-screens.md))
1. Sahip saha ekler; bir kamera fotoğrafı ve bir ekran görüntüsü yükler, ikisi de dik ve net görünür.
2. Kapak değişince Sahalar kartındaki fotoğraf da değişir.

**Çalışma saatleri ve fiyatlar** ([15](../../docs/prompts/15-pitch-hours-prices-screens.md))
1. Bir günün saatleri "Bütün günlere uygula" ile kaydedilir.
2. Dört fiyat girilir, biri Türkçe klavyeyle kuruşlu yazılır (1250,50); uyarı kutusu kalkar, saha yayına alınır.
3. Bir gün ileri bir tarihten değiştirilir; üstte değişikliği bildiren kutu çıkar.

**Takvim** ([16](../../docs/prompts/16-calendar-screen.md))
1. Sahip boş saate telefon rezervasyonu girer; satırda müşterinin adı çıkar.
2. Üç saat birden kapatılır, biri açılır; dolu saati içine alan aralıkta "Saatler kapatılamadı" penceresi çıkar.
3. Yönetici, İşletmeler'den onaylı bir işletmenin takvimini açar; boş saatlerde artı simgesi yoktur, geri tuşu İşletmeler'e döner.

**Saha arama ve saha sayfası** ([20](../../docs/prompts/20-search-screen.md), [21](../../docs/prompts/21-pitch-screen.md)); canlıda yayında saha olmalı, 2026-12-30'da liste boştu
1. Yayındaki saha aramada, il ve ilçe filtresinde çıkar; favoriye eklenince Favorilerim'de görünür, çıkarılınca kalkar.
2. Girişsiz kişi bir saat seçip "Saati ayır"dan kaydolur; aynı saat seçili gelir.
3. "Yol tarifi" haritayı sahanın adresiyle açar.
4. İki telefon aynı saati aynı anda ayırır; birinde "Bu saat az önce doldu" yazar.

**Ödeme** ([22](../../docs/prompts/22-payment-screen.md)); yayında saha ister
1. Üç test kartı kendi sonucunu verir; başarılı ödeme rezervasyonu kesinleştirir.
2. "Öde"ye basar basmaz uçak modu açılıp kapatılır; ödemenin sonucu öğrenilir ve Neon'da tek ödeme satırı vardır.
3. Kart alanlarında kayıtlı kart veya parola önerilmez, CVV'yi kaydetme sorusu çıkmaz.
4. "Saati bırak" saha sayfasına döner ve saat yeniden boş görünür.

**Henüz yazılmamış ekrana bağlı olanlar:** Takvimde rezervasyona dokunmak ve ödemeden sonraki "Rezervasyonu gör" geçici ekran açar; [23](../../docs/prompts/23-booking-screens.md) yazılınca denenir.

**Çalışan hesabıyla:** Saha açıklamasını ve çalışma saatini değiştirmek, takvimi kullanmak. Davet ekranı (31) yazılınca denenir.

## Bağlantılar
- [[2026-12-19-render-ve-neon-ucretsiz-plan]] — bölge ve kart şartının bağlı olduğu karar
- [[2026-12-19-supabase-kontrol-noktasi]] — zamanı gelen kontrol
- [[2026-12-20-veri-modeli-24-tablo]] — bu listeden kapanan, tabloların denenmesi
- [[arayuz]] — arayüz parçalarının konusu
- [[2026-12-24-saha-gezme-ekranlari-kurallari]] — bu listeden kapanan iki soru: girişsiz kişinin alt menüsü, görünmeyen favori
- [[2026-12-24-arama-siralama-ve-puan-yuvarlama]] — Türkçe arama ve sıralamanın bağlı olduğu karar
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
- [[2026-12-27-teslim-ve-uctan-uca-deneme]] — APK'nın dağıtımı ve telefondaki deneme
- [[2026-12-28-kod-asamasi-duzeni]] — telefon denemelerinin sona kalması
- [[2026-12-30-isletme-ve-oyuncu-ekranlari-oturumu]] — denenmeyen ekranların yazıldığı oturum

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
