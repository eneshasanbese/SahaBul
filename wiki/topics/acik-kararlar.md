---
tur: konu
durum: aktif
guncelleme: 2027-01-02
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
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01-4.jsonl
---

# Açık kararlar

> Henüz verilmemiş kararlar ve doğrulanmamış bilgiler.

## Kullanıcının yapacakları
Son teslim 3 Ocak 2027 Pazar 23.59. Yapılan madde bu listeden silinir.

1. **Yetkisiz rolün reddedildiğine bakmak** ve Supabase seçeneğini kapatmak: "Supabase seçeneği".
2. **SahaBul-Web'i bitirmek:** aşağıdaki "SahaBul-Web'de kalanlar".
3. **Sunum günü:** ileri bir saate yeni rezervasyon ve ilan açmak; örnekler 2 Ocak 02.00'de geçmişte kaldı.

## Mobil uygulama
Mobil prompt'ların hepsi 2027-01-01'de telefonda ve emülatörde denendi, RUNBOOK'ta "Uygulandı" oldu. İmzalı APK GitHub'da `v1.0.0` sürümündedir; kod değişirse yeniden derlenir ve yeni sürüm olarak eklenir.

- **Yorumlar'daki küçük eksik (25):** Listenin devamı yüklenirken, o sırada kaldırılmış bir yoruma cevap yazılırsa uyarı çıkar ama kart sonraki yenilemeye kadar kalabilir. 20'den çok yorum istediği için telefonda denenmesi zor.
- **Emülatörler:** Kullanıcının bilgisayarında `SahaBul_2` (Android 14, ikinci telefon) ve `SahaBul_Android7` vardır. İkincisi teslimden sonra, kullanıcı isteyince silinir.

## SahaBul-Web'de kalanlar
İşlerin sırası ve durumu [WEB-PLAN.md](https://github.com/eneshasanbese/SahaBul-Web/blob/main/WEB-PLAN.md) dosyasındadır. Biten madde bu listeden silinir.

1. **Web sayfalarını canlıda ve gerçek telefonda denemek:** Yerelde gerçek backend'le denendi. 3.1–3.7'nin yayına çıktığı görüldü; 3.8–3.10 da yayında. Davet sayfası canlıda açıldı; Raporlar, Çalışanlar ve Bildirimler girişsiz kişiyi Giriş sayfasına gönderdi. Bu üç sayfanın içine canlıda henüz bakılmadı, sahip hesabıyla giriş gerekiyor.
2. **Ajanın zayıf testleri:** Ajan, sınadığı kural bozulunca da geçen test yazabiliyor. Bu yüzden her pull request merge edilmeden önce kontrol edilir.

WEB-PLAN.md'de bekleyen satır yok.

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
Çalışan daveti, askıya alma, şikâyet ve raporlar 2027-01-01'de telefondan denendi ve çalıştı. Testleri geçen iki ayrıntıya canlıda bakılmadı:
- Yönetici ilanı kaldırınca bekleyen isteğin sahibine "İlan kapandı" bildirimi gider ([33](../../docs/prompts/33-complaint-api.md)).
- İptal edilip iadesi yapılan maçın tutarı gelirde yoktur ([36](../../docs/prompts/36-report-api.md)).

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
- [[2026-12-30-isletme-ve-oyuncu-ekranlari-oturumu]] — sonradan denenen ekranların yazıldığı oturum
- [[2026-12-30-rezervasyon-yorum-ve-ilan-kod-ayrintilari]] — bulunamayan rezervasyon sorusunun çıktığı ekranlar
- [[2026-12-30-ilan-sahibi-numaraya-dokunarak-arar]] — telefonda denenen arama
- [[2026-12-31-calisan-ve-kullanici-ekranlari-kod-ayrintilari]] — telefonda denenen çalışan ve kullanıcı ekranları
- [[2026-12-31-sikayet-rapor-ve-bildirim-kod-ayrintilari]] — telefonda denenen 35, 37 ve 38
- [[2026-12-29-mobil-temel-ve-hesap-oturumu]] — sonradan denenen diğer ekranların yazıldığı oturum
- [[sahabul-web]] — SahaBul-Web'de kalan işlerin konusu
- [[2026-12-30-web-arayuzu-react-ile]] — canlıda denenecek web arayüzü
- [[2027-01-01-web-ekranlari-ayrintilari]] — canlıda denenecek son ekranlar
- [[2026-12-30-test-turleri-ve-pipeline-sirasi]] — bu listeden kapanan yayın hattı denemeleri
- [[2027-01-01-ai-agent-eksik-testleri-yazar]] — bu listeden kapanan ajan maddeleri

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
- Aynı oturum, 2027-01-01 11:17 – 17:40 — ajanın ve yayını durdurma denemesinin kapanması, web ekranlarının bitmesi
- Aynı oturum, 2027-01-01 17:47 – 19:46 — yeni sayfaların canlıda girişsiz denenmesi, ajanın zayıf testi
