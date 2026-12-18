# SahaBul Wiki — Proje Hafızası

Yapay zekâ ile yapılan sohbetlerde verilen kararlar, gerekçeleri ve çözülen sorunlar burada durur. Yeni bir oturum projeyi baştan anlatmadan buradan devam eder.

**Projeyi kurmak için buraya değil [`docs/`](../docs/) klasörüne bakın.** Nihai gereksinimler ve prompt'lar oradadır; wiki yalnız "neden böyle oldu" sorusunu cevaplar.

## Kullanım

| İstediğiniz | Claude Code | Başka agent |
|---|---|---|
| Bu sohbetin kararlarını kaydetmek | `/wiki-ingest bu oturum` | "`.agents/skills/wiki-ingest/SKILL.md` dosyasını oku ve bu oturuma uygula" |
| Geçmişe dair soru sormak | `/wiki-query <soru>` | "`.agents/skills/wiki-query/SKILL.md` dosyasını oku ve şu soruyu cevapla: …" |
| Wiki'yi kontrol etmek | `/wiki-lint` | "`.agents/skills/wiki-lint/SKILL.md` dosyasını oku ve uygula" |

Okumaya [`index.md`](index.md) ile başlayın. Kurallar ve sayfa formatı [`AGENTS.md`](AGENTS.md) içindedir.

`raw/` klasörü git dışıdır ve yalnız sizin bilgisayarınızda durur; oturum kayıtlarında parola gibi bilgiler bulunabilir.

Desen: [selmakcby/knowledge-pipeline](https://github.com/selmakcby/knowledge-pipeline) (MIT).
