---
tur: karar
durum: aktif
guncelleme: 2026-12-28
tags: [rezervasyon, odeme]
kaynak:
  - wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl
  - wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl
  - wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.2026-12-28.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Son dakika rezervasyonu uyarı ve onayla satılır

> Maça 3 saatten az kalan saat de satılır; oyuncu iptal edilemeyeceğini onaylamadan ödeyemez.

## Karar
Saat, maç başlayana kadar satılır. Kuralın güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-29.

## Bağlam
İptal sınırı 3 saat olduğu için bu rezervasyonlar hiç iptal edilemez. Agent bu boşluğu fark edip sordu.

## Gerekçe
- Boş saatler değerlendirilir.
- 3 saat kuralına istisna eklenmez.

## Vazgeçilen seçenekler
- **Ödemeden sonra 10 dakika cayma hakkı:** İptal kuralına istisna getirirdi.
- **Satışı maça 3 saat kala kapatmak:** Son dakika saha arayan oyuncu yine telefona dönerdi.

## Sonuçlar
- Ödeme ekranında bu durum için ayrı uyarı ve onay kutusu bulunur.
- Onayı backend de ödeme anında kontrol eder; ekran 3 saatten önce açılıp sonra ödenirse uyarı atlanmaz. Agent önerdi, kullanıcı onayladı.
- Saat maç başlayana kadar ayrılır. Ödeme süresi içinde maç başlarsa ödeme yine alınır.

## Bağlantılar
- [[2026-12-28-mac-baslasa-da-odeme-alinir]] — ödeme beklerken maçın başlaması
- [[2026-12-18-iptal-siniri-3-saat]] — bu durumu doğuran kural

## Kaynaklar
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 15:52 — kullanıcının seçimi
- Oturum `c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a`, 2026-12-23 19:59 — onayın backend'de kontrolü
- Oturum `fb2ea14f-1cce-4689-beab-10ff9b9bcf1e`, 2026-12-28 21:30 — ödeme beklerken başlayan maç
