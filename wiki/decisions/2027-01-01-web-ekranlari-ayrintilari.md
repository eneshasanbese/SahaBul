---
tur: karar
durum: aktif
guncelleme: 2027-01-02
tags: [web, arayuz]
kaynak:
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-01-3.jsonl
  - wiki/raw/sessions/44d99d9e-9d03-4be6-aa46-a744a2d741d8.2027-01-02.jsonl
tarih: 2027-01-01
karar_veren: kullanici
yetkili_kaynak: gerekmez
---

# Web ekranlarının mobilden ayrılan ayrıntıları

> Seçimler sayfanın adresinde durur, sıralı listeler tek sütundur, açık duran sayfa yeni bildirimi kendiliğinden göstermez.

## Karar
Yazılar, akışlar ve hata mesajları [docs/05'ten](../../docs/05-ui-ux-guidelines.md) okunur. Yalnız web'e özel olanlar şunlardır:

- **Adres:** Seçilen sekme, filtre ve tarih sayfanın adresinde durur.
- **Tek sütun:** Yorumlar, ilan ayrıntısı ve bildirimler geniş ekranda da ortada tek sütundur.
- **Tema:** İlk seçenekte mobildeki "Telefon ayarına uy" yerine "Cihaz ayarına uy" yazar.
- **Bildirimler:** Liste ve menüdeki sayı, sayfa değişince veya sekmeye dönünce yenilenir. Açık duran sayfa yeni bildirimi kendiliğinden göstermez.
- **Kaydırma çubuğu:** Yeri her sayfada ayrılır; çubuk çıkınca veya pencere açılınca sayfa yana kaymaz (2027-01-02).

## Bağlam
Kararları agent 3. aşamadaki ekranları yazarken verdi ve her işin sonunda bildirdi. Kullanıcı 2027-01-01 17:40'ta özet olarak görüp onayladı. Kaydırma çubuğu, kullanıcının ekranlar arasında geçerken sayfanın titrediğini görmesiyle eklendi.

## Gerekçe
- **Adres:** Sayfa yenilenince veya geri dönünce seçim kaybolmaz.
- **Tek sütun:** İki sütunda bildirimlerin zaman sırası karışıyordu. Yorumlar ve ilan ayrıntısı için ayrıca gerekçe yazılmadı.
- **Tema:** Site bilgisayarda da açılıyor.
- **Bildirimler:** Sürekli sormak Render'ı hep uyanık tutardı.
- **Kaydırma çubuğu:** Kısa sayfadan uzun sayfaya geçince çubuk çıkıyor ve içerik 7,6 piksel sola kayıyordu.

## Vazgeçilen seçenekler
- **Bildirimleri belli aralıklarla sormak:** Render uyuyamazdı.

## Sonuçlar
- Kalan ekranların hepsi aynı gün bitti. Kullanıcı 2027-01-02'de arayüzleri canlıda hem mobilden hem web'den denedi, sorun bulmadı.
- Titreme canlıda ölçülerek doğrulandı: logo kısa sayfada, uzun sayfada ve pencere açıkken aynı yerde. İki Selenium testi bunu sınıyor.

## Bağlantılar
- [[sahabul-web]] — SahaBul-Web'in bütün kararları
- [[2026-12-30-web-arayuzu-react-ile]] — ekranların kapsamı ve sırası
- [[2026-12-28-saatler-uygulama-one-gelince-yenilenir]] — mobilde aynı yenilenme yaklaşımı
- [[acik-kararlar]] — canlı denemenin kapandığı liste

## Kaynaklar
- Oturum `44d99d9e-9d03-4be6-aa46-a744a2d741d8`, 2027-01-01 12:44 ve 16:13 — seçimlerin adreste durması
- Aynı oturum, 2027-01-01 13:45 — yorumlar ve ilan ayrıntısının tek sütun olması
- Aynı oturum, 2027-01-01 14:22 — tema yazısı
- Aynı oturum, 2027-01-01 17:35 — bildirimlerin sütunu ve yenilenmesi
- Aynı oturum, 2027-01-01 17:40 — kullanıcının onayı
- Aynı oturum, 2027-01-02 11:20 – 12:24 — titremenin nedeni, düzeltilmesi ve canlıda ölçülmesi
- Aynı oturum, 2027-01-02 14:48 — kullanıcının canlı denemesi
