---
tur: karar
durum: aktif
guncelleme: 2026-12-23
tags: [rezervasyon, odeme, veritabani]
kaynak:
  - wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl
tarih: 2026-12-23
karar_veren: kullanici
yetkili_kaynak: docs/03-technical-architecture.md
---

# Süresi dolan ayırmalar silinmez

> Ödenmeyen ayırmalar ve reddedilmiş ödeme denemeleri kayıt olarak kalır; temizlik yalnız oturum ve kod kayıtlarını siler.

## Karar
Güncel hâli: [teknik mimari](../../docs/03-technical-architecture.md), 7. bölüm.

## Bağlam
Mimari, süresi dolan ayırmaların temizlikte silinmesini söylüyordu. Reddedilmiş ödeme denemeleri ayırmaya bağlı olduğu için veritabanı bu silmeyi engellerdi. Agent denemelerin de birlikte silinmesini önerdi; kullanıcı ikisinin de kalmasını seçti.

## Gerekçe
- Kullanıcı gerekçe belirtmedi.

## Vazgeçilen seçenekler
- **Denemeleri ayırmayla birlikte silmek:** Agent'ın önerisiydi, kullanıcı kayıtların kalmasını istedi.

## Sonuçlar
- Süresi dolmuş ama hâlâ "ayrıldı" görünen kayıt, aynı saate girilen telefon rezervasyonunu engelleyebilirdi. Bu yüzden takvimi değiştiren her işlem önce süresi dolmuş ayırmayı kapatır; bunu agent ekledi, kullanıcı onayladı.
- Rezervasyon tablosu ödenmemiş denemelerle büyür.

## Bağlantılar
- [[2026-12-19-odeme-suresi-ek-sure-kalkti]] — ayırmanın 5 dakikalık süresi
- [[2026-12-19-kendi-test-odeme-modulumuz]] — ödeme denemelerini üreten modül
- [[2026-12-25-odemeden-cikinca-saat-bosalir]] — oyuncunun bıraktığı ayırma

## Kaynaklar
- Oturum `c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a`, 2026-12-20 03:53 — sorunun gösterilmesi ve öneri
- Aynı oturum, 2026-12-23 18:07 — kullanıcının kararı
- Aynı oturum, 2026-12-23 19:15 — mimariye eklenen cümlenin onayı
