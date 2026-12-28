---
tur: karar
durum: aktif
guncelleme: 2026-12-23
tags: [rezervasyon]
kaynak:
  - wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl
  - wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl
tarih: 2026-12-18
karar_veren: kullanici
yetkili_kaynak: docs/02-functional-requirements.md
---

# En çok 14 gün ilerisine rezervasyon yapılır

> Bütün işletmelerde aynı sınır geçerlidir: bugünden en çok 14 gün sonrası.

## Karar
Sınır 14 gündür. Telefon rezervasyonuna da uygulanır. Kuralın güncel hâli: [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-26.

## Bağlam
Agent 14 günü önerdi, kullanıcı kabul etti. Telefon rezervasyonunun aynı sınıra bağlanması taslakta öneri olarak sunuldu ve taslakla birlikte onaylandı.

## Gerekçe
- Bu haftayı ve gelecek haftayı kapsar, takvimde gün seçimi kısa kalır.
- Saatler aylar öncesinden kapatılamaz.

## Vazgeçilen seçenekler
- **7 gün:** Gelecek haftanın maçını planlamak isteyen beklerdi.
- **30 gün:** Ay görünümü gerekirdi; işletmenin sonradan yaptığı değişiklik daha çok rezervasyona çarpardı.
- **İşletmenin belirlemesi:** Oyuncu her sahada farklı kuralla karşılaşırdı.

## Sonuçlar
- Takvim ekranı en çok 14 gün ilerisini gösterir.
- 14. gün sınıra dahildir. Agent önerdi, kullanıcı onayladı.

## Bağlantılar
- [[2026-12-18-bir-saatlik-tek-dilim]] — rezervasyonun süresi
- [[2026-12-26-isletme-saha-ve-takvim-ayrintilari]] — aynı sınırın saat kapatmada kullanılması

## Kaynaklar
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 15:16 — kullanıcının seçimi
- Aynı oturum, 22:52 — taslağın onayı
- Oturum `c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a`, 2026-12-23 19:59 — son günün dahil olması
