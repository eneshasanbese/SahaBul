---
tur: kaynak
durum: tamamlandi
guncelleme: 2026-12-18
tags: [pdd, gereksinim]
kaynak:
  - wiki/raw/sessions/c9fc1ea4-4566-4699-ab18-479a8a966b80.jsonl
oturum: c9fc1ea4-4566-4699-ab18-479a8a966b80
ajan: claude-code
---

# İşlevsel gereksinimler oturumu

> Açık kalan ürün kuralları soru-cevapla netleşti ve 65 numaralı gereksinim yazıldı.

## Amaç
`docs/02-functional-requirements.md` dosyasını kullanıcıyla birlikte yazmak; kullanıcı onaylamadan dosyaya dokunmamak.

## Ne yapıldı
- Kullanıcının yedi konusu ve agent'ın gördüğü eksikler tek tek, seçenekli soruldu.
- Taslakta agent'ın sorulmadan eklediği maddeler işaretlendi. Kullanıcı altı maddede düzeltme veya ekleme istedi, kalanları toplu onayladı.
- [docs/02-functional-requirements.md](../../../docs/02-functional-requirements.md) yazıldı, proje tanımındaki Kural 3 güncellendi.
- Ham kayıt oturum sürerken, 23:00'te alındı. Bu wiki işleminin onayı ve sayfaların yazımı kayıtta yoktur.

## Önemli prompt'lar ve sonuçları
| İstenen | Çıkan | Yapılan düzeltme |
|---|---|---|
| Soruların tek tek, seçenekli ve önerili sorulması | Her kararın kendi sorusu | Yok |
| Belirsiz ödeme sorusunun daha açık sorulması | İki oyunculu örnekle anlatım | Ek süre 1 dakika oldu, ödeme süresi 10'dan 5 dakikaya indi |
| Gece saatinin cumartesi takviminde, cuma fiyatıyla olması | Gerçek tarihli takvim | Agent'ın önerisi değişti |
| Bildirimin Firebase'siz yapılması | Üç yolun karşılaştırması | Firebase yalnız bildirim için kabul edildi |
| İlanda birden çok kişi tanımlanması | Satırlı ilan yapısı | İstek, kabul ve filtre maddeleri satıra göre yeniden yazıldı |
| Tarih ve saatten önce il seçilmesi | Sıralı arama | FR-22 değişti |
| "Kuyruk mu oluşacak?" | Seçimin ilan sahibinde olduğunun açıklanması | Seçim kuralı ve isteği geri çekme eklendi |

## Kararlar
- [[2026-12-18-bir-saatlik-tek-dilim]]
- [[2026-12-18-rezervasyon-14-gun-siniri]]
- [[2026-12-18-son-dakika-satisi]]
- [[2026-12-18-dolu-saat-kapatilamaz]]
- [[2026-12-18-dort-fiyat-ve-gece-saatleri]]
- [[2026-12-18-odeme-suresi-5-dakika]]
- [[2026-12-18-girissiz-gezinme-ve-kodla-dogrulama]]
- [[2026-12-18-calisan-daveti]]
- [[2026-12-18-vergi-numarali-basvuru]]
- [[2026-12-18-il-ilce-aramasi]]
- [[2026-12-18-oyuncu-ilani-kurallari]]
- [[2026-12-18-firebase-yalniz-bildirim]]
- Genişleyen kararlar: [[2026-12-18-odeme-ekranini-kendimiz-yaziyoruz]] (kart kuralları), [[2026-12-18-yorum-kurallari]] (cevaplar)

Telefon rezervasyonlarının raporda ayrı satırda gösterilmesi, 3D Secure ve hesap silmenin ertelenmesi ile küçük sınırlar (parola, kilitlenme, fotoğraf sayısı gibi) yalnız gereksinim dokümanındadır.

## Sorunlar
Yok.

## Açık konular
- [[acik-kararlar]] — iyzico anahtarlarının denenmesi ve e-posta servisi
- Sıradaki doküman: `docs/03-technical-architecture.md`

## Bağlantılar
- [[acik-kararlar]] — bu oturumdan kalan konular
- [[2026-12-18-proje-tanimi-oturumu]] — önceki dokümanın oturumu

## Kaynaklar
- Oturum `c9fc1ea4-4566-4699-ab18-479a8a966b80`, 2026-12-18 15:08-23:00
