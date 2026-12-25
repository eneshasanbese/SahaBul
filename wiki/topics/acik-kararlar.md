---
tur: konu
durum: aktif
guncelleme: 2026-12-26
tags: [acik-kararlar, yayinlama, arayuz]
kaynak:
  - wiki/raw/sessions/aa537604-0ae1-49b8-bd32-6fe28aeae237.jsonl
  - wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl
  - wiki/raw/sessions/2fe311e0-54ae-48cc-8552-e1eefb569728.jsonl
  - wiki/raw/sessions/1fe9ef95-7618-4b21-bf71-33dcb2a0e007.jsonl
  - wiki/raw/sessions/304b6e46-e05c-483e-a907-a3c35284278e.jsonl
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.jsonl
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-25.jsonl
  - wiki/raw/sessions/5a30863a-a04a-45b0-855e-549a8d9e5375.2026-12-26.jsonl
---

# Açık kararlar

> Henüz verilmemiş kararlar ve doğrulanmamış bilgiler.

## Arayüzde sorulacaklar
Agent'ın fark ettiği, kullanıcıya henüz sorulmamış konular. Beş parçanın yazımında cevaplanmadı; ilgili prompt yazılmadan sorulacak:
- Sunucu hatası, oturum düşmesi ve zaman aşımında ekranda ne yazar?
- Bildirimlerin başlık ve açıklama metinleri türe göre ne olur?

## 2. parçada ölçüsü yazmayan ayrıntılar
2. parça yalnız [arayüz dokümanından](../../docs/05-ui-ux-guidelines.md) yeniden çizilince agent dokümanda bulamadığı şu ayrıntıları listeledi ve çizimdeki değerlerin yazılmasını önerdi; kullanıcı henüz cevap vermedi:
- Çizimde kullanılan telefon genişliği
- Seçim penceresi Filtrele'nin üstünde mi açılır, yerine mi geçer
- Seçim alanında değer ile ok arasındaki boşluk
- Alt menüde simge ile yazının arası ve rozetin tam yeri
- Şikâyet bayrağının 40'lık dokunma alanı satırı yükseltir mi
- İşletme cevabında ad ile "İşletme" etiketinin arası
- Penceredeki bağlantı hatası yazısı ile son alanın arası
- Puan özetinde uzun başlık alt satıra mı geçer, "…" ile mi biter
- Adres iki satır olunca adres kartındaki simgenin hizası
- "Eşleşen il yok." satırının yüksekliği

## Doğrulanmamış bilgiler

### Render'ın bölgesi
Mimari, Render ve Neon'un Frankfurt'ta kurulmasını söylüyor. Neon'da bu bölgenin olduğu doğrulandı; Render'ın ücretsiz planında seçilebildiği hesap açılırken kontrol edilecek.

### Render'ın kart şartı
Ücretsiz planın kart isteyip istemediği konusunda kaynaklar çelişiyor. Hesap açılırken görülecek.

### Tabloların PostgreSQL'de çalışması
[Veritabanı tasarımı](../../docs/04-database-design.md) gerçek PostgreSQL'de denenmedi. İlk Flyway dosyası yazılınca denenecek; küçük düzeltmeler çıkabilir.

### Veritabanında Türkçe arama ve sıralama
[Ad araması](../../docs/02-functional-requirements.md) (FR-22) Türkçe küçük harf kuralı ve Türk alfabesi sırası istiyor. Bunun Neon'daki PostgreSQL'de nasıl yapılacağı, ICU desteği olup olmadığı doğrulanmadı. Backend prompt'u yazılırken karar verilecek.

## Bağlantılar
- [[2026-12-19-render-ve-neon-ucretsiz-plan]] — bölge ve kart şartının bağlı olduğu karar
- [[2026-12-20-veri-modeli-24-tablo]] — denenmemiş tabloların kararı
- [[arayuz]] — arayüz parçalarının konusu
- [[2026-12-24-saha-gezme-ekranlari-kurallari]] — bu listeden kapanan iki soru: girişsiz kişinin alt menüsü, görünmeyen favori
- [[2026-12-24-arama-siralama-ve-puan-yuvarlama]] — Türkçe arama ve sıralamanın bağlı olduğu karar
- [[2026-12-24-baglanti-hatasi-ve-secim-pencereleri]] — sunucu hatası sorusunun bağlı olduğu karar
- [[2026-12-25-odemeden-cikinca-saat-bosalir]] — bu listeden kapanan ödeme soruları
- [[2026-12-25-isletme-ekranlari-kurallari]] — bu listeden kapanan başvuru, takvim ve giriş soruları
- [[2026-12-26-yonetici-ekranlari-kurallari]] — bu listeden kapanan, oyuncu ve yöneticinin ilk ekranı sorusu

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
