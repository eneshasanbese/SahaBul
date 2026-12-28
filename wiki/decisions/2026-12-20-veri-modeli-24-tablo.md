---
tur: karar
durum: aktif
guncelleme: 2026-12-26
tags: [veritabani, pdd]
kaynak:
  - wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl
tarih: 2026-12-20
karar_veren: kullanici
yetkili_kaynak: docs/04-database-design.md
---

# Veri modeli 24 tablodur

> Bilgi tekrarlanıyorsa veya başka kayıtlar ona bağlanıyorsa ayrı tablo olur, yoksa var olan tabloda alan olur; bu kuralla 24 tablo çıktı.

## Karar
Tabloların tamamı: [veritabanı tasarımı](../../docs/04-database-design.md).

- İl ve ilçe ayrı tablolardır.
- Duş ve otopark, dört fiyat, işletme başvurusu ve telefonun bildirim anahtarı ayrı tablo değildir; ilgili tabloda alandır.
- Ödeme için ayrılan saat ve telefon rezervasyonu, rezervasyon tablosunda durum ve kaynak olarak durur.

## Bağlam
Kullanıcı, farklı sohbetlerde 22, 26 ve 27 tablo önerildiğini söyleyip nedenini sordu. Gereksinimler neyin saklanacağını söylüyordu, kaç tabloya bölüneceğini söylemiyordu. Agent diğer sohbetleri göremedi; farkın aynı bilgiyi tablo veya alan yapmaktan geldiğini tahmin etti.

Yapıyı agent önerdi. Kullanıcı bunu agent'a bırakmak istemedi; bütün modelleri tek tek görüp düzelttikten sonra onayladı.

## Gerekçe
- Sayı bir dosyada sabitlenince sonraki sohbetler onu esas alır.
- İl ve ilçe listeden seçilince yanlış yazım veya yanlış ilin ilçesi girilemez.
- "Aynı saatte tek etkin rezervasyon" indeksi, ayırma ile rezervasyonun aynı tabloda durmasını gerektirir.
- Her tablonun bir gereksinimi vardır; dersin istediği 15 sayısı için tablo eklenmedi.

## Vazgeçilen seçenekler
- **Özellikler için iki tablo:** Liste kısa ve sabittir.
- **Fiyat tablosu:** Her sahada hep dört fiyat vardır.
- **Başvuru tablosu:** Bir sahibin tek işletmesi vardır, başvuru geçmişi istenmiyor.
- **Bildirim anahtarı tablosu:** Anahtar girişte kaydedilir, çıkışta silinir; ömrü oturumla aynıdır.

## Sonuçlar
- Yeni bir saha özelliği eklemek migration gerektirir.
- Tablolar 2026-12-26'da, 01 numaralı prompt yazılırken geçici bir klasörde gerçek PostgreSQL 18'de kuruldu; tasarımda hata çıkmadı.

## Bağlantılar
- [[2026-12-18-postgresql-ve-flyway]] — tabloların oluşturulma yöntemi
- [[2026-12-20-calisma-saati-gecmisi]] — çalışma saati tablosunun kuralı
- [[2026-12-20-telefon-ve-vergi-numarasi-benzersiz]] — benzersizlik kuralları
- [[dokuman-tutarlilik-kontrolu]] — dokümanlar yazılırken çıkan ders
- [[acik-kararlar]] — bu listeden kapanan, tabloların denenmesi

## Kaynaklar
- Oturum `c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a`, 2026-12-19 16:44 — tablo sayısı sorusu ve ayrım kuralı
- Aynı oturum, 2026-12-19 16:53 — modellerin tek tek istenmesi
- Aynı oturum, 2026-12-20 03:50 — 24 tablonun onayı
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 13:04 — tabloların gerçek PostgreSQL'de kurulması
