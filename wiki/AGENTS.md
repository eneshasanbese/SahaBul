# SahaBul Wiki — Kurallar

`wiki/` projenin **hafızasıdır**: sohbetlerde verilen kararları, gerekçelerini ve öğrenilen dersleri tutar. Bu klasördeki bir dosyaya dokunmadan önce bu dosyayı okuyun. Kök [`AGENTS.md`](../AGENTS.md) kuralları burada da geçerlidir.

Wiki şu soruları cevaplar:

- Bu karar ne zaman, neden verildi; hangi seçeneklerden vazgeçildi?
- Nerede kaldık, hangi kararlar hâlâ açık?
- Bu sorunu daha önce yaşadık mı, nasıl çözdük?

## Wiki nihai kaynak değildir

Nihai bilgi `docs/` altındadır. Wiki ile `docs/` çelişirse `docs/` geçerlidir.

- Wiki, `docs/` içeriğini kopyalamaz; ilgili dosyaya bağlantı verir.
- Uygulamayı etkileyen her karar `docs/`'a da işlenir. Karar sayfasındaki `yetkili_kaynak` alanı bunu izler; `yok` yazan karar henüz işlenmemiştir.
- `docs/` dosyalarını wiki skill'leri değiştirmez. Karar `docs/`'a ya kullanıcıyla doküman yazılırken ya da `pdd-recorder` ile geçer.

## Klasörler

```text
wiki/
├── AGENTS.md          bu kurallar (CLAUDE.md ve GEMINI.md içe aktarır)
├── README.md          insanlar için kısa kullanım
├── index.md           bütün sayfaların listesi; okumaya buradan başlanır
├── log.md             işlem kaydı; yalnız sona eklenir
├── decisions/         kararlar (tek karar = tek sayfa)
├── lessons/           sorunlar ve dersler
├── topics/            birden çok karar veya oturumu birleştiren konu sayfaları
├── sources/sessions/  oturum özetleri
├── sources/notes/     not özetleri (ör. ders veya görüşme notu)
├── archive/           geçersizleşmiş sayfalar (silinmez, taşınır)
└── raw/               ham kaynaklar (git dışı, değiştirilmez)
```

`raw/sessions/` oturum kayıtlarının **kopyasını** tutar ve hiçbir koşulda commit edilmez: kayıtlar okunan dosyaları ve araç çıktılarını şifresiz içerir. Claude Code eski kayıtları varsayılan olarak 30 gün sonra sildiği için kopya alınır.

## Sayfa formatı

```markdown
---
tur: karar
durum: aktif
guncelleme: 2026-01-15
tags: [backend]
kaynak:
  - wiki/raw/sessions/<oturum-kimliği>.jsonl
tarih: 2026-01-15
karar_veren: kullanici
yetkili_kaynak: docs/03-technical-architecture.md
---

# Başlık

> Tek cümlelik özet.

## …türe göre bölümler…

## Bağlantılar
- [[diger-sayfa]] — neden bağlı

## Kaynaklar
- Oturum `<oturum-kimliği>`, 2026-01-15 14:30 — hangi iddia buradan geldi
```

| Alan | Nerede | Değer |
|---|---|---|
| `tur` | Her sayfa | `kaynak`, `karar`, `ders`, `konu` |
| `durum` | Her sayfa | Aşağıdaki tablo |
| `guncelleme` | Her sayfa | Son içerik değişikliği, `YYYY-MM-DD` |
| `tags` | Her sayfa | Küçük harf ASCII (`backend`, `mobil`, `veritabani`, `pdd`) |
| `kaynak` | Her sayfa | Ham kaynağın depo köküne göre yolu |
| `oturum`, `ajan` | Oturum özeti | Oturum kimliği ve agent (`claude-code`, `codex`, `gemini-cli`…) |
| `tarih` | Karar | Kararın verildiği gün |
| `karar_veren` | Karar | `kullanici` veya `oneri` |
| `yetkili_kaynak` | Karar | Kararın işlendiği `docs/` yolu; `yok` (henüz işlenmedi) veya `gerekmez` (uygulamayı etkilemiyor, ör. çalışma düzeni) |

| Tür | `aktif` | `beklemede` | `tamamlandi` | `arsiv` |
|---|---|---|---|---|
| karar | Kullanıcı verdi, yürürlükte | Öneri veya açık konu | — | Yerine başka karar geçti |
| ders | Sorun sürüyor | — | Çözüldü, ders geçerli | Artık geçerli değil |
| konu | Güncel | — | — | Geçersizleşti |
| kaynak | — | Kısmen işlendi | İşlendi | Artık kullanılmıyor |

**Türe göre bölümler:**

- **karar:** Karar · Bağlam · Gerekçe · Vazgeçilen seçenekler · Sonuçlar
- **ders:** Belirti · Kök neden · Çözüm · Önlem
- **konu:** serbest; dayandığı sayfalara bağlantı verir
- **kaynak (oturum):** Amaç · Ne yapıldı · Önemli prompt'lar ve sonuçları · Kararlar · Sorunlar · Açık konular
- **kaynak (not):** Özet · Kararlar · Açık konular

Her sayfa `## Bağlantılar` ve `## Kaynaklar` ile biter.

**Önemli prompt'lar ve sonuçları** bölümü, ders gereksinimindeki "hangi aşamada hangi prompt verildi, etkisi ne oldu" izini tutar: sonucu değiştiren prompt'lar için birer satır (istenen · çıkan · yapılan düzeltme).

## Adlandırma ve bağlantı

- Dosya adı ASCII ve tirelidir (`ı ş ğ ü ö ç` → `i s g u o c`), wiki genelinde benzersizdir.
- Karar, oturum ve not özetleri `YYYY-MM-DD-<konu>.md`; ders ve konu sayfaları `<konu>.md`.
- Wiki içi bağlantı dosya adıyla kurulur: `[[2026-01-15-ornek-karar]]` veya `[[2026-01-15-ornek-karar|okunur metin]]`.
- Karar, ders ve konu sayfaları arasında bağlantı iki yönlüdür.
- Depo dosyasına göreli markdown bağlantısı verilir: `[mimari](../../docs/03-technical-architecture.md)`.

Çelişki silinmez, iki tarafı da yazılarak işaretlenir:

```markdown
> [!conflict] Kısa başlık
> **A:** … (kaynak) · **B:** … (kaynak) · Karar kullanıcıda.
```

## Açık kararlar

`topics/acik-kararlar.md` henüz verilmemiş kararların listesidir. İlk açık karar çıktığında oluşturulur; verilen karar listeden çıkarılır ve `decisions/` sayfasına bağlanır.

## Kurallar

1. `raw/` altındaki dosya değiştirilmez, taşınmaz, silinmez; yalnız yeni dosya eklenir.
2. Agent önerisi karar sayılmaz. Kullanıcı açıkça kabul etmediyse `karar_veren: oneri`, `durum: beklemede` yazılır.
3. Her iddianın kaynağı gösterilir; kaynakta olmayan bilgi eklenmez.
4. Değişen kararın üzerine yazılmaz: yeni sayfa açılır, eskisi `archive/`'e taşınıp `durum: arsiv` yapılır ve iki sayfa birbirine bağlanır.
5. "İleride lazım olur" diye sayfa açılmaz.
6. Parola, token, API anahtarı, e-posta, telefon, T.C. kimlik numarası ve gerçek kişi adı wiki'ye yazılmaz. Ham kaynakta sır görülürse değeri tekrarlanmadan kullanıcıya bildirilir.
7. Sayfa açan, taşıyan veya arşivleyen her işlem `index.md`'yi günceller ve `log.md`'nin sonuna kayıt ekler: `## [YYYY-MM-DD] <işlem> | <özet>`. İşlemler: `setup`, `ingest`, `query`, `lint`, `schema`, `archive`.
