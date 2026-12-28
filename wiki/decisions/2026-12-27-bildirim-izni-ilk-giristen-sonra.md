---
tur: karar
durum: aktif
guncelleme: 2026-12-28
tags: [bildirim, mobil, arayuz]
kaynak:
  - wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.2026-12-28.jsonl
tarih: 2026-12-27
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Bildirim izni ilk girişten sonra istenir

> Android'in izin penceresi ilk girişten sonra bir kez çıkar; uygulama açıkken gelen bildirim yalnız rozeti artırır.

## Karar
Kurallar [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 6'dadır; uygulanışı [38](../../docs/prompts/38-notification-screen.md) numaralı prompt'tadır.

- **İzin zamanı:** Giriş veya kayıt bitip ilk ekran açılınca.
- **Uygulama açıkken gelen bildirim:** Yalnız rozet artar, liste yenilenir; şerit veya telefon bildirimi çıkmaz.
- **İzin verilmezse** uygulama hatırlatmaz.

## Bağlam
Android 13 ve üstü telefon bildirimi için kişiden izin ister. Dokümanlarda iznin zamanı ve uygulama açıkken ne görüneceği yazmıyordu; agent 38'i yazmadan önce sordu.

## Gerekçe
Kullanıcı ayrıca gerekçe belirtmedi. Agent ilk girişi, rezervasyon iptali gibi acil bildirimler baştan ulaşsın diye önerdi.

## Vazgeçilen seçenekler
- **İzni Bildirimler ekranı ilk açılınca istemek:** O ekranı hiç açmayanın telefonuna bildirim gitmezdi.
- **İzni ilk rezervasyondan sonra istemek:** Birkaç ekrana ek iş getirirdi.
- **Uygulama açıkken altta "Gör" düğmeli şerit:** Agent'ın önerisiydi, kullanıcı seçmedi.
- **Uygulama açıkken telefon bildirimi göstermek:** Yeni paket gerekirdi.
- **İzin yokken Bildirimler'de bilgi kutusu göstermek.**

## Sonuçlar
- Alt menüsü olmayan ekrandaki kişi, gelen bildirimi o anda fark etmez.
- Yöneticiden izin istenmez, ona bildirim gitmez.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-18-firebase-yalniz-bildirim]] — telefon bildiriminin yolu
- [[2026-12-26-bildirim-okundu-kurali]] — bildirimin ne zaman okunmuş sayıldığı
- [[2026-12-27-telefon-bildirimi-ve-apk-ayrintilari]] — 38'in diğer ayrıntıları

## Kaynaklar
- Oturum `fb2ea14f-1cce-4689-beab-10ff9b9bcf1e`, 2026-12-27 21:42 — kullanıcının üç seçimi
- Aynı oturum, 2026-12-27 22:08 — uygulanması
