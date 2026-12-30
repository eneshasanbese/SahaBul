---
tur: karar
durum: aktif
guncelleme: 2026-12-28
tags: [arama, odeme, rezervasyon]
kaynak:
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27.jsonl
  - wiki/raw/sessions/0faeafc0-019f-4ba0-a541-815caabaf35d.2026-12-27-2.jsonl
  - wiki/raw/sessions/fb2ea14f-1cce-4689-beab-10ff9b9bcf1e.2026-12-28.jsonl
tarih: 2026-12-27
karar_veren: kullanici
yetkili_kaynak: docs/05-ui-ux-guidelines.md
---

# Arama, ödeme ve rezervasyon ayrıntıları

> Yeni saat hangi nedenle ayrılamazsa ayrılamasın eskisi boşalır; bağlantı kopunca ödemenin ve iptalin gerçek sonucu backend'den öğrenilir.

## Karar
Ayrıntı [arayüz dokümanında](../../docs/05-ui-ux-guidelines.md) Ekran 7, 8, 10 ve 12'de ve 17–23 numaralı prompt'lardadır; eski ayırmanın boşalması [FR-28](../../docs/02-functional-requirements.md)'dedir.

**Arama ve saha sayfası (17, 20, 21)**
- Görünmeyen sahanın yorumlarını yalnız sahibi ve çalışanı görür. Yorumda yazanın güncel adı görünür.
- Dolu saatin nedeni oyuncuya gönderilmez; oyuncunun kendi ayırdığı saat de dolu görünür.
- Seçilen saat bu sırada başladıysa arama hata vermez, "Uygun saha bulunamadı" çıkar.
- İl filtresi kaldırılınca tarih ve saat de kalkar. Saat 23:00'ten sonra bugün listede görünmez. Fiyata 0 yazılırsa alan boş sayılır.
- Favorilerim'den açılan sahaya aramadaki tarih ve saat geçmez.
- Saha yayından kalkmışsa ve saat sayfa açıkken başladıysa ayrı yazılar çıkar.
- Saat ayrılırken başka seçim yapılamaz. Ödemeden dönünce gün seçili kalır, saat yeniden seçilir.
- Yol tarifi Android'de Google Haritalar'ı, iPhone'da Apple Haritalar'ı açar.

**Saat ayırma ve ödeme (18, 22)**
- Yeni saat herhangi bir nedenle ayrılamazsa eski ayırma yine boşalır.
- Geç ulaşan ödemeden sonra ikinci ödeme alınmaz. Aynı anda iki sahada saat ayırmaya çalışan oyuncu birini alır.
- Bağlantı koparsa sonuç 30 saniye kendiliğinden sorulur, sonra "Yeniden sor" çıkar.
- Ödeme alınmadıysa form dolu hâliyle geri gelir. Ödeme sürerken süre dolarsa önce sonuç beklenir; pencere açıkken dolarsa pencere kapanır.
- Telefon, kart bilgilerini kaydetmeyi önermez.

**Rezervasyon ve iptal (19, 23)**
- İptal penceresi açıkken maç başlarsa işletme ve yönetici "Maç başladığı için iptal edilemez." görür. Başkası iptal ettiyse pencere yazısız kapanır.
- Oyuncu kendisi iptal edince de "Ücretin iade edildi" bildirimi alır.
- Müşterinin e-postası işletmeye ve yöneticiye gösterilmez.
- İptal ederken bağlantı koparsa ekran rezervasyonun gerçek durumunu gösterir. Arama uygulaması açılamazsa yazıyla bildirilir.

## Bağlam
Bu kararları agent prompt yazarken verdi ve "uymayan varsa söyle" diyerek bildirdi. Kullanıcı o sırada tek tek cevaplamadı; wiki özetinde bunların onaylanmış sayılacağı söylenince "evet, hepsini onaylıyorum" dedi.

## Gerekçe
- Tarih ve saat, il olmadan aranamaz; il kalkınca bu yüzden onlar da kalkar.
- FR-58 iadenin bildirileceğini söyler, kimin iptal ettiğini ayırmaz.

## Vazgeçilen seçenekler
Başka seçenek konuşulmadı.

## Sonuçlar
- Eski ayırmanın boşalması, kullanıcının yalnız dolmuş saat için koyduğu kuralı genişletir: [[2026-12-25-odemeden-cikinca-saat-bosalir]].
- Spring'in ayrıntılı logu hatalı yazılan kart numarasını kaydettiği için 18 bu logu yasaklar.
- Ödeme beklerken maçın başlaması ve açık sayfada saatlerin yenilenmesi bu onayın dışındaydı; 2026-12-28'de kararlaştırıldı: [[2026-12-28-mac-baslasa-da-odeme-alinir]], [[2026-12-28-saatler-uygulama-one-gelince-yenilenir]].

## Bağlantılar
- [[arayuz]] — arayüz kararlarının toplandığı konu
- [[2026-12-28-saatler-uygulama-one-gelince-yenilenir]] — Saha sayfasındaki saatlerin yenilenmesi
- [[2026-12-28-mac-baslasa-da-odeme-alinir]] — ödeme beklerken başlayan maç
- [[2026-12-24-saha-gezme-ekranlari-kurallari]] — arama ve saha sayfasının önceki kuralları
- [[2026-12-25-oyuncu-ekranlari-kurallari]] — ödeme ekranının önceki kuralları
- [[2026-12-25-odemeden-cikinca-saat-bosalir]] — genişletilen kural
- [[2026-12-26-bildirim-metinleri]] — iade bildiriminin metni
- [[2026-12-27-suren-mac-yazisi]] — süren maçın iptal notu
- [[2026-12-30-oyuncu-ekranlari-kod-ayrintilari]] — kod yazılırken netleşen ayrıntılar
- [[2026-12-30-rezervasyon-yorum-ve-ilan-kod-ayrintilari]] — rezervasyon ekranlarının kod yazılırken netleşen ayrıntıları

## Kaynaklar
- Oturum `0faeafc0-019f-4ba0-a541-815caabaf35d`, 2026-12-26 21:22 ve 22:14, 2026-12-27 02:42 — arama ve saha sayfası
- Aynı oturum, 2026-12-26 21:45 ve 2026-12-27 03:58 — saat ayırma ve ödeme
- Aynı oturum, 2026-12-26 21:57 ve 2026-12-27 11:09 — rezervasyon ve iptal
- Aynı oturum, 2026-12-27 16:25 — toplu onay
- Oturum `fb2ea14f-1cce-4689-beab-10ff9b9bcf1e`, 2026-12-28 21:30 — dışarıda kalan iki sorunun kapanması
