---
name: wiki-ingest
description: SahaBul'da biten veya süren bir yapay zekâ oturumunu ya da bir notu proje hafızasına (wiki/) işlemek için kullanılır. Kullanıcı "wiki'ye işle", "kararları kaydet", "bu oturumu kaydet" dediğinde veya karar alınan bir oturumun sonunda uygulanır. Nihai PDD dokümanı veya prompt yazmak için kullanılmaz; o iş pdd-recorder'ındır.
---

# Wiki INGEST

Önce [`wiki/AGENTS.md`](../../../wiki/AGENTS.md) dosyasını okuyun: sayfa formatı, adlandırma ve yasaklar oradadır.

**Girdi:** "bu oturum", "son oturum", oturum kimliği veya dosya yolu. Boşsa `wiki/raw/` altındaki en yeni işlenmemiş dosya alınır; o da yoksa hangi kaynağın işleneceği sorulur.

**Mod:** Varsayılan olarak 3. adımda özet gösterilir ve onay beklenir. Kullanıcı "toplu" veya "sormadan" dediyse beklenmez.

## 1. Kaynağı al

**Claude Code oturumu:** Kayıtlar `~/.claude/projects/<proje-klasörü>/<oturum-kimliği>.jsonl` içindedir. `<proje-klasörü>`, deponun mutlak yolundaki harf ve rakam dışı karakterlerin `-` yapılmış hâlidir (`c:\Projects\SahaBul` → `c--Projects-SahaBul`). Depo başka bir yerden taşındıysa eski yolun klasöründe de oturum vardır: `ls ~/.claude/projects/ | grep -i sahabul`.

```bash
node .agents/skills/wiki-ingest/scripts/oturum-oku.mjs --liste ~/.claude/projects/<proje-klasörü>
grep -rh "^oturum:" wiki/sources/sessions/      # daha önce işlenenler
cp -n ~/.claude/projects/<proje-klasörü>/<id>.jsonl wiki/raw/sessions/<id>.jsonl
```

Aynı oturum işlendikten sonra uzadıysa yeni kopya `<id>.YYYY-MM-DD.jsonl` adıyla alınır ve mevcut özet sayfası güncellenir. Oturum hâlâ açıksa kopya o ana kadarki kısmı içerir; özet sayfasına bunu yazın.

**Başka agent'ın oturumu:** Kayıt dosyası varsa aynı klasöre kopyalayın. Yoksa konuşmanın o anda görebildiğiniz kısmından özet çıkarın, `wiki/raw/sessions/YYYY-MM-DD-<konu>.md` olarak kaydedin ve onu kaynak gösterin; `oturum` alanına bu dosya adını yazın.

**Not:** Kullanıcı dosyayı `wiki/raw/notes/` veya `wiki/raw/docs/` altına koyar; adını ve yerini değiştirmeyin.

`docs/` dosyaları kaynak olarak işlenmez; onlar zaten nihai kaynaktır.

## 2. Oku ve süz

```bash
node .agents/skills/wiki-ingest/scripts/oturum-oku.mjs wiki/raw/sessions/<id>.jsonl              # konuşma
node .agents/skills/wiki-ingest/scripts/oturum-oku.mjs wiki/raw/sessions/<id>.jsonl --sonuclar    # araç sonuçlarıyla
node .agents/skills/wiki-ingest/scripts/oturum-oku.mjs wiki/raw/sessions/<id>.jsonl --tara        # gizli bilgi taraması
```

Çıkarın: kararlar, gerekçeleri, vazgeçilen seçenekler, sonucu değiştiren prompt'lar, sorunlar ve çözümleri, açık kalan konular.

Her karar için **kimin verdiğini** ayırın. "Olur", "bunu yapalım", "kararındayım" kullanıcı kararıdır. Agent'ın önerdiği ama kullanıcının cevaplamadığı şey karar değildir.

Tarama gerçek bir sır bulduysa kullanıcıya satır numarasını söyleyin, değeri tekrarlamayın ve yenilemesini önerin.

## 3. Kullanıcıya göster

En çok beş madde: kararlar, açık konular, dersler, açılacak veya değişecek sayfalar, çelişkiler. Onay gelmeden yazmayın.

## 4. Yaz

1. **Oturum özeti:** `wiki/sources/sessions/YYYY-MM-DD-<konu>.md` (not için `wiki/sources/notes/`).
2. **Kararlar:** Her biri için `wiki/decisions/YYYY-MM-DD-<konu>.md`. Önce `index.md`'de aynı konuda karar var mı bakın; varsa ve değiştiyse eskisini arşivleyip yenisini açın.
   `yetkili_kaynak` için `docs/` içinde arayın: karar orada yazıyorsa dosya yolunu, yazmıyorsa `yok`, uygulamayı etkilemiyorsa `gerekmez` yazın.
3. **Açık konular:** `wiki/topics/acik-kararlar.md`. Bu oturumda kapananları listeden çıkarın.
4. **Dersler:** Tekrarlanabilecek sorun için `wiki/lessons/<konu>.md`.
5. **Konu sayfaları:** Bir konu en az iki karar veya oturumda geçiyorsa `wiki/topics/<konu>.md` açın ya da güncelleyin.
6. **Çelişkiler:** Yeni bilgi `docs/` veya başka bir sayfayla çelişiyorsa `> [!conflict]` ile işaretleyin.
7. **`wiki/index.md`:** satırları, sayfa sayısını ve tarihi güncelleyin.
8. **`wiki/log.md`:** sona ekleyin:
   ```markdown
   ## [YYYY-MM-DD] ingest | <kaynak kısa adı>
   - Kaynak: `<ham yol>`
   - Yeni: `<yol>` …
   - Güncellenen: `<yol>` …
   ```

Küçük bir oturum yalnız bir özet ve bir karar sayfası üretebilir; sayfa sayısını artırmaya çalışmayın.

## 5. Doğrula ve bildir

```bash
node .agents/skills/wiki-lint/scripts/wiki-kontrol.mjs
```

Yeni kırık bağlantı, eksik alan veya gizlilik bulgusu bırakmayın. Kullanıcıya açılan ve güncellenen sayfaları, açık soruları ve **`docs/`'a henüz işlenmemiş kararları** (`yetkili_kaynak: yok`) söyleyin. Bu kararların hangi `docs/` dosyasına girmesi gerektiğini önerin, o dosyayı bu skill içinde değiştirmeyin.
