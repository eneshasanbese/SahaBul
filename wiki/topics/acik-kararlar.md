---
tur: konu
durum: aktif
guncelleme: 2026-12-24
tags: [acik-kararlar, yayinlama, arayuz]
kaynak:
  - wiki/raw/sessions/aa537604-0ae1-49b8-bd32-6fe28aeae237.jsonl
  - wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl
  - wiki/raw/sessions/2fe311e0-54ae-48cc-8552-e1eefb569728.jsonl
  - wiki/raw/sessions/1fe9ef95-7618-4b21-bf71-33dcb2a0e007.jsonl
---

# Açık kararlar

> Henüz verilmemiş kararlar ve doğrulanmamış bilgiler.

## Arayüz parçalarında sorulacaklar
Agent'ın fark ettiği, kullanıcıya henüz sorulmamış konular. İlgili parça çizilirken sorulacak:
- Her rol girişten sonra hangi ekranı görür; onay bekleyen sahip ne görür?
- Ödemede tutulan saat, oyuncu geri dönerse hemen bırakılır mı?
- Oyuncunun ödemesi bekleyen başka saati varken yeni saat seçerse ne olur (FR-28)?
- Bekleyen işletme başvurusu düzenlenebilir mi?
- Takvimde geçmiş günler gösterilir mi?
- Sunucu hatası, oturum düşmesi ve zaman aşımında ekranda ne yazar?
- Bildirimlerin başlık ve açıklama metinleri türe göre ne olur?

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

## Kaynaklar
- Oturum `aa537604-0ae1-49b8-bd32-6fe28aeae237`, 2026-12-18 23:06 — Render'ın kart şartı
- Aynı oturum, 2026-12-19 10:47 ve 11:37 — Frankfurt bölgesi
- Oturum `c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a`, 2026-12-20 03:53 ve 2026-12-23 20:34 — şemanın denenmemiş olması
- Oturum `2fe311e0-54ae-48cc-8552-e1eefb569728`, 2026-12-24 17:43 — arayüzde açık konuların listelenmesi
- Oturum `1fe9ef95-7618-4b21-bf71-33dcb2a0e007`, 2026-12-24 18:49 — girişsiz alt menü ve görünmeyen favori sorularının kapanması
- Aynı oturum, 2026-12-24 19:00 — ödemesi bekleyen saat sorusu
- Aynı oturum, 2026-12-24 19:48 ve 19:49 — sunucu hatası, bildirim metinleri ve veritabanında Türkçe sıralama soruları
