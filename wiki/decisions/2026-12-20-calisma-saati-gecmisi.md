---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [saha, rapor, veritabani]
kaynak:
  - wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl
tarih: 2026-12-20
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Çalışma saatinin geçmişi saklanır

> Saat değişikliği eski kaydı silmez; geçmiş raporlar o günkü saatlerle hesaplanır, değişiklik ileri tarihli yapılabilir ve bir gün tamamen kapalı olabilir.

## Karar
Güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-16, FR-21, FR-25 ve FR-59; tablo yapısı [veritabanı tasarımı](../../docs/04-database-design.md), 5.3.

## Bağlam
Doluluk oranı açık saate bölünür. Agent, saat değişince geçmiş ayların oranının ne olacağının yazmadığını fark edip sordu. İleri tarihli değişikliği ve kapalı günü kullanıcı ekledi.

## Gerekçe
- Sahip raporu fiyat ayarlamak için kullanır; geçmiş oranlar sonradan değişirse rapora güvenemez.
- İleri tarihli değişiklik ve kapalı gün için kullanıcı gerekçe belirtmedi.

## Vazgeçilen seçenekler
- **Hep bugünkü saatlerle hesaplamak:** Tablo basit kalırdı, ama günde 14 saatten 8 saate inen sahanın eski %50 oranı %88'e çıkardı; artık kapalı saatlerdeki maçlar oranı %100'ün üstüne taşıyabilirdi.

## Sonuçlar
- Bir günün kapanışı ertesi günün açılışını geçemez; yoksa aynı saat iki güne ait olur ve fiyatı belirsiz kalır.
- Açılış ve kapanış aynıysa saha 24 saat açıktır.
- Değişiklik, ödeme için ayrılmış ve süresi dolmamış saatle de çakışamaz.
- İlk iki madde ile ayrılmış saat kuralını agent önerdi, kullanıcı onayladı.

## Bağlantılar
- [[2026-12-18-dort-fiyat-ve-gece-saatleri]] — gece yarısını geçen saatlerin fiyatı
- [[2026-12-18-dolu-saat-kapatilamaz]] — değişikliğin rezervasyonla çakışması
- [[2026-12-20-veri-modeli-24-tablo]] — tablonun yer aldığı model
- [[2026-12-25-isletme-ekranlari-kurallari]] — ileri tarihli saat kutusu ve raporda sayılan saatler
- [[2026-12-26-calisma-saati-gecis-gunu]] — yeni saatlerin başladığı gün
- [[2026-12-26-calisma-saatleri-secilen-tarihe-gore]] — ileri tarihli değişikliğin ekranda girilmesi
- [[2026-12-27-rapor-ayrintilari]] — rezervasyonu olan saatin açık sayılması

## Kaynaklar
- Oturum `c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a`, 2026-12-19 16:43 — iki seçenek ve öneri
- Aynı oturum, 2026-12-20 03:36 — kullanıcının seçimi, ileri tarih ve kapalı gün
- Aynı oturum, 2026-12-20 03:50 — agent eklerinin onayı
- Aynı oturum, 2026-12-23 20:34 — ayrılmış saatin çakışma sayılması
