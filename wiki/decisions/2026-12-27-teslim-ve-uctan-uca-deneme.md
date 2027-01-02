---
tur: karar
durum: aktif
guncelleme: 2027-01-02
tags: [teslim, test, mobil]
kaynak:
  - wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.2026-12-28.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2027-01-02.jsonl
tarih: 2026-12-27
karar_veren: kullanici
yetkili_kaynak: docs/03-technical-architecture.md
---

# APK GitHub Releases'tan verilir, senaryolar iki yolla denenir

> Uçtan uca senaryolar backend'de otomatik, telefonda elle denenir; imzalı APK GitHub Releases'tan indirilir.

## Karar
Yayınlama ve test kuralları [mimarinin](../../docs/03-technical-architecture.md) 12. ve 13. bölümlerinde, simgenin çizimi [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md), adımlar [39](../../docs/prompts/39-release.md) numaralı prompt'tadır.

- **Senaryolar:** Backend testi olarak kendiliğinden koşar, sonra yayındaki backend'le gerçek telefonda bir kez elle denenir.
- **APK:** GitHub Releases'a yüklenir; depoya kısa bir README eklenir.
- **Uygulama simgesi:** Koyu yeşil zeminde beyaz saha çizgisi.
- **Örnek veri:** Ayrıca hazırlanmaz. Telefondaki denemede oluşan işletme, saha, rezervasyon ve ilan silinmez, sunumda kullanılır.
- **Alanlara test kimliği verilmez:** Yazılmış prompt'lar değişmez.

## Bağlam
Agent 39'u yazmadan önce sordu. Kullanıcı senaryo sorusunda, projenin unit, integration, Selenium ve E2E testlerini başka bir projede yazacağını söyleyip hangisini seçmesi gerektiğini sordu. İki projenin testlerinin birbirine engel olmadığı açıklanınca önerileni seçti.

## Gerekçe
Kullanıcı ayrıca gerekçe belirtmedi; sonunda bütün konularda agent'ın önerdiği seçeneği aldı.

## Vazgeçilen seçenekler
- **Senaryoları yalnız telefonda elle denemek:** Kod değişince her şeyi yeniden elle denemek gerekirdi.
- **Senaryoları telefonda da otomatik koşmak (`integration_test`):** E-posta kodlarını okumak için backend'e yalnız teste özel bir yol gerekirdi. İlk soruda sunuldu, ikincisinde yoktu.
- **APK'yı yalnız dosya olarak iletmek.**
- **"S" harfli simge veya kullanıcının kendi görseli.**
- **Hazır örnek veri dosyası:** Tarihleri eskirdi. **Boş bırakmak** da sunuldu.
- **Alanlara Appium için sabit kimlik vermek:** Bütün ekran prompt'larının yeniden elden geçmesi gerekirdi.

## Sonuçlar
- İmzalı APK 2027-01-01'de GitHub'da `v1.0.0` olarak yayınlandı. Telefondaki senaryolar yedi turda denendi ve geçti; ikinci telefon olarak emülatör kullanıldı.
- APK'yı herkesin indirebilmesi için deponun herkese açık olması gerekir. Depo açık; kullanıcı 2026-12-31'de açık kalmasını onayladı. Bütün geçmiş, wiki ve commit'lerdeki e-posta adresi de görünür; agent bunu sorarken söyledi. Geçmişte bilinen anahtar biçimleri tarandı, gerçek bir gizli değer çıkmadı.
- Test projesinin konusu ertesi gün netleşti: [[2026-12-28-selenium-testleri-ayri-projede]].

## Bağlantılar
- [[acik-kararlar]] — sunum günü için kalan adımlar
- [[2026-12-28-selenium-testleri-ayri-projede]] — diğer projedeki testler
- [[2026-12-27-telefon-bildirimi-ve-apk-ayrintilari]] — 39'un diğer ayrıntıları
- [[2026-12-24-tema-yazi-tipi-ve-simgeler]] — simgenin rengi ve çizgisinin geldiği tasarım
- [[2026-12-19-render-ve-neon-ucretsiz-plan]] — telefonun bağlandığı yayındaki backend
- [[2026-12-29-uygulama-ek-ayarsiz-canli-adrese-baglanir]] — APK'nın bağlandığı adres

## Kaynaklar
- Oturum `fb2ea14f-1cce-4689-beab-10ff9b9bcf1e`, 2026-12-27 23:24 — kullanıcının ilk cevapları ve sorusu
- Aynı oturum, 2026-12-27 23:27 — senaryo ve test kimliği seçimleri
- Aynı oturum, 2026-12-28 00:01 — uygulanması
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-31 — deponun açık kalması
- Aynı oturum, 2027-01-01 17:25 ve 19:27 — yayınlanan APK ve 7. turun bitmesi
