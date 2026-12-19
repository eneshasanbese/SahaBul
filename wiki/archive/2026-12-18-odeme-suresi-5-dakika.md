---
tur: karar
durum: arsiv
guncelleme: 2026-12-19
tags: [odeme, rezervasyon]
kaynak:
  - wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Ödeme süresi 10 yerine 5 dakikadır

> Seçilen saat ödeme için 5 dakika ayrılır; ödemenin sonucu bilinmiyorsa en çok 1 dakika daha tutulur.

**Arşiv (2026-12-19):** 5 dakikalık süre geçerli, 1 dakikalık ek süre kalktı. Yerine geçen: [[2026-12-19-odeme-suresi-ek-sure-kalkti]].

## Karar
- Süre 10 dakikadan 5 dakikaya indi.
- iyzico'dan cevap gelmediyse saat en çok 1 dakika daha tutulur. Ödeme daha sonra başarılı çıkarsa otomatik iade edilir.

Kuralların güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-28 ve FR-38.

## Bağlam
Proje tanımında 10 dakika yazıyordu. Agent, süre dolduğunda sonucu belli olmayan ödemeyi sordu ve 10 dakikalık ek süre önerdi. Kullanıcı ek süreyi 1 dakikaya indirdi ve 10 dakikanın baştan uzun olup olmadığını sordu.

## Gerekçe
- Kartı yazmak genelde 1-2 dakika sürer; 5 dakika, reddedilen kartın yerine başkasını denemeye de yeter.
- Ödemekten vazgeçen oyuncu saati boşuna uzun süre kapalı tutmaz.
- Ek süre, parası çekilmiş olabilecek oyuncunun saati kaybetme ihtimalini azaltır.

## Vazgeçilen seçenekler
- **10 dakika:** Yoğun akşam saatini gereksiz yere kapalı tutardı.
- **3 dakika:** Kartı reddedilen oyuncu süreyi kaçırabilirdi.
- **Belirsiz ödemede saati hemen açmak:** Ödeme yapan oyuncu saati kaybedebilirdi.

## Sonuçlar
- [Proje tanımı](../../docs/01-project-overview.md) Kural 3 de 5 dakika olarak güncellendi.

## Bağlantılar
- [[2026-12-19-odeme-suresi-ek-sure-kalkti]] — yerine geçen karar
- [[2026-12-18-uygulamadan-odeme-iyzico-sandbox]] — saatin ödeme sürerken ayrılması
- [[2026-12-18-odeme-ekranini-kendimiz-yaziyoruz]] — aynı ekranın kart kuralları

## Kaynaklar
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 15:41 ve 15:45 — belirsiz ödeme ve 1 dakikalık ek süre
- Aynı oturum, 15:46 — 5 dakika seçimi
- Aynı oturum, 22:52 — Kural 3'ün güncellenmesi isteği
