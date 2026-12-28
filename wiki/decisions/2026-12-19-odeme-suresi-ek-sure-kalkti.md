---
tur: karar
durum: aktif
guncelleme: 2026-12-19
tags: [odeme, rezervasyon]
kaynak:
  - wiki/raw/sessions/aa537604-0ae1-49b8-bd32-6fe28aeae237.jsonl
tarih: 2026-12-19
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Ödeme süresi 5 dakikadır, ek süre yoktur

> Seçilen saat ödeme için 5 dakika ayrılır; süre dolunca saat her durumda boşalır.

## Karar
5 dakikalık süre değişmedi. Belirsiz ödeme için tanınan 1 dakikalık ek süre kalktı. Güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-28 ve FR-38.

## Bağlam
Ek süre, iyzico'dan cevap gelmeyen ödeme içindi. Ödeme kendi backend'imize geçince bu durum ortadan kalktı.

## Gerekçe
- Ödeme sonucu ve rezervasyon aynı işlemde yazılır; backend sonucu her zaman bilir.
- 5 dakikanın gerekçesi önceki kararda açıklanır: [[2026-12-18-odeme-suresi-5-dakika]].

## Vazgeçilen seçenekler
- **Ek süreyi korumak:** Karşılayacağı bir durum kalmadı.

## Sonuçlar
- Ödeme sırasında telefonun bağlantısı koparsa uygulama sonucu backend'den sorar.

## Bağlantılar
- [[2026-12-18-odeme-suresi-5-dakika]] — yerine geçtiği karar (arşiv)
- [[2026-12-19-kendi-test-odeme-modulumuz]] — ek süreyi gereksiz kılan karar
- [[2026-12-23-suresi-dolan-ayirma-silinmez]] — süresi dolan ayırmanın kaydı
- [[2026-12-25-odemeden-cikinca-saat-bosalir]] — süre dolmadan bırakılan saat
- [[2026-12-28-mac-baslasa-da-odeme-alinir]] — 5 dakika içinde başlayan maç

## Kaynaklar
- Oturum `aa537604-0ae1-49b8-bd32-6fe28aeae237`, 2026-12-19 10:44 — değişikliğin önerilmesi
- Aynı oturum, 10:45 — kullanıcının onayı
