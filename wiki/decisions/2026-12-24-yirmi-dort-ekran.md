---
tur: karar
durum: aktif
guncelleme: 2026-12-26
tags: [arayuz, pdd]
kaynak:
  - wiki/raw/sessions/2fe311e0-54ae-48cc-8552-e1eefb569728.jsonl
tarih: 2026-12-24
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Uygulamada 24 ekran var

> İlk önerilen 35 ekran, gereksinim silinmeden birbirine yakın ekranlar birleştirilerek 24'e indi.

## Karar
Ekran listesi ve rollerin kullandığı ekranlar [arayüz dokümanının](../../docs/05-ui-ux-guidelines.md) 1. bölümündedir. Sekme, adım ve pencere ayrı ekran sayılmaz. Birden çok rolün kullandığı ekran bir kez yapılır, içeriği role göre değişir.

## Bağlam
Agent önce 35 ekran önerdi. Kullanıcı bunu çok buldu, 20-25 ekran istedi ve gereksinim kaldırmayı sordu. Agent, sayının işten değil ekranları bölme biçiminden geldiğini gösterdi: saha düzenleme dört ekrandan sekmeli tek ekrana, kayıt ile e-posta doğrulama iki adımlı tek ekrana indi; ayrıntı ve davet formları pencere oldu.

## Gerekçe
- Hiçbir özellik kaybolmadı; ders şartı olan 15 ekran rahatça karşılanıyor.
- Kullanıcı daha az sayfa değiştirir, ilgili işler bir arada durur.

## Vazgeçilen seçenekler
- **35 ekran:** Gereğinden fazla bölünmüştü.
- **Gereksinim silmek** (oyuncu ilanları, çalışan rolü, şikâyetler, raporlar): Ekran sayısını az düşürür, beş dokümanı birden değiştirirdi.

## Sonuçlar
- "İlanlarım" ve "İsteklerim" sekmeleri için FR-73 eklendi.
- Saha arama yalnız girişsiz kişinin ve oyuncunun menüsünde; yetki tablosu değişmedi.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-24-arayuz-parca-parca-cizimle]] — ekranların nasıl yazıldığı
- [[2026-12-18-kapsama-oyuncu-bulma-eklendi]] — silinmesi düşünülüp korunan ilan özelliği
- [[2026-12-26-ekranlar-arasi-gecisler]] — ekranların birbirine nasıl bağlandığı
- [[2026-12-30-web-arayuzu-react-ile]] — aynı ekranların web hâli

## Kaynaklar
- Oturum `2fe311e0-54ae-48cc-8552-e1eefb569728`, 2026-12-23 20:54 — 35 ekranın çok bulunması
- Aynı oturum, 2026-12-24 10:42 — "24 ekranla devam et"
