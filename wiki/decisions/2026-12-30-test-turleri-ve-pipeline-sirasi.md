---
tur: karar
durum: aktif
guncelleme: 2027-01-02
tags: [test, yayinlama, backend]
kaynak:
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01.jsonl
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01-3.jsonl
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-02.jsonl
tarih: 2026-12-30
karar_veren: kullanici
yetkili_kaynak: gerekmez
---

# Testler türüne göre ayrılır, pipeline sırayla çalışır

> Sıra Build → Unit → Integration → E2E → AI Agent → Deploy'dur; bir aşama düşerse sonrakiler çalışmaz ve yayın yapılmaz.

## Karar
Kurallar SahaBul-Web'in [AGENTS.md](https://github.com/eneshasanbese/SahaBul-Web/blob/main/AGENTS.md) dosyasındadır.

**Testler** (2026-12-28)
- Klasörler: `unit/`, `integration/`, `e2e/` ve `support/`. Konu klasörleri bunların içinde açılır.
- Spring veya veritabanı açan test integration'dır, açmayan unit'tir; Selenium testleri `e2e/` içindedir.
- Prompt'taki test yolu farklıysa bu düzen geçerlidir; prompt bunun için değiştirilmez.

**Pipeline** (2026-12-30)
- Her aşama ayrı bir iştir ve bir öncekini bekler. Build en baştadır.
- Testsiz aşama eklenmez: E2E ve AI Agent, ilk testleri yazılınca sıradaki yerine girer.
- Yayını yalnız pipeline başlatır; Render'ın kendi otomatik yayını kapalıdır. Bu kural [mimaride](../../docs/03-technical-architecture.md) de yazılıdır.

**Selenium testleri** (2026-12-31)
- Backend'i geçici veritabanı ve sahte e-postayla kendisi açar. Her test boş veritabanı ve yeni bir Chrome ile başlar.
- Öğeler yazısıyla değil `data-testid` adıyla bulunur.
- Düşen testin ekran görüntüsü rapora eklenir.
- Her web ekranının Selenium testi, ekranla aynı işte yazılır (2027-01-01).

## Bağlam
Pipeline 03 uygulanırken kuruldu. Web iskeletiyle gelen ilk düzende React derlemesi unit testleriyle aynı anda çalışıyordu. Kullanıcı bunu ayrı ilk aşama yaptırdı ve sırayı kendisi yazdı. Selenium'un düzenini agent kurdu, kullanıcı 2.1, 2.2 ve 2.3'ü tek tek başlattı.

## Gerekçe
- Test düşerse hatalı sürüm yayına çıkmaz.
- Testler yayındaki backend'e ve veritabanına dokunmaz.
- Kullanıcı sıra için ayrıca gerekçe belirtmedi.

## Vazgeçilen seçenekler
- **React derlemesinin unit testleriyle aynı anda çalışması:** İlk kurulan düzendi.
- **E2E ve AI Agent aşamalarını boş eklemek:** Testsiz aşama zaten hata verir.

## Sonuçlar
- E2E aşaması 2.3, AI Agent aşaması 2.5 ile eklendi; altı aşama da GitHub'da geçti: [[2027-01-01-ai-agent-eksik-testleri-yazar]].
- Web ekranları bitince E2E'de 218, unit ve integration'da 1.433 test vardı.
- 2027-01-02'de unit'te 296, integration'da 1.142, E2E'de 223 test vardı; hepsi geçti. Ardından ajanın iki E2E testi daha alındı.
- E2E aşaması web arayüzünü kendi içinde yeniden derler, çünkü her aşama boş bir bilgisayarda başlar.
- Düşen testin yayını durdurduğu [25 numaralı çalışmada](https://github.com/eneshasanbese/SahaBul-Web/actions/runs/53106803535) görüldü: integration düştü, sonraki aşamalar çalışmadı ve yayındaki sürüm değişmedi. Nedeni: [[arka-plandaki-is-testi-kilitler]].
- İlgisiz dosyanın pipeline'ı başlatmadığı 2027-01-02'de görüldü: kullanıcı yalnız `WEB-PLAN.md`'yi değiştirip gönderdi (`1fe80c1`), çalışma açılmadı. Böylece [03](../../docs/prompts/03-deployment.md)'ün bütün kriterleri kapandı.

## Bağlantılar
- [[acik-kararlar]] — yayın hattı denemelerinin kapandığı liste
- [[sahabul-web]] — SahaBul-Web'in bütün kararları
- [[2026-12-28-selenium-testleri-ayri-projede]] — Selenium'un neden SahaBul-Web'de olduğu
- [[2026-12-28-tek-backend-sahabul-web-deposunda]] — sınanan backend
- [[2026-12-30-web-arayuzu-react-ile]] — Build aşamasının derlediği arayüz
- [[2027-01-01-ai-agent-eksik-testleri-yazar]] — E2E ile Deploy arasındaki aşama
- [[2026-12-19-render-ve-neon-ucretsiz-plan]] — pipeline'ın yayınladığı yer
- [[test-sonucu-saate-ve-internete-bagli-kalmaz]] — bu testlerden çıkan ders
- [[arka-plandaki-is-testi-kilitler]] — pipeline'ı bir kez durduran kilitlenme
- [[yeni-yayin-tarayicida-eski-kalabilir]] — yeşil pipeline'ın göstermediği hata

## Kaynaklar
- Oturum `44d99d9e-9d03-4be6-aa46-a744a2d741d8`, 2026-12-28 22:11 ve 22:16 — test klasörleri ve uygulanması
- Aynı oturum, 2026-12-28 23:41 — pipeline'ın ilk hâli
- Aynı oturum, 2026-12-30 20:32 ve 20:47 — pipeline sırası ve uygulanması
- Aynı oturum, 2026-12-30 23:37 – 2026-12-31 01:09 — Selenium altyapısı, senaryoları ve E2E aşaması
- Aynı oturum, 2026-12-31 20:00 — E2E aşamasının GitHub'da geçmesi
- Aynı oturum, 2027-01-01 10:41 ve 11:37 — düşen integration aşaması ve yayının durması
- Aynı oturum, 2027-01-01 11:38 — ekran testlerinin ekranla birlikte yazılması
- Aynı oturum, 2027-01-01 17:35 — son test sayıları
- Aynı oturum, 2027-01-02 10:35 — kullanıcının son pipeline denemesi
- Aynı oturum, 2027-01-02 14:42 — türlerine göre test sayıları
