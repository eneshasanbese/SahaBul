---
tur: ders
durum: tamamlandi
guncelleme: 2027-01-01
tags: [test, web]
kaynak:
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01.jsonl
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01-3.jsonl
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01-4.jsonl
---

# Testin sonucu bilgisayarın saatine ve internetin hızına bağlı kalmaz

> Süre sınırı tam üstünden sınanmaz, internetten alınan araç her testte yeniden sorulmaz.

## Belirti
- `PaymentTest.rejectsExpiredHold` ara sıra düştü; 700 tekrarın 125'inde başarısız oldu.
- E2E testleri 2–3 dakika yerine bir kez 21, bir kez 14,5 dakika sürdü. Testlerin hepsi geçiyordu.
- Ajanın ilk pull request'indeki ödeme testi hafta içi geçiyordu ama yarının tarihiyle denenince düştü. Favori testi de kayıt 1 saniye yavaşlatılınca düştü.
- Ajanın iki testi, sınadığı kural bozulunca da geçti: biri fiyat filtresi, diğeri eski kayıttaki çalışan adı.

## Kök neden
- Test saati tam 5 dakika ileri alıyordu, yani ödeme süresinin sınırına. Windows'un saati küçük adımlarla ilerlediği için sonuç bazen sınırın öbür tarafında kaldı.
- Selenium her testte yeni Chrome açarken uygun sürücüyü internetten sorguluyordu. Cevap gelmeyince ilk testlerin her biri dakikalarca bekledi.
- Ödeme testi bugünün tarihine hep hafta içi fiyatını bekliyordu. Favori testi kaydın bitmesini beklemeden sayfa değiştiriyordu.
- Filtre testindeki sahaların fiyatı aynıydı. Ad testi yalnız veritabanına bakıyordu, ekrana giden cevaba bakmıyordu.

## Çözüm
- Saat 5 dakika 1 saniye ileri alındı. Kullanıcı değişikliği önceden onayladı; 700 tekrarda hiç düşmedi.
- Sürücü artık koşu başına bir kez aranıyor ve bekleme süresi kısaltıldı. 36 E2E testi 2 dakika 22 saniyede bitti.
- Ödeme testi hep gelecek salıyı kullanıyor, favori testi kaydı bekliyor. İki kural ajanın prompt'una da eklendi.
- Filtre testinin yerine, fiyatı aralığın altında, içinde ve üstünde kalan üç sahayla sınayan test yazıldı. Ad testi projeye alınmadı.

## Önlem
- Süre kuralı, sınırın açıkça bir yanında kalan değerle sınanır.
- Fiyatı veya sonucu güne göre değişen testte günün türü sabitlenir.
- Sayfa değiştirmeden önce kaydın bittiği beklenir.
- Ajanın testi merge edilmeden önce okunur; başka günde ve yavaş kayıtla denenir.
- Geçen test sağlam sayılmaz: sınadığı kural geçici kopyada bozulur, test düşmüyorsa alınmaz.
- Ara sıra düşen test yeniden çalıştırılıp geçilmez; çok kez tekrarlanıp nedeni bulunur.
- Her testte tekrarlanan hazırlıkta internete bağlı adım bırakılmaz.
- Testler geçse de sürenin birden uzaması incelenir; pipeline'daki E2E aşaması 20 dakikada durdurulur.

## Bağlantılar
- [[2026-12-30-test-turleri-ve-pipeline-sirasi]] — bu testlerin koştuğu pipeline
- [[2027-01-01-ai-agent-eksik-testleri-yazar]] — testleri düzeltilen ajan
- [[arka-plandaki-is-testi-kilitler]] — ara sıra düşen testin başka bir nedeni
- [[sahabul-web]] — SahaBul-Web'in konusu

## Kaynaklar
- Oturum `44d99d9e-9d03-4be6-aa46-a744a2d741d8`, 2026-12-30 19:19, 20:01 ve 20:11 — düşen test, kullanıcının onayı ve düzeltme
- Aynı oturum, 2027-01-01 01:24 — uzun süren E2E koşusu
- Aynı oturum, 2027-01-01 02:50 — sürücünün bir kez aranması
- Aynı oturum, 2027-01-01 11:17 ve 11:31 — ajanın iki testinin sorunu ve düzeltilmesi
- Aynı oturum, 2027-01-01 18:13 – 19:44 — kural bozulunca da geçen iki test
