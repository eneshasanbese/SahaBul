# SahaBul — Agent Talimatları

Bu dosya projedeki bütün code agent'lar (Claude Code, Codex, Cursor, Gemini CLI, Copilot vb.) için **tek talimat kaynağıdır**. `CLAUDE.md` ve `GEMINI.md` yalnız bu dosyayı içe aktarır; kuralı oraya değil buraya yazın.

## Proje

SahaBul, mobil programlama dersinin dönem projesidir ve **PDD (Prompt Driven Development)** ile geliştirilir. Mobil uygulama Flutter, backend Spring Boot'tur.

Uygulamanın konusu, rolleri ve kapsamı `docs/` altındadır. Bir konu `docs/` içinde yazmıyorsa henüz kararlaştırılmamıştır: tahmin etmeyin, kullanıcıya sorun.

**Ders gereksinimleri** (her karar bunları karşılamalıdır):

- En az 15 anlamlı ve ilişkili tablo, en az 15 farklı ekran
- Online çalışan gerçek backend; mock veya yalnız cihazda duran veri kabul edilmez
- Kayıt, giriş, çıkış ve oturum yönetimi
- Birden çok rol; yetki işlem bazında ve **backend'de de** uygulanır, buton gizlemek yetmez
- Ekranlarda loading, error ve empty durumları; farklı ekran boyutlarına uyum
- Android veya iOS'ta çalışan uygulama
- Gereksinim → prompt → kod → test zincirinin dokümanlardan izlenebilmesi

## Nihai karar ile hafıza ayrıdır

| | `docs/` | `wiki/` |
|---|---|---|
| Ne tutar | **Nihai** gereksinim, mimari, veri modeli ve prompt'lar | Sohbetlerde verilen kararlar, gerekçeleri, vazgeçilen seçenekler, dersler |
| Kimin için | Projeyi ilk kez gören kişi ve onun yapay zekâsı | Proje üzerinde çalışmaya devam eden kişi ve agent'lar |
| Nasıl yazılır | Geçmiş anlatılmaz; baştan yazılmış tek şartname gibi | Tarihli ve kaynaklı; "neden böyle oldu" anlatılır |
| Çelişkide | **Geçerli olan budur** | Düzeltilir veya işaretlenir |

- `docs/` tek başına yeterli olmalıdır: projeyi yeniden kuracak kişinin `wiki/`'yi okuması gerekmez. `docs/` içinden `wiki/`'ye bağlantı verilmez.
- Uygulamayı etkileyen bir karar yalnız `wiki/`'de kalırsa iş bitmemiştir; `docs/`'a da işlenir.
- Aynı kural iki dokümanda tekrar yazılmaz; bir yerde yazılır, diğerinden bağlantı verilir.

## Depo haritası

```text
mobile/            Flutter uygulaması
backend/           Spring Boot API
docs/              Nihai PDD dokümanları
  01-project-overview.md            konu, kullanıcılar, kapsam
  02-functional-requirements.md     numaralı gereksinimler (FR-01, FR-02 …)
  03-technical-architecture.md      teknoloji, sürümler, klasörler, API kuralları, yayınlama
  04-database-design.md             tablolar, alanlar, ilişkiler
  05-ui-ux-guidelines.md            ekranlar, navigasyon, görsel kurallar
  06-authentication-authorization.md  oturum, roller, yetki tablosu
  modules/<modül>.md                modülün NE yapacağı
  prompts/NN-<konu>.md              yapay zekâya verilecek YAP komutu, uygulama sırasıyla
  prompts/RUNBOOK.md                projeyi sıfırdan kurma rehberi
wiki/              Proje hafızası → wiki/AGENTS.md
.agents/skills/    Bütün agent'ların ortak skill'leri
.claude/commands/  Claude Code komutları; skill'i okutan ince sarmalayıcılar
```

`docs/` dosyaları gerektikçe oluşturulur; haritada adı geçen dosya henüz yazılmamış olabilir.

## Çalışma sırası

1. **Gereksinim:** Kuralı kullanıcıyla netleştirip ilgili `docs/` dosyasına yazın. Maddeler numaralı ve test edilebilir olur.
2. **Prompt:** `docs/prompts/NN-<konu>.md` taslağını yazın.
3. **Kod:** Prompt'u uygulayın.
4. **Test:** Kabul kriterlerini çalıştırarak doğrulayın.
5. **Eşitleme:** Modül bitince `pdd-recorder` ile prompt'u kodun son hâline eşitleyin.
6. **Hafıza:** Karar alınan veya sorun çözülen oturumun sonunda kullanıcıya `wiki-ingest` önerin.

Çıktı istenen gibi değilse önce nedenini bulun. Doküman eksikse önce dokümanı, sonra kodu düzeltin. Doküman doğruysa yalnız kodu düzeltin. Düzeltme yalnız sohbette kalmaz.

## Skill'ler

Skill'ler `.agents/skills/<ad>/SKILL.md` içindedir. Aşağıdaki durumlardan biri oluştuğunda ilgili dosyayı okuyup adımlarını uygulayın. Claude Code'da aynı adla slash komutu da vardır (`/wiki-ingest` gibi).

| Skill | Ne zaman |
|---|---|
| [`pdd-recorder`](.agents/skills/pdd-recorder/SKILL.md) | Modül veya özellik bittiğinde; "pdd kaydet", "promptu derle" dendiğinde. `docs/`'a yazar |
| [`wiki-ingest`](.agents/skills/wiki-ingest/SKILL.md) | Biten oturumu veya notu hafızaya alırken; "kararları kaydet", "wiki'ye işle" dendiğinde. `wiki/`'ye yazar |
| [`wiki-query`](.agents/skills/wiki-query/SKILL.md) | "Neden böyle yapmıştık?", "nerede kaldık?" gibi geçmişe dair sorularda |
| [`wiki-lint`](.agents/skills/wiki-lint/SKILL.md) | Teslimden önce ve birkaç ingest'te bir; wiki ile `docs/` uyumunu kontrol ederken |

Yeni skill `.agents/skills/<ad>/SKILL.md` olarak eklenir; bu tabloya satırı ve `.claude/commands/<ad>.md` sarmalayıcısı da eklenir.

## Genel kurallar

- Açık bir ürün veya teknoloji kararını kendiniz vermeyin; seçenekleri kısaca sunup kullanıcıya sorun.
- Parola, token, API anahtarı ve bağlantı bilgisi depoya yazılmaz; ortam değişkeninin yalnız adı yazılır.
- Örnek ve test verilerinde gerçek kişi bilgisi kullanılmaz.
- Commit ve push yalnız kullanıcı istediğinde yapılır.
- Kullanıcıyla ve dokümanlarda dil Türkçedir.
