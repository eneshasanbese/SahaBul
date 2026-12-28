---
tur: karar
durum: aktif
guncelleme: 2026-12-28
tags: [odeme, rezervasyon]
kaynak:
  - wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.2026-12-28.jsonl
tarih: 2026-12-28
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Maç başlasa da ayrılan saat ödenebilir

> Ayrılan saatin maçı 5 dakika dolmadan başlarsa oyuncu süresi dolana kadar yine öder.

## Karar
Kural [işlevsel gereksinimlerde](../../docs/02-functional-requirements.md) FR-28'dedir. İptal ve iade edilemeyeceğinin onayı (FR-29) bu durumda da gerekir.

## Bağlam
Maça 5 dakikadan az kala ayrılan saatin maçı, ödeme sürerken başlayabilir. Agent 18'i yazarken bunu kendisi kararlaştırmıştı, kullanıcı açık konu yaptı. Kod aşaması başlamadan iki seçenek yeniden sunuldu, kullanıcı A'yı seçti.

## Gerekçe
- Oyuncuya söz verilen 5 dakika kısalmaz.
- İptal ve iade olmadığını oyuncu zaten onaylar.

## Vazgeçilen seçenekler
- **Maç başlayınca ödetmemek:** Oyuncu kart bilgisini yazarken saati kaybedebilirdi; Ödeme ekranına yeni bir yazı da gerekirdi.

## Sonuçlar
- Saatin başlayıp başlamadığına yalnız ayrılırken bakılır (FR-26).
- [18](../../docs/prompts/18-booking-payment-api.md) ve [22](../../docs/prompts/22-payment-screen.md) numaralı prompt'lara kural ve test eklendi. Geçici projedeki backend kodunun değişmesi gerekmedi.

## Bağlantılar
- [[acik-kararlar]] — bu kararla kapanan soru
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-18-son-dakika-satisi]] — maça 3 saatten az kalan saatin satışı ve onayı
- [[2026-12-19-odeme-suresi-ek-sure-kalkti]] — 5 dakikalık ödeme süresi
- [[2026-12-27-arama-odeme-ve-rezervasyon-ayrintilari]] — ödemenin diğer ayrıntıları

## Kaynaklar
- Oturum `fb2ea14f-1cce-4689-beab-10ff9b9bcf1e`, 2026-12-28 21:29 — iki seçenek
- Aynı oturum, 2026-12-28 21:30 — "1A 2A"
- Aynı oturum, 2026-12-28 21:43 — dokümanlara işlenmesi
