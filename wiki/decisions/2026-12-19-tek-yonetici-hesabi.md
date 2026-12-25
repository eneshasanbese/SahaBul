---
tur: karar
durum: aktif
guncelleme: 2026-12-23
tags: [yetki, roller]
kaynak:
  - wiki/raw/sessions/274d4dea-2e1d-409d-840c-d1e282c2a0c3.jsonl
  - wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl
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
- Yöneticinin adı "admin"dir ve değiştirilemez; bunu kullanıcı belirledi.
- Yöneticinin telefonu yoktur. Agent önerdi, kullanıcı seçti: numaranın görüneceği bir ekran yok.

## Bağlantılar
- [[2026-12-18-roller-ve-isletme-onayi]] — roller kararı
- [[2026-12-19-askiya-almanin-etkileri]] — askıya almanın kuralları
- [[2026-12-26-yonetici-ekranlari-kurallari]] — yönetici hesabının listede görünmemesi

## Kaynaklar
- Oturum `274d4dea-2e1d-409d-840c-d1e282c2a0c3`, 2026-12-19 12:59 — kullanıcının seçimi
- Oturum `c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a`, 2026-12-23 18:07 — yöneticinin adı
- Aynı oturum, 2026-12-23 19:15 — telefonunun olmaması
