---
tur: konu
durum: aktif
guncelleme: 2026-12-31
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
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2026-12-31-2.jsonl
---

# Açık kararlar

> Henüz verilmemiş kararlar ve doğrulanmamış bilgiler.

## Kullanıcının yapacakları
Son teslim 3 Ocak 2027 Pazar 23.59. Yapılan madde bu listeden silinir.

1. **Mobil ekranları telefonda denemek:** aşağıdaki "Telefonda yapılacaklar". Uygulamayı kurmak ve deneme hesaplarını hazırlamak da oradadır.
2. **Backend'i canlıda denemek:** aşağıdaki "Backend'in canlıda denenmesi" adımları.
3. **Yetkisiz rolün reddedildiğine bakmak** ve Supabase seçeneğini kapatmak: "Supabase seçeneği".
4. **Sürümü GitHub'da yayınlamak:** "Telefonda yapılacaklar"daki 39.

## Telefonda yapılacaklar
Aşağıdaki prompt'ların kodu bitti, testleri geçiyor. RUNBOOK'ta "Uygulandı" olmaları için yalnız buradaki adımlar kaldı; kullanıcı bunları sonra kendisi deneyecek.

- Bir prompt'un bütün adımları geçince RUNBOOK'taki satırı "Uygulandı" yapılır ve başlığı bu listeden silinir.
- Çalışmayan adım, ne görüldüğüyle birlikte agent'a yazılır; prompt "Yazıldı" kalır.
- Adımlar canlı veriyi değiştirir. Deneme işletmesi, deneme sahası ve test kartı kullanılır; parolaları kullanıcı yazar.
- **⏳** işaretli adım henüz yazılmamış bir ekranı bekler; şimdi denenemez ve prompt'unu "Uygulandı" olmaktan alıkoyar.

### Önce hazırlık
1. İmzalı sürüm telefona kurulur. Telefondaki eski sürümün imzası farklıdır, önce o silinir; yalnız telefondaki oturum gider, hesaplar kalır. Kablo takılıp depo klasöründe çalıştırılır:
   ```powershell
   & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" uninstall com.sahabul
   ```
   ```powershell
   & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install mobile\build\app\outputs\flutter-apk\app-release.apk
   ```
2. Beş ayrı e-posta hazırlanır: sahip, iki oyuncu, davet edilecek iki kişi. Yöneticinin hesabı zaten var. 29 üçüncü bir oyuncu da ister.
3. İkinci bir telefon işi kolaylaştırır; 13'ün 4. ve 21'in 3. adımı için gereklidir.
4. Backend uzun süre kullanılmadıysa ilk cevap yaklaşık bir dakika sürer; bu hata değildir.

Adımlar yazıldığı sırayla denenir: 13–15 bitmeden yayında saha olmaz, 20–29 da yayında saha ister. 31'in ilk iki adımı için onaylı işletme yeter; 14, 15, 16, 23 ve 25'in çalışan adımları için önce onlar yapılır.

### 13 — İşletme ekranları ([13-business-screens.md](../../docs/prompts/13-business-screens.md))
1. Yeni sahip hesabıyla kaydolup başvuru gönder: "İnceleniyor" görünür.
2. Yöneticiyle gir: İşletmeler simgesinde sayı vardır. Başvuruyu gerekçe yazarak reddet: kart kalkar, sayı azalır.
3. Sahiple gir: gerekçe ve dolu form görünür. Bir bilgiyi düzeltip yeniden gönder.
4. Sahibin uygulaması açıkken ikinci telefondan yönetici onaylasın; sahip uygulamadan çıkıp dönsün: Takvim açılır.

### 14 — Saha ekranları ([14-pitch-screens.md](../../docs/prompts/14-pitch-screens.md))
1. Sahip saha ekler; bir kamera fotoğrafı ve bir ekran görüntüsü yükler: ikisi de dik ve net görünür.
2. Kapağı değiştir: Sahalar kartındaki fotoğraf da değişir.
3. 15'in adımlarından sonra sahayı yayına al: "Yayında" yazar.
4. Çalışan aynı sahanın açıklamasını değiştirir (önce 31'in 1. ve 2. adımı).

### 15 — Çalışma saatleri ve fiyatlar ([15-pitch-hours-prices-screens.md](../../docs/prompts/15-pitch-hours-prices-screens.md))
1. Bir günün saatlerini "Bütün günlere uygula" ile kaydet.
2. Dört fiyatı gir, birini Türkçe klavyeyle kuruşlu yaz (1250,50): uyarı kutusu kalkar.
3. Bir günü ileri bir tarihten değiştir: üstte değişikliği bildiren kutu çıkar.
4. Çalışan cumayı ileri bir tarihten değiştirir (önce 31'in 1. ve 2. adımı).

### 16 — Takvim ([16-calendar-screen.md](../../docs/prompts/16-calendar-screen.md))
1. Sahip boş saate telefon rezervasyonu girer: satırda müşterinin adı çıkar.
2. Üç saati birden kapat, birini aç.
3. Yönetici İşletmeler'den bu işletmenin takvimini açar: boş saatlerde artı simgesi yoktur, geri tuşu İşletmeler'e döner.
4. Çalışan, dolu saati içine alan bir aralığı kapatmayı dener: "Saatler kapatılamadı" penceresi çıkar (önce 31'in 1. ve 2. adımı).

### 20 — Saha arama ([20-search-screen.md](../../docs/prompts/20-search-screen.md))
1. Giriş yapmadan, sahanın ilini, yarını ve boş bir saati seçip ara: saha listede çıkar, karta dokununca Saha sayfası açılır.
2. Oyuncuyla sahayı favoriye ekle: Favorilerim'de görünür. Çıkar: kalkar.
3. Yeniden ekle, uçak modunu aç ve çıkarmayı dene: kart geri gelir. Uçak modunu kapat.

### 21 — Saha sayfası ([21-pitch-screen.md](../../docs/prompts/21-pitch-screen.md))
1. Giriş yapmadan saat seç, "Saati ayır"dan kaydol: aynı sahaya dönülür ve saat seçili gelir.
2. "Yol tarifi"ne bas: harita sahanın adresiyle açılır.
3. İki telefonda aynı saati seçip aynı anda "Saati ayır"a bas: biri Ödeme'yi, diğeri "Bu saat az önce doldu. Başka bir saat seç." yazısını görür.

### 22 — Ödeme ([22-payment-screen.md](../../docs/prompts/22-payment-screen.md))
1. Ekrandaki "Test kartları"ndan üç kartı dene: ikisi nedeniyle reddedilir, başarılı olan rezervasyonu kesinleştirir.
2. "Öde"ye basar basmaz uçak modunu açıp kapat: ödemenin sonucu öğrenilir. Neon'da bu rezervasyonun tek ödeme satırı vardır.
3. Kart alanlarına dokun: kayıtlı kart veya parola önerilmez, CVV'yi kaydetme sorusu çıkmaz.
4. Yeni bir saat ayırıp "Saati bırak"a bas: Saha sayfasına dönülür, saat yeniden boştur.

### 23 — Rezervasyon ekranları ([23-booking-screens.md](../../docs/prompts/23-booking-screens.md))
1. Oyuncu, ödediği ve başlamasına 3 saatten çok kalan rezervasyonu Rezervasyon sekmesinde açıp iptal eder: iade tutarı ve tarihi çıkar, saat Saha sayfasında yeniden boştur.
2. Yönetici İşletmeler'den açtığı takvimde bir oyuncunun rezervasyonuna dokunur, müşterinin numarasına basar: arama uygulaması açılır. Sonra gerekçeyle iptal eder: oyuncu gerekçeyi görür.
3. Çalışan aynısını Takvim'den yapar (önce 31'in 1. ve 2. adımı).
4. Sahibi askıya alınmış işletmenin çalışanı rezervasyonu görür ve iptal eder (34'ün 3. adımında, sahip askıdayken).

Denenmeyenler: liste, ayrıntı ve iki iptal, canlı backend'de hesapla. Yalnız oturumsuz istek denendi, dört adres de 401 döndü.

### 25 — Yorum ve değerlendirme ekranları ([25-review-screens.md](../../docs/prompts/25-review-screens.md))
Bitmiş bir maç gerekir: ödenmiş rezervasyonun saati geçince denenir. En yakın boş saati ayırmak beklemeyi kısaltır.
1. Oyuncu, Rezervasyon > Geçmiş'teki maçı açıp "Değerlendir"e basar; emojili bir yorum yazar: "Değerlendirmen" çıkar, puan saha sayfasındaki ortalamaya yansır.
2. Sahip Sahalar'dan sahayı açıp "Yorumlar"a girer ve yoruma cevap yazar.
3. Başka bir oyuncu hesabıyla (tercihen ikinci telefonda) saha sayfasından "Bütün yorumları gör"e bas: cevap işletme adı ve "İşletme" etiketiyle görünür.
4. Çalışan yorumları okur, "Cevap yaz"ı görmez (önce 31'in 1. ve 2. adımı).

Denenmeyenler:
- Yorum okuma, değerlendirme ve cevap, canlı backend'de hesapla. Yalnız oturumsuz istek denendi: olmayan sahanın yorumları 404, değerlendirme ve cevap 401 döndü.
- Kodda görülen küçük eksik: listenin devamı yüklenirken, o sırada kaldırılmış bir yoruma cevap yazılırsa uyarı çıkar ama kart sonraki yenilemeye kadar kalabilir. 20'den çok yorum istediği için telefonda denenmesi zor; "Uygulandı" için şart değildir.

### 28 — İlan listesi ve ilan açma ekranları ([28-ad-list-screens.md](../../docs/prompts/28-ad-list-screens.md))
Oyuncunun ödenmiş ve maçına 30 dakikadan çok kalmış bir rezervasyonu gerekir. İki oyuncu hesabı kullanılır.
1. Birinci oyuncu rezervasyonun ayrıntısında "İlan açıp oyuncu ara"ya basar, iki satır doldurup "İlanı yayınla"ya basar: ilanın sayfası açılır. Geri basınca ayrıntıda "İlanım" satırı "Açık · … yer" yazar.
2. Birinci oyuncunun İlanlar > İlanlarım sekmesinde ilan "Açık" görünür, kendi "Tüm ilanlar"ında görünmez.
3. İkinci oyuncu "Tüm ilanlar"da ilanı görür; uyan mevki ve seviye filtresinde kalır, uymayanda kalkar.
4. Birinci oyuncu rezervasyonu iptal eder: pencerede açık ilanın kapanacağı yazar. Sonra ilan İlanlarım'da "Kapandı" olur, ikinci oyuncunun listesinden kalkar.

Denenmeyenler:
- İlan arama, ilanlarım, isteklerim ve ilan açma, canlı backend'de hesapla. Yalnız oturumsuz istek denendi.
- İsteklerim'in dolu hâli: istek 29'daki ekrandan gönderilir, 29'un adımlarında görülür.

### 29 — İlan ayrıntısı ([29-ad-detail-screen.md](../../docs/prompts/29-ad-detail-screen.md))
Birinci oyuncunun açık bir ilanı gerekir (28'in 1. adımı; 4. adımdaki iptalden önce veya yeni bir ilanla). Üç oyuncu hesabı kullanılır.
1. İkinci oyuncu ilanı açar, bir satır seçip "İstek gönder"e basar: "İsteğin" bölümü "Cevap bekliyor" der. İlan, İlanlar > İsteklerim'de de görünür.
2. Birinci oyuncu ilanında "İstekler (1)"i görür, "Kabul et"e basar: oyuncu "Katılanlar"a geçer, yeri dolar.
3. Birinci oyuncu "Katılanlar"daki numaraya, ikinci oyuncu "İlan sahibi"ndeki telefon simgesine basar: ikisinde de arama uygulaması diğerinin numarasıyla açılır.
4. İkinci oyuncu "Katılımdan vazgeç"i onaylar: numara iki tarafta da kalkar, yer boşalır. Birinci oyuncunun ekranı, çıkıp yeniden girince güncellenir.
5. Üçüncü oyuncu "Tüm ilanlar"ı açık bırakır. Birinci oyuncu "İlanı kapat"ı onaylar. Üçüncü oyuncu listede duran karta basar: "Bu ilan artık yok" görünür.

Denenmeyenler:
- İlan ayrıntısı, istek gönderme, geri çekme, vazgeçme, kabul, ret, çıkarma ve kapatma, canlı backend'de hesapla. Yalnız oturumsuz istek denendi.

### 31 — Davet ve çalışan ekranları ([31-employee-screens.md](../../docs/prompts/31-employee-screens.md))
Onaylı bir işletme, hesabı olmayan iki e-posta ve bir oyuncu gerekir.
1. Sahip Hesabım > Çalışanlar'dan "Çalışan davet et"i açar, aranan sayıya 1 yazıp hesabı olmayan iki kişiyi davet eder: davet kartı çıkar, ikisi de "Bekliyor"dur.
2. Birinci kişi Giriş'teki "Davet kodum var"dan e-postasına gelen kodla katılır: Takvim açılır.
3. İkinci kişi kendi koduyla dener: "Kontenjan doldu" görür. Sahibin ekranında davet "Doldu", ikinci kişi "Geçersiz" olur.
4. Sahip, açık ilanı olan bir oyuncuyu davet eder. Oyuncu Hesabım > "Çalışan davetini kabul et"te kodu yazar: "Daveti henüz kabul edemezsin." ve ilanı görür.
5. Oyuncu ilanı kapatır, listede çıkan diğer kayıtları da bitirir (gelecek rezervasyonunu iptal eder) ve daveti kabul eder: Giriş açılır, yeniden girince Takvim gelir.
6. Çalışanın telefonunda uygulama açıkken sahip onu çıkarır: çalışanın sıradaki işlemi Giriş'i açar. 14, 15, 16, 23 ve 25'in çalışan adımları bundan önce yapılır.

Denenmeyenler:
- Davet, yeni kod, iptal, kabul ve çıkarma, canlı backend'de hesapla. Yalnız oturumsuz istek denendi: sahibin beş adresi ve oyuncunun kabulü 401, boş gövdeyle kod doğrulama ve kabul 400 döndü.

### 34 — Kullanıcılar ekranı ([34-user-management-screen.md](../../docs/prompts/34-user-management-screen.md))
Yönetici, açık ilanı olan bir oyuncu ve yayında sahası olan onaylı bir sahip gerekir. Oyuncu ile yönetici aynı anda açık olmalıdır (iki telefon veya telefon ile emülatör).
1. Yönetici Kullanıcılar'da oyuncuyu e-postasıyla arar ve askıya alır: kartta "Askıda" yazar. Oyuncunun telefonundaki sıradaki işlem Giriş'i açar, oyuncu giriş yapamaz, ilanı İlanlar'dan kalkar.
2. Yönetici hesabı yeniden açar: oyuncu giriş yapar, ilanı kapalı kalır.
3. Yönetici onaylı sahibi askıya alır: sahası Saha arama'da görünmez, İşletmeler'de "Sahibi askıda" yazar. 23'ün 4. adımı da bu sırada yapılır.
4. Yönetici sahibi yeniden açar: saha aramaya geri gelir.

Denenmeyenler:
- Liste, arama, askıya alma ve yeniden açma, canlı backend'de hesapla. Yalnız oturumsuz istek denendi, üç adres de 401 döndü.

### 35 — Şikâyet ekranları ([35-complaint-screens.md](../../docs/prompts/35-complaint-screens.md))
Yönetici, iki oyuncu, altında cevap olan bir yorum ve iki açık ilan gerekir. Yorumu ve ilanları şikâyet eden oyuncu yazmış olmamalıdır; kişi kendi içeriğini şikâyet edemez. 35'li sürüm kurulu olmalıdır.
1. İki oyuncu Yorumlar'da aynı yorumu, biri ayrıca altındaki cevabı şikâyet eder: bayrak dolar ve bir daha dokunulmaz.
2. Yönetici uygulamayı açar: menüde "Şikâyetler"de 3 yazar. Yorumu kaldırır: üç kart birden kalkar, menüdeki sayı silinir. Yorum saha sayfasında görünmez, puanı ortalamadan çıkar.
3. Oyuncu bir ilanı şikâyet eder, yönetici ilanı kaldırır: ilan İlanlar'dan kalkar, sahibi ilanın yönetici tarafından kaldırıldığını görür.
4. Oyuncu ikinci ilanı şikâyet eder, yönetici şikâyeti reddeder: ilan yerinde kalır, şikâyet Sonuçlanan'da "Reddedildi" yazar.

2. adımdaki sayının 3 olması için önceden bekleyen şikâyet kalmamalıdır.

Denenmeyenler:
- Şikâyet etme, liste, ayrıntı, ret ve kaldırma, canlı backend'de hesapla. Yalnız oturumsuz istek denendi, sekiz adres de 401 döndü.

### 37 — Raporlar ekranı ([37-report-screen.md](../../docs/prompts/37-report-screen.md))
İki sahası ve geçmiş rezervasyonları olan sahip gerekir. Yalnız başlamış saatler sayılır; işletme bu ay kurulduysa "Geçen ay" boş görünür, 1. adım o zaman "Bu ay" ile de denenir. 37'li sürüm kurulu olmalıdır.
1. Sahip Raporlar'ı açar, "Geçen ay"ı, sonra bir sahasını seçer: iki alan seçileni yazar, doluluk, gelir ve tablo o sahaya göre değişir.
2. Takvim'de aynı sahanın geçmiş bir gününde dolu saatleri sayar. Raporlar'da "Aralık seç" ile yalnız o günü seçer: karttaki dolu saat sayısı aynıdır.

Denenmeyenler:
- Raporun hiçbir seçeneği canlı backend'de hesapla denenmedi. Yalnız oturumsuz istek denendi, 401 döndü.

### 38 — Bildirimler ekranı ve telefon bildirimi ([38-notification-screen.md](../../docs/prompts/38-notification-screen.md))
Yayında sahası olan sahip ve iki oyuncu gerekir. `google-services.json` yerinde ve imzalı APK'nın içindedir. Yayındaki backend'de `FIREBASE_CREDENTIALS_BASE64` değerinin dolu ve aynı Firebase projesinden olduğuna bakılır; değer hiçbir yere yazılmaz.

1. Oyuncu Bildirimler'i açar, okunmamış bir bildirime dokunur. İlgili ekran açılır, geri dönünce kart okunmuş görünür ve rozet bir azalır. "Tümünü okundu say" rozeti siler.
2. Oyuncu ilk girişte izin penceresini görür ve izin verir. Uygulama kapalıyken işletme, oyuncunun rezervasyonunu iptal eder: zil simgeli bildirim gelir. Dokununca Rezervasyon ayrıntısı açılır, geri tuşu Sahalar'a döner, bildirim listede okunmuş görünür.
3. Aynısı uygulama açıkken yapılır: telefon bildirimi ve şerit çıkmaz, yalnız rozet artar.
4. Oyuncu çıkış yapar, işletme bir rezervasyonunu daha iptal eder: telefona bildirim gelmez. Aynı telefonda ikinci oyuncu girince yalnız onun bildirimleri gelir.
5. Uygulama silinip yeniden kurulur ve izin verilmez: bildirimler listede görünür, uygulama yeniden açılınca izin bir daha sorulmaz.

Denenmeyenler:
- Beş bildirim adresinin hiçbiri canlı backend'de hesapla denenmedi. Yalnız oturumsuz istek denendi, hepsi 401 döndü.
- Uygulama `google-services.json` ile derlendi, ama Firebase'den gerçek bildirim alınmadı.

### Durumu etkilemeyen iki bakış (05)
Prompt 05 "Uygulandı"; bunlar testlerde geçti ama gerçek telefonda görülmedi.
- Telefonu yan çevir: ekran dikey kalır.
- Telefonun yazı boyutunu en büyüğe al: yazılar en çok 1,3 kat büyür, ekranlar taşmaz.

### 39 — İmzalı APK ve uçtan uca deneme ([39-release.md](../../docs/prompts/39-release.md))
Bütün ekranların testi, uygulama simgesi ve README hazır. İmzalı APK 2026-12-31'de `google-services.json` ile derlendi; imzası, sürümü, simgesi ve Firebase ayarı kontrol edildi. Kalan adımlar yukarıdaki prompt'lar bitince sırayla yapılır:

1. Yukarıdaki denemelerde kod değiştiyse imzalı APK yeniden derlenir.
2. Kod `main`'e gönderilir. GitHub'da `v1.0.0` sürümü açılıp `app-release.apk` dosyası `sahabul-1.0.0.apk` adıyla eklenir. README'deki bağlantı oturumsuz bir tarayıcıda dosyayı indirmelidir.
3. T1–T11 senaryoları, GitHub'dan indirilen APK ile yapılır.
4. Görünüme bakılır: 320 genişlikte ve en büyük yazıda dört rolün ana ekranları, tablet emülatöründe dikey ve yatay, karanlık tema.
5. Simgeye bakılır: Android 7.0 emülatöründe ve temalı simgesi açık bir Android 13 veya üstünde.

Denenmeyenler:
- İmzalı APK telefona kurulmadı; Firebase'den gerçek bildirim alınmadı.
- Simge ve tablet görünümü telefonda veya emülatörde görülmedi, yalnız testte.
- README'deki indirme bağlantısı sürüm açılana kadar çalışmaz.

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

### Veritabanında Türkçe arama ve sıralama
[Ad araması](../../docs/02-functional-requirements.md) (FR-22) Türkçe küçük harf kuralı ve Türk alfabesi sırası istiyor. `tr-x-icu` harf sırası seçildi ve yerel PostgreSQL'de çalıştı. Neon'un dokümanı bunu desteklediğini yazıyor; 03'ün kodu uygulanınca Neon'da denenecek.

### Bildirim, Docker ve uçtan uca deneme
Ekranların telefondaki denemesi "Telefonda yapılacaklar"dadır. Onun dışında şunlar denenmedi:
- Firebase'in gerçek telefona bildirim göndermesi (38)
- Backend testlerinin Testcontainers (Docker) ile koşması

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

**Yayın hattı:** Son commit'lerin GitHub'daki Actions sonucu yeşil mi, bakılacak; agent bunu bilgisayardan göremiyor. [03](../../docs/prompts/03-deployment.md)'ün "Uygulandı" olması için 9. bölümündeki pipeline maddeleri de denenir: `backend/` dışındaki değişiklik pipeline'ı başlatmaz, bir test düşünce yayındaki sürüm değişmez.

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
- [[2026-12-27-teslim-ve-uctan-uca-deneme]] — APK'nın dağıtımı ve telefondaki deneme; bu listeden kapanan, deponun herkese açık olması
- [[2026-12-28-kod-asamasi-duzeni]] — telefon denemelerinin sona kalması
- [[2026-12-30-isletme-ve-oyuncu-ekranlari-oturumu]] — denenmeyen ekranların yazıldığı oturum
- [[2026-12-30-rezervasyon-yorum-ve-ilan-kod-ayrintilari]] — bulunamayan rezervasyon sorusunun çıktığı ekranlar
- [[2026-12-30-ilan-sahibi-numaraya-dokunarak-arar]] — telefonda denenecek arama
- [[2026-12-31-calisan-ve-kullanici-ekranlari-kod-ayrintilari]] — telefonda denenecek çalışan ve kullanıcı ekranları
- [[2026-12-31-sikayet-rapor-ve-bildirim-kod-ayrintilari]] — telefonda denenecek 35, 37 ve 38
- [[2026-12-29-mobil-temel-ve-hesap-oturumu]] — denenmeyen diğer ekranların yazıldığı oturum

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
