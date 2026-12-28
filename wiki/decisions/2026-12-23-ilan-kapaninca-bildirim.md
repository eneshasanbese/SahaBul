---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [ilan, bildirim]
kaynak:
  - wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl
tarih: 2026-12-23
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# İlan kapanınca bildirim, isteğin durumuna göre gider

> Rezervasyon iptalinde cevap bekleyen ve kabul edilmiş oyuncular, diğer kapanmalarda yalnız cevap bekleyenler bildirim alır.

## Karar
Tablonun güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-58. Kabul edilmiş katılımların sürmesi FR-55 ve FR-63'tedir.

## Bağlam
"İlanın iptali" bildiriminin hangi kapanmada kime gideceği yazmıyordu. Agent eksikliği gösterip kapsamı önerdi, kullanıcı durum durum tabloya çevirdi.

## Gerekçe
- Rezervasyon iptal edilince maç yoktur; kabul edilen oyuncunun bilmesi gerekir.
- Diğer kapanmalarda maç sürer; kabul edilmiş oyuncunun durumu değişmez.
- Maça 30 dakika kala olan kapanma kayıt okunurken hesaplanır, bu yüzden bildirim doğuran bir işlem yoktur.

## Vazgeçilen seçenekler
Başka seçenek konuşulmadı.

## Sonuçlar
- Rezervasyon iptal edilse de kabul edilmiş istek "kabul edildi" durumunda kalır; maçın iptali rezervasyondan anlaşılır.
- Son 30 dakikada cevapsız kalan oyuncu, isteğinin düştüğünü bildirimle öğrenmez.
- İlan önceden kapanmışken rezervasyon iptal edilirse kabul edilmiş oyuncular yine bildirim alır. Bu durum ilk tabloda yoktu; agent ekledi, kullanıcı 2026-12-27'de onayladı.

## Bağlantılar
- [[2026-12-18-oyuncu-ilani-kurallari]] — ilanın kapanma kuralları
- [[2026-12-19-askiya-almanin-etkileri]] — askıdaki oyuncunun ilanı
- [[2026-12-20-kabul-edilen-oyuncuyu-cikarma]] — kabul edilmiş katılımın bitmesi
- [[2026-12-20-sikayet-nedeni-ve-sonucu]] — yöneticinin ilanı kaldırması
- [[2026-12-18-firebase-yalniz-bildirim]] — bildirimlerin gönderilme yolu
- [[2026-12-26-yonetici-ekranlari-kurallari]] — kapanmış ilanın kaldırılması
- [[2026-12-26-bildirim-metinleri]] — bu bildirimin metni
- [[2026-12-27-degerlendirme-ve-ilan-ayrintilari]] — önceden kapanmış ilanda maçın iptali

## Kaynaklar
- Oturum `c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a`, 2026-12-20 03:53 — eksikliğin gösterilmesi
- Aynı oturum, 2026-12-23 18:07 — kullanıcının tablosu
- Aynı oturum, 2026-12-23 19:15 — metinlerin onayı
