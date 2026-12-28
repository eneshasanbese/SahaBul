---
tur: ders
durum: tamamlandi
guncelleme: 2026-12-26
tags: [backend, bildirim]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl
---

# Türkçe dil ayarı kütüphanenin yazdığı sabiti bozabilir

> Dili Türkçe olan bilgisayarda "I" harfi "ı" olur; backend açılırken varsayılan dil sabitlenir.

## Belirti
Geçici projede Firebase'e giden bildirimin önceliği `high` yerine `hıgh` çıktı.

## Kök neden
Firebase kütüphanesi önceliği bilgisayarın diliyle küçük harfe çeviriyor. Türkçede "I" harfinin küçüğü "ı"dır.

## Çözüm
Backend açılırken varsayılan dil `Locale.ROOT` yapılır. Kural [mimaride](../../docs/03-technical-architecture.md), uygulanışı [08 numaralı prompt'tadır](../../docs/prompts/08-notification-api.md).

## Önlem
- Türkçe yazı üreten kod (tarih, tutar) dili açıkça verir.
- `@SpringBootTest` `main`'i çalıştırmaz; dile bağlı test dili kendisi ayarlar ve geri alır.
- Dil sabitlenince backend, dili Türkçe olan bilgisayarda da Render'daki gibi davranır.

## Bağlantılar
- [[2026-12-26-teknik-altyapi-ayrintilari]] — bildirim altyapısının kararları
- [[prompt-yazarken-gecici-projede-denenir]] — sorunu yakalayan deneme

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 14:34 — sorunun ve çözümün bildirilmesi
