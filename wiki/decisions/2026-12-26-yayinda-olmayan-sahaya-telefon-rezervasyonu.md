---
tur: karar
durum: aktif
guncelleme: 2026-12-26
tags: [isletme, takvim]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Yayında olmayan sahaya telefon rezervasyonu girilmez

> Yayından kalkan saha yeni rezervasyon almaz; saat kapatma çalışmaya devam eder.

## Karar
Kural [FR-30](../../docs/02-functional-requirements.md)'da, pencere ve hata yazıları [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 17'dedir.

## Bağlam
FR-30 yalnız fiyatların girilmiş olmasını şart koşuyordu. Agent buna dayanıp yayında olmayan sahaya da rezervasyon girilmesine izin verdi ve bildirdi; kullanıcı "girilmesin, bunu düzelt" dedi.

## Gerekçe
Kullanıcı ayrıca gerekçe belirtmedi.

## Vazgeçilen seçenekler
- **Fiyatı girilmiş her sahaya izin vermek:** Agent'ın ilk yazdığı kuraldı.

## Sonuçlar
- Yayından kaldırma gelecek rezervasyon varken zaten reddedildiği için yayında olmayan sahada gelecek rezervasyon bulunmaz. İki işlem geçici projede aynı anda 20 kez denendi, her seferinde yalnız biri geçerli oldu.
- Yayından kaldırma penceresi, telefon rezervasyonunun da girilemeyeceğini söyler.

## Bağlantılar
- [[2026-12-25-isletme-ekranlari-kurallari]] — telefon rezervasyonunun önceki şartı
- [[2026-12-18-dolu-saat-kapatilamaz]] — yayından kaldırmayı engelleyen çakışma kuralı
- [[2026-12-26-isletme-saha-ve-takvim-ayrintilari]] — takvimin diğer kuralları

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 16:23 — agent'ın ilk kuralı
- Aynı oturum, 2026-12-26 18:19 — kullanıcının düzeltmesi
- Aynı oturum, 2026-12-26 18:21 — düzeltmenin denenmesi
