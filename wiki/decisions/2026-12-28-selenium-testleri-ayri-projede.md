---
tur: karar
durum: aktif
guncelleme: 2026-12-28
tags: [test, calisma-duzeni]
kaynak:
  - wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.2026-12-28.jsonl
tarih: 2026-12-28
karar_veren: kullanici
yetkili_kaynak: gerekmez
---

# Selenium testleri SahaBul-Web projesindedir

> Kullanıcı Selenium testlerini ayrı SahaBul-Web projesinde web üzerinde yazacak; o projede mobil uygulama test edilmeyecek.

## Karar
Selenium testleri bu depoda değil, SahaBul-Web projesinde yazılır. Bu depodaki testler [mimarinin](../../docs/03-technical-architecture.md) 13. bölümündeki gibi kalır.

## Bağlam
Kullanıcı 39 yazılırken unit, integration, Selenium ve E2E testlerini başka bir projede yazacağını söyledi. Agent, Selenium'un yalnız tarayıcıda çalıştığını hatırlatıp Appium'un kabul edilip edilmediğinin hocaya sorulmasını önerdi. Kullanıcı o projede web'i test edeceğini söyleyince soru kapandı.

## Gerekçe
Selenium web arayüzünü test eder; test edilecek uygulama da web'dir.

## Vazgeçilen seçenekler
- **Mobil uygulamayı Appium ile test etmek:** Gerek kalmadı.

## Sonuçlar
Bu projenin dokümanlarında ve prompt'larında değişiklik gerekmez.

## Bağlantılar
- [[2026-12-27-teslim-ve-uctan-uca-deneme]] — bu depodaki senaryo testleri
- [[2026-12-28-kod-asamasi-duzeni]] — aynı projede yazılan backend

## Kaynaklar
- Oturum `fb2ea14f-1cce-4689-beab-10ff9b9bcf1e`, 2026-12-27 23:24 — testlerin başka projede yazılacağı
- Aynı oturum, 2026-12-28 00:01 — agent'ın Selenium ve Appium notu
- Aynı oturum, 2026-12-28 21:44 — kullanıcının açıklaması
