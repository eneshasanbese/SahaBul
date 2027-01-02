---
tur: karar
durum: aktif
guncelleme: 2027-01-02
tags: [backend, calisma-duzeni]
kaynak:
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01.jsonl
tarih: 2026-12-28
karar_veren: kullanici
yetkili_kaynak: docs/prompts/RUNBOOK.md
---

# Tek backend vardır, kodu SahaBul-Web deposundadır

> Mobil uygulama ve web arayüzü yayındaki aynı backend'e bağlanır; backend'in kodu, web sayfaları, testler ve pipeline SahaBul-Web'dedir.

## Karar
- **SahaBul-Web:** Backend, web arayüzü, testler ve pipeline.
- **SahaBul (bu depo):** Mobil uygulama, `docs/`, prompt'lar ve wiki.
- **Prompt'lar** kopyalanmaz, aslı bu depoda kalır. Numaralı prompt'larda SahaBul-Web'den söz edilmez.
- **API değişirse** bu depodaki prompt da düzeltilir.
- **Projeyi kuracak yapay zekâ** kod yazmadan önce bir kez sorar: hazır uzak backend mi, kendi backend'imiz mi? Sorunun kuralları, canlı adres ve kaynak kodu bağlantısı [RUNBOOK'tadır](../../docs/prompts/RUNBOOK.md).

## Bağlam
İki ders için iki proje gerekiyordu. Mobil ders online çalışan bir backend, yazılım doğrulama dersi (YDG) testleri ve yayın hattı olan bir Java web uygulaması istiyor. Kullanıcı ayrımın nasıl yapılacağını sordu. Agent, backend'in SahaBul-Web'e kopyalanmasını önerdi. Kullanıcı aynı gün bu yoldan vazgeçtiğini yazıp kararları verdi.

## Gerekçe
Kullanıcı ayrıca gerekçe belirtmedi. Agent, kopyanın eksisini önceden yazmıştı: kopyadan sonra çıkan hata iki yerde düzeltilir.

## Vazgeçilen seçenekler
- **Backend'in kopyası:** SahaBul-Web'in kendi yayını ve veritabanı olacaktı.
- **SahaBul-Web'de yalnız web arayüzü:** O depoda JUnit ile sınanacak Java kodu kalmazdı.
- **Web sayfalarını bu depoya eklemek:** İki ödev tek depoya karışırdı.

## Sonuçlar
- Testler yayındaki backend'e dokunmaz; geçici veritabanıyla koşar: [[2026-12-30-test-turleri-ve-pipeline-sirasi]].
- Bu depodaki `backend/` klasörü, uzak backend seçildiği için boştur.

## Bağlantılar
- [[sahabul-web]] — SahaBul-Web'in bütün kararları
- [[2026-12-28-kod-asamasi-duzeni]] — mobil tarafın uzak backend'le yürümesi
- [[2026-12-18-backend-spring-boot]] — backend'in teknolojisi
- [[2026-12-19-render-ve-neon-ucretsiz-plan]] — backend'in yayınlandığı yer
- [[2026-12-28-selenium-testleri-ayri-projede]] — testlerin SahaBul-Web'de yazılması
- [[2026-12-30-web-arayuzu-react-ile]] — aynı backend'i kullanan web arayüzü
- [[2027-01-02-runbook-durum-tutmaz]] — README'nin backend kodu için bu depoya göndermesi

## Kaynaklar
- Oturum `44d99d9e-9d03-4be6-aa46-a744a2d741d8`, 2026-12-28 18:59 ve 19:02 — kullanıcının sorusu ve üç seçenek
- Aynı oturum, 2026-12-28 21:57 — kullanıcının kararları
- Aynı oturum, 2026-12-28 22:18 — sıranın RUNBOOK'taki cevaba göre seçilmesi
