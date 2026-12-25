---
tur: ders
durum: tamamlandi
guncelleme: 2026-12-24
tags: [calisma-duzeni]
kaynak:
  - wiki/raw/sessions/2fe311e0-54ae-48cc-8552-e1eefb569728.jsonl
---

# Cevap kısa olur ve sorulan konuda kalır

> Kullanıcı tek soru sorduğunda, ilgisiz öneri ve araştırma eklenmeden o soru cevaplanır.

## Belirti
Arayüz oturumunda cevaplar sorulmayan önerilerle uzadı: skill kurma teklifi tekrarlandı, eksik listeleri ve sonraki adımlar her mesaja eklendi. Kullanıcı hasta olduğunu ve bazı şeyleri anlayamadığını söyledi; bir açıklamayı iki kez yeniden istedi. Sonunda "bazı şeylerin çok dışına çıkarak cevap veriyorsun" dedi.

## Kök neden
Agent her mesajda bütün açık işleri ve önerilerini tekrar etti; kullanıcının asıl sorusu bunların arasında kayboldu.

## Çözüm
Cevaplar kısaltıldı: önce sorunun cevabı, sonra en fazla bir soru veya onay.

## Önlem
- Önce sorulan soru cevaplanır; bir mesajda en fazla bir yeni konu açılır.
- Kullanıcı bir öneriyi reddettiyse (ör. skill eklemek) yeniden önerilmez.
- Teknik terim yerine kullanıcının kelimeleri kullanılır; örnek veya küçük çizim uzun açıklamadan iyidir.

## Bağlantılar
- [[2026-12-24-arayuz-tasarimi-oturumu]] — dersin çıktığı oturum
- [[uzun-iste-kapsam-onceden-soylenir]] — uzun işte yapılacakların baştan söylenmesi
- [[cizimde-yeni-icerik-az-tutulur]] — aynı dersin çizimdeki hâli

## Kaynaklar
- Oturum `2fe311e0-54ae-48cc-8552-e1eefb569728`, 2026-12-24 10:53 — "hasta olduğumdan pek anlayamıyorum"
- Aynı oturum, 2026-12-24 15:24 — "çok dışına çıkarak cevap veriyorsun"
