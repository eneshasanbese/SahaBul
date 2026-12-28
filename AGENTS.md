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
README.md          uygulamanın tanıtımı, APK ve doküman bağlantıları
mobile/            Flutter uygulaması
backend/           Spring Boot API; yalnız kendi backend'imizi kurarken kullanılır, uzak backend seçildiyse boş kalır
docs/              Nihai PDD dokümanları
  01-project-overview.md            konu, kullanıcılar, kapsam
  02-functional-requirements.md     numaralı gereksinimler (FR-01, FR-02 …)
  03-technical-architecture.md      teknoloji, sürümler, klasörler, API kuralları, yayınlama
  04-database-design.md             tablolar, alanlar, ilişkiler
  05-ui-ux-guidelines.md            ekranlar, navigasyon, görsel kurallar
  06-authentication-authorization.md  oturum, roller, yetki tablosu
  prompts/NN-<konu>.md              yapay zekâya verilecek YAP komutu, uygulama sırasıyla
  prompts/TEMPLATE.md               bütün prompt'ların şablonu
  prompts/RUNBOOK.md                prompt'ların sıralı listesi ve durumu; projeyi sıfırdan kurma rehberi
wiki/              Proje hafızası → wiki/AGENTS.md
.agents/skills/    Bütün agent'ların ortak skill'leri
.claude/commands/  Claude Code komutları; skill'i okutan ince sarmalayıcılar
```

`docs/` dosyaları gerektikçe oluşturulur; haritada adı geçen dosya henüz yazılmamış olabilir.

## Çalışma sırası

Proje iki aşamada yürür:

1. **Prompt aşaması:** Listedeki bütün prompt'lar sırayla yazılır. Bu aşamada `backend/` ve `mobile/` içine kod yazılmaz ve kod yazmak önerilmez.
2. **Kod aşaması:** Listede "Yazılacak" satır kalmayınca ve kullanıcı başlatınca, prompt'lar [Sıra kuralına](#prompt-listesi) göre uygulanır.

Prompt yazarken bir bilgiyi denemek gerekirse deneme proje klasörünün dışında, geçici bir klasörde yapılır.

Prompt aşamasında 1, 2 ve 6. adımlar, kod aşamasında 3–6. adımlar uygulanır:

1. **Gereksinim:** Kuralı kullanıcıyla netleştirip ilgili `docs/` dosyasına yazın. Maddeler numaralı ve test edilebilir olur.
2. **Prompt:** Sıradaki `docs/prompts/NN-<konu>.md` dosyasını [aşağıdaki kurallarla](#prompt-listesi) yazın.
3. **Kod:** Prompt'u uygulayın.
4. **Test:** Kabul kriterlerini çalıştırarak doğrulayın.
5. **Eşitleme:** Modül bitince `pdd-recorder` ile prompt'u kodun son hâline eşitleyin.
6. **Hafıza:** Karar alınan veya sorun çözülen oturumun sonunda kullanıcıya `wiki-ingest` önerin.

Çıktı istenen gibi değilse önce nedenini bulun. Doküman eksikse önce dokümanı, sonra kodu düzeltin. Doküman doğruysa yalnız kodu düzeltin. Düzeltme yalnız sohbette kalmaz.

## Prompt listesi

Hangi prompt'un ne zaman yazılacağı ve neyi kapsadığı [`docs/prompts/RUNBOOK.md`](docs/prompts/RUNBOOK.md) dosyasındadır. Bir prompt'u yazmadan, değiştirmeden veya uygulamadan önce her seferinde bu dosyayı okuyun.

- **Sıra:** Prompt aşamasında sıradaki, durumu "Yazılacak" olan ilk satırdır. Kod aşamasında sıradaki, [RUNBOOK'taki backend sorusunun](docs/prompts/RUNBOOK.md#önce-sor-hangi-backend) cevabına göre seçilir; cevap yoksa önce soru sorulur. Kullanıcı istemeden sıra atlanmaz.
  - **Uzak backend:** Backend prompt'ları ile 00 ve 39'un backend kısımları atlanır. Sıradaki, durumu "Yazıldı" olan ilk mobil prompt'tur. 00 ve 39'un mobil kısımları da bu sıradadır: durum "Backend uygulandı" ise mobil kısım hâlâ yapılacaktır, "Mobil uygulandı" ise satır bitmiştir.
  - **Kendi backend'imiz:** Sıradaki, durumu "Yazıldı" olan ilk satırdır. Yalnız bir kısmı uygulanmış 00 veya 39 da bitmemiş sayılır.
- **Kapsam:** Prompt yalnız kendi satırındaki işi, ekranları ve gereksinimleri kapsar. Birden çok prompt'a yayılan işte "Birden çok prompt'a bölünen işler" tablosuna uyulur.
- **Biçim:** Bütün prompt'lar [`TEMPLATE.md`](docs/prompts/TEMPLATE.md) şablonuyla yazılır.
- **Deneme:** Prompt'taki iş geçici klasörde kurulup test edilir. Testler geçince önemli kurallar bilerek tek tek bozulur; testlerin yakalamadığı kural için test güçlendirilir.
- **Durum:** Dosya yazılınca satır "Yazıldı", kodu bitip kabul kriterleri geçince "Uygulandı" yapılır; yalnız bir kısmı biten 00 ve 39'a ne yazılacağı RUNBOOK'tadır. Teslimden önce Durum sütunu ve açıklaması kaldırılır.
- **Değişiklik:** Prompt eklemek, bölmek, birleştirmek veya sırasını değiştirmek için önce kullanıcıya sorulur, sonra tablo güncellenir. Tabloda olmayan prompt dosyası açılmaz.

### Teslim mesajı

Prompt bitince kullanıcıya sade Türkçeyle, kısa bir mesaj yazılır. Bölümler bu sıradadır; içeriği olmayan bölüm yazılmaz:

1. "Hedef okuyucu: …" satırı
2. Dosyanın bağlantısı, listedeki durumu ve neyi kapsadığı
3. **Deneme:** neyle denendiği, kaç testin geçtiği, kaç kuralın bozulduğu ve kaçının ilk seferde yakalanmadığı, neyin denenmediği
4. **Benim verdiğim kararlar** (uymayan varsa söyle): her karar kalın başlıklı tek madde, yanında yazıldığı dokümanın bağlantısı. Önemli ürün kararı burada bildirilmez, prompt yazılmadan önce sorulur.
5. **Önceki prompt'larda değişenler**
6. **Hâlâ açık** konular
7. Commit durumu ve kararları henüz wiki'de olmayan prompt'lar
8. Sıradaki prompt ve kapsamı. Mesaj, ona geçilsin mi diye tek soruyla biter.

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
- Parola, token, API anahtarı ve bağlantı bilgisi depoya yazılmaz; ortam değişkeninin yalnız adı yazılır. Canlı backend'in adresi bunun dışındadır, RUNBOOK'ta durur.
- Örnek ve test verilerinde gerçek kişi bilgisi kullanılmaz.
- Commit ve push yalnız kullanıcı istediğinde yapılır.
- Kullanıcıyla ve dokümanlarda dil Türkçedir.
