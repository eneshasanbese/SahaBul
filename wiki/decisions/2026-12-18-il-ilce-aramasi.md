---
tur: karar
durum: aktif
guncelleme: 2026-12-24
tags: [arama, mobil]
kaynak:
  - wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# Saha il ve ilçeye göre aranır, harita uygulamaya girmez

> Oyuncu il ve isteğe bağlı ilçe seçer; yol tarifi telefonun harita uygulamasında açılır.

## Karar
- Arama il/ilçe seçimiyle yapılır, konum izni istenmez.
- Tarih ve saat ancak il seçildikten sonra seçilebilir.

Kuralların güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-22 ve FR-23.

## Bağlam
İl/ilçe seçimini agent önerdi. Taslakta tarih ve saat tek başına seçilebiliyordu; kullanıcı, açık sahaların hangi ilde veya ilçede arandığı bilinsin diye ilin önce seçilmesini istedi.

## Gerekçe
- Konum izni ve harita servisi gerekmez, testi kolaydır.
- İl seçilmeden yapılan saat araması, oyuncunun gidemeyeceği sahaları da getirirdi.

## Vazgeçilen seçenekler
- **Yakınımdakiler:** Konum izni ve işletmelerin doğru konum girmesini gerektirirdi.
- **Uygulama içinde harita:** Harita servisi hesabı ve anahtarı gerekirdi, en çok iş çıkaran yoldu.

## Sonuçlar
- Sahalar uzaklığa göre sıralanamaz.

## Bağlantılar
- [[2026-12-18-vergi-numarali-basvuru]] — il ve ilçenin girildiği başvuru
- [[2026-12-24-arama-siralama-ve-puan-yuvarlama]] — ad araması ve sonuçların sırası
- [[2026-12-24-baglanti-hatasi-ve-secim-pencereleri]] — il ve ilçenin seçildiği pencereler

## Kaynaklar
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 15:53 — arama seçenekleri ve seçim
- Aynı oturum, 22:52 — ilin önce seçilmesi
