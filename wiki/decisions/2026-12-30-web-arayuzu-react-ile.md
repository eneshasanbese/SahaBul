---
tur: karar
durum: aktif
guncelleme: 2027-01-02
tags: [web, arayuz, kapsam]
kaynak:
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01.jsonl
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01-3.jsonl
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-02.jsonl
tarih: 2026-12-30
karar_veren: kullanici
yetkili_kaynak: gerekmez
---

# Web arayüzü React ile yazılır, hedef mobildeki 24 ekrandır

> Web arayüzü React ile yazılır; önce ana akış, sonra testler, en son kalan ekranlar gelir.

## Karar
- **Kapsam:** Mobildeki 24 ekranın yaptığı işler web'de de yapılır.
- **Sıra:** Ana akış → Selenium ve AI Agent testleri → kalan ekranlar. Kalanlar süre yettikçe eklenir.
- **Araçlar:** React, TypeScript ve Vite.
- **Klasör:** `web/`, `backend/` ile yan yanadır.
- **Yayın:** Derlenen sayfaları backend aynı adreste sunar; ikinci bir yayın yoktur.
- **İlerleme** SahaBul-Web'deki [WEB-PLAN.md](https://github.com/eneshasanbese/SahaBul-Web/blob/main/WEB-PLAN.md) dosyasından izlenir. Renkler, yazılar ve akışlar [docs/05'ten](../../docs/05-ui-ux-guidelines.md) okunur, sayfa düzeni web'e göre tasarlanır.

## Bağlam
Kullanıcı ilk planda 5–6 sayfalık bir web arayüzü istemişti. 2026-12-30'da neden bu kadar az olduğunu, mobil ekranların web hâlinin yapılıp yapılamayacağını sordu. React'i ve sıranın bir dosyada tutulmasını da kullanıcı istedi.

## Gerekçe
- **Sıra:** Süre yetmezse yalnız ek sayfalar eksik kalır, testler tamamlanmış olur.
- **React:** Selenium ile sorunsuz çalışır; takvim, saat seçimi ve ödeme sayacı gibi sayfalar daha kolay yazılır.
- **TypeScript:** API alanlarındaki yazım hataları derlemede yakalanır.
- **Aynı adres:** İkinci yayın ve ek ayar gerekmez.

## Vazgeçilen seçenekler
- **5–6 sayfayla yetinmek:** Ders şartı değildi; yalnız süreyi testlere ayırmak için seçilmişti.
- **Flutter uygulamasını web'e çevirmek:** Sayfayı çoğunlukla tek çizim alanı olarak üretir, Selenium düğmeleri zor bulur.
- **Kodu `backend/web/` içinde tutmak:** Agent önerdi ve iskelet öyle yazıldı. Kullanıcı aynı akşam iki klasörün yan yana durmasını istedi.

## Sonuçlar
- Ana akışın sekiz işi 2026-12-30'da bitti: hesap, saha arama, saha sayfası, ödeme, rezervasyonlar, takvim ve işletme başvuruları.
- `Dockerfile` depo köküne taşındı; Render'da Root Directory boş bırakılır.
- Kalan ekranlar 2027-01-01'de bitti (3.1–3.10); mobildeki 24 ekranın web hâli tamamlandı. Web'e özel ayrıntılar: [[2027-01-01-web-ekranlari-ayrintilari]].
- Kullanıcı 2027-01-02'de arayüzleri canlıda hem mobilden hem web'den denedi, sorun bulmadı.
- Backend'in sunduğu sayfa, yeni yayından sonra bazı tarayıcılarda eski kalıyordu; düzeltildi: [[yeni-yayin-tarayicida-eski-kalabilir]].

## Bağlantılar
- [[sahabul-web]] — SahaBul-Web'in bütün kararları
- [[2026-12-28-tek-backend-sahabul-web-deposunda]] — web'in bağlandığı backend
- [[2026-12-24-yirmi-dort-ekran]] — hedef alınan ekranlar
- [[2026-12-30-test-turleri-ve-pipeline-sirasi]] — web'i de derleyen pipeline
- [[2026-12-28-selenium-testleri-ayri-projede]] — bu arayüzü sınayan testler
- [[2027-01-01-web-ekranlari-ayrintilari]] — ekranların web'e özel ayrıntıları
- [[yeni-yayin-tarayicida-eski-kalabilir]] — sayfaların sunulmasından çıkan ders
- [[acik-kararlar]] — canlı denemenin kapandığı liste

## Kaynaklar
- Oturum `44d99d9e-9d03-4be6-aa46-a744a2d741d8`, 2026-12-28 21:57 — 5–6 sayfalık ilk plan
- Aynı oturum, 2026-12-30 18:37 – 18:39 — kapsam ve sıra
- Aynı oturum, 2026-12-30 18:40 ve 18:43 — React, plan dosyası, Vite ve TypeScript
- Aynı oturum, 2026-12-30 20:01 ve 20:11 — klasörün taşınması
- Aynı oturum, 2027-01-01 12:17 – 17:35 — kalan ekranların yazılması
- Aynı oturum, 2027-01-02 14:48 — kullanıcının canlı denemesi
