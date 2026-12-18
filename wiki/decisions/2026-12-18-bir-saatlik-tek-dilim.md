---
tur: karar
durum: aktif
guncelleme: 2026-12-18
tags: [rezervasyon]
kaynak:
  - wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Rezervasyon 1 saatlik tek dilimdir

> Her rezervasyon tam 1 saattir; iki saat oynamak isteyen iki ayrı rezervasyon yapar.

## Karar
Rezervasyon saat başında başlayan tek dilimdir. Kuralın güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-25.

## Bağlam
Agent, arka arkaya en çok iki dilimin tek rezervasyon sayılmasını önerdi. Kullanıcı tek dilimi seçti.

## Gerekçe
Kullanıcı neden belirtmedi. Seçenekte yazan neden, yazması ve test etmesi en kolay yol olmasıydı.

## Vazgeçilen seçenekler
- **En çok 2 dilim (agent'ın önerisi):** İki saat oynayan tek ödeme yapardı.
- **Süreyi işletmenin belirlemesi:** Takvimi, saat aramasını ve süre değişince eski rezervasyonların durumunu karmaşıklaştırırdı.

## Sonuçlar
- İki saat isteyen iki kez öder; arada ikinci saati başkası alabilir.

## Bağlantılar
- [[2026-12-18-takvim-ve-aninda-rezervasyon]] — dilimlerin yer aldığı takvim
- [[2026-12-18-rezervasyon-14-gun-siniri]] — dilimlerin ne kadar ilerisine açıldığı
- [[2026-12-18-dort-fiyat-ve-gece-saatleri]] — dilimin fiyatı

## Kaynaklar
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 15:08 — seçenekler
- Aynı oturum, 15:12 — kullanıcının seçimi
