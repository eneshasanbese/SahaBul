---
tur: karar
durum: aktif
guncelleme: 2027-01-02
tags: [bildirim, mobil, teslim]
kaynak:
  - wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.2026-12-28.jsonl
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.2027-01-02.jsonl
tarih: 2026-12-27
karar_veren: kullanici
yetkili_kaynak: docs/03-technical-architecture.md
---

# Telefon bildirimi ve APK ayrıntıları

> Firebase'in yeni telefon anahtarı kullanılır, bütün telefonlara tek imzalı APK kurulur.

## Karar
Teknik kurallar [mimarinin](../../docs/03-technical-architecture.md) 10–12. bölümlerinde, ekrandaki davranış [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 6 ve "Simgeler"de, adımlar [38](../../docs/prompts/38-notification-screen.md) ve [39](../../docs/prompts/39-release.md) numaralı prompt'lardadır.

**Telefon bildirimi (38)**
- Firebase'in yeni telefon anahtarı kullanılır, çünkü eski yöntem kullanımdan kalkıyor.
- Oturum yokken bildirime dokununca Giriş açılır; girişten sonra bildirimin ekranı açılmaz.
- Bildirimin ekranı kişinin rolüne kapalıysa rolün ilk ekranı açılır.
- Okundu bilgisi kaydedilemezse hata çıkmaz; liste yenilenince bildirim yine okunmamış görünür.
- Firebase dosyası olmadan da uygulama derlenir ve çalışır, yalnız telefon bildirimi gelmez.

**APK (39)**
- Bütün telefonlara aynı dosya kurulur (yaklaşık 59 MB); ilk sürüm 1.0.0'dır.
- İmza anahtarı depo dışında, proje sahibinde durur. Kaybolursa yeni sürüm eskisinin üstüne kurulmaz.
- README'de hesap bilgisi ve backend adresi yazmaz.
- Android 7'de simge, köşesi yuvarlak kare görünür.
- En düşük sürüm Android 7.0 kalır. İmzalı APK Android 7.0 emülatöründe açıldı ve canlı backend'e bağlandı (2027-01-01).

## Bağlam
Bu kararları agent prompt yazarken verdi ve "uymayan varsa söyle" diyerek bildirdi. Kullanıcı o sırada tek tek cevaplamadı; wiki özetinde bunların onaylanmış sayılacağı söylenince "Onaylıyorum" dedi.

## Gerekçe
Agent'ın yazdığı gerekçeler maddelerin içindedir; diğerleri için gerekçe yazılmadı.

## Vazgeçilen seçenekler
- **Alt sınırı Android 8 yapmak:** Kullanıcı sordu. Yeni APK, yeni sürüm ve doküman değişikliği gerekirdi; Android 7.0 denenip sınır korundu.
- Diğerlerinde başka seçenek konuşulmadı.

## Sonuçlar
- Kod aşamasında Firebase'de Android uygulamasını açmak ve imza anahtarını üretmek proje sahibinin işidir.
- [08](../../docs/prompts/08-notification-api.md) yeni anahtara göre, [04](../../docs/prompts/04-mobile-foundation.md) role kapalı ekrana göre değişti.
- Yatay tablette listeli ekranlar 600 genişlik sınırını aşıyordu; [05](../../docs/prompts/05-mobile-components.md) düzeltildi.

## Bağlantılar
- [[2026-12-18-firebase-yalniz-bildirim]] — Firebase'in kapsamı
- [[2026-12-26-teknik-altyapi-ayrintilari]] — bildirimin gittiği telefonlar ve backend ayarı
- [[2026-12-27-bildirim-izni-ilk-giristen-sonra]] — iznin zamanı ve açıkken gelen bildirim
- [[2026-12-27-teslim-ve-uctan-uca-deneme]] — APK'nın dağıtımı ve denemeler
- [[2026-12-26-kucuk-telefon-ve-tablet]] — 600 genişlik sınırı
- [[2026-12-31-sikayet-rapor-ve-bildirim-kod-ayrintilari]] — bildirim ekranının kod yazılırken netleşen ayrıntıları
- [[arayuz]] — arayüz kararlarının toplandığı konu

## Kaynaklar
- Oturum `fb2ea14f-1cce-4689-beab-10ff9b9bcf1e`, 2026-12-27 22:08 — 38'in kararları
- Aynı oturum, 2026-12-28 00:01 — 39'un kararları
- Aynı oturum, 2026-12-28 21:47 — toplu onay
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2027-01-01 17:29 – 17:52 — Android 7.0 sınırı ve denemesi
