---
name: wiki-lint
description: SahaBul proje hafızasının (wiki/) sağlığını ve docs/ ile uyumunu kontrol etmek için kullanılır. docs/'a işlenmemiş kararları, çelişkileri, kırık bağlantıları, işlenmemiş oturumları ve gizli bilgi kalıplarını bulur. Teslimden önce ve birkaç ingest'te bir çalıştırılır.
---

# Wiki LINT

Kurallar: [`wiki/AGENTS.md`](../../../wiki/AGENTS.md).

**Mod:** Varsayılan olarak yalnız raporlar. Kullanıcı "düzelt" derse kırık ve tek yönlü bağlantılar, frontmatter biçimi ve `index.md` eksikleri düzeltilir. İçerik çelişkisini hiçbir modda kendiniz çözmeyin.

## 1. Mekanik kontrol

```bash
node .agents/skills/wiki-lint/scripts/wiki-kontrol.mjs --oturumlar ~/.claude/projects/<proje-klasörü>
```

`<proje-klasörü>` için bkz. [`wiki-ingest`](../wiki-ingest/SKILL.md) 1. adım.

## 2. Okuyarak kontrol

1. **`docs/`'a işlenmemiş karar:** `yetkili_kaynak: yok` olan her aktif karar için hangi `docs/` dosyasına girmesi gerektiğini yazın. Bu en önemli bulgudur: karar yalnız wiki'deyse projeyi `docs/`'tan kuran kişi onu göremez.
2. **Çelişki:** `yetkili_kaynak` gösteren kararları o dosyayla karşılaştırın; dosya kararı gerçekten içeriyor mu, farklı bir şey mi söylüyor?
3. **`docs/` temizliği:** `docs/` içinde `wiki/` bağlantısı veya sohbet izi ("önce şöyle yapmıştık") var mı?
4. **Açık kararlar:** `topics/acik-kararlar.md`'de aslında kapanmış konu var mı? Öneri olduğu hâlde `durum: aktif` yazılmış karar var mı?
5. **Gizlilik:** Betiğin yakalayamayacağı kişi adı veya kişiyi tanıtan ayrıntı var mı?

## 3. Rapor

Sonucu sohbette verin; ayrı rapor dosyası yazılmaz. Bulguları önem sırasıyla, her birini tek satırda dosya ve önerilen düzeltmeyle yazın. Sonra `wiki/log.md`'nin sonuna ekleyin:

```markdown
## [YYYY-MM-DD] lint | N bulgu (Y:x O:y D:z)
- En önemli bulgular: …
```

"Düzelt" modunda değişiklikten sonra betiği yeniden çalıştırın.
