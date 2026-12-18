---
name: wiki-query
description: SahaBul'un geçmişine dair soruları ("neden böyle yapmıştık?", "bu konuda karar var mı?", "nerede kaldık?") proje hafızasından (wiki/) kaynak göstererek cevaplamak için kullanılır.
---

# Wiki QUERY

Kurallar: [`wiki/AGENTS.md`](../../../wiki/AGENTS.md).

**Girdi:** soru. Yoksa kullanıcıya sorun.

1. `wiki/index.md`'yi okuyun. "Nerede kaldık?" sorusunda `wiki/topics/acik-kararlar.md` ve `wiki/log.md`'nin son kayıtlarıyla başlayın.
2. Yalnız ilgili sayfaları açın, bağlantıları gerektiği kadar izleyin. Sayfayı bulamazsanız: `grep -ril "<terim>" wiki --include=*.md --exclude-dir=raw`.
3. Cevap uygulamanın **şu anki** davranışıyla ilgiliyse `docs/` içindeki ilgili bölümü de okuyun. Wiki ile `docs/` farklıysa `docs/` geçerlidir; farkı kullanıcıya söyleyin.
4. Kısa cevap verin ve dayandığınız sayfaları gösterin.
   - Karar verilmemişse "bu karar verilmedi" deyin; `karar_veren: oneri` olan sayfayı karar gibi sunmayın.
   - Wiki'de bilgi yoksa bunu söyleyin ve işlenmemiş oturum olabileceğini belirtip `wiki-ingest` önerin.
5. Cevap birkaç sayfayı birleştiren kalıcı bir karşılaştırma veya analizse `wiki/topics/<konu>.md` olarak kaydetmeyi önerin. Kullanıcı kabul ederse sayfayı yazın, `index.md`'ye ekleyin ve `log.md`'ye `## [YYYY-MM-DD] query | <soru özeti>` kaydı düşün. Kaydedilmeyen soru için log yazılmaz.
