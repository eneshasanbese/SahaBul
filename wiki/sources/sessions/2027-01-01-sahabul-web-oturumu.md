---
tur: kaynak
durum: beklemede
guncelleme: 2027-01-01
tags: [backend, web, test, yayinlama]
kaynak:
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01.jsonl
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01-2.jsonl
oturum: 44d99d9e-9d03-4be6-aa46-a744a2d741d8
ajan: claude-code
---

# SahaBul-Web oturumu

> Backend'in ilk prompt'ları, web arayüzünün ana akışı, Selenium testleri, pipeline ve AI Agent bu oturumda yazıldı.

## Amaç
İki dersin projesini yetiştirecek bir plan yapmak, sonra SahaBul-Web'de backend'i, web arayüzünü, testleri ve yayın hattını sırayla yazmak.

## Ne yapıldı
- **Backend:** 00'ın backend kısmı, 01–03, 06, 08–12, 17–19, 24 ve 26. Kalan backend prompt'ları başka bir hesaptaki oturumda yazıldı.
- **Web arayüzü:** İskelet ve ana akış, [planın](https://github.com/eneshasanbese/SahaBul-Web/blob/main/WEB-PLAN.md) 1.1–1.8 satırları.
- **Testler:** Selenium altyapısı, 36 E2E testi ve pipeline'daki E2E aşaması (2.1–2.3).
- **AI Agent:** Programı, prompt'ları ve JaCoCo yazıldı (2.4). Gerçek Gemini ile denenmediği için "Yapılıyor" duruyor.
- Son koşuda 1.432 unit ve integration, 36 E2E ve ajanın kendi 65 testi geçti.
- **Bu sayfanın kapsamı:** Yalnız depo ayrımı, web, test, pipeline ve ajan kararları işlendi. Backend prompt'larının ayrıntıları kapsam dışında bırakıldı. Kayıt oturum sürerken alındı, 2027-01-01 03:05'e kadar olan kısmı içerir.

## Önemli prompt'lar ve sonuçları
| İstenen | Çıkan | Yapılan düzeltme |
|---|---|---|
| İki projeyi 6 günde bitirecek yol haritası | Backend'in kopyalanması önerisi | Kullanıcı vazgeçti: tek backend, SahaBul-Web'de |
| Testleri türüne göre ayır | `unit`, `integration`, `e2e`, `support` klasörleri | Ayrım artık etikete değil klasöre bağlı |
| "neden 5-6 sayfa ?" | 24 ekranın hepsi hedef oldu | Sıra WEB-PLAN.md'ye yazıldı |
| İskelete başla | React kodu `backend/web/` içinde | Kullanıcı istedi, `web/` dışarı taşındı |
| Pipeline sırasını düzelt | Build ayrı ilk aşama | Gerekmedi |
| 2.4'e başla | Groq ile sayfaları gezen ajan tasarımı | Kullanıcının tasarımı: eksik testleri yazan ajan |
| "3 test gözüme az geldi" | Gemini önerisi | Groq'tan vazgeçildi; sınır sonra 5 test oldu |
| JaCoCo'yu ajana bağla, yüzde hedefi koy | Oran %99,5 çıktı | Hedef kaldırıldı, yalnız rapor ve ipucu kaldı |

## Kararlar
- Kullanıcının verdiği: [[2026-12-28-tek-backend-sahabul-web-deposunda]], [[2026-12-30-web-arayuzu-react-ile]], [[2026-12-30-test-turleri-ve-pipeline-sirasi]], [[2027-01-01-ai-agent-eksik-testleri-yazar]]
- Agent'ın verip kullanıcının onayladığı üç ayrıntı son sayfada yazılıdır.

## Sorunlar
- Ödeme testi ara sıra düşüyordu, E2E testleri bazen çok uzun sürüyordu: [[test-sonucu-saate-ve-internete-bagli-kalmaz]].
- Ajanın ilk prompt'u bütün kaynak kodu içerdiği için büyük; Gemini'nin dakikalık sınırına sığıp sığmadığı gerçek denemede görülecek.

## Açık konular
- Ajanın gerçek denemesi, pipeline aşaması, yayını durdurma denemesi ve kalan 15 ekran: [[acik-kararlar]].

## Bağlantılar
- [[sahabul-web]] — bu oturumdan çıkan kararların konusu
- [[2026-12-29-mobil-temel-ve-hesap-oturumu]] — aynı günlerde süren mobil oturum
- [[2026-12-28-son-promptlar-oturumu]] — uygulanan prompt'ların bittiği oturum

## Kaynaklar
- Oturum `44d99d9e-9d03-4be6-aa46-a744a2d741d8`, 2026-12-28 18:59 – 2027-01-01 03:05
