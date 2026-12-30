---
tur: karar
durum: aktif
guncelleme: 2026-12-27
tags: [isletme, mobil, arayuz]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27-2.jsonl
tarih: 2026-12-27
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# İşletme ve saha ekranlarının ayrıntıları

> Fotoğraf yüklenmeden önce JPEG'e çevrilir; bağlantı kopunca aynı saha iki kez açılmaz; kaydetme sürerken geri tuşu çalışmaz.

## Karar
Ayrıntı [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 16, 19 ve 22'de, [mimaride](../../docs/03-technical-architecture.md) ve 13, 14 numaralı prompt'lardadır.

- **İşletme penceresi** hemen açılır; bilgiler gelene kadar yükleniyor işareti, gelmezse "Yeniden dene" görünür.
- **Bekleyen başvuru rozeti** girişte, menü değişince, ekrana dönünce, uygulama öne gelince ve karar verince yenilenir. Yenilenemezse eski sayı kalır.
- **Onay, sahip formdayken gelirse** Takvim açılır, yarım form sorulmadan kapanır.
- **Telefon türü değişince** yazılan numara silinmez.
- **İl ve ilçe listesi** uygulama kapanana kadar bellekte kalır.
- **Fotoğraflar** tek tek yüklenir. Kapak hemen değişir, işlem başarısızsa eski hâline döner. Açılamayan fotoğraf ve 5 fotoğraf sınırı için yazılar eklendi.
- **Saha eklerken bağlantı koparsa** yeniden denemede önce sahanın eklenip eklenmediğine bakılır.
- **Kaydetme sürerken** geri tuşu ve sekmeler çalışmaz.
- **Yeni paket:** `image`.

## Bağlam
Bu kararları agent prompt yazarken verdi ve "uymayan varsa söyle" diyerek bildirdi. Kullanıcı o sırada tek tek cevaplamadı; wiki özetinde bunların onaylanmış sayılacağı söylenince "evet, hepsini onaylıyorum" dedi.

## Gerekçe
- Saydam olabilen resimler (ör. ekran görüntüsü) telefondan PNG gelir, backend yalnız JPEG kabul eder; `image` paketi bu yüzden eklendi.
- Kaydetme sürerken geri tuşuna basınca çıkış onayı açılıp ekranda kalıyordu.

## Vazgeçilen seçenekler
Başka seçenek konuşulmadı.

## Sonuçlar
- Çıkış onayı ekranların ortak parçası oldu.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-25-isletme-ekranlari-kurallari]] — ekranların önceki kuralları
- [[2026-12-26-isletme-saha-ve-takvim-ayrintilari]] — backend tarafındaki ayrıntılar
- [[2026-12-19-fotograflar-veritabaninda]] — fotoğrafın saklandığı yer
- [[2026-12-30-isletme-ekranlari-kod-ayrintilari]] — kod yazılırken netleşen ayrıntılar

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 18:48 — 13'ün kararları
- Aynı oturum, 2026-12-26 19:33 — 14'ün kararları
- Aynı oturum, 2026-12-27 16:25 — toplu onay
