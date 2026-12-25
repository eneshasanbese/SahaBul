---
tur: ders
durum: tamamlandi
guncelleme: 2026-12-25
tags: [arayuz, calisma-duzeni]
kaynak:
  - wiki/raw/sessions/02d2bc1d-9ccb-410b-9395-f60a3fcb3d4e.jsonl
  - wiki/raw/sessions/527dc4e5-6792-4ec0-8398-e9c120975cb4.jsonl
---

# Çizimde dokümanda olmayan içerik az tutulur

> 58 maddelik "dokümanda olmayanlar" listesi kullanıcıya fazla geldi. Çizim mevcut bileşenlerle yapılır; karar gerektiren az sayıda konu ayrı sorulur.

## Belirti
3. parçanın ilk çiziminde 72 çizim ve kullanıcının onaylaması beklenen 58 madde vardı. Kullanıcı "çok fazla dokümanda olmayan var, sen buraları biraz abarttın ve çok karmaşık olmuş" deyip ekranların yeniden tasarlanmasını istedi.

## Kök neden
Komut, eksik bir ölçü veya kural gerekince agent'ın kendisinin seçip listelemesini söylüyordu; sayı sınırı yoktu. Küçük ölçülerle gerçek ürün kararları aynı listede durduğu için neyin karar beklediği görünmüyordu.

## Çözüm
Ekranlar baştan çizildi: 51 çizim. Yeni parçalar çizimin üstünde "yeni" etiketiyle gösterildi; kullanıcının karar vermesi gereken konular 6 soruya indi ve seçenekleriyle soruldu. Altısı da karara bağlandı.

## Önlem
- 4. ve 5. parçada önce mevcut ortak bileşenler kullanılır; yenisi ancak gerekliyse eklenir.
- Ürün kararı ile ölçü gibi küçük ayrıntı ayrılır. Kullanıcıya yalnız kararlar, öneri ve seçenekle sorulur.
- Yeni içerik çizimin üstünde işaretlenir; uzun liste okutulmaz.

## Bağlantılar
- [[2026-12-24-arayuz-parca-parca-cizimle]] — çizim ve onay süreci
- [[kisa-ve-konuda-cevap]] — kısa ve konuda kalma dersi
- [[2026-12-25-oyuncu-ekranlari-oturumu]] — dersin çıktığı iş

## Kaynaklar
- Oturum `02d2bc1d-9ccb-410b-9395-f60a3fcb3d4e`, 2026-12-24 20:20 — çizim komutu
- Aynı oturum, 2026-12-24 21:09 — 72 çizim ve 58 madde
- Aynı oturum, 2026-12-24 21:26 — kullanıcının tepkisi
- Oturum `527dc4e5-6792-4ec0-8398-e9c120975cb4`, 2026-12-24 21:49 — 51 çizim ve 6 soru
