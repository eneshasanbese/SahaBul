---
tur: karar
durum: aktif
guncelleme: 2026-12-24
tags: [pdd, dokuman]
kaynak:
  - wiki/raw/sessions/2fe311e0-54ae-48cc-8552-e1eefb569728.jsonl
tarih: 2026-12-24
karar_veren: kullanici
yetkili_kaynak: gerekmez
---

# docs/modules klasörü kullanılmıyor

> Modül dokümanı ayrı tutulmaz: iş kuralları docs/01–06'da, uygulama ayrıntısı docs/prompts/'ta durur.

## Karar
Boş `docs/modules/` klasörü silindi. [AGENTS.md](../../AGENTS.md) depo haritasından ve [pdd-recorder](../../.agents/skills/pdd-recorder/SKILL.md) skill'inden ilgili satırlar çıkarıldı. Bir modülün iş kuralı `docs/01`–`06`'ya yazılır; prompt hangi bölümün okunacağını söyler.

## Bağlam
Kullanıcı klasörü kullanmak istemedi ve projeyi bozup bozmayacağını sordu. Klasör boştu, hiçbir kod ona bağlı değildi.

## Gerekçe
- İçine yazılacak her bilginin zaten bir yeri var; aynı kural iki yerde yazılmaz.
- Gereksinim → prompt → kod → test zinciri `docs/02` ile `docs/prompts/` arasında korunuyor.

## Vazgeçilen seçenekler
- **Modül başına ayrı doküman:** Ders yönergesindeki örnek düzen; yönerge farklı düzene izin veriyor.

## Sonuçlar
- `mobile/lib/models/` bu karardan etkilenmez; Flutter veri sınıfları orada durur.
- Yönerge her prompt'ta "diğer modüllerle ilişkiler"i istiyor; pdd-recorder şablonunda bunun ayrı başlığı yok. Agent eklemeyi önerdi, kullanıcı cevaplamadı.

## Bağlantılar
- [[2026-12-24-arayuz-tasarimi-oturumu]] — kararın alındığı oturum

## Kaynaklar
- Oturum `2fe311e0-54ae-48cc-8552-e1eefb569728`, 2026-12-23 21:07 — klasörün sorulması
- Aynı oturum, 2026-12-24 10:42 — "modules klasörünü de sil"
