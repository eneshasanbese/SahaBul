---
tur: kaynak
durum: beklemede
guncelleme: 2027-01-01
tags: [backend, web, test, yayinlama]
kaynak:
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01.jsonl
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01-2.jsonl
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01-3.jsonl
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01-4.jsonl
oturum: 44d99d9e-9d03-4be6-aa46-a744a2d741d8
ajan: claude-code
---

# SahaBul-Web oturumu

> Backend'in ilk prompt'ları, web arayüzünün ana akışı, Selenium testleri, pipeline ve AI Agent bu oturumda yazıldı.

## Amaç
İki dersin projesini yetiştirecek bir plan yapmak, sonra SahaBul-Web'de backend'i, web arayüzünü, testleri ve yayın hattını sırayla yazmak.

## Ne yapıldı
- **Backend:** 00'ın backend kısmı, 01–03, 06, 08–12, 17–19, 24 ve 26. Kalan backend prompt'ları başka bir hesaptaki oturumda yazıldı.
- **Web arayüzü:** İskelet ve ana akış, [planın](https://github.com/eneshasanbese/SahaBul-Web/blob/main/WEB-PLAN.md) 1.1–1.8 satırları. Kalan ekranlar 3.1–3.10 ile 2027-01-01'de bitti.
- **Testler:** Selenium altyapısı, 36 E2E testi ve pipeline'daki E2E aşaması (2.1–2.3). 3. aşamada her ekranın testi ekranla birlikte yazıldı.
- **AI Agent:** Programı, prompt'ları ve JaCoCo yazıldı (2.4), gerçek Gemini ile denendi ve pipeline'a eklendi (2.5). İlk isteği ikiye bölündü, yedek model eklendi. Aynı gün, zaten sınanan davranışa test yazmaması sağlandı.
- **Yayının durması (2.6):** Düşen integration testi yayını durdurdu, ayrıca deneme gerekmedi.
- Son koşuda 1.433 unit ve integration ile 218 E2E testi geçti. Ajanın kendi testleri son değişiklikten sonra 79 oldu, hepsi geçti.
- **Bu sayfanın kapsamı:** Yalnız depo ayrımı, web, test, pipeline ve ajan kararları işlendi. Backend prompt'larının ayrıntıları kapsam dışında bırakıldı. Kayıt oturum sürerken alındı, 2027-01-01 19:46'ya kadar olan kısmı içerir.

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
| Ajanı gerçek Gemini ile dene | 8 denemenin 3'ünde yanlış yere düştü | Gereksinimin tamamı verildi, iddia iki kez daha soruluyor |
| Pipeline'ı kontrol et, hata satırlarını yapıştır | Testler arası kilitlenme bulundu | Her testten önce arka plandaki işler bekleniyor |
| Testleri ve ajanın prompt'unu düzelt | İki test sağlamlaştı | Gün ve kayıt bekleme kuralları prompt'a girdi |
| Gemini sınırının ekran görüntüsü, "baska gemini modeline geçemez miyiz ?" | Tek isteğin sınırı aşacağı ölçüldü | İstek bölündü, yedek model eklendi |
| Denenmeyen durumu dene, testini yaz (3.6) | Kod doğru çıktı | Yalnız test eklendi |
| Ajanın prompt'unu düzelt, önceki testlerini yeniden eklemesin | Prompt tek başına yetmedi | Programa, benzer testlerin koduna bakan adım eklendi |

## Kararlar
- Kullanıcının verdiği: [[2026-12-28-tek-backend-sahabul-web-deposunda]], [[2026-12-30-web-arayuzu-react-ile]], [[2026-12-30-test-turleri-ve-pipeline-sirasi]], [[2027-01-01-ai-agent-eksik-testleri-yazar]]
- Agent'ın verip kullanıcının onayladığı: [[2027-01-01-web-ekranlari-ayrintilari]] ve ajan sayfasındaki ayrıntılar.

## Sorunlar
- Ödeme testi ara sıra düşüyordu, E2E testleri bazen çok uzun sürüyordu: [[test-sonucu-saate-ve-internete-bagli-kalmaz]].
- Arka plandaki bildirim, sıradaki testin tablo temizliğiyle kilitlendi: [[arka-plandaki-is-testi-kilitler]].
- Ajanın iki testi, sınadığı kural bozulunca da geçti: [[test-sonucu-saate-ve-internete-bagli-kalmaz]].
- Toplu E2E koşusunda 12 test hiç çalışmadan düştü: VS Code, derlenmiş test dosyasının üstüne yazmıştı. Yeniden koşunca geçtiler; sonraki toplu koşular geçici kopyada yapıldı.

## Açık konular
- Yeni web sayfalarının canlıda ve telefonda denenmesi: [[acik-kararlar]].

## Bağlantılar
- [[sahabul-web]] — bu oturumdan çıkan kararların konusu
- [[2026-12-29-mobil-temel-ve-hesap-oturumu]] — aynı günlerde süren mobil oturum
- [[2026-12-28-son-promptlar-oturumu]] — uygulanan prompt'ların bittiği oturum

## Kaynaklar
- Oturum `44d99d9e-9d03-4be6-aa46-a744a2d741d8`, 2026-12-28 18:59 – 2027-01-01 19:46
