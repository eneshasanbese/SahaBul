---
tur: ders
durum: tamamlandi
guncelleme: 2027-01-01
tags: [test, web]
kaynak:
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01.jsonl
---

# Testin sonucu bilgisayarın saatine ve internetin hızına bağlı kalmaz

> Süre sınırı tam üstünden sınanmaz, internetten alınan araç her testte yeniden sorulmaz.

## Belirti
- `PaymentTest.rejectsExpiredHold` ara sıra düştü; 700 tekrarın 125'inde başarısız oldu.
- E2E testleri 2–3 dakika yerine bir kez 21, bir kez 14,5 dakika sürdü. Testlerin hepsi geçiyordu.

## Kök neden
- Test saati tam 5 dakika ileri alıyordu, yani ödeme süresinin sınırına. Windows'un saati küçük adımlarla ilerlediği için sonuç bazen sınırın öbür tarafında kaldı.
- Selenium her testte yeni Chrome açarken uygun sürücüyü internetten sorguluyordu. Cevap gelmeyince ilk testlerin her biri dakikalarca bekledi.

## Çözüm
- Saat 5 dakika 1 saniye ileri alındı. Kullanıcı değişikliği önceden onayladı; 700 tekrarda hiç düşmedi.
- Sürücü artık koşu başına bir kez aranıyor ve bekleme süresi kısaltıldı. 36 E2E testi 2 dakika 22 saniyede bitti.

## Önlem
- Süre kuralı, sınırın açıkça bir yanında kalan değerle sınanır.
- Ara sıra düşen test yeniden çalıştırılıp geçilmez; çok kez tekrarlanıp nedeni bulunur.
- Her testte tekrarlanan hazırlıkta internete bağlı adım bırakılmaz.
- Testler geçse de sürenin birden uzaması incelenir; pipeline'daki E2E aşaması 20 dakikada durdurulur.

## Bağlantılar
- [[2026-12-30-test-turleri-ve-pipeline-sirasi]] — bu testlerin koştuğu pipeline
- [[sahabul-web]] — SahaBul-Web'in konusu

## Kaynaklar
- Oturum `44d99d9e-9d03-4be6-aa46-a744a2d741d8`, 2026-12-30 19:19, 20:01 ve 20:11 — düşen test, kullanıcının onayı ve düzeltme
- Aynı oturum, 2027-01-01 01:24 — uzun süren E2E koşusu
- Aynı oturum, 2027-01-01 02:50 — sürücünün bir kez aranması
