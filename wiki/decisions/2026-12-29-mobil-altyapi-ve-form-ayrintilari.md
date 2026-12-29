---
tur: karar
durum: aktif
guncelleme: 2026-12-29
tags: [mobil, arayuz, hesap]
kaynak:
  - wiki/raw/sessions/0a581563-d590-436a-a870-a1de28c9e175.jsonl
tarih: 2026-12-29
karar_veren: kullanici
yetkili_kaynak: docs/prompts/05-mobile-components.md
---

# Mobil altyapı, bileşen ve form ayrıntıları

> Oturum düşünce hata şeridi çıkmaz, "Yeniden dene" alanlardaki son değerleri gönderir, bugünün tarihi hep dışarıdan verilir.

## Karar
Ayrıntı [04](../../docs/prompts/04-mobile-foundation.md), [05](../../docs/prompts/05-mobile-components.md) ve [07](../../docs/prompts/07-account-screens.md) numaralı prompt'lardadır.

- **Alt menü:** Yazı sığmazsa kesilmez, küçülür ([docs/05](../../docs/05-ui-ux-guidelines.md)).
- **Kod biçimi:** Satır en çok 100 karakterdir ([00](../../docs/prompts/00-project-setup.md)).
- **Kapalı adres:** Ayrıntı ekranındayken kişiye kapalı adres açılırsa ilk ekrana dönülür.
- **Giriş yapınca** menü ekranları baştan açılır.
- **`today`:** Tarih yazan işlev ve bileşenlerde zorunludur. Bugünü veren `Formats.today()` [13'te](../../docs/prompts/13-business-screens.md) yazılır.
- **Pencereler:** Seçim penceresi seçenekleri hep işlevle alır. Onay düğmesi, aksi söylenmezse kırmızıdır. Karar penceresi basılan düğmeyi döndürür, isteği ekran yapar.
- **Listeler:** Kart aralığı 10'dur, yalnız Bildirimler'de 8.
- **Kartlar:** İlan kartı tutar almaz. Seçim çubuğu tutarı hazır yazı olarak alır.
- **İç başlık:** Geri işlevi verilmezse önceki ekrana döner. [Ödeme ekranında](../../docs/prompts/22-payment-screen.md) geri simgesi pasif olabilir veya hiç görünmez.
- **Oturum düşünce** (401) hiçbir ekranda hata şeridi çıkmaz; yalnız Giriş'teki "Oturumun kapandı" yazısı görünür.
- **"Yeniden dene"** formu, alanlarda o an yazan değerlerle gönderir.
- **Form kodu:** Gönderme ve adım mantığı ortaktır, sonraki formlar da onu kullanır.

## Bağlam
Bu kararları agent kod yazarken verdi ve "uymayan varsa söyle" diyerek bildirdi. Kullanıcı 04'ünkileri prompt'lara kendisi işledi, 05 ve 07'ninkileri agent'a işletti. `Formats.today()`'in taşınmasını agent sordu, kullanıcı onayladı.

## Gerekçe
- Tarihte yılın yazılması bugüne bağlıdır; `today` unutulursa kod derlenmez.
- `Formats.today()` 15'te yazılıyordu, oysa 13'ün İşletmeler ekranı da tarih yazıyor.
- Oturum düşünce önce bir an "Bir sorun oluştu" görünüyordu.
- Kapalı adres ve girişten sonra eski hâliyle kalan Saha arama, prompt aşamasındaki deneme kodunda hataydı.

## Vazgeçilen seçenekler
- **Seçim penceresine hazır liste vermek:** Prompt buna da izin veriyordu, kaldırıldı.
- **`Formats.today()`'i 15'te bırakmak:** 13 daha önce yazıldığı için olmadı.

## Sonuçlar
- 13, 15, 16, 21, 22, 23, 25, 29, 31, 34, 35, 37 ve 38 numaralı prompt'lar bu kararlara göre düzeltildi.
- 05'in iki yardımcı sınıfı sonraki modellerle aynı adı taşıyordu; adları `AdCardRow` ve `BookingCardBody` oldu.

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-28-kod-asamasi-duzeni]] — kararların çıktığı aşama
- [[2026-12-26-sunucu-hatasi-ve-oturum-dusmesi]] — oturum düşünce açılan ekran
- [[2026-12-26-teknik-altyapi-ayrintilari]] — mobil altyapının önceki kararları
- [[2026-12-26-hesap-ve-oturum-ayrintilari]] — hesap ekranlarının kuralları

## Kaynaklar
- Oturum `0a581563-d590-436a-a870-a1de28c9e175`, 2026-12-28 23:45 — 04'ün kararları ve deneme kodundaki iki hata
- Aynı oturum, 2026-12-29 02:11 — kullanıcının bunları prompt'lara işlemesi
- Aynı oturum, 2026-12-29 02:58 ve 09:32 — 05'in yedi kararı ve işlenmesi isteği
- Aynı oturum, 2026-12-29 09:36 — ödeme ekranının geri simgesi ve Bildirimler'in aralığı
- Aynı oturum, 2026-12-29 09:48 ve 09:50 — `Formats.today()`, karar penceresi, ilan kartı ve değişen adlar
- Aynı oturum, 2026-12-29 10:23 ve 10:34 — 07'nin kararları ve işlenmesi isteği
