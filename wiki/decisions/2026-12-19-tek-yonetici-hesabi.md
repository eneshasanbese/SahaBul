---
tur: karar
durum: aktif
guncelleme: 2026-12-19
tags: [yetki, roller]
kaynak:
  - wiki/raw/sessions/274d4dea-2e1d-409d-840c-d1e282c2a0c3.jsonl
tarih: 2026-12-19
karar_veren: kullanici
yetkili_kaynak: docs/06-authentication-authorization.md
---

# Tek sistem yöneticisi hesabı vardır

> Yönetici hesabı yalnız ortam değişkenlerinden oluşur ve askıya alınamaz.

## Karar
Güncel hâli: [yetkilendirme dokümanı](../../docs/06-authentication-authorization.md), 1. bölüm ve [işlevsel gereksinimler](../../docs/02-functional-requirements.md), FR-61.

## Bağlam
Mimari "ilk yönetici"den söz ediyordu; başka yöneticinin nasıl ekleneceği yazmıyordu.

## Gerekçe
- Yönetici kendini dışarıda bırakamaz.
- Ek davet akışı ve ekran gerekmez.

## Vazgeçilen seçenekler
- **Yöneticinin yeni yönetici davet etmesi:** Birbirini askıya alma ve son yöneticiyi koruma kuralları isterdi.

## Sonuçlar
- Yönetim işini iki kişi ayrı hesaplarla paylaşamaz.

## Bağlantılar
- [[2026-12-18-roller-ve-isletme-onayi]] — roller kararı
- [[2026-12-19-askiya-almanin-etkileri]] — askıya almanın kuralları

## Kaynaklar
- Oturum `274d4dea-2e1d-409d-840c-d1e282c2a0c3`, 2026-12-19 12:59 — kullanıcının seçimi
