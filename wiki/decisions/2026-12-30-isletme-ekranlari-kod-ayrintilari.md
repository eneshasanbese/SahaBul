---
tur: karar
durum: aktif
guncelleme: 2026-12-30
tags: [isletme, takvim, mobil]
kaynak:
  - wiki/raw/sessions/cade9c1d-c0db-4df9-9ae8-5a7c838e5243.2026-12-30.jsonl
tarih: 2026-12-30
karar_veren: kullanici
yetkili_kaynak: docs/prompts/15-pitch-hours-prices-screens.md
---

# İşletme ekranlarının kod yazılırken netleşen ayrıntıları

> Yalnız bakılan gün değişmiş sayılmaz, kısa ekranda takvimin saatlerine yer ayrılır, askıda hata şeridi çıkmaz.

## Karar
Ayrıntı [05](../../docs/prompts/05-mobile-components.md), [14](../../docs/prompts/14-pitch-screens.md), [15](../../docs/prompts/15-pitch-hours-prices-screens.md) ve [16](../../docs/prompts/16-calendar-screen.md) numaralı prompt'lardadır.

- **Uzun pencere başlığı** pencerenin en çok %40'ını kaplar, sığmazsa kendi içinde kayar ([docs/05](../../docs/05-ui-ux-guidelines.md)).
- **Liste kaydırılınca** klavye kapanır.
- **İşletme sahibi askıdaysa** çalışanın işlemi hata şeridi göstermez, askı görünümü açılır.
- **Bakılıp "Tamam" denen gün** değişmiş sayılmaz. Tarih değişince günlerin altındaki hata da kalkar.
- **Kısa ekranda çalışma saatleri:** Sayfa, 7 günün altındaki hata yazısına kayar.
- **Kısa ekranda takvim:** Gün özetine ve saatlere en az 160 yükseklik kalır ([docs/05](../../docs/05-ui-ux-guidelines.md), Ekran 17).
- **Takvimde sahalar yüklenirken** gün seçilebilir; seçilen gün saklanır.
- **Kaydetme kodu** Saha düzenle'nin üç sekmesinde aynı yapıdadır.

## Bağlam
İlk üç kararı önceki mobil oturum prompt'lara yazmıştı, bu oturumda kullanıcıya bildirildi. Diğerlerini agent kod yazarken verdi. Kullanıcı hepsini özet olarak görüp onayladı.

## Gerekçe
- Bakılan gün değişmiş sayılsaydı, sonradan ileri bir tarih seçilince o gün fark edilmeden eski saatiyle kaydedilirdi.
- Tarih değişince listedeki saatler de değişir, eski hata yanlış kalabilirdi.
- Küçük telefonda askı kutusu varken takvimin saatlerine yer kalmıyordu.

## Vazgeçilen seçenekler
- **Çalışma saatlerini ayrı bir yapıyla kaydetmek:** Prompt böyle yazıyordu; üç sekme aynı olsun diye değişti.

## Sonuçlar
- 15 ve 16 numaralı prompt'lar kodla eşitlendi, 16'nın kısa ekran düzeni 20'de ortak parça oldu: [[2026-12-30-oyuncu-ekranlari-kod-ayrintilari]].

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-27-isletme-ve-saha-ekranlari-ayrintilari]] — 13 ve 14'ün prompt yazılırken verilen kararları
- [[2026-12-26-saha-saatleri-ve-takvim-ekrani-ayrintilari]] — 15 ve 16'nın prompt yazılırken verilen kararları
- [[2026-12-30-oyuncu-ekranlari-kod-ayrintilari]] — aynı oturumun oyuncu ekranları

## Kaynaklar
- Oturum `cade9c1d-c0db-4df9-9ae8-5a7c838e5243`, 2026-12-30 14:15 — önceki oturumdan kalan üç karar
- Aynı oturum, 2026-12-30 14:41 — 15'in kararları
- Aynı oturum, 2026-12-30 15:24 — 16'nın kararları
- Aynı oturum, 2026-12-30 17:36 — özetin onayı
