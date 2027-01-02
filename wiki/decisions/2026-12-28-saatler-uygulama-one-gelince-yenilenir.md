---
tur: karar
durum: aktif
guncelleme: 2026-12-28
tags: [arayuz, takvim, rezervasyon]
kaynak:
  - wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.2026-12-28.jsonl
tarih: 2026-12-28
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Saatler uygulama öne gelince de yenilenir

> Takvim ve Saha sayfası ekrana dönünce ve uygulama öne gelince yenilenir; açık dururken kendiliğinden yenilenmez.

## Karar
Kural [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 8 ve 17'dedir; uygulanışı [16](../../docs/prompts/16-calendar-screen.md) ve [21](../../docs/prompts/21-pitch-screen.md) numaralı prompt'lardadır.

## Bağlam
Ekrana dönünce yenilenme kararlaştırılmıştı. Agent 16'yı yazarken kalanına kendisi karar vermişti, kullanıcı bunu açık konu yaptı. Kod aşaması başlamadan üç seçenek yeniden sunuldu, kullanıcı A'yı seçti.

## Gerekçe
- Telefonu yeniden eline alan kişi güncel saatleri görür.
- Eski saate bakan kişi de aynı saati ikinci kez alamaz, backend reddeder.

## Vazgeçilen seçenekler
- **Açık dururken dakikada bir yenilemek:** Bütün gün açık duran takvim backend'i ve veritabanını uyutmaz, ücretsiz planın aylık sınırı daha çabuk dolabilirdi.
- **Yalnız başka ekrandan dönünce yenilemek:** Uygulamaya geri dönen kişi eski saatleri görürdü.

## Sonuçlar
- Ödeme süresi dolan saat, ekran yenilenene kadar "Ödeme bekliyor" görünür.
- Geçici projede denenince iki hata çıktı, kuralları ve testleri 16 ile 21'e yazıldı:
  - Rezervasyon kaydedilirken uygulama öne gelirse takvim penceresi eski saatlerle kapanıyordu.
  - Bağlantı kopup uygulamaya dönülünce Saha sayfasındaki "Yeniden dene" çalışmayabiliyordu.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[acik-kararlar]] — bu kararla kapanan soru
- [[2026-12-26-saha-saatleri-ve-takvim-ekrani-ayrintilari]] — takvimin diğer ayrıntıları
- [[2026-12-27-arama-odeme-ve-rezervasyon-ayrintilari]] — Saha sayfasının diğer ayrıntıları
- [[2026-12-19-render-ve-neon-ucretsiz-plan]] — aylık sınırın kaynağı
- [[2027-01-01-web-ekranlari-ayrintilari]] — web'de bildirimlerin aynı şekilde yenilenmesi

## Kaynaklar
- Oturum `fb2ea14f-1cce-4689-beab-10ff9b9bcf1e`, 2026-12-28 21:29 — üç seçenek
- Aynı oturum, 2026-12-28 21:30 — "1A 2A"
- Aynı oturum, 2026-12-28 21:43 — dokümanlara işlenmesi ve denemede çıkan iki hata
