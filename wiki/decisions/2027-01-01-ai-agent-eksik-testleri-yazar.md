---
tur: karar
durum: aktif
guncelleme: 2027-01-01
tags: [test, yapay-zeka]
kaynak:
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01.jsonl
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01-2.jsonl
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
- **Servis:** Google Gemini 3.5 Flash-Lite, ücretsiz kullanım.
- **Sınırlar:** Bir çalışmada en çok 5 test, test başına 1 düzeltme, 50 istek, 15 dakika.
- **Yazabildiği yer:** Yalnız `unit/agent/`, `integration/agent/`, `e2e/agent/` ve `raporlar/`. Kaynak koda, mevcut testlere ve ayarlara dokunamaz. Sınırları prompt'la birlikte program da korur.
- **Düşen test:** Hata testteyse bir kez düzeltilir, olmazsa silinir ve nedeni rapora yazılır. Hata uygulamadaysa loglardan olası neden yazılır ve yayın durur.
- **Rapor:** Her çalışma tarih ve saatli yeni bir dosya açar, eskisinin üzerine yazmaz.
- **Projeye giriş:** Pipeline testleri ve raporu ayrı bir dala koyup pull request açar; kullanıcı kabul eder veya kapatır. Kabul edilince pipeline bir kez daha çalışır, ajan o turda yeni test yazmaz. Reddedilen test yeniden önerilmez.
- **JaCoCo:** Testlerin hangi satırları çalıştırdığını raporlar ve ajana ipucu verir. Yüzde hedefi yoktur, yayını durdurmaz.
- **Programın yeri:** `ai-agent/` klasörü; yayınlanan uygulamaya girmez.

**Agent'ın verip kullanıcının onayladığı ayrıntılar:**
- Uygulama hatası sayılması için test iki kez düşmelidir.
- Testler bittikten sonra yalnız rapordaki yorum alınamazsa yayın durmaz.
- Ajanın yazdığı testler çalışırken `.env` değerlerinin yerine geçersiz değer görür.

## Bağlam
YDG dersi, testlerden sonra çalışan bir yapay zekâ ajanı istiyor. Agent'ın ilk tasarımında ajan Groq ile web sayfalarını gezip senaryo deniyordu. Kullanıcı kendi tasarımını yazdı: ajan eksik testleri bulup `agent/` klasörlerine yazsın, kaynak koda dokunmasın. Servis, test sayısı ve sınırlar bundan sonra netleşti.

## Gerekçe
- **Testler projede kalır:** Sonraki push'larda da koşar, derste gösterilebilir.
- **Pull request:** Okunmamış test projeye girmez; `main`'e doğrudan yazılırsa kullanıcının sıradaki push'u reddedilir.
- **Gemini:** Groq'un ücretsiz sınırı bütün projeyi okumaya yetmiyordu. Agent'ın bulduğu sınırlar: Groq'ta dakikada 8 bin token, Gemini'de 250 bin. Gemini'nin sayısı bir blogdan alındı, Google yayımlamıyor.
- **Yüzde hedefi yok:** Ölçümde satırların %99,5'i zaten çalışıyordu. Hedef, işe yaramaz testleri de özendirebilirdi.

## Vazgeçilen seçenekler
- **Ajanın tarayıcıda senaryo denemesi:** Yazdığı testler projede kalmazdı.
- **Groq:** Kullanıcı önce seçti; günlük sınıra sığması için çalışma başına 3 test önerilince bunu az buldu.
- **Ollama:** Kullanıcı istemedi.
- **Claude Haiku:** Ücretliydi.
- **Testleri doğrudan `main`'e yazmak:** Kullanıcının okumadığı test projeye girerdi.
- **JaCoCo için yüzde hedefi veya %98 alt sınırı:** Kullanıcı sade hâline dönmek istedi.
- **10 test, 2 düzeltme, 60 istek, 30 dakika:** Agent'ın önerisiydi, kullanıcı düşürdü.

## Sonuçlar
- Program ve prompt'lar yazıldı; kendi 70 testi geçiyor. Hazır cevap veren sahte bir sunucuyla denendi, bilerek bozulan iptal kuralını buldu.
- Gerçek Gemini ile 8 kez denendi; iki denemede kendi yanlış testini uygulama hatası sandı. Bunun üzerine ajana gereksinimin tamamı verildi ve agent önerisiyle, iddianın iki ayrı soruda da doğrulanması şartı eklendi. Kullanıcı bu şartı henüz onaylamadı.
- Pipeline aşaması yazıldı, GitHub'da henüz çalışmadı: [[acik-kararlar]].
- Ücretsiz kullanımda Google, gönderilen kodu ürünlerini geliştirmek için kullanabilir. Depo herkese açıktır; `.env` gönderilmez.

## Bağlantılar
- [[sahabul-web]] — SahaBul-Web'in bütün kararları
- [[2026-12-30-test-turleri-ve-pipeline-sirasi]] — ajanın gireceği pipeline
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
