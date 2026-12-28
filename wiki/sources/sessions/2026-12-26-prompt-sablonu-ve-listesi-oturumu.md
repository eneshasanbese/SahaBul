---
tur: kaynak
durum: tamamlandi
guncelleme: 2026-12-27
tags: [pdd, calisma-duzeni]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-2.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-26-3.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27-2.jsonl
oturum: 0faeafc0-019f-4ba0-a541-815caabaf35d
ajan: claude-code
---

# Prompt şablonu ve listesi oturumu

> Prompt'ların şablonu ve 40 maddelik sırası belirlendi, ardından 00–31 numaralı prompt'lar yazılıp geçici projede denendi.

## Amaç
Ana dokümanlar bittikten sonra `docs/prompts/` için sabit bir şablon belirlemek ve yazılacak prompt'ları sıralamak; sonra prompt'ları bu sırayla yazmak.

## Ne yapıldı
- [TEMPLATE.md](../../../docs/prompts/TEMPLATE.md) 10 bölümle yazıldı; `pdd-recorder` içindeki eski şablon kaldırılıp bu dosyaya bağlandı.
- Altı ana doküman baştan sona okundu, [RUNBOOK.md](../../../docs/prompts/RUNBOOK.md) 40 prompt'la yazıldı. Gereksinim ve ekran kapsamı script'le kontrol edildi.
- [AGENTS.md](../../../AGENTS.md)'ye "Prompt listesi" bölümü eklendi: sıra, kapsam, biçim, durum ve değişiklik kuralları.
- [Mimaride](../../../docs/03-technical-architecture.md) kalan eski 90 saniyelik bekleme süresi kaldırıldı; süre artık tek yerde yazıyor.
- Ekran 4 ve FR-67 iki adımlı davete göre yeniden yazıldı.
- 00–31 numaralı prompt'lar yazıldı; [RUNBOOK](../../../docs/prompts/RUNBOOK.md)'ta "Yazıldı" durumundadır. Eksik çıkan kurallar ana dokümanlara işlendi.
- Hataya açık parçalar depo dışında geçici bir projede kurulup denendi. `backend/` ve `mobile/` boş kaldı.
- 13–31'de ayrıca kurallar bilerek bozulup testlerin bunu yakaladığı görüldü.
- Render, gerçek telefon, gerçek e-posta ve Firebase bildirimi denenmedi.
- Commit yapılmadı. Kayıt oturum sürerken altı kez alındı; sonuncusu 13–31 özetinin onaylandığı ana kadar olan kısmı içerir.

## Önemli prompt'lar ve sonuçları
| İstenen | Çıkan | Yapılan düzeltme |
|---|---|---|
| Prompt'lar için sabit şablon; eksik alan varsa öner | Skill'deki eski şablon bulundu, 10 bölümlük yenisi önerildi | Kullanıcı Çıktılar'dan test sonuçlarını ve sapma listesini çıkarttı, kalanı onayladı |
| Dokümanları oku, sıralı listeyi çıkar, projede tut, agent'ı ona baktır | 40 prompt'luk liste, AGENTS.md kuralları, dokümanlarda iki boşluk | Kullanıcı listeyi onayladı; davet ekranını iki adımlı yaptırdı |
| 00 numaralı prompt'u yaz | Prompt yazıldı; agent sonra kodunu yazmayı önerdi | Kullanıcı önce bütün prompt'ların yazılacağını söyledi, kural AGENTS.md'ye girdi |
| Giriş engeli yazılarını ekle, 06'yı yaz | Agent, onaylanan kilit yazısında açık buldu ve sordu | Kilit yazısı her denemede çıkacak biçimde değişti |
| 07'yi yaz | Dört hesap ekranı; 06'daki bir adresin gereksiz olduğu çıktı | 06'dan adres kaldırıldı; 04 ve 05'in testleri düzeltildi |
| 08'i yaz | Bildirimin ne zaman okunmuş sayılacağı dokümanda yoktu | Kullanıcı "Dokununca + Tümünü okundu say" seçeneğini seçti |
| 12'yi yaz | Yayında olmayan sahaya telefon rezervasyonu girilebiliyordu | Kullanıcı düzelttirdi; FR-30 ve prompt değişti |
| 15'i yaz | Aynı tarihe ikinci değişiklik ilkini geri alıyordu; agent sordu | Liste seçilen tarihte geçerli saatleri gösterecek biçimde değişti |
| 16 ve 18'i yaz | Agent takvimin yenilenmesine ve ödeme beklerken başlayan maça kendisi karar verdi | Kullanıcı ikisini de açık konu olarak bıraktı; kurallar `docs/`'tan çıkarıldı |
| 23'ü yaz | Süren maçta 3 saat notu görünüyordu | Kullanıcı ayrı yazı istedi; 19'daki cevaba alan eklendi |
| 30'u yaz | Davet kabul edilemeyince ne görüneceği yazmıyordu | Agent önce sordu, kullanıcı iki öneriyi seçti |
| 30 ve 31 bitti | Tek e-posta gitmezse davet hiç kaydedilmiyordu | Kullanıcı değiştirdi; `code_sent_at` alanı eklendi |

## Kararlar
- [[2026-12-26-prompt-sablonu]]
- [[2026-12-26-prompt-sirasi]]
- [[2026-12-26-davet-ekrani-iki-adim]]
- [[2026-12-26-once-promptlar-sonra-kod]]
- [[2026-12-26-giris-engeli-yazilari]]
- [[2026-12-26-bildirim-okundu-kurali]]
- [[2026-12-26-calisma-saati-gecis-gunu]]
- [[2026-12-26-yayinda-olmayan-sahaya-telefon-rezervasyonu]]
- Agent'ın verip kullanıcının topluca onayladıkları: [[2026-12-26-hesap-ve-oturum-ayrintilari]], [[2026-12-26-isletme-saha-ve-takvim-ayrintilari]], [[2026-12-26-teknik-altyapi-ayrintilari]]
- 13–31'de kullanıcının verdikleri: [[2026-12-26-calisma-saatleri-secilen-tarihe-gore]], [[2026-12-27-suren-mac-yazisi]], [[2026-12-27-davet-kabul-engelleri]], [[2026-12-27-kodu-gitmeyen-davetli]]
- 13–31'de agent'ın verip kullanıcının topluca onayladıkları: [[2026-12-26-saha-saatleri-ve-takvim-ekrani-ayrintilari]], [[2026-12-27-isletme-ve-saha-ekranlari-ayrintilari]], [[2026-12-27-arama-odeme-ve-rezervasyon-ayrintilari]], [[2026-12-27-degerlendirme-ve-ilan-ayrintilari]], [[2026-12-27-davet-ve-calisan-ayrintilari]]

## Sorunlar
- Bekleme süresi 3 dakikaya çıkarılırken mimarinin 12. bölümünde 90 saniye kalmıştı. Aynı türden sorun: [[dokuman-tutarlilik-kontrolu]].
- Denemeler, dokümandan okununca görünmeyen hatalar buldu: [[prompt-yazarken-gecici-projede-denenir]], [[turkce-dil-ayari-kutuphaneyi-bozar]].
- 13 prompt boyunca ingest yapılmadı, kararlar birikti. Kullanıcı sorunca fark edildi. 13–31'de agent her prompt'ta önerdi, ingest yine sonda yapıldı.
- Agent birçok ürün kararını önce sormadan verip sonradan bildirdi; [AGENTS.md](../../../AGENTS.md) açık kararın önce sorulmasını ister. Kullanıcı hepsini 2026-12-27'de onayladı.

## Açık konular
- Ödeme beklerken maçın başlaması ve açık duran saatlerin kendiliğinden yenilenmesi: [[acik-kararlar]].
- Yayında ve gerçek telefonda denenecekler aynı sayfadadır.
- Sıradaki prompt 32 numaralıdır; kullanıcı yeni sohbette devam edecek.

## Bağlantılar
- [[arayuz]] — davet ekranı kararının konusu
- [[2026-12-25-oyuncu-ekranlari-oturumu]] — önceki oturum, arayüzün bitişi
- [[2026-12-28-son-promptlar-oturumu]] — sonraki oturum, 32–39 numaralı prompt'lar

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 11:51 – 18:28 (00–12) ve 18:34 – 2026-12-27 16:25 (13–31)
