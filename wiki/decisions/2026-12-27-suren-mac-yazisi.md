---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [rezervasyon, arayuz]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27.jsonl
tarih: 2026-12-27
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Süren maçta iptal notu ayrıdır

> Maç oynanırken oyuncu "Maç oynanıyor, artık iptal edilemez." yazısını görür.

## Karar
Yazı [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 12'dedir.

## Bağlam
Agent 23'te süren maç için ayrı yazı eklemediğini, oyuncunun "Maça 3 saatten az kaldığı için iptal edilemez." notunu göreceğini bildirdi. Kullanıcı ayrı yazı istedi ve metnini verdi.

## Gerekçe
Kullanıcı ayrıca gerekçe belirtmedi.

## Vazgeçilen seçenekler
- **Süren maçta da 3 saat notunu göstermek.**

## Sonuçlar
- Uygulama telefonun saatine bakmaz; maçın başladığını backend bildirir. Bunun için 19'daki cevaba alan eklendi.
- İlana katılan oyuncunun "Maç oynanıyor, artık vazgeçemezsin." yazısı da böyledir: [[2026-12-27-degerlendirme-ve-ilan-ayrintilari]].

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-18-iptal-siniri-3-saat]] — iptal sınırı
- [[2026-12-27-arama-odeme-ve-rezervasyon-ayrintilari]] — rezervasyon ekranlarının diğer ayrıntıları
- [[2026-12-27-degerlendirme-ve-ilan-ayrintilari]] — ilandaki benzer yazı

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-27 11:09 — agent'ın bildirdiği hâl
- Aynı oturum, 2026-12-27 12:06 — kullanıcının metni
- Aynı oturum, 2026-12-27 12:17 — uygulanması
