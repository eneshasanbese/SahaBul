---
tur: karar
durum: aktif
guncelleme: 2027-01-02
tags: [test, yapay-zeka]
kaynak:
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01.jsonl
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01-2.jsonl
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01-3.jsonl
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01-4.jsonl
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-02.jsonl
tarih: 2027-01-01
karar_veren: kullanici
yetkili_kaynak: gerekmez
---

# AI Agent eksik testleri bulur, yazar ve çalıştırır

> Ajan, Gemini ile eksik testleri yazıp yayından önce çalıştırır; geçen testler projeye pull request ile, kullanıcı onaylarsa girer.

## Karar
Akışın ve sınırların tamamı SahaBul-Web'in [WEB-PLAN.md](https://github.com/eneshasanbese/SahaBul-Web/blob/main/WEB-PLAN.md) dosyasındadır.

- **Yeri:** E2E testleri geçtikten sonra, yayından önce çalışır.
- **İşi:** Kaynak kodu, gereksinimleri ve mevcut testleri okur; eksik testleri yazar, derler, çalıştırır ve Türkçe rapor yazar.
- **Servis:** Google Gemini 3.5 Flash-Lite, ücretsiz kullanım. Cevap vermezse veya günlük hakkı biterse yedek model 3.1 Flash-Lite'a geçilir.
- **İlk istek:** Eksik testler backend ve web için iki ayrı istekte aranır. En büyük istek 200 bin tokenı geçerse rapora uyarı yazılır.
- **Tekrar test yazılmaz:** Ajan, test yazmadan önce benzer testlerin koduna bakar; kendi eski testleri de buna dahildir. Davranış zaten sınanıyorsa testi yazmaz, rapora nedenini yazar ve sıradaki eksiğe geçer.
- **Kuralı gerçekten sınayan test:** Prompt, "kural bozulsaydı test düşer miydi?" diye sordurur. Örneğin fiyat filtresi, fiyatı farklı sahalarla sınanır.
- **Sınırlar:** Bir çalışmada en çok 5 test, test başına 1 düzeltme, 50 istek, 15 dakika.
- **Yazabildiği yer:** Yalnız `unit/agent/`, `integration/agent/`, `e2e/agent/` ve `raporlar/`. Kaynak koda, mevcut testlere ve ayarlara dokunamaz. Sınırları prompt'la birlikte program da korur.
- **Düşen test:** Hata testteyse bir kez düzeltilir, olmazsa silinir ve nedeni rapora yazılır. Hata uygulamadaysa loglardan olası neden yazılır ve yayın durur. Yazılan testlerin hiçbiri çalışmazsa da yayın durur.
- **Rapor:** Her çalışma tarih ve saatli yeni bir dosya açar, eskisinin üzerine yazmaz.
- **Projeye giriş:** Pipeline testleri ve raporu ayrı bir dala koyup pull request açar; kullanıcı kabul eder veya kapatır. Kabul edilince pipeline bir kez daha çalışır, ajan o turda yeni test yazmaz. Reddedilen test yeniden önerilmez.
- **JaCoCo:** Testlerin hangi satırları çalıştırdığını raporlar ve ajana ipucu verir. Yüzde hedefi yoktur, yayını durdurmaz.
- **Programın yeri:** `ai-agent/` klasörü; yayınlanan uygulamaya girmez.

**Agent'ın verip kullanıcının onayladığı ayrıntılar:**
- Uygulama hatası sayılması için test iki kez düşmelidir. Ardından iddia, onu çürütmeye çalışan iki ayrı soruda da doğrulanmalıdır; doğrulanmazsa test silinir ve yayın durmaz.
- Test, sınadığı işlemi yapmadan düştüyse veya gereksinime aykırı kod satırı gösterilemiyorsa iddia reddedilir (2027-01-02).
- Ajan internet kesintisini deneyen test yazamaz.
- Bulunan eksiklerin hepsi zaten sınanıyorsa aşama geçer, yayın durmaz.
- Testler bittikten sonra yalnız rapordaki yorum alınamazsa yayın durmaz.
- Ajanın yazdığı testler çalışırken `.env` değerlerinin yerine geçersiz değer görür.

## Bağlam
YDG dersi, testlerden sonra çalışan bir yapay zekâ ajanı istiyor. Agent'ın ilk tasarımında ajan Groq ile web sayfalarını gezip senaryo deniyordu. Kullanıcı kendi tasarımını yazdı: ajan eksik testleri bulup `agent/` klasörlerine yazsın, kaynak koda dokunmasın. Servis, test sayısı ve sınırlar bundan sonra netleşti.

## Gerekçe
- **Testler projede kalır:** Sonraki push'larda da koşar, derste gösterilebilir.
- **Pull request:** Okunmamış test projeye girmez; `main`'e doğrudan yazılırsa kullanıcının sıradaki push'u reddedilir.
- **Gemini:** Groq'un ücretsiz sınırı bütün projeyi okumaya yetmiyordu. Agent'ın bulduğu sınırlar: Groq'ta dakikada 8 bin token, Gemini'de 250 bin. Gemini'nin sayısı bir blogdan alındı, Google yayımlamıyor.
- **İsteği bölmek:** Bütün kodu içeren istek 202 bin tokendı, sınır dakikada 250 bin. Kalan ekranlar eklenince aşılması bekleniyordu. Bölününce en büyük istek 141 bine indi.
- **Yedek model:** Google sınırları her model için ayrı uygular. Yedek model fikri kullanıcınındır.
- **İddiayı yeniden sormak:** İlk sekiz denemenin ikisinde ajan kendi yanlış testini uygulama hatası sandı; biri internet kesintisi testiydi.
- **Mevcut testlerin koduna bakmak:** Ajan eksik ararken testlerin yalnız adlarını görüyordu. [pull request #4](https://github.com/eneshasanbese/SahaBul-Web/pull/4)'teki ödeme testi bu yüzden var olan bir testin aynısıydı. Prompt'a yazmak yetmedi, programa bir adım eklendi.
- **Yüzde hedefi yok:** Ölçümde satırların %99,5'i zaten çalışıyordu. Hedef, işe yaramaz testleri de özendirebilirdi.

## Vazgeçilen seçenekler
- **Ajanın tarayıcıda senaryo denemesi:** Yazdığı testler projede kalmazdı.
- **Groq:** Kullanıcı önce seçti; günlük sınıra sığması için çalışma başına 3 test önerilince bunu az buldu.
- **Ollama:** Kullanıcı istemedi.
- **Claude Haiku:** Ücretliydi.
- **İlk istekten veri sınıflarını ve ayarları çıkarmak:** İstek yalnız 185 bine iniyordu, bölmek daha güvenliydi.
- **Hiçbir test çalışmazsa yayını sürdürmek:** Agent önerdi, kural değişmedi. Ajanın kötü testi yüzünden de durabilir; o zaman yalnız o aşama yeniden çalıştırılır.
- **Testleri doğrudan `main`'e yazmak:** Kullanıcının okumadığı test projeye girerdi.
- **JaCoCo için yüzde hedefi veya %98 alt sınırı:** Kullanıcı sade hâline dönmek istedi.
- **10 test, 2 düzeltme, 60 istek, 30 dakika:** Agent'ın önerisiydi, kullanıcı düşürdü.

## Sonuçlar
- Program ve prompt'lar yazıldı; kendi 79 testi geçiyor. Hazır cevap veren sahte bir sunucuyla denendi, bilerek bozulan iptal kuralını buldu.
- Pipeline aşaması GitHub'da ilk kez 26 numaralı çalışmada geçti.
- Aynı gün beş pull request açtı, toplam 13 test önerdi. Kullanıcı ilk üçünü merge etti. [pull request #4](https://github.com/eneshasanbese/SahaBul-Web/pull/4) ve [pull request #5](https://github.com/eneshasanbese/SahaBul-Web/pull/5) merge edilmeden kapatıldı, yalnız sağlam testleri alındı: ilkinden bir, ikincisinden iki. Uygulama hatası bulmadı.
- #4'teki filtre testi fiyatı hiç sınamıyordu. Yerine, fiyatı iki sınırdan sınayan bir test projeye eklendi.
- Yeni hâliyle ilk çalışması olan 33 numaralı pipeline'da önerdiği 3 testin hiçbiri tekrar değildi. Biri yine zayıftı, bu yüzden alınmadı: [[test-sonucu-saate-ve-internete-bagli-kalmaz]].
- İlk pull request'teki iki test merge edilmeden düzeltildi: biri hafta sonu düşecekti, diğeri kaydın bitmesini beklemiyordu. İki kural ajanın prompt'una eklendi: [[test-sonucu-saate-ve-internete-bagli-kalmaz]].
- #5'ten alınan iki testle koşan 34 numaralı pipeline'ın altı aşaması da geçti. Yalnız ajanın testleri değiştiği için ajan yeni test yazmadı, pull request açmadı.
- **35 numaralı pipeline** (2027-01-02) ajan aşamasında durdu: yazdığı testlerin hiçbiri çalışmadı, uygulamada hata yoktu. Prompt'a iki kural eklendi: listeden seçmeden önce seçeneğin gelmesi beklenir, emin olunmayan kütüphane metodu kullanılmaz. 36'da ajan yeni test eklemedi.
- **37 numaralı pipeline** yanlış bir iddiayla durdu: "oyuncu vazgeçince ilan sahibi telefonunu görmeye devam ediyor" (FR-53). Uygulama doğruydu. Ajan ilan sahibi yerine işletme sahibiyle giriş yapmış, sayfada yanlış numarayı aramış ve vazgeçmeyi onaylamamıştı; test vazgeçme adımına hiç gelmemişti. Aşama yeniden çalıştırılınca geçti.
- Bunun üzerine kullanıcının onayıyla iki kural eklendi: hazırlıkta düşen test uygulama hatası sayılmaz; ilanın sahibinin kim olduğuna ve öğe adındaki numaranın neyin numarası olduğuna bakılır.
- Yeni kurallar gerçek Gemini'yle denendi. Aynı yanlış iddiayı yedek model eski kurallarla 4 seferin 3'ünde kabul etti; son hâliyle iki model de 8'er seferin hepsinde reddetti. Bilerek bozulan kodu iki model de 4'er seferin hepsinde yakaladı. Tek örnekle denendi, ajan başka konuda yine yanılabilir.
- [pull request #6](https://github.com/eneshasanbese/SahaBul-Web/pull/6)'daki iki test (işletme araması ve yol tarifi) kuralları bozularak denendi, ikisi de düştü ve projeye alındı.
- Yedek modele gerçek çalışmada ilk kez 37'de geçildi; ana model cevap vermemişti.
- Ücretsiz kullanımda Google, gönderilen kodu ürünlerini geliştirmek için kullanabilir. Depo herkese açıktır; `.env` gönderilmez.

## Bağlantılar
- [[acik-kararlar]] — ajan maddelerinin kapandığı liste
- [[sahabul-web]] — SahaBul-Web'in bütün kararları
- [[2026-12-30-test-turleri-ve-pipeline-sirasi]] — ajanın çalıştığı pipeline
- [[test-sonucu-saate-ve-internete-bagli-kalmaz]] — ajanın ilk testlerinden çıkan ders
- [[yeni-yayin-tarayicida-eski-kalabilir]] — ajan aşaması durduğu için yayını bekleyen düzeltme
- [[2026-12-28-selenium-testleri-ayri-projede]] — ajanın da ekleyebildiği E2E testleri

## Kaynaklar
- Oturum `44d99d9e-9d03-4be6-aa46-a744a2d741d8`, 2026-12-31 19:58 – 20:00 — Groq seçimi ve ilk tasarım
- Aynı oturum, 2026-12-31 20:11 — kullanıcının tasarımı
- Aynı oturum, 2026-12-31 20:28 – 20:37 — Gemini'ye geçiş
- Aynı oturum, 2026-12-31 20:44 ve 20:46 — düzeltme, rapor ve pull request
- Aynı oturum, 2026-12-31 21:37 – 2027-01-01 01:29 — JaCoCo, ölçüm ve yüzde hedefinden vazgeçilmesi
- Aynı oturum, 2027-01-01 01:32 – 01:47 — merge ve ret, sınırların son hâli
- Aynı oturum, 2027-01-01 01:52 ve 02:07 — raporların ayrı dosya olması, kodun başlatılması
- Aynı oturum, 2027-01-01 02:50 — deneme sonuçları ve agent'ın kararları
- Aynı oturum, 2027-01-01 03:04 — `ai-agent/` klasörünün onaylanması; aynı gün sonraki mesajda üç ayrıntının onaylanması
- Aynı oturum, 2027-01-01 04:07 — sekiz deneme, iddianın yeniden sorulması ve ağ kesme yasağı
- Aynı oturum, 2027-01-01 10:18 ve 10:19 — hiçbir test çalışmazsa yayının durması
- Aynı oturum, 2027-01-01 11:17 – 11:37 — GitHub'daki ilk çalışma, ilk pull request ve düzeltilmesi
- Aynı oturum, 2027-01-01 11:41 – 12:17 — token sınırı, isteğin bölünmesi ve yedek model
- Aynı oturum, 2027-01-01 17:40 — agent'ın iki ayrıntısının onaylanması
- Aynı oturum, 2027-01-01 18:13 – 19:11 — tekrar testin önlenmesi, fiyat testi ve #4'ün kapatılması
- Aynı oturum, 2027-01-01 19:12 – 19:46 — 33 numaralı pipeline, #5'in kapatılması ve agent'ın kararının onaylanması
- Aynı oturum, 2027-01-02 11:34 ve 11:36 — 35'in raporu ve eklenen iki kural
- Aynı oturum, 2027-01-02 13:41 – 14:17 — 37'nin yanlış iddiası, kurallar, Gemini denemesi ve #6
- GitHub Actions, 34 numaralı çalışma, 2027-01-01 20:01 — iki testle geçen pipeline
