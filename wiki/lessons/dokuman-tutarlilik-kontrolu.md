---
tur: ders
durum: tamamlandi
guncelleme: 2026-12-23
tags: [pdd, dokuman]
kaynak:
  - wiki/raw/sessions/c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a.jsonl
---

# Numara kontrolü dokümanların tutarlı olduğunu göstermez

> Script "eksik FR yok" dese de çelişki kalabilir; kural değişince onu sayan listelere bakılır ve bitirmeden dokümanlar baştan sona okunur.

## Belirti
`docs/04` yazıldıktan sonra kontrol "çelişki yok" dedi. Sonraki okumaların her birinde yeni çelişki veya eksik çıktı:
- Doğrulanmamış kişinin rolü değişebiliyordu, ama `docs/06`'daki "Rol yalnız şu durumlarda değişir" listesi bunu saymıyordu. Aynı liste daveti kabul eden kişide de eksik kaldı.
- Parola sıfırlama e-postanın kayıtlı olduğunu gizliyordu; mimarideki "e-posta gönderilemezse hata döner" cümlesi bunu açığa çıkarıyordu.
- Proje tanımındaki kısa kurallar, gereksinimlerdeki ayrıntıyla ters düşüyordu.

## Kök neden
- Script yalnız numaraları, tablo adlarını ve bağlantıları karşılaştırır; cümlenin anlamına bakmaz.
- Kontrol, değişen maddelerle sınırlı kaldı. Aynı kural başka dokümanda liste veya özet olarak da yazıyordu.

## Çözüm
Beş doküman baştan sona okundu; bulunanlar kullanıcının onayıyla düzeltildi.

## Önlem
- Bir kural değişince "yalnız", "her", "hepsi" diyen listeler ve proje tanımındaki özet kurallar da aranır.
- Her yeni durum için sorulur: bu kişi giriş, sıfırlama, davet ve askı kurallarında ne yaşar?
- "Çelişki yok" demeden önce dokümanlar tam okunur; script yalnız yardımcıdır.

## Bağlantılar
- [[2026-12-20-veri-modeli-24-tablo]] — dersin çıktığı doküman
- [[uygulamada-yazilan-dokuman-depoya-alinir]] — dışarıdan alınan dokümanın kontrolü
- [[prompt-yazarken-gecici-projede-denenir]] — okuyarak bulunamayan hatalar

## Kaynaklar
- Oturum `c44bceb3-af79-4cf6-9f0e-c8f4f9f74f8a`, 2026-12-20 03:53 — ilk kontrol
- Aynı oturum, 2026-12-23 19:17 — rol listesindeki eksik
- Aynı oturum, 2026-12-23 19:29 ve 20:08 — sonraki okumalarda çıkanlar
