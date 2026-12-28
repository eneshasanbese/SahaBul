---
tur: karar
durum: aktif
guncelleme: 2026-12-18
tags: [rezervasyon, yetki]
kaynak:
  - wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# İçinde rezervasyon olan saat kapatılamaz

> İşletme, çakışan rezervasyonları önce gerekçeyle iptal eder; saati ancak sonra kapatabilir.

## Karar
Saat kapatma veya çalışma saati değişikliği gelecekteki bir rezervasyonla çakışırsa sistem kabul etmez ve çakışanları listeler. Kuralın güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-21.

## Bağlam
İşletmenin, satılmış bir saati örneğin bakım için kapatmak istemesi durumu. Sahayı yayından kaldırmanın aynı kurala bağlanması taslakta önerildi ve taslakla birlikte onaylandı.

## Gerekçe
- Yanlışlıkla toplu iptal yapılmaz.
- Her oyuncu gerekçeli bildirim ve tam iade alır.

## Vazgeçilen seçenekler
- **Rezervasyonların geçerli kalması:** Bakım için kapatılan günde maç takvimde kalır ve gözden kaçabilirdi.
- **Tek onayla hepsini iptal etmek:** Tek yanlış onay birçok maçı iptal ederdi.

## Sonuçlar
- Çok rezervasyonlu bir günü kapatmak işletme için zahmetlidir.

## Bağlantılar
- [[2026-12-18-takvim-ve-aninda-rezervasyon]] — takvimi işletmenin yönetmesi
- [[2026-12-20-calisma-saati-gecmisi]] — ileri tarihli saat değişikliği
- [[2026-12-25-isletme-ekranlari-kurallari]] — art arda saatlerin toplu kapatılması
- [[2026-12-26-yayinda-olmayan-sahaya-telefon-rezervasyonu]] — yayından kalkan sahaya rezervasyon girilmemesi

## Kaynaklar
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 15:49 — kullanıcının seçimi
- Aynı oturum, 22:52 — taslağın onayı
