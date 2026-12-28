---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [isletme, arayuz]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Çalışma saatleri listesi seçilen tarihi gösterir

> Saha düzenle'deki liste bugünün değil, seçilen başlangıç tarihinde geçerli olan saatleri gösterir.

## Karar
Ayrıntı [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 19'dadır.

## Bağlam
Dokümana göre liste hep bugünkü saatleri gösteriyor, kaydederken yedi günü birden yazıyordu. Cumayı 1 Ocak'tan değiştirip sonra aynı tarihe cumartesiyi ekleyen sahibin ikinci kaydı, cumayı bugünkü saatine döndürürdü. Agent bunu 15'i yazarken fark edip sordu.

## Gerekçe
Aynı tarihe parça parça yapılan değişiklikler birbirini silmez.

## Vazgeçilen seçenekler
- **Listenin hep bugünü göstermesi.**

## Sonuçlar
- İleri tarihli değişiklik, o tarih seçilip eski saatler elle girilerek geri alınır.
- Bu yüzden agent şunları değiştirdi, kullanıcı onayladı:
  - Tarih alanı listenin üstüne geçti.
  - Tarih değişince değiştirilmiş günler kalır, diğerleri o tarihin saatlerine geçer.
  - Kaydedince tarih seçili kalır.
  - Yalnız tarih seçmek değişiklik sayılmaz, çıkarken onay sorulmaz.
  - Hiçbir gün değişmeden kaydedilirse istek gönderilmez.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-20-calisma-saati-gecmisi]] — ileri tarihli değişikliğin kuralı
- [[2026-12-25-isletme-ekranlari-kurallari]] — ekranın önceki kuralları
- [[2026-12-26-saha-saatleri-ve-takvim-ekrani-ayrintilari]] — aynı sekmenin diğer ayrıntıları

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 20:23 — sorun ve seçenek
- Aynı oturum, 2026-12-26 20:30 — "Liste, seçilen tarihte geçerli saatleri göstersin"
- Aynı oturum, 2026-12-26 20:33 ve 20:48 — değişen ayrıntılar ve onayı
