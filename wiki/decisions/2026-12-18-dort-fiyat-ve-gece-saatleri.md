---
tur: karar
durum: aktif
guncelleme: 2026-12-18
tags: [fiyat, rezervasyon]
kaynak:
  - wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Saha başına dört fiyat; gece saatleri gerçek tarihinde görünür

> Fiyat hafta içi/sonu ve gündüz/akşam olarak ayrılır; gece yarısından sonraki saat kendi tarihinde durur ama önceki akşamın fiyatıyla satılır.

## Karar
- Saha başına 4 fiyat girilir, akşamın başlangıcını sahip seçer.
- Saha gece yarısından sonra da açık olabilir. Cumartesi 00:00-01:00 cumartesi takviminde görünür, cuma akşamı fiyatıyla satılır.

Kuralların güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-16 – FR-19.

## Bağlam
Agent, 01:00 maçını cuma takviminde cuma gecesinin devamı olarak göstermeyi önerdi. Kullanıcı cumartesi takviminde ama cuma akşamı fiyatıyla görünmesini istedi.

## Gerekçe
- Takvim hep gerçek tarihi gösterir, oyuncu günü karıştırmaz.
- Dört fiyat, sahibin raporda boş gördüğü saatleri ucuzlatmasına izin verir ve formu küçük kalır.

## Vazgeçilen seçenekler
- **Tek fiyat:** Boş gündüz saatleri ucuzlatılamazdı.
- **Serbest fiyat kuralları:** Çakışan veya fiyatsız kalan aralıkların kontrolü gerekirdi.
- **Gece saatini önceki günün takviminde göstermek:** Agent'ın önerisiydi, kullanıcı değiştirdi.
- **En geç 00:00'da kapanış:** Gece açık işletmeler o saatleri satamazdı.

## Sonuçlar
- Takvim günü ile fiyatın bağlı olduğu çalışma günü farklı olabilir; fiyat hesabı çalışma gününe bakar.
- Pazarı pazartesiye bağlayan gece hafta sonu akşam fiyatıyla satılır.
- Rezervasyon yapıldığı andaki fiyatı saklar.

## Bağlantılar
- [[2026-12-18-bir-saatlik-tek-dilim]] — fiyatın uygulandığı dilim
- [[2026-12-20-calisma-saati-gecmisi]] — çalışma saatlerinin saklanması
- [[2026-12-26-calisma-saati-gecis-gunu]] — saatler değişirken eski gece saatleri

## Kaynaklar
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 15:15 — dört fiyat seçimi
- Aynı oturum, 15:48 — gece saatleri için kullanıcının önerisi
