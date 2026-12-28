---
tur: karar
durum: aktif
guncelleme: 2026-12-26
tags: [pdd, dokuman]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26.jsonl
tarih: 2026-12-26
karar_veren: kullanici
yetkili_kaynak: docs/prompts/TEMPLATE.md
---

# Bütün prompt'lar tek şablonla yazılır

> Her prompt aynı 10 bölümden oluşur ve ana dokümanlardaki kuralı kopyalamaz, yerini gösterir.

## Karar
Şablon [TEMPLATE.md](../../docs/prompts/TEMPLATE.md) dosyasındadır; bölümlerin adı ve sırası değişmez. Prompt, `docs/01`–`06` içindeki kurala numarasıyla veya bölümüyle gönderir.

## Bağlam
Sabit şablonu ve ana dokümanlara referans verilmesini kullanıcı istedi; amaç, dosyalar, kapsam, adımlar, kabul kriterleri, çıktılar ve sınırlar onun saydığı alanlardır. `pdd-recorder` skill'inde bir şablon zaten vardı, ama adımlar, çıktılar ve modül ilişkileri onda yoktu.

## Gerekçe
- Kural tek yerde durunca değişiklik tek yerde yapılır.
- Modül ilişkilerini ders yönergesi her prompt'ta istiyor.
- API adresleri ana dokümanlarda yok; backend ile mobil aynı adresi kullansın diye prompt'ta kesin yazılır.

## Vazgeçilen seçenekler
- **Çıktılar bölümünde test sonuçları ve dokümandan sapma listesi:** Agent'ın önerisiydi; kullanıcı çıkarttı, gerekçe belirtmedi.

## Sonuçlar
- Ön koşullar ve ilişkiler, teknik sözleşme ve uç durumlar bölümlerini agent ekledi, kullanıcı onayladı.
- Skill'deki eski şablon kaldırıldı; skill ve [AGENTS.md](../../AGENTS.md) yeni dosyaya gönderir.

## Bağlantılar
- [[2026-12-26-prompt-sirasi]] — bu şablonla yazılacak prompt'ların listesi
- [[2026-12-24-docs-modules-kaldirildi]] — uygulama ayrıntısının prompt'larda durması

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 11:51 — şablon isteği ve sayılan alanlar
- Aynı oturum, 2026-12-26 11:52 — 10 bölümlük öneri ve gerekçeleri
- Aynı oturum, 2026-12-26 12:02 — iki maddenin çıkarılması ve onay
