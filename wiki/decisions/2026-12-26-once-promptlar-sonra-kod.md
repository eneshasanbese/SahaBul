---
tur: karar
durum: aktif
guncelleme: 2026-12-29
tags: [pdd, calisma-duzeni]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl
  - wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.2026-12-28.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: gerekmez
---

# Önce bütün prompt'lar yazılır, kod en sona kalır

> Listedeki 40 prompt bitmeden `backend/` ve `mobile/` içine kod yazılmaz, agent bunu önermez de.

## Karar
Kural [AGENTS.md](../../AGENTS.md)'nin "Çalışma sırası" bölümündedir.

- **Prompt aşaması:** Bütün prompt'lar sırayla yazılır.
- **Kod aşaması:** Listede "Yazılacak" satır kalmayınca ve kullanıcı başlatınca prompt'lar baştan uygulanır.
- Prompt yazarken deneme gerekirse proje klasörünün dışında yapılır.

## Bağlam
00 numaralı prompt bitince agent iki yol sundu: 00'ın kodunu hemen yazmak veya 01'e geçmek. Kodu önerdi; kullanıcı önce yalnız prompt'ların yazılacağını söyledi ve kuralı AGENTS.md'ye yazdırdı.

## Gerekçe
Kullanıcı ayrıca gerekçe belirtmedi.

## Vazgeçilen seçenekler
- **Her prompt'un kodunu hemen yazmak:** Agent'ın önerisiydi; tablolar çalışan proje üzerinde denenir, hata erken çıkardı.

## Sonuçlar
Hatanın geç çıkması riski, geçici projede denemeyle azaltılır: [[prompt-yazarken-gecici-projede-denenir]].

Prompt aşaması 2026-12-28'de bitti; kullanıcı aynı gün kod aşamasını başlattı: [[2026-12-28-kod-asamasi-duzeni]].

## Bağlantılar
- [[2026-12-26-prompt-sirasi]] — yazılan listenin sırası
- [[prompt-yazarken-gecici-projede-denenir]] — kod yazmadan deneme yolu
- [[2026-12-28-kod-asamasi-duzeni]] — kod aşamasının kuralları

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 12:48 — agent'ın iki yolu sunması
- Aynı oturum, 2026-12-26 12:54 — "şuan ilk olarak sadece promptları yazıcağız, kod işlemi en son olucak"
- Oturum `fb2ea14f-1cce-4689-beab-10ff9b9bcf1e`, 2026-12-28 00:01 — listede yazılacak prompt kalmaması
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-28 23:11 — kod aşamasının başlaması
