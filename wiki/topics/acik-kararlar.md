---
tur: konu
durum: aktif
guncelleme: 2026-12-29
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
